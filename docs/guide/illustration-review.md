[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Illustration review

<p class="lead">This page explains where readers lose track of a part, a value or a control, and what to change first. The inventory below pairs each chapter with its figures and a redesign suggestion.</p>

## Fine Line migration

**Bulk migration paused.** Before continuing with the former next static SVG ([understeer and oversteer](understeer.md#which-end-lets-go-first)), complete the calibration gate below. The [Fine Line example](illustration-styles.md) and [Quick access controls](design-rules.md) remain the agreed visual standard, not evidence of teaching quality.

### Pedagogical calibration before resuming

The [independent 1 January assessment](https://github.com/leaukojo/carlito/blob/d4bf224537f98f9d495d13e35e3cb84ecdc80dc2/.claude/review_journal/summary.md#independent-holiday-assessment-1-january-2027) found real improvements, but the migration overemphasised styling, layout and comparison counts instead of testing whether a novice understood the mechanism. Parking pawl is a successful reference; governor, idle screw and friction ellipse still require consequential inference (fuel control beyond the sleeve, shared shaft, and how braking limits turning, respectively). The damper's body/wheel references also merit attention. Do not discard accepted work or equate mobile screenshot checks with reader comprehension.

**Pilot only, after the user returns:**

1. Select three difficult existing examples with different explanatory problems; the governor, idle screw and friction ellipse are candidates. For each, write one concrete learning question and an expected causal answer, check real mechanical references, then explore two substantially different compositions or viewpoints. Use original SVG and verified photographs, not AI raster artwork. Keep approved prose unchanged.
2. Have a fresh independent reviewer examine each phone-size diagram without its intended explanation or expected answer. Ask them to identify what moves, what causes it, what changes next and answer the learning question. Record their actual answer before revealing the intended one; reject incorrect, ambiguous, incomplete or label-dependent explanations. Check mechanical fidelity separately. An AI reviewer is a screening step, not evidence that a real child understood; involve an actual novice if feasible.
3. Repair failed examples and repeat the blind test. Do not use further cosmetic polishing, extra labels or a passing gallery checker as a substitute for resolving the causal gap.
4. Show the user the three before/after examples, learning questions, actual reviewer responses and remaining trade-offs. Ask for a single calibration decision, not approval of every individual shape. Only expand in small related batches after that decision; repeat the independent interpretation check on significant redesigns and stop if the teaching test fails.

Keep the existing automated width/theme/interaction checks and comparison gallery. They are visual QA, not the pedagogical acceptance gate. Record both kinds of evidence separately, and report when an illustration is unverified rather than describing the migration as complete. No pilot, rework or new batch until the user is ready.

**Redesign, not conversion:** preserve the teaching objective, mechanical meaning and required interactive behaviour, not the original composition or geometry. Use Fine Line as the primary design language; freely rethink layout, viewpoint, shapes, labels and visual hierarchy when a clearer, more polished and consistent result is possible. Prefer a coherent new illustration to a close tracing of the old one.

### Visual review gallery

[Open the before/after gallery](illustration-gallery.md). Compare Weight transfer, rollover, the coach tilt table, Forces, the timing drive, variable valve timing, the accessory belt, the diesel cutaway, the air and exhaust paths, the seven engine gallery photos, the engine overview, the four-stroke cycle, the idle screw, the mechanical governor, the carburettor, the torque curve, the turbocharger, the pedal map, governor droop, the camshaft, the cylinder head cutaway, camshaft arrangements and the [coupling sequence](illustration-gallery.md#coupling-overview) through the converter torque ratio. Compare the three [other couplings](illustration-gallery.md#wet-multi-plate-starting-clutch) with both states visible. Compare the [gearbox overview](illustration-gallery.md#gearbox-overview), tractor cutaway, gear pair, [bicycle gears](illustration-gallery.md#bicycle-gears), transfer case, [speed and torque by gear](illustration-gallery.md#speed-and-torque-by-gear) and rev matching. Follow the [manual gearbox](illustration-gallery.md#constant-mesh) from the helical pairs to reverse. Compare the [selector rails](illustration-gallery.md#selector-rails), lockout and [synchroniser](illustration-gallery.md#synchroniser-contact) through engagement. Compare the [truck gear knob](illustration-gallery.md#truck-gear-knob), shift forks, dual-clutch shafts and sequential gearbox. Trace the [automatic gearbox](illustration-gallery.md#automatic-planetary-drive) through the output clutches and two sets in series. Compare the [parking pawl](illustration-gallery.md#parking-pawl), powershift, belt drive, [hydrostatic drive](illustration-gallery.md#hydrostatic-drive), power split and gearbox photos. Follow the [differential](illustration-gallery.md#differential-overview) from the pinion through the [racks](illustration-gallery.md#differential-racks), clutch, lock and [tyre forces](illustration-gallery.md#tyre-force-on-ice). Compare the [fuel sender](illustration-gallery.md#fuel-delivery-and-gauge), jet pump, [ignition sequences](illustration-gallery.md#spark-and-self-ignition) and consumption in [still air](illustration-gallery.md#fuel-consumption-by-speed) and a [headwind](illustration-gallery.md#headwind-at-the-same-speed). Trace the [cooling circuit](illustration-gallery.md#cooling-circuit) and inspect the [radiator cutaway](illustration-gallery.md#radiator-cutaway). Compare the [wax thermostat](illustration-gallery.md#wax-thermostat) and [engine compartment airflow](illustration-gallery.md#engine-compartment-airflow). Follow the [tyre parts](illustration-gallery.md#tyre-parts) through the [grip limit](illustration-gallery.md#grip-limit). Compare [slip ratio](illustration-gallery.md#slip-ratio) and angle, the grip curve, the friction ellipse and [load sensitivity](illustration-gallery.md#load-sensitivity). Compare the [eight treads](illustration-gallery.md#tyre-treads) and [surface grip](illustration-gallery.md#surface-grip). Follow [cornering force](illustration-gallery.md#cornering-force) through the [steering linkage](illustration-gallery.md#ackermann-linkage) and [steering taper](illustration-gallery.md#steering-taper). Trace the [suspension](illustration-gallery.md#suspension-overview) and [damper valves](illustration-gallery.md#damper-valves). The pending list includes the hidden study and repeated uses of shared assets.

- [x] Captured the original at `b33f007` and the redesign at `9a0ded5` in Chromium 156.0.8078.79 with reduced motion. Compared braking at 1440 × 900 in light mode, acceleration at 390 × 844 in light mode and cornering at 12 m/s² at 390 × 844 in dark mode. The phone controls and equation now fit, with a taller panel.
- [x] Checked the gallery at 1440, 390 and 320 px in both themes and ran the docs checker. Screenshots support visual review only. The checker reported the same top-level docs budget overrun as on unchanged `05708fa` (421 characters).

For each verified placement, add a labelled comparison to the relevant chapter above the pending list. Copy the Weight transfer comment with the chapter filename and checklist label, link the live section, give the review status and pin both revisions. Match viewport, theme and state. Use compact lazy-loaded captures with full-size links, reuse assets and preserve photo credits. Exclude gallery captures from the migration inventory.

For a batch of static figures, use `python3 tools/review_static.py --help` for the capture and gallery checks. Reuse the same selectors before and after. One chapter load covers all twelve combinations of width, theme and text size. Inspect the rendered diagrams and photo markers separately. Keep the interaction checks for widgets.

Run `python3 tools/review_gallery.py` to refresh the pending list from this checklist. Run it with `--check` to verify the list and comparison labels. Render on desktop and phone and run the docs checker before committing.

- [x] Rechecked the idle screw, mechanical governor and carburettor after the checkpoint. Compared `507fd83` with `b9cb649` in Chromium 156.0.8078.79. All 12 full-size targets matched their captures. Gallery and chapter passed at 1440, 390 and 320 px in light and dark with reduced motion and 100% and 125% text. Gallery inventory and docs checks passed. No blockers.

- [x] Torque curve through governor droop, `9bf223c` to `f18c96d`. Checked the chapter and gallery at 1440, 390 and 320 px in light and dark, normal and 125% text, Chromium 156.0.8078.79 with reduced motion. All four figures are taller on phones. No overflow. Gallery inventory and docs checks passed.

- [x] Camshaft, cylinder head and arrangements, `60841b0` to `31d6764`. Compared chapter and gallery in Chromium 156.0.8078.79 with reduced motion at 1440, 390 and 320 px in light and dark at normal and 125% text size. Both disclosures expanded. No overflow. Gallery and docs checks passed.

- [x] Coupling overview through oil return passage, `a264722` to `ca581d7`. All 28 gallery images decoded at the listed dimensions and matched their full-size links. No horizontal overflow in the chapter or gallery at 1440, 390 and 320 px in light and dark with normal and 125% text. Gallery inventory and docs checks passed.

- [x] Shaped wheels through converter torque ratio, `76d13e2` to `9194474`. All 44 images decoded at the listed dimensions and matched their full-size links. Chapter and gallery fit at 320, 390 and 1440 px in light and dark at 100% and 125% text. Gallery inventory and docs checks passed. No blockers.

- [x] Other couplings, `5a13566` to `876f47a`. All 12 images decoded at the listed dimensions and matched their full-size links. Chapter and gallery fit at 320, 390 and 1440 px in both themes with normal and 125% text. Gallery inventory and docs checks passed. No blockers.

- [x] Gearbox overview, both tractor views and gear pair, `204e23e` to `89f4b9f`. All 12 images decoded and matched their full-size links. Checked the local gallery and chapter at 320, 390 and 1440 px in both themes at 100% and 125% text. Tested the paused obstacle result, play, pause and removal. Checked both tooth profiles for intersections every 0.1° through one input tooth pitch. Gallery and docs checks passed. The public preview was unreachable through the network proxy.

- [x] Bicycle gears and transfer case, `7c6c2b6` to `d49762f`. Followed both gallery links in the local guide and opened both disclosures. All eight new images decoded and matched their full-size links. Checked all four sprockets by keyboard at 320, 390 and 1440 px in both themes with normal and 125% text. The panel height stayed fixed and the turn counts matched 32 divided by the rear tooth count. Gallery and docs checks passed.

- [x] Speed and torque by gear and rev matching, `6388102` to `932ca06`. Checked 40 forward gears against the vehicle specifications and all ten shift directions at 1,500, 5,900 and 6,800 rpm. Followed both links and tested a D4 to D5 shift at 5,370 rpm in the local guide. Both widgets and the gallery fit at 320, 390 and 1440 px, light and dark, normal and 125% text. All eight new images decoded and matched their full-size links. Gallery and docs checks passed.

- [x] Manual gearbox through reverse, `f85d076` to `a48110f`. In the local reader, Chromium 156.0.8078.79 with reduced motion, checked 1440, 390 and 320 px in both themes at normal and 125% text size. All 20 gallery captures decoded at the listed dimensions and matched their links. The original gears ran even with reduced motion, so the captures match gear selection but not rotation angle.
  - Swept the collar both ways with arrow keys and a pointer. Tracks measured 745, 335 and 265 px. The slider and following heading stayed put during keyboard sweeps. Tried neutral and all six gears. Checked play and pause in all three views. The six-speed shafts run vertically on phones.
  - The gallery and these six placements fit. At 320 px with enlarged text the later hydrostatic readout still extends the chapter by 39 px, also present before this batch. Recheck with the hydrostatic redesign.

- [x] Selector rails through synchroniser tooth contact, including the shared writer’s example, `1df3001` to `aef1fa6`. In Chromium 156.0.8078.79 with reduced motion, checked the local reader at 1440, 390 and 320 px in both themes with normal and 125% text. Opened both disclosures. All 36 gallery captures decoded at the listed dimensions and matched the full-size links.
  - Checked all seven lever positions. Swept progress in both shift directions in all six views and zoom from 1× to 4×. No movement beyond 1 px in the tracks, panel height or following content at a fixed view. Tried pointer drags, arrow keys, cutaway, turn buttons, hub tracking, quarter speed, pause and replay. All 1,202 synchroniser model states matched the previous calculations.
  - The synchroniser models an upshift or downshift without assigning a gear number. The rotating views use schematic pitch marks. Use Teeth for bevel contact and End for angular alignment. The phone controls take more space, particularly in Cone. The earlier hydrostatic overflow remains outside this batch.

- [x] Double-clutching in both directions, `e6e4c0f` to `74f703c`. Opened the disclosure in the local reader at 320, 390 and 1440 px, both themes, normal and 125% text. Both shifts fit. The phone pair grows from 283 to 543 px high. Checked the two pedal presses and the shared 1,500 and 2,000 rpm endpoints against the caption. No blockers for these figures.

- [x] Truck gear knob through Aprilia gearbox, `de1271b` to `4369276`. Local reader in Chromium 156.0.8078.79 with reduced motion, including the open truck disclosure. All five figures fit at 1440, 390 and 320 px in light and dark at normal and 125% text. The dual-clutch drawing uses the full phone width. Checked the open clutch gap, the collar positions against both drum tracks, the photo markers and unchanged credits. The anatomy widget still uses the original I-Shift photo without the overlay. All 20 gallery captures decoded at the listed sizes and matched their links. Gallery layout and docs checks passed.

- [x] Automatic planetary drive, output clutches and two sets in series, `bfda44d` to `8773be4`. Local reader in Chromium 156.0.8078.79 with reduced motion, both themes at 1440, 390 and 320 px, normal and 125% text. Opened both disclosures and checked all three output choices and All. The automatic layout alone changes in the shared widget.
  - Tried all eight arrangements and every percentage of the shift in both directions in all three views. Checked the displayed ratio against the speed ramp. The track, panel height and following content stayed within 1 px at a fixed width. Checked pointer dragging, arrow keys, tab switching, play and pause. The original keeps rotating with reduced motion, so the captures match the arrangement and shift progress but differ in tooth position. All ten gallery images decoded at the stated sizes and matched their full-size links. Gallery and docs checks passed.

- [x] Parking pawl through Porsche gearbox, `6c2d9c0` to `839105e`. Ten placements. Checked the local reader and gallery in Chromium 156.0.8078.79 at 1440, 390 and 320 px in both themes, normal and 125% text. The original powershift overflows at 320 px with enlarged text. The new chapter fits. Checked five photo markers and original links. All 40 gallery captures decoded at their listed dimensions and matched their links.
  - Checked all 16 gears, 101 belt settings in each view, the full drive pedal in both directions, neutral and 91 sun speeds in each range. Panel heights held steady at a fixed view. Tested pointer input, arrow keys, cone visibility, the four phone view options, pause and resume. The original loops can run with reduced motion. The comparison matches settings but angles can differ. At 390 px the circuit view still takes about 846 px, with the shaft end available separately.

- [x] Differential overview through centre differential, `87251e2` to `f9c8609`. Checked all 12 placements in the local reader and gallery in Chromium 156.0.8078.79 with reduced motion, 1440, 390 and 320 px, both themes, normal and 125% text. All 48 gallery images decoded and matched their links and dimensions. Checked the photo markers, credit and original link.
  - Tested both final drive views through all 401 positions, wheel paths with and without the differential, both centre settings through 101 positions and the limits panel. The two turn comparisons now have 268 px tracks at 320 px. Some phone panels are taller.
  - Checked the three rack conditions including forces at full travel, all five conditions in both 3D views, Play, Step, Follow carrier, All pairs, both clutch and lock states and all three thrust settings. Compared the speed strips, torque totals and pin engagement. The existing 3D gear views require WebGL.

- [x] Fuel, `6bb7ce5` to `0a0b8d8`. Two tank drawings, one new ignition comparison and the consumption widget. Compared the original cetane introduction with the same passage plus the new figure. Checked the local reader and gallery in Chromium 156.0.8078.79 with reduced motion at 320, 390 and 1440 px, light and dark, normal and 125% text. Opened the low-fuel disclosure. All 20 gallery images decoded at the stated dimensions and matched their full-size links.
  - Compared the original and revised model across 377,349 combinations of speed, slope, wind and gear choice. The feasible samples, idle results and minimum descriptions agreed. Swept each slider in Auto and gears 1 through 6. Tested pointer and keyboard input, five upshifts in still air, two downshifts under load and three separate fuel cut-off intervals. At 390 px the tracks stay 338 px wide in still air and a 50 km/h headwind. The phone layout takes more height, especially with enlarged text.

- [x] Cooling circuit and radiator cutaway, `4862712` to `73dfc9b`. Local reader and gallery in Chromium 156.0.8078.79 with reduced motion at 320, 390 and 1440 px, light and dark, normal and 125% text. Checked the two return routes, cold bypass, airflow and heat arrows. Both drawings are taller on phones. All eight captures decoded and matched their dimensions and full-size links.

- [x] Wax thermostat and engine compartment airflow, `e35db55` to `a137df8`. Both figures and the local gallery fit at 320, 390 and 1440 px in light and dark at 100% and 125% text in Chromium 156.0.8078.79 with reduced motion. All eight captures decoded and matched their full-size links. Both diagrams take more vertical space on phones.

**Mechanical correction to retain independently of design approval** — In the original thermostat the closed discs overlap their seats. Keep the main disc against the underside of its seat when cold and the bypass disc against the top of its seat when warm. Both discs move down together by the same distance. The piston stays fixed.

- [x] Tyre parts, sources of grip and grip limit, `cd1abe5` to `30f01ca`. Checked the local chapter and gallery in Chromium 156.0.8078.79 with reduced motion at 320, 390 and 1440 px, light and dark, normal and 125% text. All twelve captures decoded and matched their full-size links. The molecular detail now takes a second row.

**Mechanical correction to retain independently of design approval** — In the grip limit diagram, draw the tyre’s push on the road from the contact patch along the surface. The original horizontal arrow floated to the right of the wheel. The load and the approximate 2,500 N limit for μ ≈ 1 are unchanged.

- [x] Slip ratio through load sensitivity, `5c3957b` to `ff4694e`. Checked five static figures and the local gallery in Chromium 156.0.8078.79 with reduced motion at 320, 390 and 1440 px in light and dark at 100% and 125% text. All twenty captures decoded and matched their full-size links. The live widget remains pending.

**Mechanical clarification to retain independently of design approval** — Keep the distinction between signed slip ratio and the magnitude plotted on the grip curve. A locked wheel has ratio −1 and belongs at magnitude 1. The original dot for zero tyre speed was correct. The new speed labels make the calculation explicit.

- [x] Tyre treads and surface grip, `3278a77` to `b571d22`. Checked the local chapter and gallery in Chromium 156.0.8078.79 with reduced motion at 320, 390 and 1440 px in light and dark at 100% and 125% text. All eight captures decoded and matched their full-size links. Both figures are taller on phones. The tread order follows the approved description. The photographs remain pending.

**Data check** — All 20 bar lengths use the unrounded result of `TyreClass.grip_response` with all-season stock. The labels match the original values to two decimal places. No mechanical correction needed.

- [x] Cornering force through steering taper, `4e32a45` to `4eb85a2`. Checked the six static figures and local gallery in Chromium 156.0.8078.79 with reduced motion at 320, 390 and 1440 px in light and dark at 100% and 125% text. All 24 captures decoded and matched their full-size links. The Ackermann widget remains pending.

**Mechanical clarification to retain independently of design approval** — At constant radius, doubling speed requires exactly four times the inward force. The finite gap from the straight path to the circle only approaches that ratio for a short time step. The artwork now marks the gap as approximate. For a radius of 800 and steps of 195 and 390, the radial gaps are about 23.4 and 90 units.

**Geometry and data checks** — A fixed-length track rod gives 24.78° inside for 20° outside in this linkage, rounding to 25°. The three lock plots use the vehicle specifications and the same speed scale. The dots are at 151.2, 39.6 and 90 km/h for the sedan, tractor and semi respectively.

- [x] Suspension overview and damper valves, `d3fdc9e` to `c7fa378`. Checked the two static drawings and the gallery in Chromium 156.0.8078.79 with reduced motion at 320, 390 and 1440 px in light and dark at 100% and 125% text. All eight captures decoded and matched their full-size links. Both views are taller on phones.

**Mechanical detail to retain independently of design approval** — The original schematic omitted the bar’s body mounts and end links. The centre rotates in two mounts on the body. Short links connect the arms to the moving suspension. Equal wheel travel rotates the bar without twisting it. The original oil directions were correct. Piston movement is relative to the tube.

### Independent visual-direction checkpoint

**Independent review complete. Keep Fine Line and Quick access.** No change of direction needs approval. I compared all 20 [gallery entries](illustration-gallery.md) with the reference and sampled the rendered Engine, Weight transfer and Forces chapters at `dcd595b` in Chromium 156.0.8078.79 with reduced motion, light and dark, at 1440 × 900, 390 × 844 and 320 × 844.

- **Keep the visual hierarchy of the [timing drive](illustration-gallery.md#the-timing-drive).** Shared labels now connect the two views. The 48 and 24 teeth explain the ratio, and the phase buttons, angle slider and valve state fit with the drawing on a phone. Thin leaders, darker outlines and pale faces also tie the piston to the [four-stroke cycle](illustration-gallery.md#four-stroke-cycle). The fixed paper stands out in dark mode, but keeps these details legible. Keep controls in the page theme.
- **Revisit the [idle screw](illustration-gallery.md#idle-screw) first.** The contact dot helps, yet both versions spend most of their width on straight pipe. At 320 px the blue path nearly touches the wall and flap. Shorten the pipe and enlarge the pivot area. Separate the external arm from the passage in an aligned detail so the reader can see how the stop leaves a gap. Keep the shared shaft and show air passing above the tip.
- **Test what the picture explains without its labels.** The [governor](illustration-gallery.md#mechanical-governor) retains the old pair of tiny linkages. Bold outcomes dominate the moving parts. Keep the paired states, align the fixed pivots and enlarge the linkage so the change in weight spread and sleeve height leads the eye to the fuel result. Reserve the strongest type for that result.
- **Check the whole experiment on a phone.** [Weight transfer](illustration-gallery.md#acceleration) trades height for usable tracks and a readable equation. In [Forces](illustration-gallery.md#steering-right) the stable 2,153 px panel at 390 px still separates the drawing from the force list. At 60 km/h, steering from straight to 20% right changes the Top key from 500 N to 5 kN. Repeat the active scale beside the result and flag changes there so readers can compare arrows while adjusting the slider. Keep both views and their independent scales.
- **Use photos to connect views.** The [coach](illustration-gallery.md#coach-tilt-table) gains a pivot line the photo alone cannot show. The [engine gallery](engine.md#gallery) gains useful caption links while retaining the photos and credits. Keep the uncluttered images. At the planned photo review, check whether a reader can find the Porsche throttle flap on a phone before adding any callout.

For the next comparison, identify the relationship a reader should spot first, then try a different crop or viewpoint if that relationship is still small. Check it at phone size alongside its neighbouring figure. Bring any material style change to Camille for approval.

### Next illustration (after the checkpoint)

Compare the [three paths](understeer.md#which-end-lets-go-first) from a common start. Keep the direction the car points distinct from its path. Suspension photos and widgets remain pending.

### Preparation checks

- [x] The reference uses the fixed `--fine-*` palette, outline, seam and rounded ends and joins from `guide.css`. Use `GuideKit.fineLine()` for literal SVG or canvas values at 640 units wide. In static SVGs include a fallback such as `var(--fine-ink, #193337)`. Keep controls and semantic colours separate.
- [x] Matched the [placement checklist](#placement-checklist) to all 52 entries in `pages.json` at `b33f007`, including the hidden study. The original audit counts below remain historical.
- [x] Compared the reference and Weight transfer against `b33f007` in Chromium 156.0.8078.79. All 42 PNG pairs were byte-identical. The SVG export retained literal colours. The default braking result was 1,600 N. That baseline showed narrow controls and equation overflow at 390 px.

### Repeat the comparison

1. From the repository root, serve the unchanged guide with `python3 -m http.server 8743 --bind 127.0.0.1 --directory docs/guide`. Use Python Playwright and Chromium on PATH (or Playwright’s installed Chromium). Keep browser version, fonts and zoom fixed.
2. In a second terminal run `python3 tools/capture_guide.py http://127.0.0.1:8743/ ../before`. Use fresh output directories outside the checkout. Repeat after editing with `../after`. Compare matching files side by side and use `diff -qr ../before ../after` to find changes.
3. Each run uses light and dark at 1440 × 900, 390 × 844 and 320 × 844 with reduced motion. It captures Spread at 100% and 0%, then default braking, acceleration and cornering, followed by cornering at 0 and 12 m/s². For another widget adapt the target and state sequence in both runs. Expand disclosures, wait for the drawing and pause motion at a named stage.
4. Run the [redesign checks](#checks-for-a-redesign) separately. Record the base revision, browser, states, visible differences, measurements and outstanding issues beside each placement. Keep raw QA PNG sets out of Git; the review gallery may use deliberately selected, compact published comparison images.

### Work remaining

Each row describes a group of related illustrations. Start with the first unfinished item and work in coherent, tested batches. Camille explicitly prefers grouping several related simple static SVGs and photographs per turn (within one chapter or shared asset family) instead of a separate turn for each. Reuse the same baseline checkout, browser setup, captures and docs/gallery checks across the batch; verify mechanical accuracy, responsive legibility, credits and the review entry for every placement. Do not force a batch size or skip checks to finish faster. A complex interactive widget remains a suitable individual task; refresh context when the work type changes or quality suffers. Preserve approved prose and all original photo credits, and checkpoint early when quota is tight.

| Area | Remaining work |
| --- | --- |
| Visual-direction checkpoint | [Complete](#independent-visual-direction-checkpoint). Keep Fine Line and Quick access. |
| Review gallery | Update the gallery with each verified batch. |
| Vehicle loads | [Forces](illustration-gallery.md#forces-on-a-vehicle) complete. Both scales checked against the list. |
| Engine and driveline | All 24 engine placements complete through [Camshaft arrangements](illustration-gallery.md#camshaft-arrangements). All 18 coupling placements complete through [Converter torque ratio](illustration-gallery.md#converter-torque-ratio). All three [other couplings](other-couplings.md) complete. All eight gearbox placements complete through [Rev matching](illustration-gallery.md#rev-matching). All 34 Kinds of gearbox placements complete through the [Porsche gearbox](illustration-gallery.md#porsche-gearbox). All 12 differential placements complete through the [centre differential](illustration-gallery.md#centre-differential). All four Fuel placements complete through the [consumption plot](illustration-gallery.md#fuel-consumption-by-speed). All four Engine cooling placements complete through [engine compartment airflow](illustration-gallery.md#engine-compartment-airflow). |
| Tyres and handling | Three [Tyres and grip diagrams](illustration-gallery.md#tyre-parts) compared. All five [static slip diagrams](illustration-gallery.md#slip-ratio) compared. Both [static surface diagrams](illustration-gallery.md#tyre-treads) compared. All six [static steering figures](illustration-gallery.md#cornering-force) compared. Both [static suspension figures](illustration-gallery.md#suspension-overview) compared. Fourteen photo placements and five widgets remain through Suspension, then the rest of the [handling inventory](#tyres-and-handling). |
| Brakes and control | [Brake hardware, heat, ABS and holding](#brakes-and-control). Check the force and slip conventions against the tyre chapter. |
| Trucks and tractors | [Trucks](truck.md), [tractors](tractor.md), [towing, implements and air supply](#trucks-and-tractors). Check shared vehicle views in every chapter that uses them. |
| Instruments and auxiliary systems | [Climate control, position and distance](#instruments-and-auxiliary-systems). Include the 3D views. |
| Basics and other pages | [Driving](driving-basics.md), [mechanics](mechanical-basics.md), [electronics](electronics-basics.md), [cars](car.md) and [controls](controls.md). Check shared cockpit and anatomy views. |
| Final pass | Reconcile the current page manifest with completed work. Include new or previously unreviewed pages and the [writer’s synchroniser](design-rules.md). Keep the alternative style studies available as comparisons. |
| After migration | [Independent page-by-page factual review](factual-review.md) of human-approved pages. Preserve approved prose and correct only verified illustration issues; propose text corrections separately. |
| After factual review | [Real-world photo gallery pass](#real-world-photo-gallery-pass). Unify the mechanism and add useful, reusable examples to relevant pages. |
| After photo gallery pass | [Visual field guide to real vehicles and equipment](#visual-field-guide-to-real-vehicles-and-equipment). [Vehicle field guide](field-guide.md) ready for human review. |

### Real-world photo gallery pass

After the current migration and factual-review work, revisit the existing [engine gallery](engine.md#gallery) and propose a lean shared mechanism suitable for all relevant chapters. Prefer an optional group near the end of a page for real-world examples and recognition; keep essential explanatory photos adjacent to their teaching point. Group longer galleries by concept, use compact or collapsible presentation where helpful, and avoid interrupting reading with arbitrary mini-galleries. Consider showing roughly four to six carefully chosen photos in a chapter, with a “See more related pictures” link to an anchored, topic-specific photo library page when additional licensed photos justify it. Share assets rather than duplicate files. Evaluate this option and keep the simpler layout when a separate gallery adds little. Revisit engine gallery organisation as part of unification.

- Audit the current galleries and photos, then identify chapters where real components, comparisons or cutaways add genuine educational value (e.g. gearbox kinds, differentials, brakes, suspension, towing, implements and compressed air). No requirement to add photos to abstract topics or every page.
- Use actual photographs with verified reusable licences (e.g. public domain, CC BY, compatible CC BY-SA). Check the original source, rights, licence terms and attribution for each image; preserve credits, alt text and image provenance. Do not copy non-reusable manufacturer images, generate raster artwork, or fabricate a photograph/caption; only original Fine Line SVG illustrations where needed. Avoid redundant assets and excessive file sizes.
- Keep the approved article prose unchanged. Add only optional gallery material, including concise accurate captions that highlight something visible and fit the chapter; fact-check each new caption and comparison. Preserve source photos and credits; don't move a teaching photo into a gallery unless it stays accessible where the explanation needs it.
- Reuse a consistent, accessible and mobile-friendly mechanism, including full-size inspection and lazy loading. Link each depicted/labelled component or concept to the relevant explanation section with a precise guide anchor. Make the image labels clickable where practical; if labels cannot be clickable, place the link in the caption instead. Keep label links usable by touch and keyboard, and ensure they do not conflict with opening the full-size image. Review each page and shared asset, test the rendering and documentation checker, update the plan/checklist per batch. Do not force a gallery where the existing content is sufficient.

- [x] **Brakes and towing.** [Brakes](brakes.md#gallery) pairs the air reservoir with a truck disc brake, then shows an ABS hydraulic unit and a retarder. [Towing](towing.md#gallery) compares the fifth wheel with an air connector. All six photos reuse the anatomy files. Keep the existing teaching photos in place.
- [x] **Gallery format.** Keep the [engine gallery](engine.md#gallery) together. Its seven photos already wrap into rows, with separate links for inspection and explanation. Reuse those rows for short sets. The [gearbox cutaway](gearbox-kinds.md#gallery) can keep its shaft markings. A separate library would repeat these examples.
- [x] **Final comparisons.** [Differentials](differentials.md#gallery) shows a truck axle housing and an exposed ring gear. [Suspension](suspension.md#gallery) compares a truck leaf spring with a tractor axle pivot. [Clutch and torque converter](coupling.md#gallery) pairs two cutaways so readers can compare friction surfaces with curved blades. The anatomy image named `torsen.jpg` is a drawing. The source for `lsd.jpg` leaves the mechanism unclear. Neither is included.
- [x] **Gallery pass complete.** Five new galleries share twelve existing anatomy photos. Gearbox types, implements and tyres already have photo comparisons beside the relevant explanations. The air reservoir stays beside the compressor explanation and also appears alongside the truck brake. Further galleries would repeat those examples.

### Visual field guide to real vehicles and equipment

Create one or several new reference pages to help an intellectually curious 12-year-old recognise actual vehicle and equipment types, their purposes, and visible differences. This is a selective taxonomy, not an exhaustive list of brands/models and not a description limited to Carlito's simulated vehicles. First inspect existing car, truck, tractor and implement pages to avoid duplication. Consider separate linked pages for passenger/special-purpose cars (small car, estate, SUV, van, racing car), commercial trucks (urban delivery, rigid trucks, tractor/semi-trailer combinations and vocational types), tractors and agricultural equipment (mounted/towed implements, loaders, cultivation, seeding, spraying, harvesting, hay/baling), and relevant trailers or machinery as warranted. Let the agent choose useful organisation and examples; compare confusing types visually with typical role/scale and the distinguishing features, not marketing specifications. Use everyday names as the primary labels; include helpful professional or regional terms as optional “also called…” synonyms (e.g. compact car, European C-segment). Explain differing classification schemes rather than treating them as universal or exact equivalents.

Prefer actual, verified reusable real product photographs with author, licence, source, accessible caption and alt text. **No AI-generated raster imagery (PNG/JPEG or other bitmap artwork).** When no suitable image is available, create a clear original SVG illustration following the established Fine Line style and label it as an illustration; do not imply it is a photograph or a specific model. Keep the selected examples diverse, relevant and accurate; link to the existing mechanical explanations. Reuse the gallery/photo-library mechanism and assets where appropriate. Keep every new page marked [AI-GENERATED CONTENT AWAITING HUMAN REVIEW], register it in the guide manifest, and leave human-approved article text unchanged. Split work across coherent sessions if the scope warrants; check sources, factual labels, image licences, links and phone/desktop rendering. These draft pages are excluded from the factual audit until human approval.

- [x] [Vehicle field guide](field-guide.md) in Reference. Three original Fine Line illustrations compare twelve side views at a common scale within each group. The racing car reuses Lutz H’s resized photo from Air and rolling resistance. Checked the Commons file record and CC BY 2.0 DE licence. No new bitmap files.
- [x] Checked the reader in Chromium at 320, 390 and 1440 px, both themes, 100% and 125% text with reduced motion. Inspected phone figures again after clearing the van and tipper labels and restoring the plough highlight. Checked the internal routes, section targets, photo link, external sources and docs checker.
- **Next up** — Human review of the [field guide](field-guide.md), starting with the scale bars and regional names. Keep the banner and exclude this page from the factual audit pending approval.

### Passing work on

- Cover every guide illustration, including inline drawings, external images, hidden examples and live widgets. Preserve review warnings. Keep source photos and their credits intact and apply the style to frames and overlays.
- Use the inventory below for specific problems. It records an earlier audit and omits some pages. Check the current chapter and every use of a shared asset before marking it complete.
- Render the changes and run the [redesign checks](#checks-for-a-redesign). Verify the mechanics, labels and units against the original. Run the documentation checker.
- Update this table and **Next up** in the same commit as each batch. Record the finished page and figure or widget, checks performed, any blockers and the exact item to resume with. Leave untested items in the queue for the next agent.

## Keep the controls still

**Moving a slider should change the demonstration without moving the slider, resizing the widget or pushing the next paragraph down.** Readers need to be able to go back and forth across a threshold and compare the two sides.

These are CSS pixels measured in Chromium at a 390 px viewport, starting from each widget's default settings.

- **[Forces](forces.md)** — In the default car at 60 km/h, press the right arrow four times on Steering to go from straight to 20% right. The explanation above the controls grows. The widget goes from 1,552 to 1,698 px high. Steering drops **146 px** and its track shrinks from 116 to 103 px. The control also moves at desktop width.
- **[Ackermann](steering.md#two-wheels-two-circles-ackermann-steering)** — In the sedan with full Ackermann, steer from 0° to 2°. The turn centre leaves the drawing and a longer explanation appears. The panel grows from 499 to 573 px. At 30° it is 548 px high.
- **[Grip](slip.md#the-grip-curve)** — On dry asphalt, move Slip from 0 to 1. The control stays put. The panel grows from 437 to 485 px as the result wraps.
- **[Fuel](fuel.md#speed-and-fuel-consumption)** — Change Wind from still air to a 50 km/h headwind. Height stays constant, but the longer value shortens the track from 215 to 143 px. The other rows share that column.
- **[ABS](driver-aids.md#how-abs-works)** — Switch from Hold to Reduce. The same circuit gains a line of explanation. Height changes from 345 to 369 px.

**How to fix it**

1. In `guide.css`, give each narrow `.w-controls` row a label and a right-aligned value, then a full-width control underneath. The [torque curve](engine.md#the-torque-curve) already does this. Use tabular digits and reserve room for the longest signed value and unit. Keep the same track endpoints throughout the range.
2. Give the drawing a stable frame. Put a short result in a predictable place and longer reasoning below the controls. In Forces, keep the net force and direction visible and put the multi-line explanation of grip in an expandable section. Keep the arrow explanation separate from the live result.
3. Size the result for the longest common message at each width. For a few known states, stack the alternatives in one grid cell with inactive copies hidden from readers and assistive technology. For calculated results, use short labelled fields and reserve lines in the readout. Allow text to grow at larger font sizes. Avoid clipping, scrolling inside a sentence or leaving a large empty box for a rare explanation.
4. Allow a deliberate view change to resize the frame when it buys a clearer explanation. In the [belt CVT](gearbox-kinds.md#the-belt-cvt), changing from the complete pulleys to a close-up of belt contact earns the space. Keep the view buttons anchored and retain the ratio. Moving **Ratio** within either view should leave the frame alone.

Also check the fan and oil stages (up to 52 px change), diaphragm spring, bicycle gears, belt ratio, hydrostatic pedal, drawbar angle, implement mass and odometer wheelspin. The Forces brake control moved 122 px over its range. The 3D clock control in [Position](position.md#from-three-spheres-to-four) also moved 27 px at desktop width. Small changes add up when several widgets share a chapter.

## Make the drawings legible

- **Restore usable controls.** The [valve timing adjustment](illustration-gallery.md#variable-valve-timing) grew from 4 to 304 px at a 390 px viewport. Follow Weight transfer’s stacked controls and split equation. At 320 px the swinging axle has the same problem.
- **Spend space on the mechanism.** The rollover car grew from about 60 to 118 px inside a 358 px panel. Its fixed scale also fits the tilted truck. Check the tallest vehicle and the largest arrows before cropping.
- **Check type at its displayed size.** At phone width the engine compartment's “Engine” is set at about 5 CSS px and the planetary output labels start around 6 px. The dual-clutch shafts get only half the column even here. Give them the full mobile width. Split dense multi-panel drawings, or place numbered keys in HTML. Aim for at least 12 px for essential labels and 14–16 px for instructions. Offer an enlarged view with the same labels.
- **Fix theme contrast.** In [Parking](holding.md#parking), the white wheels and P nearly disappear against the pale car in dark mode. The SVG uses an undefined `--fig-paper` with a pale fallback. Use a theme surface for the body and contrasting ink for the pawl. In [powershift](gearbox-kinds.md#partial-and-full-powershift), select gear 5. The active step and range have dark text on dark blue in light mode and white on pale blue in dark mode. Match the legible selected gear button below.
- **Keep one experiment in view.** On a 390 × 844 screen the hydrostatic widget is about 1,475 px tall. The reader has to leave the pedal to see the shaft-end response. Keep a compact pump-to-motor view beside the result and let the reader choose a detail view. In Forces show one large view at a time on phones, with an option to compare both. Keep the force list as a keyboard and touch alternative to the tiny arrows.

## Carry meaning across chapters

**[Towing paths](towing.md#cornering-and-off-tracking) and the widget immediately below**

The drawing uses orange for the truck front axle and blue for the trailer rear axle. The widget reverses them. Use the same colours and line patterns, label both curves directly and mark the distance between them.

**[Slip](slip.md#the-grip-curve), [Brakes](brakes.md#the-tyre-grip-limit) and [ABS](driver-aids.md#abs)**

The signed slip ratio has lock at −1. The grip plot uses positive magnitudes and ABS uses percentages. Put “braking slip magnitude” on the braking plot and mark the same landmarks, 0, 0.12 (12%) and 1 (100%, locked). Explain the sign change where the plots meet.

**[Understeer](understeer.md) and [corrective braking](driver-aids.md#corrective-braking)**

Keep the same bend, viewing direction, panel order and dashed intended path. Show the sliding axle and label the braked wheel separately. Red marks locked wheels in one illustration and a corrective action in another. Give lock and intervention distinct symbols.

**[Engine](engine.md), [gear speeds](gearbox.md#speed-and-torque-by-gear) and [brake heat](brakes.md#what-fade-changes)**

Similar vehicle icons select different examples. Print the current vehicle and variant beside the picker, including whether the truck has a trailer. Use one spelling for rpm, unit placement and thousands separators. Retain meaningful differences in the available vehicles.

**[Cooling](cooling.md), [air supply](truck-air.md) and [hydraulics](implements.md#the-hydraulic-remote)**

Colour means temperature, flow or pressure depending on the circuit. Give each circuit a short local key. Put arrows on moving fluid and use a separate convention for a control signal or inactive path. The solid and dashed lines in the two brake actuation paths are a useful model.

### A common interaction pattern

Use the chosen [Quick access widget rules](design-rules.md) for all redesigns. The synchroniser on that page is the working reference.

- Start with the question the illustration answers. Use the same order for scenario or view, drawing, labelled controls and result. Keep a single primary action easy to find. Put secondary settings behind a labelled button.
- Use the existing `widget-kit.js` controls. Distinguish **How it works** from **Model limits** with visible labels in consistent positions. The torque plot's warning sits at the top, the grip plot's at the bottom and the coupling uses a question mark. A warning triangle alone gives little reason to open an explanation.
- Use named stage buttons and a progress slider for sequences. Offer Play only when timing matters. Autoplay the looping clutch drawings with pause and resume controls. Start from a useful still with reduced motion enabled. Keep the differential’s single-step control.
- Keep the guide's existing theme colours, line weights and type hierarchy across views of the same part. Use a flat section for flow, a cutaway for contact and a photograph for recognition. Preserve the part's colour and name across all three. Mark changes of viewpoint explicitly.
- Use the photograph's width for its caption. A lone portrait often sits against the left edge with most of the row empty. Pair detail and context as in the tractor gearbox. Preserve credits and licence links, with the observation first. Use a consistent credit treatment across the gallery and the truck air reservoir.

## Placement checklist

At the preparation checkpoint, 165 images, six inline SVGs, 73 widget mounts and seven study panels yielded 253 entries after counting the clutch overlay with its photo and adding three coupling help views. The chapter inventories double as checklists. “Expand” marks a disclosure. Check each placement only after verification, including overlays, alternate views, help and photo cards in that widget. Append the result to its row. Search by filename and widget name across chapters before signing off a shared asset. For cockpit and anatomy, open each part card in each vehicle family and check the image, credit and licence against the widget’s photo table.

The new [ignition comparison](illustration-gallery.md#spark-and-self-ignition) brings the inventory to 254 placements.

Reconcile new manifest entries, Markdown images, HTML images, inline SVGs, widget mounts and study panels on each pass. At the preparation checkpoint these pages had no placements — index, reading-guide, auxiliary, glossary, signals, simplifications, how-its-built, simulation, chassis-view, making-a-level, electric-and-hybrid, template (code examples only), inventory, open_questions and illustration-review.

<details><summary>Additional placements · 32 items</summary>

[Driving basics](driving-basics.md)

- [ ] Widget `cockpit`

[Mechanical engineering basics](mechanical-basics.md)

- [ ] `img/spanner-torque.svg`
- [ ] `img/seesaw-balance.svg`
- [ ] `img/gear-pair.svg`
- [ ] `img/planetary-parts.svg`
- [ ] `img/planetary-shafts.svg`
- [ ] Widget `planetary-drive` (basics)
- [ ] `img/sprag-clutch.svg`

[Electrical and electronic engineering basics](electronics-basics.md)

- [ ] `img/alternator-regulation.svg`
- [ ] `img/rotation-sensors.svg`
- [ ] `img/rotation-reference.svg`

[The trucks](truck.md)

- [ ] `img/tanker-baffles.svg` (expand)
- [ ] Widget `cockpit`
- [ ] `img/cockpit/truck-clutch-pedal.jpg`
- [ ] `img/cockpit/truck-gear-lever-manual.jpg`
- [ ] Widget `anatomy`

[The tractors](tractor.md)

- [ ] Widget `cockpit`
- [ ] `img/cockpit/white-tractor-cab.jpg`
- [ ] Widget `anatomy`

[The cars](car.md)

- [ ] Widget `anatomy`

[Controls and who drives](controls.md)

- [ ] `img/input-pipeline.svg`

[Illustration styles](illustration-styles.md)

- [ ] Widget `illustration-styles` — Fine Line disc reference
- [ ] Widget `illustration-styles` — comparison gallery, seven choices across ten styles, including `img/brake-disc-caliper.jpg` (expand)

[Widget design rules](design-rules.md)

- [x] Widget `design-rules` — [Quick access reference](illustration-gallery.md#quick-access-reference).

[A stop in slow motion](braking-study.md)

- [ ] Widget `illustration-styles` — hidden study selector, all ten editions
- [ ] Panel `car`
- [ ] Panel `pipes`
- [ ] Panel `disc`
- [ ] Panel `section`
- [ ] Panel `photo` — locator on `img/brake-disc-caliper.jpg`
- [ ] Panel `curve`
- [ ] Panel `turn`

</details>

## Inventory and chapter notes

The audit covers the 31 pages without a review warning in the sidebar manifest at `2311813`. It excludes 17 marked pages from design review. For cleanup, references on those pages and in their widgets still count. The unpublished guide drafts are outside this inventory.

The review includes expandable sections. It covers **215 figure groups and widgets** rendered in Chromium at 1440 × 900 in light mode and 390 × 844 in dark mode. The 153 figures use **100 SVG, 42 JPEG and 7 PNG files** across the guide, plus inline artwork. Another **62 placements use 52 widget scripts**. A composite counts once, a reused image counts once per placement, and the file totals count distinct files. These are snapshots of the starting views. Slider checks sampled 21 positions per visible range at 320, 390 and 1440 px, with other settings at their defaults. Additional keyboard and button checks covered the examples above.

Find each image under `img/` and each named widget in `widgets/` with a .js extension. Repeated stages are listed separately. The [introduction](index.md), [reading guide](reading-guide.md) and [signal reference](signals.md) need no figures for their current tasks. [Electrical supply](auxiliary.md) also has none and would benefit from one.

## Engine and driveline

### Overview

[Open Overview](driveline.md)

Use the labelled power path as the orientation map for the next four chapters. The dark perspective view gives way to flat sections with no locator. Repeat a small highlighted path at each change of scale. On phones some part buttons are only 16 px tall and the turn arrows rendered as empty squares in Chromium. Use SVG arrows and a selectable part list below the drawing.

<details><summary>Inventory · 1 item</summary>

- [ ] Widget `driveline`

</details>

### The engine

[Open The engine](engine.md)

The cycle explains one cylinder and then four, while the timing belt asks the reader to infer the same relationship from tooth counts. Carry a common crank-angle marker across cycle, cam and timing views. Label the two turns of the crank against one turn of the cam. Pair the turbo cutaway with its flow diagram where the compressor is first introduced.

<details><summary>Inventory · 24 items</summary>

- [x] `img/engine-overview.svg` — [Engine overview](illustration-gallery.md#engine-overview), `16c3ce6` to `c47a8b6`. Checked the sole placement in Chromium 156.0.8078.79 with reduced motion at 1440, 390 and 320 px in both themes and at 125% text size. At 320 px the drawing grew from 118 to 140 px tall and labels from 12.3 to 14.4 px. No horizontal overflow. Solid input arrowheads, a clockwise shaft arrow matching the crank pin in the four-stroke view and three heat waves distinguish the paths by shape. Caption and alt text unchanged. No blockers.
- [x] Widget `engine-cycle` — [Four-stroke cycle](illustration-gallery.md#four-stroke-cycle), `91d97b7` to `233ffda`. Chromium 156.0.8078.79, reduced motion, both themes at 1440, 390 and 320 px with normal and 125% text. Compared both engines at every degree from 0° to 720° and all 55 RPM settings. Valve motion, spark and spray, rod and crank geometry, firing order 1–3–4–2 and timing results match. The 720° endpoint still holds the final exhaust drawing. Checked the clockwise mark against the timing drive, stage buttons, mode keys and all eight part tips. Pointer and keyboard sweeps moved neither slider nor the following paragraph. At 320 px the tracks grew from 198 and 139 px to 265 px each. The panel grew from 812 to 970 px to fit the labels and stroke controls. No blockers.
- [x] `img/idle-screw.svg` (expand) — [Idle screw](illustration-gallery.md#idle-screw), `507fd83` to `b9cb649`. At 320 px the gap above the flap spans about 8 px. The air path clears the wall and the tip. The opening is exaggerated for clarity. Expanded in Chromium 156.0.8078.79 with reduced motion at 1440, 390 and 320 px in both themes at normal and 125% text. Taller figure, no overflow. Caption and alt text unchanged.
- [x] `img/mechanical-governor.svg` (expand) — [Mechanical governor](illustration-gallery.md#mechanical-governor), `507fd83` to `b9cb649`. Both arms turn 40° about fixed pins. At 320 px the sleeve rises about 12 px as the weights spread. The spring pushes it back down for more fuel. Expanded in Chromium 156.0.8078.79 with reduced motion at 1440, 390 and 320 px in both themes at normal and 125% text. Taller figure, no overflow. Caption and alt text unchanged.
- [x] `img/carburettor.svg` (expand) — [Carburettor](illustration-gallery.md#carburettor), `507fd83` to `b9cb649`. At 320 px labels grew from 9.7 to 12.5 px. Traced the open fuel path through the jet and both streams past the blade towards the engine. The pivot matches the idle detail. Expanded in Chromium 156.0.8078.79 with reduced motion at 1440, 390 and 320 px in both themes at normal and 125% text. Taller figure, no overflow. Caption and alt text unchanged.
- [x] Widget `torque-curve` — [Torque curve](illustration-gallery.md#torque-curve), `9bf223c` to `f18c96d`. All 1,117 speed settings across four vehicles matched the original readings, peaks, percentages, rounded watts and normalised marker heights. The 10 rpm step and defaults are unchanged. At 320 px the saloon panel now stays at 586 px instead of shifting by 24 px. Tracks span 525, 335 and 265 px. Checked drags, arrow keys, Home, End, vehicle selection, Model limits and Escape. No shift in the track or following text during sweeps.
- [x] `img/turbocharger.svg` (expand) — [Turbocharger](illustration-gallery.md#turbocharger), `9bf223c` to `f18c96d`. Expanded the disclosure and traced both flows and the horizontal shaft. Enter on “turbine” reaches the Garrett photo and its caption links back. Preserved the caption wording, alt text, JPEG, Tommi Nummelin credit, CC BY-SA 3.0 and source.
- [x] `img/pedal-map.svg` — [Pedal map](illustration-gallery.md#pedal-map), `9bf223c` to `f18c96d`. Verified both quadratic curves at 0%, 50% and 100% pedal. Half pedal gives 25% and 75% torque. Direct labels replace the key. Axis text at 320 px grew from 8.8 to 12.1 px.
- [x] `img/governor-droop.svg` — [Governor droop](illustration-gallery.md#governor-droop), `9bf223c` to `f18c96d`. Both dips start at the same load step. Only the solid line returns to the initial RPM. The dashed trace settles lower. Preserved the qualitative axes, caption and alt text.
- [x] Widget `camshaft` — [Camshaft](illustration-gallery.md#camshaft), `60841b0` to `31d6764`. All 361 angles matched the original rotation, lift, spring path, valve state and explanation. The valve reads open from 99° to 261°. Checked 0°, 135°, 180°, 225° and 360°, stage selection, keyboard focus, Home, End, arrows and pointer drags both ways. Tracks span 541, 335 and 265 px. At 320 px the panel grew from 323 to 511 px when closed. The original 24 px shift in the next paragraph fell to zero. The slider, result and panel stayed fixed throughout each sweep.
- [x] `img/engine-gallery/cylinder-head-valves.jpg` (expand) — [Cylinder head cutaway](illustration-gallery.md#cylinder-head-cutaway), `60841b0` to `31d6764`. The seven numbers match the drawing. The key sits alongside the photo on desktop and below it on phones. Verified unchanged JPEG, alt text, caption wording, Stahlkocher and AntoniusJ credits, CC BY-SA 3.0 and Commons source. Enter opens the 596 px image in a new tab. The cam link returns to the widget section.
- [x] `img/engine-camshaft-arrangements.svg` (expand) — [Camshaft arrangements](illustration-gallery.md#camshaft-arrangements), `60841b0` to `31d6764`. Traced the pushrod from the block to the rocker, the two followers on one overhead shaft and the direct tappets under two overhead shafts. All five valves are seated. At 320 px part labels grew from 5.1 to 12.5 px. The stacked drawing is taller. Caption and alt text unchanged.
- [x] Widget `timing-drive` — [Fine Line comparison](illustration-gallery.md#the-timing-drive), `65967c5` to `1d229ab`. All 721 crank angles matched the original pulley, belt marker, cam, valve, spring, piston, rod and pin positions. Stroke boundaries agree with the engine cycle. That view shows intake open throughout the first stroke and holds the 719° drawing at 720°. Here the valve starts seated, opens at 1–179° and the cam completes 360° at the endpoint.
  - Chromium 156.0.8078.79 with reduced motion. Captured 0°, 90°, 180°, 360°, 540° and 720° in both themes at 1440, 390 and 320 px. Tracks span 532, 335 and 265 px. At 390 px the panel grew from 388 to 555 px.
  - Checked pointer drags, arrow keys, focus, stroke selection and reset to Intake. At normal and 125% text size, the track, result height, widget height and following paragraph stayed fixed throughout the sweep. Gallery and docs checks passed.
- [x] Widget `variable-valve-timing` (expand) — [Fine Line comparison](illustration-gallery.md#variable-valve-timing), `af1bdc8` to `5d3fab5`. All 41 settings matched the original rotor angles, lift curves, endpoints and readings. A 40° advance moves the cam 20° ahead and the inlet event from −10°…220° to −50°…180°. Retarding by 40° gives 30°…260°. Duration stays at 230° across the cycle boundary.
  - Chromium 156.0.8078.79 with reduced motion. Captured −40°, 0° and +40° at 1440, 390 and 320 px in both themes. Tracks span 290, 304 and 234 px respectively, up from 4 px on both phones. At 390 px the panel grew from 370 to 532 px.
  - Checked keyboard focus, pointer and arrow sweeps both ways and return to reference. At normal and 125% text size the track, widget height, result height and following paragraph stayed fixed. Gallery and docs checks passed.
- [x] `img/engine-accessory-drive.svg` — [Accessory belt](illustration-gallery.md#accessory-belt), `3bd831f` to `495d940`. Kept all four pitch circles and the original belt path under one uniform scale. All eight contact points matched the radii and tangents within 0.01 original drawing units. Only the tensioner contacts the back of the belt.
  - Chromium 156.0.8078.79 with reduced motion. Checked the five labels and leaders at 1440, 390 and 320 px in both themes at normal and 125% text size. At 320 px the labels grew from 8.8 to 12.6 px and the drawing from 206 to 221 px tall. Kept the caption and alt text. Gallery and docs checks passed.
- [x] `img/engine-cutaway-systems.svg` — [Diesel engine cutaway](illustration-gallery.md#diesel-engine-cutaway), `7c40b9d` to `e63c316`. Verified the submerged pickup, right-hand feed to the pump, upward flow to the filter and outlet to the main bearing below the offset crankpin. Kept the engine geometry and oil route. Added a bearing label and checked the gasket, glow plug and left mount leaders against the original. Caption and alt text unchanged.
  - Chromium 156.0.8078.79 with reduced motion, both themes at 1440, 390 and 320 px. The eight original labels measured 18.1, 11.9 and 9.6 px. All nine now fit at 24.0, 15.8 and 12.7 px without changing the drawing height. At 125% text the phone margins still narrow the drawing. The smallest labels grew from 9.3 to 12.3 px. Gallery and docs checks passed.
- [x] `img/engine-air-path.svg` — [Air and exhaust paths](illustration-gallery.md#air-and-exhaust-paths), `44b4e0b` to `0be452d`. Traced both cylinder feeds and exhaust runners. The solid shaft connects the turbine and compressor. The dashed EGR route branches before the turbine and rejoins after the intercooler. The two oxygen sensors flank the catalytic converter upstream of the muffler and tailpipe. Preserved the caption and alt text.
  - Chromium 156.0.8078.79 with reduced motion at 1440, 390 and 320 px in both themes. Labels grew from 18.1, 11.9 and 9.6 px to 23.8, 15.7 and 12.6 px. At 320 px the figure grew from 267 to 297 px tall. All labels fit at 125% text size with a minimum of 12.25 px. Checked the EGR valve clearance, shaft and sensor leaders. Gallery and docs checks passed.
- [x] `img/engine-gallery/bmw-inline-six-block.jpg` — [BMW N52 engine block](illustration-gallery.md#bmw-n52-engine-block), `d288ace` to `a3ab6c8`. Count the six bores from the far end of the block to the near end. Verified the JPEG, alt text, caption, 160SX credit, CC BY-SA 3.0 and Commons source. Enter opens the 960 px photograph in a new tab. The “piston” link leads to the cylinder and four-stroke illustration.
  - Chromium 156.0.8078.79 with reduced motion in light and dark at 1440, 390 and 320 px. The BMW and Porsche figures share a row on desktop and stack in that order on phones. At 320 px the photo remains 288 px wide (280 px at 125% text). Caption links fit without changing figure height. Gallery and docs checks passed.
- [x] `img/engine-gallery/porsche-carburettor.jpg` — [Porsche triple carburettor](illustration-gallery.md#porsche-triple-carburettor), `d288ace` to `a3ab6c8`. Find the brass float between the blue passages, then look for the throttle flap at the foot of the left passage. Verified the JPEG, alt text, caption, BerndB credit, CC BY-SA 3.0 and Commons source. Enter opens the 960 px photograph in a new tab. The “triple carburettor” link leads to the “How did older engines control fuel?” disclosure.
  - Chromium 156.0.8078.79 with reduced motion in light and dark at 1440, 390 and 320 px. The BMW and Porsche figures share a row on desktop and stack in that order on phones. At 320 px the photo remains 288 px wide (280 px at 125% text). Caption links fit without changing figure height. Gallery and docs checks passed.
- [x] `img/engine-gallery/garrett-turbocharger.jpg` — [Garrett turbocharger](illustration-gallery.md#garrett-turbocharger), `cb5dc2a` to `a894cf2`. Trace the shaft from the turbine on the left to the compressor on the right. The [turbocharger section](illustration-gallery.md#turbocharger) now matches this view. In the air and exhaust diagram the same shaft runs vertically, with the compressor above the turbine. Verified the JPEG, alt text, caption, Tommi Nummelin credit, CC BY-SA 3.0 and Commons source. Enter opens the 960 px photograph in a new tab. The “turbocharger” link leads to the “What is a turbocharger?” disclosure.
  - Chromium 156.0.8078.79 with reduced motion in light and dark at 1440, 390 and 320 px. At 1440 px the Garrett ends the first row and the GAZ starts the second. They share a row at 125% text and stack on phones. At 320 px the photo remains 288 px wide (280 px at 125% text). Caption links fit without changing figure height. Gallery and docs checks passed.
- [x] `img/engine-gallery/gaz-21-engine.jpg` — [GAZ-21 petrol engine](illustration-gallery.md#gaz-21-petrol-engine), `cb5dc2a` to `a894cf2`. Follow the ignition leads to the distributor. The black starter motor sits below it, to the right of the fuel pump with the glass bowl. Verified the JPEG, alt text, caption, DL24 credit, CC0 1.0 and Commons source. Enter opens the 960 px photograph in a new tab. The “starter motor” link leads to the Starting section.
  - Chromium 156.0.8078.79 with reduced motion in light and dark at 1440, 390 and 320 px. At 1440 px the Garrett ends the first row and the GAZ starts the second. They share a row at 125% text and stack on phones. At 320 px the photo remains 288 px wide (280 px at 125% text). Caption links fit without changing figure height. Gallery and docs checks passed.
- [x] `img/engine-gallery/subaru-flat-four.jpg` — [Subaru flat-four](illustration-gallery.md#subaru-flat-four), `f4c8908` to `43f9b65`. Find the low engine on the left and follow the casing to the cutaway transmission on the right. This side view hides the opposite bank of cylinders. Verified the JPEG, alt text, caption, TTTNIS credit, CC0 1.0 and Commons source. Enter opens the 960 px photograph in a new tab. The “transmission” link leads to the explanation of continuously variable transmissions.
  - Chromium 156.0.8078.79 with reduced motion in light and dark at 1440, 390 and 320 px. At 1440 px the photo measures 245 px wide. At 320 px the photo remains 288 px wide (280 px at 125% text). Caption links fit without changing figure height. Gallery and docs checks passed.
- [x] `img/anatomy/tractor-engine.jpg` — [AGCO Sisu tractor diesel](illustration-gallery.md#agco-sisu-tractor-diesel), `f4c8908` to `43f9b65`. Look inside the yellow cut edge on the right. The silver piston sits above the connecting rod. Verified the JPEG, alt text, caption, Tommi Nummelin credit, CC BY-SA 3.0 and Commons source. Enter opens the 500 px photograph in a new tab. The “piston” link leads to the four-stroke illustration. Checked the same photo and credit in the tractor anatomy widget. The widget remains a separate review.
  - Chromium 156.0.8078.79 with reduced motion in light and dark at 1440, 390 and 320 px. At 1440 px the photo measures 245 px wide. At 320 px the photo remains 288 px wide (280 px at 125% text). Caption links fit without changing figure height. Gallery and docs checks passed.
- [x] `img/engine-gallery/man-v8-diesel.jpg` — [MAN V8 diesel](illustration-gallery.md#man-v8-diesel), `f4c8908` to `43f9b65`. Find the middle piston, higher than its neighbours. Follow the injector tip above it, then look for the matching tip above each outer piston. Verified the JPEG, alt text, caption, Olivier Cleynen credit, CC BY-SA 3.0 and Commons source. Enter opens the 960 px photograph in a new tab. The “fuel injector” link leads to the explanation of fuel injection under Changing speed.
  - Chromium 156.0.8078.79 with reduced motion in light and dark at 1440, 390 and 320 px. At 1440 px the photo measures 343 px wide. At 320 px the photo remains 288 px wide (280 px at 125% text). Caption links fit without changing figure height. Gallery and docs checks passed.

</details>

### Clutch and torque converter

[Open Clutch and torque converter](coupling.md)

Compared `a264722` and `ca581d7` through the housing experiment in Chromium 156.0.8078.79 with reduced motion. Checked light and dark at 1440, 390 and 320 px with normal and 125% text. The overview now uses two rows. At 320 px the fan tracks span 265 px. The taller controls keep their positions, as does the next paragraph, across the speed and resistance ranges and with the housing removed. Checked pointer and arrow keys, zero flow, held turbine and the return to rest. The pedal takes up clearance through 20%, then tips the spring. Checked both limits and the first step past contact. The kit JPEG, link, caption and dave_7 credit are unchanged.

Compared `76d13e2` and `9194474` from shaped wheels through the torque ratio plot. Chromium 156.0.8078.79 with reduced motion, light and dark at 1440, 390 and 320 px, normal and 125% text. Opened each help panel and expanded the simulation details. The stacked sections are taller on phones. Full-width tracks leave the figures above the controls. Pause motion holds the current blade positions for inspection.

Checked pointer and keyboard travel from zero to 1200 rpm and zero to full resistance. At 1200 rpm the unloaded turbine reads 1128 rpm. Holding it still leaves oil circulating. At zero input the arrows disappear. Switching blade views, fitting the stator and locking the clutch kept the widget height and following paragraph stable. Checked the 14-unit plate travel to the cover, 95% to 100% output share and the mirrored circulation in lock-up. Checked the curve against `TorqueConverter.torque_ratio` and the speed threshold in `drivetrain.gd`.

<details><summary>Inventory · 18 items</summary>

- [x] `img/coupling-overview.svg` — [Coupling overview](illustration-gallery.md#coupling-overview). Compare the right shaft in the two rows. The engine keeps running in both, while the gearbox input can stop or turn.
- [x] `img/friction-clutch.svg` — [Friction clutch](illustration-gallery.md#friction-clutch). Follow disc 4 along the splines of hub 5. The two dark strips show where the disc touches the flywheel and pressure plate when the gaps close.
- [x] `img/clutch-kit-pressure-plate-disc.jpg` with inline numbered overlay (expand) — [Clutch kit](illustration-gallery.md#clutch-kit). Find disc 4 and its toothed centre, 5. The larger numbers leave the spring fingers and hub visible. The cover of assembly 1 hides the pressure plate.
- [x] Widget `diaphragm-spring` — [Diaphragm spring](illustration-gallery.md#diaphragm-spring). Look for the orange plate in assembly 1 in both views. As bearing 3 pushes left, spring 2 pivots and the plate moves right, freeing disc 4.
- [x] Widget `coupling-fans` (air) — [Fan and pinwheel](illustration-gallery.md#fan-and-pinwheel). Trace the three jets to the folded blades. Hold the pinwheel still with the resistance control. The air keeps moving even as the share turning the pinwheel falls to zero.
- [x] Widget `coupling-fans` (oil) — [Open oil bath](illustration-gallery.md#open-oil-bath). The oil surface and tank walls frame the same two wheels. Follow the arrows past the turbine into the open bath.
- [x] Widget `coupling-fans` (housing) — [Oil return passage](illustration-gallery.md#oil-return-passage). Follow the upper arrow from the impeller to the turbine. The oil turns down at the right, returns below the divider and rises on the left. Remove the housing to see the oil disperse.
- [x] `img/fluid-coupling-wheels.svg` — [Shaped wheels](illustration-gallery.md#shaped-wheels). Find the smaller guide ring crossing the sixteen blades inside each bowl. The orange impeller faces the blue turbine when assembled.
- [x] Widget `coupling-fans` (shaped wheels) — [Fluid coupling section](illustration-gallery.md#fluid-coupling-section). Pause as the blades cross the green planes. Follow the oil out through the impeller, across at the rim, in through the turbine and back near the shaft. The lower loop mirrors the upper one.
- [x] Shaped wheels help — `img/fluid-coupling-wheels.svg` (#fc-force) — [Tangential force](illustration-gallery.md#tangential-force). The green arrow points right along the tangent to the far blade. Follow the clockwise rotation around the hub. The blue arrows in the section show a different direction of motion.
- [x] `img/stator.svg` — [Stator blades](illustration-gallery.md#stator-blades). Locate the green stator beside the shaft. In the enlarged passage below, follow the oil from the turbine on the right between two curved blades.
- [x] Widget `coupling-fans` (stator) — [Stator reaction](illustration-gallery.md#stator-reaction). Watch the two blade rows rise at different speeds. Adding the stator turns the return flow upward and reverses the force arrow. With 100 N·m at the impeller, the example turbine torque rises from 100 to 160 N·m.
- [x] Stator help — `img/fluid-coupling-wheels.svg` (#fc-cut) — [Stator cutting plane](illustration-gallery.md#stator-cutting-plane). Each green plane crosses a hub and two sides of its trough. Match the impeller on the left and turbine on the right to the section.
- [x] `img/stator-freewheel.svg` — [Stator freewheel](illustration-gallery.md#stator-freewheel). Read from right to left. Compare the last two rows at the same turbine speed. The oil strikes the stuck blade but passes between the moving blades when the stator freewheels.
- [x] Widget `coupling-fans` (lock-up) — [Lock-up clutch](illustration-gallery.md#lock-up-clutch). The engine still drives from the left. Trace the cover around the turbine to the impeller on the right. Closing the clutch brings the plate against the cover and reduces slip from 100 rpm to zero.
- [x] Lock-up help — `img/fluid-coupling-wheels.svg` (#fc-lockup) — [Lock-up cutting plane](illustration-gallery.md#lock-up-cutting-plane). The labels put the turbine on the left and the impeller on the right, matching the lock-up view. The cutting planes still pass through both hubs.
- [x] `img/dual-clutch-paths.svg` — [Dual clutch paths](illustration-gallery.md#dual-clutch-paths). Follow the two routes from the engine. First and third share clutch 1. Second and fourth share clutch 2. The diagram shows gear choices, not simultaneous engagement.
- [x] `img/converter.svg` (expand) — [Converter torque ratio](illustration-gallery.md#converter-torque-ratio). Read the speed ratio along the bottom. The multiplier drops from 2 at stall to 1 at 0.9 and stays there. The shaded band marks only the speed condition for lock-up.

</details>

### Other couplings

[Open Other couplings](other-couplings.md)

Compared `5a13566` and `876f47a` in Chromium 156.0.8078.79 at 1440, 390 and 320 px in light and dark at 100% and 125% text. At 320 px with normal text, the wet, centrifugal and powder drawings are 455, 233 and 278 px high. The last two are taller to make room for the key and the second gap. No horizontal overflow.

The wet clutch replaces the oblique cutaway with two aligned sections and retains the plate end views. Checked the fixed backing plate and the five 24-unit clearances against 120 units of piston travel. Both shoe linings keep the drum’s radius and travel 20 units outward. Each powder chain spans the 96-unit gap. Both states remain visible with reduced motion. With motion enabled, compared the first frame, half a cycle and a full cycle. Only the engine marks move in the open views. The engaged marks move together and both loops return to their starting frames.

<details><summary>Inventory · 3 items</summary>

- [x] `img/wet-multiplate-clutch.svg` — [Wet multi-plate starting clutch](illustration-gallery.md#wet-multi-plate-starting-clutch). Find the five gaps in the top section. In the lower section the piston has moved left by their combined width. Follow the outer tabs to the engine drum and the inner teeth to the gearbox hub.
- [x] `img/centrifugal-clutch.svg` — [Centrifugal clutch](illustration-gallery.md#centrifugal-clutch). The same two shoes slide outward on their guides. At idle there is a gap around both linings. At higher speed the springs stretch and the linings meet the drum.
- [x] `img/magnetic-powder-clutch.svg` — [Magnetic powder clutch](illustration-gallery.md#magnetic-powder-clutch). Look across the same gap with the current off and on. The same 42 grains form seven chains in the lower view. With motion enabled, the stripes on both surfaces move with the chains.

</details>

### Gearbox and shifting

[Open Gearbox and shifting](gearbox.md)

Follow the roller on each output arm to see which gear stalls. For the saloon, use the button below the table to see the same road speed during an upshift.

<details><summary>Inventory · 8 items</summary>

- [x] `img/gearbox-overview.svg` — [Gearbox overview](illustration-gallery.md#gearbox-overview). Compare the two output shafts at the same starting input.
- [x] `img/tractor-cutaway.jpg` (crop) — [Tractor cutaway](illustration-gallery.md#tractor-cutaway). Follow the two parallel axes.
- [x] `img/tractor-cutaway.jpg` (full) — [Tractor cutaway](illustration-gallery.md#tractor-cutaway). Find the detail below the seat.
- [x] Widget `gear-pair` — [Gear pair](illustration-gallery.md#gear-pair). Add the obstacle. Watch the roller on each output shaft.
- [x] Widget `bicycle-gears` (expand) — [Bicycle gears](illustration-gallery.md#bicycle-gears). Count wheel turns for one turn of the pedals. Try 16 and 36 rear teeth.
- [x] `img/transfer-case.svg` (expand) — [Transfer case](illustration-gallery.md#transfer-case). Follow the two output shafts. Compare four gearbox turns in 4H and 4L.
- [x] Widget `gear-speed` — [Speed and torque by gear](illustration-gallery.md#speed-and-torque-by-gear). Compare the chosen speed and torque with idle and redline in the same gear.
- [x] Widget `rev-match` — [Rev matching](illustration-gallery.md#rev-matching). Follow the vertical arrow from the starting dot. Reverse the shift at the same road speed.

</details>

### Kinds of gearbox

[Open Kinds of gearbox](gearbox-kinds.md)

The collar, lever and synchroniser use a slider, gear buttons and playback for related steps. Keep a common selected-gear label and highlight the same collar. Caption the two end views “Blocked” and “Aligned” on screen. Mark the white and black teeth with leaders. Split the three planetary output rows into selectable states at phone width.

<details><summary>Inventory · 34 items</summary>

- [x] `img/gearbox-pairs.svg` — [Constant mesh](illustration-gallery.md#constant-mesh).
- [x] `img/dog-clutch-free.svg` — [Dog clutch in section](illustration-gallery.md#dog-clutch-in-section).
- [x] `img/dog-clutch-locked.svg` — [Dog clutch in section](illustration-gallery.md#dog-clutch-in-section).
- [x] Widget `manual-gearbox` (two pairs) — [Selecting a pair](illustration-gallery.md#selecting-a-pair).
- [x] Widget `manual-gearbox` (six gears) — [Six forward gears](illustration-gallery.md#six-forward-gears).
- [x] Widget `manual-gearbox` (reverse) — [Reverse idler](illustration-gallery.md#reverse-idler).
- [x] Widget `shift-linkage` — [Selector rails](illustration-gallery.md#selector-rails).
- [x] `img/reverse-lockout.svg` (expand) — [Lift-up reverse lockout](illustration-gallery.md#lift-up-reverse-lockout).
- [x] Widget `synchroniser` — [Synchroniser contact](illustration-gallery.md#synchroniser-contact).
- [x] `img/synchroniser-exploded.svg` (expand) — [Synchroniser parts](illustration-gallery.md#synchroniser-parts).
- [x] `img/synchroniser-section.svg` (expand) — [Synchroniser section](illustration-gallery.md#synchroniser-section).
- [x] Inline SVG of sleeve and ring (blocked, expand) — [Blocked and aligned](illustration-gallery.md#blocked-and-aligned).
- [x] Inline SVG of sleeve and ring (aligned, expand) — [Blocked and aligned](illustration-gallery.md#blocked-and-aligned).
- [x] `img/synchroniser-teeth.svg` (expand) — [Sleeve tooth travel](illustration-gallery.md#sleeve-tooth-travel).
- [x] `img/double-clutch-downshift.svg` (expand) — [Double-clutching](illustration-gallery.md#double-clutching).
- [x] `img/double-clutch-upshift.svg` (expand) — [Double-clutching](illustration-gallery.md#double-clutching).
- [x] Inline SVG of the truck gear knob (expand) — [Truck gear knob](illustration-gallery.md#truck-gear-knob).
- [x] `img/anatomy/truck-gearbox-amt.jpg` — [I-Shift forks](illustration-gallery.md#i-shift-forks).
- [x] `img/dual-clutch-shafts.svg` — [Dual-clutch shafts](illustration-gallery.md#dual-clutch-shafts).
- [x] `img/sequential-four-speed.svg` — [Sequential drum](illustration-gallery.md#sequential-drum).
- [x] `img/gearbox-sequential-aprilia.jpg` — [Aprilia gearbox](illustration-gallery.md#aprilia-gearbox).
- [x] Widget `planetary-drive` (automatic) — [Automatic planetary drive](illustration-gallery.md#automatic-planetary-drive).
- [x] `img/planetary-output-clutches.svg` (expand) — [Planetary output clutches](illustration-gallery.md#planetary-output-clutches).
- [x] `img/planetary-series.svg` (expand) — [Planetary sets in series](illustration-gallery.md#planetary-sets-in-series).
- [x] `img/parking-pawl.svg` — [Parking pawl](illustration-gallery.md#parking-pawl).
- [x] Widget `powershift-ranges` (expand) — [Powershift ranges](illustration-gallery.md#powershift-ranges).
- [x] Widget `belt-cvt` — [Belt CVT](illustration-gallery.md#belt-cvt).
- [x] `img/cvt-pulley.jpg` — [Pulley faces](illustration-gallery.md#pulley-faces).
- [x] `img/cvt-van-doorne.jpg` — [Van Doorne transmission](illustration-gallery.md#van-doorne-transmission).
- [x] `img/cvt-scooter.jpg` — [Scooter belt](illustration-gallery.md#scooter-belt).
- [x] `img/cvt-toyota-cutaway.jpg` — [Toyota steel belt](illustration-gallery.md#toyota-steel-belt).
- [x] Widget `hydrostatic` — [Hydrostatic drive](illustration-gallery.md#hydrostatic-drive).
- [x] Widget `planetary-drive` (power split) — [Power split](illustration-gallery.md#power-split).
- [x] `img/gearbox-cutaway-manual.jpg` — [Porsche gearbox](illustration-gallery.md#porsche-gearbox).

</details>

### Differentials and four-wheel drive

[Open Differentials and four-wheel drive](differentials.md)

The rack and 3D gear views are a strong pair. Preserve left and right wheel order and a common speed strip when moving to the clutch and lock comparisons. Label the ice and dry bars in newtons so readers can compare the 2.5× example without estimating lengths.

<details><summary>Inventory · 12 items</summary>

- [x] `img/differential-overview.svg` — [Differential overview](illustration-gallery.md#differential-overview).
- [x] Widget `final-drive` — [Final drive](illustration-gallery.md#final-drive).
- [x] Widget `diff-turn` — [Wheel paths](illustration-gallery.md#wheel-paths).
- [x] Widget `diff-racks` — [Differential racks](illustration-gallery.md#differential-racks).
- [x] Widget `diff-open` — [Open differential](illustration-gallery.md#open-differential).
- [x] `img/differential-cutaway.jpg` — [Differential cutaway](illustration-gallery.md#differential-cutaway).
- [x] Widget `diff-clutch` (expand) — [Clutch differential](illustration-gallery.md#clutch-differential).
- [x] Widget `diff-open` (Torsen) (expand) — [Paired pinions](illustration-gallery.md#paired-pinions).
- [x] Widget `diff-torsen` (expand) — [Sideways thrust](illustration-gallery.md#sideways-thrust).
- [x] Widget `diff-clutch` (lock) (expand) — [Locking pins](illustration-gallery.md#locking-pins).
- [x] `img/differential.svg` — [Tyre force on ice](illustration-gallery.md#tyre-force-on-ice).
- [x] Widget `diff-centre` — [Centre differential](illustration-gallery.md#centre-differential).

</details>

### Fuel

[Open Fuel](fuel.md)

The tank drawings lead from pump delivery to the float sender and reservoir. The new cylinder pairs compare spark ignition, knock and diesel self-ignition. The consumption curve marks automatic gear changes and identifies the minimum and current point.

<details><summary>Inventory · 4 items</summary>

- [x] `img/fuel-tank-gauge.svg` — [Fuel delivery and gauge](illustration-gallery.md#fuel-delivery-and-gauge).
- [x] `img/fuel-tank-baffles.svg` (expand) — [Tank baffles and jet pump](illustration-gallery.md#tank-baffles-and-jet-pump).
- [x] `img/fuel-ignition.svg` (new) — [Spark and self-ignition](illustration-gallery.md#spark-and-self-ignition).
- [x] Widget `fuel-burn` — [Fuel consumption by speed](illustration-gallery.md#fuel-consumption-by-speed).

</details>

### Engine cooling

[Open Engine cooling](cooling.md)

The circuit, radiator and thermostat form a useful sequence. Highlight the component in a miniature circuit beside each close-up. Stack cold and warm sections on a phone. In the side view use the empty space over the roof for a numbered grille-to-radiator key.

<details><summary>Inventory · 4 items</summary>

- [x] `img/cooling-circuit.svg` — [Cooling circuit](illustration-gallery.md#cooling-circuit).
- [x] `img/radiator-cutaway.svg` — [Radiator cutaway](illustration-gallery.md#radiator-cutaway).
- [x] `img/wax-thermostat.svg` — [Wax thermostat](illustration-gallery.md#wax-thermostat).
- [x] `img/engine-compartment-airflow.svg` (expand) — [Engine compartment airflow](illustration-gallery.md#engine-compartment-airflow).

</details>

## Tyres and handling

### Tyres and grip

[Open Tyres and grip](tyres.md)

The pressure footprint is a small plot with a tiny scale. Crop unused margins and explain the colours beside it. Pair it with the contact-patch callout. Keep the molecular inset large enough to read separately from the road texture.

<details><summary>Inventory · 8 items</summary>

- [x] `img/tyre-parts.svg` — [Tyre parts](illustration-gallery.md#tyre-parts).
- [ ] `img/tyre-footprint-pressure.jpg`
- [x] `img/tyre-grip-sources.svg` — [Sources of grip](illustration-gallery.md#sources-of-grip).
- [x] `img/tyre-mu-limit.svg` — [Grip limit](illustration-gallery.md#grip-limit).
- [ ] `img/tyre-racing-slicks.jpg`
- [ ] `img/tyre-road-tread.jpg`
- [ ] `img/tyre-winter-sipes.jpg`
- [ ] `img/tyre-tractor-lugs.jpg`

</details>

### Slip and the grip curve

[Open Slip and the grip curve](slip.md)

Use the curve and the live marker together. Keep the peak and locked endpoint labelled as the reader changes ground. Show the eraser analogy as a patch stretching before it slides. The source also requests photos of a cornering tyre deforming and a flat spot after a skid.

<details><summary>Inventory · 6 items</summary>

- [x] `img/slip-ratio.svg` — [Slip ratio](illustration-gallery.md#slip-ratio).
- [x] `img/slip-angle.svg` — [Slip angle](illustration-gallery.md#slip-angle).
- [x] `img/grip-curve.svg` — [Grip curve](illustration-gallery.md#grip-curve).
- [ ] Widget `slip-grip`
- [x] `img/friction-ellipse.svg` — [Friction ellipse](illustration-gallery.md#friction-ellipse).
- [x] `img/load-sensitivity.svg` — [Load sensitivity](illustration-gallery.md#load-sensitivity).

</details>

### Ground and tyre types

[Open Ground and tyre types](surfaces.md)

The eight tread drawings and six photos use different orders. Match their order and cropping so a reader can find the real version of each pattern. The two pending photos are all-season and truck M+S drive. Add pattern or direct labels to the red and green bars.

<details><summary>Inventory · 9 items</summary>

- [ ] `img/tractor-tracks-mud.jpg`
- [x] `img/tyre-treads.svg` — [Tyre treads](illustration-gallery.md#tyre-treads).
- [ ] `img/tyre-road-tread.jpg`
- [ ] `img/tyre-winter-sipes.jpg`
- [ ] `img/tyre-studded.jpg`
- [ ] `img/tyre-mud-terrain.jpg`
- [ ] `img/tyre-tractor-lugs.jpg`
- [ ] `img/tyre-racing-slicks.jpg`
- [x] `img/surface-grip.svg` — [Surface grip](illustration-gallery.md#surface-grip).

</details>

### Steering and Ackermann

[Open Steering and Ackermann](steering.md)

At 2° both construction lines leave the panel before meeting. Show a small overview of the distant centre or an off-screen direction with radius. The source requests a real track rod and angled arms, and a long vehicle cutting inside a turn. Reuse the latter in Towing.

<details><summary>Inventory · 7 items</summary>

- [x] `img/speed-squared.svg` — [Cornering force](illustration-gallery.md#cornering-force).
- [x] `img/bicycle-model.svg` — [Bicycle model](illustration-gallery.md#bicycle-model).
- [x] `img/speed-wider-circle.svg` — [Wider turns at speed](illustration-gallery.md#wider-turns-at-speed).
- [ ] Widget `ackermann`
- [x] `img/ackermann-linkage.svg` — [Ackermann linkage](illustration-gallery.md#ackermann-linkage).
- [x] `img/compliance-steer.svg` — [Compliance steer](illustration-gallery.md#compliance-steer).
- [x] `img/steer-taper.svg` (expand) — [Steering taper](illustration-gallery.md#steering-taper).

</details>

### Suspension

[Open Suspension](suspension.md)

Carry the orange anti-roll bar from diagram to widget and mark it in the underside photo. Show a one-wheel bump beside a two-wheel bump at the same scale. The pending front-on tractor photo needs a clearly marked central pivot to match the swinging axle.

<details><summary>Inventory · 7 items</summary>

- [x] `img/suspension.svg` — [Suspension overview](illustration-gallery.md#suspension-overview).
- [ ] `img/suspension-spring-damper-cutaway.jpg`
- [x] `img/damper-valves.svg` (expand) — [Damper valves](illustration-gallery.md#damper-valves).
- [ ] `img/suspension-sway-bar.jpg`
- [ ] Widget `anti-roll-bar`
- [ ] Widget `anti-dive`
- [ ] Widget `swing-axle`

</details>

### Weight transfer and rollover

[Open Weight transfer and rollover](weight-transfer.md)

Keep the axle load changes visible next to the tyres. Pair the side and rear views with explicit direction labels and distinguish transferred load in newtons from share of total load in percent. The plan beside the coach shows the pivot line because the tyre contacts are obscured.

<details><summary>Inventory · 3 items</summary>

- [x] Widget `weight-transfer` — Fine Line side and rear views, signed load changes, joined manoeuvre buttons and a three-line phone equation. Compared with `86694e1` in Chromium 156.0.8078.79. All 1,103 comparisons matched the original numbers, explanations and force-arrow coordinates, including 1,600 N braking and wheel lift. Wheelbase and track retained their separate settings.
  - Captured braking, acceleration, cornering, zero, 12 m/s² and lift in both themes. At 1440, 390 and 320 px the four tracks measured 421, 335 and 265 px respectively. Phone equation overflow fell from 56 and 126 px to zero.
  - Pointer sweeps and arrow keys in all three modes moved the controls, result and next paragraph by 0 px. Checked mode keys, focus, Model limits and Escape. Repeated layout sweeps at 125% text size. The fixed drawing leaves room above the roof for the highest centre of mass.
- [x] Widget `rollover` — [Fine Line comparison](illustration-gallery.md#wheel-lift-and-rollover) from `19505bf` to `3caa347`. The original and revised widgets agreed on tilt, control values and explanations in 1,600 cases in Chromium 156.0.8078.79, allowing for the new rounding labels. Near lift, positive loads now show <1% and the other side >99% instead of zero and 100%. With 2 m track and height both widgets hold at 4.9 and lift at 5.0 m/s² (threshold 4.905).
  - Checked the tallest tilted truck at both track limits and maximum grip. Captured holding, sliding and tipping. At 1440, 390 and 320 px the four tracks span 421, 335 and 265 px. Both themes passed range sweeps at normal and 125% text size with no movement of the controls, result or following paragraph. Checked pointer drags, arrow keys, vehicle selection, Model limits and Escape. The phone panel is taller.
  - Gallery and docs checks passed. Moving the guide instructions to the guide directory with a docs-wide pointer resolved the earlier budget overrun.
- [x] `img/coach-tilt-table.jpg` — [Coach tilt table](illustration-gallery.md#coach-tilt-table), `5857e0f` to `f03e958`. The Fine Line plan marks the downhill contacts schematically. Preserved the original JPEG, alt text, caption, Rich Webb credit, CC BY 2.0 and source link. Verified the full-size link and compared the figure at 1440, 390 and 320 px in both themes in Chromium 156.0.8078.79, including 125% text. The plan stacks below the credit on phones. Gallery and docs checks passed.

</details>

### Understeer and oversteer

[Open Understeer and oversteer](understeer.md)

The path drawing answers where the car goes. The widget switches to angle arithmetic. Add a small matching path trace with the requested turn dashed so a change in balance has a visible consequence. The wet-track photo also appears in Brakes. Point out the rear slide in both captions.

<details><summary>Inventory · 3 items</summary>

- [ ] `img/understeer.svg`
- [ ] `img/car-oversteer-wet.jpg`
- [ ] Widget `steer-balance` (expand)

</details>

### Air and rolling resistance

[Open Air and rolling resistance](resistance.md)

Label the intersection where drag overtakes rolling resistance. Reuse the chapter's 100 km/h example with a 20 km/h headwind and tailwind. Add a force arrow to the wing detail so the photograph explains downforce as well as identifying the car.

<details><summary>Inventory · 2 items</summary>

- [ ] `img/resistance.svg`
- [ ] `img/racing-car-wings-side.jpg`

</details>

### Wind and conditions

[Open Wind and conditions](conditions.md)

The compass resolves “from” and “towards” clearly. Put the car on that same compass and add a crosswind case. Keep the direction wording in the Forces wind selector consistent with the forecast.

<details><summary>Inventory · 2 items</summary>

- [ ] `img/windsock-motorway.jpg`
- [ ] `img/wind-from.svg`

</details>

## Brakes and control

### Brakes

[Open Brakes](brakes.md)

The hardware comparison is clear. Connect the pedal to it with a master-cylinder inset and a matching callout on the caliper photo. The static fade plot uses a fraction and the live plot uses percent. Give them matching scales and keep the selected material identifiable. Connect the spring chamber's two states to the air supply.

<details><summary>Inventory · 14 items</summary>

- [ ] `img/brake-hardware.svg`
- [ ] `img/brake-disc-caliper.jpg` (expand)
- [ ] `img/drum-brake-shoes-backplate.jpg` (expand)
- [ ] Widget `brake-energy-split` (expand)
- [ ] `img/brake-axle-lock.svg`
- [ ] `img/brake-two-ways.svg`
- [ ] `img/brake-drum-in-hat.svg` (expand)
- [ ] `img/car-oversteer-wet.jpg` (expand)
- [ ] `img/brake-fade.svg`
- [ ] Widget `brake-energy`
- [ ] `img/air-brake-chamber.svg`
- [ ] `img/oil-retarder.svg`
- [ ] `img/exhaust-brake.svg`
- [ ] `img/compression-release-brake.svg`

</details>

### ABS, traction and stability control

[Open ABS, traction and stability control](driver-aids.md)

The red hydraulic circuit becomes blue in the enlarged valve view. Mark which branch is enlarged and keep the pressure and return paths keyed. Let readers follow one Increase → Hold → Reduce cycle beside a slip trace. Add a short split-grip comparison showing what traction control does to a spinning drive wheel.

<details><summary>Inventory · 8 items</summary>

- [ ] `img/abs-grip-curve.svg`
- [ ] `img/abs-steering.svg`
- [ ] `img/abs-hydraulic-layout.svg`
- [ ] Widget `abs-modulator` (expand)
- [ ] `img/abs-split-grip.svg` (expand)
- [ ] `img/esc.svg`
- [ ] `img/truck-roll-stability.svg`
- [ ] `img/esc-off.svg`

</details>

### Holding still

[Open Holding still](holding.md)

The slope bars make it easy to compare three forces. Keep the limiting bar labelled when grip drops. Give Auto hold a pedal-release timeline alongside hill-start assist. The standalone button only shows what to look for on the dashboard.

<details><summary>Inventory · 3 items</summary>

- [ ] Widget `holding-slope`
- [ ] `img/auto-hold.svg`
- [ ] `img/park-on-ice.svg` (expand)

</details>

## Trucks and Tractors

### Towing

[Open Towing](towing.md)

Keep yaw, pitch and roll in the order established by the opening triptych. Label the camera direction in each fifth-wheel view. After matching the path colours, mark the inside kerb so the risk of cutting the corner is visible at a glance.

<details><summary>Inventory · 8 items</summary>

- [ ] `img/hitch-motion.svg`
- [ ] `img/fifth-wheel-plate.jpg`
- [ ] Widget `fifth-wheel`
- [ ] `img/semi-coupling.svg` (expand)
- [ ] `img/rig-corner-paths.svg`
- [ ] Widget `off-tracking`
- [ ] `img/jackknife.svg`
- [ ] `img/trailer-brakes.svg`

</details>

### Implements and the PTO

[Open Implements and the PTO](implements.md)

The five-connection overview is a good index. Carry its names and callouts into the rear photographs. The drawbar and hitch both use “Requested angle”. Name the motion being requested and show which joint prevents it. Add matching front and rear load arrows to the draft sketch and load calculator.

<details><summary>Inventory · 17 items</summary>

- [ ] `img/five-connections.svg`
- [ ] `img/anatomy/tractor-drawbar.jpg`
- [ ] `img/drawbar-eye.svg`
- [ ] Widget `drawbar`
- [ ] `img/anatomy/tractor-hitch.jpg`
- [ ] Widget `hitch-points`
- [ ] `img/hitch-lift-chain.svg`
- [ ] Widget `mower-joints`
- [ ] Widget `implement-load`
- [ ] `img/tractor-plough-hitch.jpg`
- [ ] `img/draft-weight-transfer.svg`
- [ ] `img/position-draft-control.svg`
- [ ] `img/anatomy/tractor-pto.jpg`
- [ ] `img/pto-shaft-guard-topper.jpg`
- [ ] `img/pto-driveshaft.svg`
- [ ] `img/hydraulic-remote.svg`
- [ ] `img/anatomy/tractor-isobus.jpg`

</details>

### Compressed-air supply

[Open Compressed-air supply](truck-air.md)

The overview ends at “Pneumatic equipment”. Extend the outlet to the two service circuits and the spring brake, with a link to the trailer lines. Mark the closed non-return valve in the purge view so it is obvious why the reservoir stays full.

<details><summary>Inventory · 3 items</summary>

- [ ] `img/truck-air-overview.svg`
- [ ] `img/anatomy/truck-air-tanks.jpg`
- [ ] `img/truck-air-purge.svg`

</details>

## Instruments and auxiliary systems

### Electrical supply and instruments

[Open Electrical supply and instruments](auxiliary.md)

This is the largest gap in coverage. Add a three-state diagram beside the voltage table. Show the battery feeding the starter, the alternator feeding loads and charging the battery, then the battery helping when demand is high. Label current direction and tie the charging lamp to loss of alternator output. Keep real cranking voltage separate from Carlito's simplified model.

### Climate control

[Open Climate control](climate-control.md)

Demisting shows the order of the cabin components but leaves the refrigerant circuit unexplained. Add a loop with compressor, condenser, expansion valve and evaporator. Align the evaporator with the existing drawing and mark where heat leaves the car.

<details><summary>Inventory · 1 item</summary>

- [ ] `img/demisting-airflow.svg`

</details>

### Position, heading and distance

[Open Position, heading and distance](position.md)

Pair the 2D and 3D examples at the same satellite count and clock error. Keep Rotate and Tilt as alternatives to dragging. On phones the map ticks are tiny and coordinate values break mid-number. Put each value below its label and fold away secondary coordinate systems. Add the chapter's reversing example with the nose pointing north and travel pointing south.

<details><summary>Inventory · 12 items</summary>

- [ ] Widget `trilateration`
- [ ] Widget `trilateration-3d`
- [ ] Widget `gps-clock`
- [ ] Widget `gps-clock-3d`
- [ ] `img/latitude-longitude.svg`
- [ ] Widget `latlon-globe`
- [ ] `img/geodetic-latitude.svg` (expand)
- [ ] `img/satellite-geometry.svg`
- [ ] `img/ground-speed-radar.svg`
- [ ] Widget `odometer`
- [ ] `img/imu-sensors.svg`
- [ ] `img/navigation-sensor-fusion.svg`

</details>

## Reference

### Forces on a vehicle

[Open Forces on a vehicle](forces.md)

Keep the named force list. Very short resistance arrows are hard to pick. Show the selected force in both views and label the scale prominently on each. The default top and side keys represent 500 N and 5 kN respectively. A reader comparing lengths needs to see that tenfold difference before drawing a conclusion.

<details><summary>Inventory · 1 item</summary>

- [x] Widget `forces` — [Fine Line comparison](illustration-gallery.md#forces-on-a-vehicle), `7b1cddb` to `c82bdf1`. All 3,003 model results matched across the car, truck and tractor. At 60 km/h straight ahead the two drive arrows total 1,571 N by the 500 N top key (list 1.6 kN). The weight arrow measures 11,270 N by the 5 kN side key (list 11 kN).
  - Chromium 156.0.8078.79, reduced motion, both themes at 1440, 390 and 320 px. Captured straight, 20% right, then 50% and full brake. Tracks span 367, 335 and 265 px. At 390 px the panel stays at 2,153 px through the sweep, up from 1,552 px straight ahead. Phones open on Top with Side and Both available.
  - Checked range sweeps at normal and 125% text size across all three vehicles. No movement beyond 1 px in the controls, widget height or following heading. Checked pointer drags, arrow keys, example selection, rolling resistance in both views, focus, motion details, Model limits and Escape. Gallery and docs checks passed.

</details>

## Checks for a redesign

1. Open the chapter through the guide, including any illustrations behind disclosure buttons. Compare light and dark at 1440, 390 and 320 px, then enlarge text. Check the printed units, leaders, focus rings and selected states.
2. At a fixed width, sweep each slider both ways with a pointer and arrow keys. Include zero, thresholds, extremes and the longest values. Compare the widget height, the control's position and width, and the next paragraph's position. Aim for no change beyond one pixel of rounding while the view stays the same.
3. Try switching views, stopping the motion, returning to the starting condition and reading the result without colour. Confirm the reader can still tell which part moved, what caused it and what changed.
4. Check related figures together. Follow one axle, shaft or flow from overview to detail to worked example. Correct any unexplained reversal of direction, colour, units or part names.
