# Forces on a vehicle

<p class="lead">This page draws every force on a vehicle on a diagram. Use it to observe the effect of the different parameters that impact a vehicle.</p>

<!-- widgets/forces.js: its header and data blocks name every figure the widget uses -->
<div class="widget fx-widget" data-widget="forces"></div>

<!-- Shown behind the widget's warning button (GuideKit.limitsButton). -->
<div class="widget-limits" hidden>

The arrows come from a simplified copy of the simulator's formulas, worked out for one instant.
They use its figures for each vehicle: its weight, grip, engine, brakes and drag. The simulator
itself works wheel by wheel, 60 times a second, with springs, slip and momentum, so its numbers
differ from these. This drawing leaves out:
<!-- src/vehicles/CLAUDE.md: the physics runs at 60 Hz -->

- **Time.** The drawing shows one instant. Nothing springs, rolls, pitches or builds up speed; the
  readout only says which way the vehicle would go.
- **Tyre detail.** A tyre here grips up to its
  [coefficient of friction](glossary.md#coefficient-of-friction) times the weight on it, and no
  further. The simulated tyres also grip a little less per kilogram as the load rises
  ([load sensitivity](glossary.md#load-sensitivity)), and build their forces from
  [slip](glossary.md#slip). Past the limit the page uses the simulator's figure: a locked or spinning
  tyre keeps 0.8 of its best grip, and ABS or traction control hold it at the best.
  <!-- GroundDriveSpec.grip_curve (1, 0.8); RayWheel.ABS_SLIP, TCS_SLIP hold the peak -->
- **Turning.** The wheels point along a circle set by the wheelbase and the steering angle, the
  [bicycle angle](glossary.md#bicycle-angle). The side force is shared between the axles by where
  the weight sits, and the load moves to the outside wheels. The simulated tyres turn with a
  [slip angle](glossary.md#slip-angle); here they do not.
- **The engine.** The drive force is the throttle's share of the most the best gear can give at
  that speed. There are no gear changes, pedal maps or engine braking, and at low speed the
  engine is allowed to sit at its strongest while the clutch or converter slips.
- **Brakes.** Moving, the brakes push at their full strength for the pedal; at a standstill they
  push only as hard as it takes to hold. No heat, no fade and no hill-start assist.
- **The ground.** Four kinds only, each with the all-season tyre's grip for all three vehicles.
  The simulator has more grounds and tyres: see [Ground and tyre types](surfaces.md).
- **Driver aids.** Only ABS and traction control. There is no stability control.
- **The differential.** Each driven wheel is asked for the same drive and keeps what its own grip
  allows. A real open differential would hold both wheels to what the weaker one can take.
- **The air.** A steady wind with no gusts: see [Wind and conditions](conditions.md).
- **The tractor's load.** Every implement is placed where the harrow's weight sits when raised.

</div>

## What you see in sloppyCAN

No signal sends a force itself. These show what the forces do:

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `accLong`, `accLat` | out | m/s² | Acceleration along and across the vehicle: the net force divided by the mass. |
| `axle_load` | out | kg | The weight on the drive axle, read off its springs (Truck and tractor). |
| `draft_force` | out | % | The pull of an implement working in the soil (Tractor). |

<!-- contract/carlito_contract.json: accLong, accLat (m/s^2), axle_load (tractor, truck, kg), draft_force (tractor, %); base_vehicle.gd: acc_long and acc_lat are VehicleTelemetry.body_accel of the velocity change -->

## Related

- [Slip and the grip curve](slip.md): how a tyre makes its drive, braking and side forces.
- [Weight transfer and rollover](weight-transfer.md): why the ground's push moves between the
  wheels.
- [Understeer and oversteer](understeer.md): which tyres reach their limit first in a turn.
- [Brakes](brakes.md) and [The engine](engine.md): where the braking and drive forces come from.
- [Air and rolling resistance](resistance.md): the two forces that are always there.
- [Glossary](glossary.md): every term on this page.

<style>
  .page:has(.fx-widget), .page .widget.fx-widget { max-width: 72rem; }
  .page .widget.fx-widget { container-type: inline-size; padding: .65rem; line-height: 1.4; }
  .fx-pick { display: flex; align-items: center; gap: .4rem; margin-bottom: .6rem; flex-wrap: wrap; }
  .fx-pick details { flex: 1 1 60%; margin: 0; }
  .fx-pick summary { cursor: pointer; padding: .6rem; }
  .fx-pick .wt-modes button { flex: 1 1 17em; }
  .fx-controls .wt-modes { grid-column: 1 / -1; }
  .fx-controls strong { width: 100%; margin-bottom: .3rem; }
  .fx-widget .w-help { width: auto; height: auto; min-width: 44px; min-height: 44px; border-radius: .4rem; padding: .3rem .6rem; }
  .fx-widget .w-foot .w-help::after { content: " Model limits"; }
  .fx-widget .w-help-pop.w-pop-up { width: min(36rem, 100cqi); }
  .fx-motion { margin-top: .75rem; }
  .fx-views, .fx-panels { display: grid; gap: .75rem; grid-template-columns: minmax(0, 1fr); }
  .fx-view {
    background: var(--fine-paper); border: 1px solid var(--rule); border-radius: 6px;
    --fig-ink: var(--fine-ink); --fig-muted: #48575e; --fig-blue: #205b99;
    --fig-green: #236e31; --fig-orange: #bc500a; --fig-red: #b3261e; --fx-purple: #7b3fb0;
  }
  .fx-view svg { max-width: 32rem; margin: auto; }
  .fx-view-title { margin: .45rem 0 0; text-align: center; font-weight: 650; color: var(--fine-ink); }
  .fx-info { padding: .45rem .6rem; min-height: 4.5lh; border-left: 3px solid var(--accent); background: var(--accent-soft); }
  .fx-changed { text-decoration: line-through; }
  .fx-widget .w-readout { display: grid; margin: .5rem 0; padding: .35rem .5rem; }
  .fx-widget .w-readout b { grid-column: 2; text-align: right; }
  .fx-widget .w-readout span { grid-column: 1 / -1; min-height: 2lh; }
  @container (max-width: 15rem) {
    .fx-widget .w-readout b { grid-column: 1; min-height: 1lh; text-align: left; }
  }
  .fx-panels { align-items: start; }

  .fx-controls { display: grid; grid-template-columns: 1fr 1fr; align-items: center; gap: .25rem; }

  .fx-controls .w-controls { grid-column: 1 / -1; margin: 0; gap: 0; grid-template-columns: 1fr 9em; }
  .fx-controls input[type="range"] { grid-row: 2; grid-column: 1 / -1; margin: 0; height: 44px; }
  .fx-legend { margin: 0; padding: .3rem .5rem; border: 1px solid var(--rule); border-radius: 6px; min-width: 0; }
  .fx-legend legend { color: var(--muted); padding: 0 .3rem; }
  .fx-row { display: grid; grid-template-columns: auto 24px 1fr; gap: 0 .4rem; align-items: center; padding: .25rem 0; }
  .fx-name { min-height: 44px; font: inherit; color: var(--ink); background: none; border: 0; padding: 0; text-align: left; cursor: pointer; text-decoration: underline dotted; text-underline-offset: .2em; }
  .fx-name:hover, .fx-name[aria-pressed="true"] { color: var(--accent); text-decoration: underline solid 2px; }
  .fx-row:has([aria-pressed="true"]) { background: var(--accent-soft); }
  .fx-val { grid-column: 3; font-variant-numeric: tabular-nums; color: var(--muted); }
  .fx-off { opacity: .6; }
  .fx-widget input[type="checkbox"] { width: 24px; height: 24px; margin: 0; }
  .fx-glass, .fx-load { fill: var(--fine-edge); }
  .fx-lamp { fill: var(--fine-accent); }
  .fx-wheel { fill: var(--fine-paper); }
  .fx-lifted { stroke-dasharray: 3 2; }
  .fx-grip { opacity: .65; pointer-events: none; stroke: none; }
  .fx-ground { stroke: var(--fine-ink); stroke-width: 1.5; }
  .fx-guide { stroke: var(--fig-muted); stroke-width: 1; stroke-dasharray: 4 4; }
  .fx-arrow { cursor: pointer; }
  .fx-arrow:focus-visible { outline: 3px solid var(--fine-ink); }
  .fx-marker { fill: none; pointer-events: none; }
  .fx-arrow:is([aria-pressed="true"], :hover, :focus-visible) .fx-marker { stroke: var(--fine-ink); stroke-width: 2; stroke-dasharray: 4 2; }
  .fx-far { opacity: .5; }
  .fx-hit { stroke: transparent; stroke-width: 14; pointer-events: all; }
  @container (min-width: 28rem) {
    .fx-row { grid-template-columns: auto 24px 1fr 7.6em; min-height: 44px; }
    .fx-val { grid-column: 4; text-align: right; }
    .fx-widget .w-readout span { min-height: 1lh; }
    .fx-info { min-height: 3lh; }
  }
  @container (min-width: 43rem) {
    .fx-views:not(:has([hidden])), .fx-panels { grid-template-columns: repeat(2, minmax(0, 1fr)); }
    .fx-info { min-height: 2.5lh; }
  }
</style>
