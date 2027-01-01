extends Node
## Bridge autoload — CAN bridge to sloppyCAN.
##
## Web-only postMessage transport. The export head-include installs `window.__carlito`,
## stashing inbound values with a timestamp and exposing publish() for outbound. This
## autoload polls the inbound stash each physics tick (freshness-gated at 300 ms) and
## publishes telemetry at ~20 Hz, marshaling by contract name — never a hand-written field
## list. On desktop OS.has_feature("web") is false: bridge stays inactive, never touches JS.

const FRESHNESS_MS := 300           ## stale inbound past this is ignored → local input owns
const PUBLISH_HZ := 20
const PUBLISH_INTERVAL := 1.0 / PUBLISH_HZ

var _web := false
var _active := false                ## fresh bridge data arrived within FRESHNESS_MS at last poll
var _inbound := {}                  ## last fresh inbound values, keyed by contract "in" name
var _inbound_version := 0           ## contract version stamped by the peer (0 = none sent)
var _publish_accum := 0.0
var _telem: VehicleTelemetry = null ## that level's active vehicle telemetry, resolved at bind
var _version_warned := false
var _missing_warned := {}           ## out-signal names already warned as absent from telemetry
var _shape_warned := {}             ## out-signal names already warned as the wrong VALUE SHAPE
var _nonfinite_warned := {}         ## out-signal names already warned as a non-finite value
## The challenge in progress, or null. Rides the carlitoOutput ENVELOPE, not the contract: it is no
## CAN value. sloppyCAN silences its RAMN demo ECUs B and C while it is set, so hand-sent frames
## are not overwritten (ECU D stays on to light the lamps), and tells scripts when an attempt
## starts and ends.
var _runner: ChallengeRunner = null


func _ready() -> void:
	# Polls and publishes under an open menu too; InputRouter stays pausable (no toggles from menu keys).
	process_mode = Node.PROCESS_MODE_ALWAYS
	_web = OS.has_feature("web")
	if _web:
		var version := Contract.data.version if Contract.data != null else 0
		var content_hash := Contract.data.content_hash if Contract.data != null else ""
		JavaScriptBridge.eval("if(window.__carlito){window.__carlito.outVer=%d;window.__carlito.outHash=%s;}" % [
			version, JSON.stringify(content_hash)], true)


func _physics_process(delta: float) -> void:
	# Poll before InputRouter reads them same frame (autoload tick order).
	_poll_inbound()
	if not _web:
		return
	_publish_accum += delta
	if _publish_accum >= PUBLISH_INTERVAL:
		_publish_accum -= PUBLISH_INTERVAL
		_publish()


## Whether fresh bridge data is currently arriving. Drives UI and input arbitration.
func is_active() -> bool:
	return _active


## Last fresh inbound values keyed by contract "in" name ({} when inactive).
func get_input_values() -> Dictionary:
	return _inbound if _active else {}


## Set by the shell on entering (the attempt's runner) / leaving (null) a challenge.
func set_challenge(runner: ChallengeRunner) -> void:
	_runner = runner


## The envelope's `challenge` value: false outside a challenge, else the attempt's state. `t` is
## the attempt clock, which restarts on a retry or a respawn; `msg` says why an attempt failed.
static func challenge_envelope(id: String, status: ChallengeCheck.Status, elapsed: float,
		message: String) -> Variant:
	if id == "":
		return false
	var out := {"id": id, "t": snappedf(elapsed, 0.01)}
	match status:
		ChallengeCheck.Status.PASS:
			out["state"] = "passed"
		ChallengeCheck.Status.FAIL:
			out["state"] = "failed"
			out["msg"] = message
		_:
			out["state"] = "running"
	return out


func _challenge_value() -> Variant:
	if not is_instance_valid(_runner) or _runner.def == null:
		return false
	var attempt := _runner.attempt
	if attempt == null:  # the course never started: the runner already reported it as a fail
		return challenge_envelope(_runner.def.id, ChallengeCheck.Status.FAIL, 0.0, "did not start")
	return challenge_envelope(_runner.def.id, attempt.status, attempt.elapsed, attempt.message)


## The challenge id the embedding page asked for since the last call (a `carlitoCommand` message,
## stashed by the head-include), or "". Reading it clears it. The shell starts it.
func take_challenge_request() -> String:
	if not _web:
		return ""
	var id: Variant = JavaScriptBridge.eval(
			"(function(){var c=window.__carlito;if(!c||!c.cmd)return '';var v=c.cmd;c.cmd='';return v;})();", true)
	return id if typeof(id) == TYPE_STRING else ""


## Register Level's telemetry source. Resolved once per vehicle change, not per publish.
func bind(level: Node) -> void:
	_telem = null
	# A new vehicle family's telemetry starts with a clean warning slate: a signal that was
	# missing/wrong-shaped on the last family must not silence the same bug on this one.
	_missing_warned.clear()
	_shape_warned.clear()
	_nonfinite_warned.clear()
	if level != null:
		var vehicle: Node = level.get("vehicle")
		if vehicle != null:
			_telem = vehicle.get("telemetry")


