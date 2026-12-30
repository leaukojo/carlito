# Unit 8a, local sources and shaping

Read pad_layer, both local sources, key_shaper, cycles and subsystem_counts,
plus test_pad_layer, test_key_shaper, test_input_map and router_fixtures.
Checked local merge order and pad slot selection against docs/systems.md.
Action registry, router, touch UI and bridge reads remain partial.

## Held buttons

At 9f95d37 a simulated Cross press followed by focus loss with no button
release leaves the device/button entry in PadLayer._held. With the engine
action separately cleared, the next down looks like a repeat and strength
stays zero. Without that clearing, real injected InputEventAction events
with two synthetic devices leave handbrake strength at 1.0 after the
focus notification. Device 0 disconnect alone correctly leaves device 1
in control. The L1 legend also stays on without a matching release.

78a15bd releases the recorded actions with their original device IDs on
application or window focus loss. It clears the held L1 set and preserves
the session hint history. A repeated notification, late button up and
fresh press are covered. Disconnect still releases only that device.
No changes to analog axes, the parking latch or pad mappings. Both the
stubbed and real injection regressions fail separately on baseline
(exit 100). No browser focus delivery or physical controller test.

## Keyboard law

At twice STEER_V0 (20 m/s), the denominator is 5. A held key adds
0.18 of full lock per second at full softening. The test comment implied
0.1125. A temporary cubic denominator gave 0.10 and still passed 23/23
including the high-speed tap. d21d27d corrects the explanation and
checks the quadratic result. The same mutation fails (exit 100).
Restored the unmodified runtime law. Keyboard steer is shaped before
touch merge, digital pedals afterwards and pad axes last.

## Verification

Godot 4.7.1 via `bash tools/review_tests.sh tests/test_pad_layer.gd tests/test_key_shaper.gd tests/test_input_arbitration.gd tests/test_action_registry.gd tests/test_touch_controls.gd tests/test_input_map.gd`
passed 196/196. A separate 248-case run included shell menus before
strengthening the injection test. Headless tests exercise action state
and direct notifications, without OS or browser event delivery.

Full `bash tools/review_tests.sh` passed 2626/2626 in 110 suites, exit 0,
zero orphans. The runner logged debugger, missing-resource and invalid
fixture diagnostics, including stack-frame index errors during failed
resource loads. No script errors or failed tests.