func _poll_inbound() -> void:
	if not _web:
		return
	# Freshness gate in JS: stash only while fresh, else "".
	var code := "(function(){var c=window.__carlito;return (c && performance.now()-c.inT < %d) ? JSON.stringify({v:c.ver,h:c.hash,d:c.in}) : '';})();" % FRESHNESS_MS
	var raw: Variant = JavaScriptBridge.eval(code, true)
	if typeof(raw) != TYPE_STRING or (raw as String).is_empty():
		_active = false
		_inbound = {}
		return
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		_active = false
		_inbound = {}
		return
	_inbound = parsed.get("d", {})
	# Agrees with bridge_source.poll(), which reports inactive on an empty value dict.
	_active = not _inbound.is_empty()
	_inbound_version = int(parsed.get("v", 0))
	if _version_warned:
		return
	var peer_hash: Variant = parsed.get("h", "")
	var mismatch := contract_mismatch(_inbound_version, str(peer_hash) if peer_hash != null else "",
			Contract.data.version, Contract.data.content_hash)
	if not mismatch.is_empty():
		_version_warned = true
		push_warning("Bridge: %s" % mismatch)
		# The kind is the message's second word ("contract version …" / "contract content …").
		GameState.notice.emit("SLOPPYCAN CONTRACT %s MISMATCH" % mismatch.split(" ")[1].to_upper(), 0.0)


## What disagrees between the peer's contract stamp and ours ("" when nothing does). A version
## mismatch wins; a content (hash) mismatch is reported only at the same version. An absent stamp
## (0 / "") is an older peer and is not reported.
static func contract_mismatch(peer_version: int, peer_hash: String, version: int, content_hash: String) -> String:
	if peer_version != 0 and peer_version != version:
		return "contract version mismatch — sloppyCAN v%d vs game v%d" % [peer_version, version]
	if peer_version == version and not peer_hash.is_empty() and peer_hash != content_hash:
		return "contract content mismatch at v%d — sloppyCAN %s vs game %s (a copy was edited without a version bump, or not regenerated)" % [
			version, peer_hash.left(12), content_hash.left(12)]
	return ""


func _publish() -> void:
	var values := _publish_values()
	if values.is_empty():
		return
	# JSON valid in JS object-literal syntax, embeds directly to publish() with no escaping.
	JavaScriptBridge.eval("if(window.__carlito&&window.__carlito.publish)window.__carlito.publish(%s,%s);" % [
		JSON.stringify(values), JSON.stringify(_challenge_value())], true)


## The autoload can run before the first vehicle tick after a spawn or reset.
## Skip that slot, including its challenge envelope, until both describe the new run.
func _publish_values() -> Dictionary:
	if _telem == null or not _telem.has_sample:
		return {}
	var dict: Dictionary = _telem.to_bridge_dict()
	var values := {}
	# Only signals the active vehicle declares (avoid false warnings for missing PTO on cars).
	for sig in Contract.data.signals_for_vehicle(GameState.current_vehicle, "out"):
		if sig.todo:
			continue
		if not dict.has(sig.name):
			if not _missing_warned.has(sig.name):
				_missing_warned[sig.name] = true
				push_warning("Bridge: out signal '%s' has no telemetry value" % sig.name)
			continue
		var value: Variant = dict[sig.name]
		# Shape must match contract: instanced → Array of count, scalar → not Array.
		if sig.is_instanced():
			if not _is_instance_array(value, sig.count):
				_warn_shape(sig.name, "an Array of %d numbers" % sig.count, value)
				continue
		elif typeof(value) == TYPE_ARRAY:
			_warn_shape(sig.name, "a scalar (contract declares no 'count')", value)
			continue
		if not _all_finite(value):
			_warn_nonfinite(sig.name)
			continue
		values[sig.name] = value
	return values


func _warn_shape(sig_name: String, expected: String, got: Variant) -> void:
	if _shape_warned.has(sig_name):
		return
	_shape_warned[sig_name] = true
	push_warning("Bridge: out signal '%s' must be %s, got %s" % [sig_name, expected, got])


func _warn_nonfinite(sig_name: String) -> void:
	if _nonfinite_warned.has(sig_name):
		return
	_nonfinite_warned[sig_name] = true
	push_warning("Bridge: out signal '%s' has a non-finite value, skipped" % sig_name)


## Whether `value` (a scalar or an Array, per the shape check above) is safe to
## JSON.stringify into the JavaScriptBridge.eval string — a non-finite float serialises as
## bare `nan`/`inf`, which is not valid JS and throws inside eval, killing every publish.
static func _all_finite(value: Variant) -> bool:
	if typeof(value) == TYPE_ARRAY:
		for v: Variant in (value as Array):
			if typeof(v) == TYPE_FLOAT and not is_finite(v):
				return false
		return true
	return not (typeof(value) == TYPE_FLOAT and not is_finite(value))


## An instanced signal's value: an Array of exactly `count` numbers.
static func _is_instance_array(value: Variant, count: int) -> bool:
	if typeof(value) != TYPE_ARRAY or (value as Array).size() != count:
		return false
	for v: Variant in (value as Array):
		if typeof(v) != TYPE_INT and typeof(v) != TYPE_FLOAT:
			return false
	return true
