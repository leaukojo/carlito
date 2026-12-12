[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Gearbox and shifting

<p class="lead">This page explains how a gearbox lets one engine both crawl up a hill and cruise
on a motorway, and how a gear is chosen.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="Six-speed automatics; the racing cars a six-speed sequential">Car</span>
<span class="badge yes" title="Six-speed automatics on the rigid trucks; twelve-speed automated gearboxes on the semis">Truck</span>
<span class="badge yes" title="A sixteen-speed powershift, or a stepless CVT">Tractor</span>
</div>

An engine works well over a limited range of RPM. A gearbox lets it use that range across
many road speeds, from pulling away to cruising efficiently. See [The torque curve](engine.md#the-torque-curve).

![At the same input speed and torque, low gear gives lower output speed and more torque, illustrated by a car towing a trailer uphill. High gear gives higher output speed and less torque, illustrated by the same car cruising on a highway.](img/gearbox-overview.svg)

<span id="two-gears-trading-speed-for-strength"></span>

## What a gear does

When a small gear drives a gear with three times as many teeth, the output turns at one
third of the input speed and delivers three times the torque before losses. See
[Gears and gear ratios](mechanical-basics.md#gears-and-gear-ratios).

<div class="widget" data-widget="gear-pair"></div>

That extra torque is why a car uses a low gear to pull away. It gives the wheels a stronger
push while the [clutch or torque converter](coupling.md#why-a-coupling-is-needed) lets
the engine keep turning. As the car gains speed, the engine would soon reach its RPM limit
in that gear. Shifting up lets the wheels turn faster at the same engine RPM, which suits
cruising when the car needs less wheel torque.

### Bicycle gears

On a bicycle with one front sprocket, a larger rear sprocket gives the wheel more torque
and fewer turns for each pedal revolution. A smaller one lets you go faster at the same
pedalling speed. While you pedal, the selected rear sprocket turns with the rear wheel.
Bicycle gearing is usually given in wheel turns per pedal turn.

<div class="widget" data-widget="bicycle-gears"></div>

## Where the final drive fits

In a car, truck or tractor, the [final drive](glossary.md#final-drive) adds a fixed reduction
between the gearbox and the driven wheels. It is often built into the same assembly as the
[differential](differentials.md).

![Power runs from the engine through the clutch or torque converter, the gearbox and the final drive. The differential then passes it to the left and right driven wheels.](img/final-drive-path.svg "The gearbox changes ratio. The final drive keeps the same ratio in every gear.")

Multiply the selected gear ratio by the final-drive ratio to get the **overall ratio**.
With the coupling locked and the vehicle going straight, this is how many times the engine
turns for one turn of the driven wheels. One Carlito car has an overall ratio of about
18 in first and 3.6 in sixth. A higher gear uses a smaller ratio, so at the same road
speed the engine turns more slowly.
<!-- sedan_spec.tres gear_ratios 4.5 ... 0.925; final_drive 3.9: 17.6 and 3.6 -->

The overall ratio also multiplies torque. With 150 N·m at the engine, a ratio of 18 gives
the driven wheels about 2,700 N·m in total before losses. A ratio of 3.6 gives 540 N·m
and turns the wheels five times as fast at the same engine RPM.

<details class="gear-ratio-examples"><summary>First and top gear ratios on real vehicles</summary>

These are overall ratios at the driven wheels, including the final drive. A ratio of
16:1 means 16 engine turns for one wheel turn.

| Vehicle | First | Top |
| --- | ---: | ---: |
| Small car · 2019 Honda Fit LX, 6-speed manual <span class="sources">[Honda specifications](https://hondanews.com/en-US/honda-automobiles/releases/release-6998143a5e4e4959a22b0455b466cef8-2019-honda-fit-specifications-features)</span> | 15.99:1 | 3.36:1 (6th) |
| Race car · CUPRA Leon VZ TCR, SADEV ST90-17 <span class="sources">[CUPRA workshop manual](https://vwgroupmotorsport-onlineplatform.com/storage/downloads/240416_LEON_VZ_TCR_Workshop_Manual_v1%5B444%5D.pdf#page=19)</span> | 9.02:1 | 3.25:1 (6th) |
| Truck · Volvo FH 500 I-Save, I-Shift AT2812F and 2.31 axle <span class="sources">[TRUCKER road test](https://www.volvotrucks.com/content/dam/volvo-trucks/markets/master/home/news/press-releases/2022/may/volvo-fh-with-i-save-fuel-economy-winner-in-several-tests/TRUCKER-Volvo-I-Save-test-EN.pdf#page=6)</span> | 34.51:1 | 2.31:1 (12th) |
| Tractor · John Deere 1010 Utility, serial 31001 and up <span class="sources">[John Deere service manual](https://www.jensales.com/content/ppp/john-deere-tractor-service-manual-jd-s-sm2033.pdf#page=4)</span> | 150:1 | 23:1 (5th) |

</details>

### Why trucks and tractors often have more gears

A loaded truck needs enough torque to start on a steep grade and a high gear to cruise
at low RPM. Close steps between gears help it climb without letting engine RPM fall too
far on an upshift.
<span class="sources">[Volvo Trucks on low gearing](https://www.volvotrucks.com/en-en/news-stories/stories/2018/may/I-shift-crawler-gears.html)</span>

A tractor needs slow gears for field work and faster ones for the road. Close steps let it
pick a ground speed while keeping the engine at the RPM an implement needs. The John Deere
7R e23, for example, has ten gears in its main field range of 5–16 km/h.
<span class="sources">[John Deere 7R brochure](https://www.deere.com/assets/pdfs/region-1/products/tractors/7R_Brochure.pdf#page=13)</span>

A passenger car usually has less load to move and fewer jobs that call for an exact slow
speed, so it can cover everyday driving with fewer ratios.

## Speed and torque by gear

<div class="widget" data-widget="gear-speed"></div>

<div class="widget-limits" hidden>

Speed assumes a locked coupling. Drive torque comes from the full-throttle engine
curve with 10% lost through the driveline. The acceleration estimate leaves out
road resistance and traction limits. Speed at redline is set by gearing alone.
<!-- widgets/gear-speed.js; VehicleSpec.efficiency 0.9 -->

</div>

<span id="choosing-a-gear-p-r-n-and-d"></span>

## Choosing a gear

### Manual

The driver presses the [clutch pedal](coupling.md#the-friction-clutch), moves the lever to a
numbered gear and lets the clutch back up to reconnect the engine. **N** is Neutral and
**R** is Reverse. A manual car uses its parking brake to hold it when parked.

Some manual gearboxes lock out Reverse while the car is moving forward. In a manual,
selecting too low a forward gear and letting the clutch up can force the engine past
its redline. <span class="sources">[Honda owner's manual, reverse lockout](https://techinfo.honda.com/rjanisis/pubs/OM/R0144D/R0144DOM.pdf#page=326)</span> · [The rev limiter](engine.md#limits-the-rev-limiter-and-the-speed-governor).

### Automatic

The selector usually offers **P** for Park, **R** for Reverse, **N** for Neutral and
**D** for Drive. In D, the gearbox chooses the forward gear. In P, a **parking pawl**
hooks into a toothed wheel on the gearbox output to hold it still. Heavy trucks often
use a separate parking brake and have no P position. See
[Automatic gear selector](driving-basics.md#automatic-gear-selector) and
[Holding still](holding.md#the-park-pawl).

![Two views of a parking pawl and the toothed parking gear on the output shaft. The pawl clears the teeth out of Park and rotates into a gap when Park is selected.](img/parking-pawl.svg "In Park, the pawl catches between two teeth and stops the output shaft from turning.")

#### Changing selector position while moving

- **Park at 60 km/h.** An electronic selector can reject the request. In some mechanical
  designs the pawl skips across the moving teeth. Selecting Park while moving can damage
  the transmission.
  <span class="sources">[GM parking mechanism](https://patents.google.com/patent/US5630339A/en)</span>
- **Reverse at 60 km/h.** A protected gearbox can refuse Reverse or select Neutral.
  If reverse drive does engage while the car is moving forward, the sudden load can
  damage the transmission or cause a loss of control.
- **Neutral or Drive.** In Neutral the vehicle coasts without engine power or engine
  braking. If you reselect Drive while rolling forward, the gearbox chooses a forward
  gear for the current speed.

Stop before selecting Park or changing direction.
<span class="sources">[Toyota electronic selector](https://www.toyota.com/content/dam/toyotaowners/digital-owners-manual-v2/en/om47f65u/chapter/ch04se020403.html) ·
[Toyota driving instructions](https://www.toyota.com/content/dam/toyotaowners/digital-owners-manual-v2/en/om02688u/chapter/ch04se010401.html)</span>

#### How the automatic chooses a gear

The rules that an automatic follows are called its [shift policy](glossary.md#shift-policy).

- **Light pedal, early shifts.** When driving gently, it changes up at low RPM to keep the engine
  slow, quiet and thrifty. With the pedal fully down, it can hold a gear longer to make more
  power available for acceleration.
- **Avoiding gear hunting.** The upshift and downshift thresholds are spaced apart.
  If an upshift drops the engine below the downshift threshold, the gearbox can change
  straight back down and repeat the cycle.
- **Kickdown.** Pressing the accelerator most of the way down makes the automatic drop one or more
  gears at once. A lower gear multiplies torque more and raises the engine RPM toward
  the range where it can make more power, so the car accelerates harder.
- **Hills.** On a climb, it avoids changing up into a gear that could not hold the speed: the
  higher gear would push too weakly, the car would slow, and the gearbox would have to change
  straight back down. When braking down a long hill, it can change down so that the engine helps
  to brake ([engine braking](engine.md#engine-braking)).
- **Starting gear.** Heavy trucks and tractors do not always start in first. First gear can push
  far harder than a light or flat start needs, and every gear skipped saves time, wear and fuel.
  They use the highest gear that can still pull away cleanly, which depends on the load and the
  slope.
- **Skipping gears.** A gearbox with many closely spaced gears can skip a gear if the engine
  can still pull after the larger drop in RPM. A lightly loaded truck might go straight from
  sixth to eighth.

## What happens during a change

![A graph of engine speed against road speed for a saloon car in five gears. In each gear the engine's speed climbs along a line to about 5,900 rpm, then drops at the upshift to a lower speed in the next gear, making a sawtooth.](img/gears-rpm-sawtooth.svg "Engine speed against road speed, through five gears.")

At the same road speed, an upshift slows the engine and a downshift speeds it up. With the
coupling locked before and after the shift, the change in engine RPM depends on the two gear ratios.

<div class="formula"><math display="block">
  <mtext>New RPM</mtext><mo>=</mo><mtext>old RPM</mtext><mo>×</mo>
  <mfrac><mtext>new gear ratio</mtext><mtext>old gear ratio</mtext></mfrac>
</math></div>

Example — shifting from fourth to fifth at 100 km/h.

<div class="formula"><math display="block">
  <mrow><mn>4,100</mn><mtext> rpm</mtext></mrow><mo>×</mo><mfrac><mn>1.11</mn><mn>1.43</mn></mfrac>
  <mo>≈</mo><mrow><mn>3,200</mn><mtext> rpm</mtext></mrow>
</math></div>
<!-- sedan at 100 km/h: 27.8 m/s ÷ wheel_radius 0.36 × (1.431 or 1.109) × final_drive 3.9 × 60/2π ≈ 4,100 and 3,200 rpm -->

If the engine speed differs from what the new gear calls for, the
[coupling](coupling.md) brings the two speeds together.
In a manual, releasing the clutch quickly with a large speed difference can jerk the
car and heat the clutch. Before reconnecting, the driver can let the RPM fall on an
upshift or tap the accelerator to raise it on a downshift. Many automatic gearboxes
coordinate the engine and clutches to smooth the change.

Tractors can [keep pulling through a powershift](gearbox-kinds.md#the-powershift).
Race cars can [shift quickly with a sequential gearbox](gearbox-kinds.md#the-sequential-gearbox).
An [automated manual](gearbox-kinds.md#the-automated-manual) opens its clutch to shift, so there
is a brief pause in drive.

## The stepless gearbox

A [CVT](glossary.md#cvt) has no fixed gears. It changes its ratio smoothly, so the engine can
stay at the speed where it works best while the vehicle speeds up, with no steps to feel. (How it
does this is in [Kinds of gearbox](gearbox-kinds.md#the-cvt-no-steps-at-all).) On a tractor with a
CVT, the accelerator asks for a road speed: the gearbox sets the ratio that gives it, while the
engine's governor holds the engine speed. The ratio can go down to zero, which holds the wheels
still with the engine running, so the tractor can stand on a slope without its brakes.

## What Carlito simulates

The parameters the simulator uses for this, and where each is set, are listed in
[How the simulation works](simulation.md#gearbox-and-shifting):

- **Per vehicle**:
  - [Ratios and efficiency](simulation.md#ratios) (`gear_ratios`, `reverse_ratio`, `final_drive`,
    `efficiency`)
  - [Shift points](simulation.md#shift-points) (`shift_up_rpm`, `shift_down_rpm`,
    `shift_up_light_rpm`, `shift_down_light_rpm`)
  - [Kickdown](simulation.md#kickdown) (`kickdown_pedal`)
  - [Start gear](simulation.md#start-gear) (`start_gear_max`)
  - [Shift timing](simulation.md#shift-timing) (`shift_cut_s`, `shift_torque_ramp_s`,
    `shift_handover_s`)
  - [Least time in gear](simulation.md#least-time-in-gear) (`shift_dwell_s`)
  - [Skip shifts](simulation.md#skip-shifts) (`skip_shifts`)

<details><summary>Simplification list</summary>

- **No gear lever or paddles.** Shifting by hand moves one gear per press, and there is no P on
  the manual ladder (the parking brake holds instead).
- **No clutch pedal**, so no stalling or slipping the clutch by hand.
- **No crunching gears or missed shifts.**
- **No range or splitter buttons** on the semis' twelve gears. The automated gearbox chooses.
- **One shift map.** The automatics' rules follow measurements of one real car (a 2013 family car
  with a six-speed). The tractor and the racing cars have no kickdown.
  <!-- docs/drivetrain.md The shift policy: the Malibu map [34]; VehicleSpec.kickdown_pedal -->
- **A fixed loss.** Every gearbox loses a tenth of the power, in every gear.
  <!-- VehicleSpec.efficiency 0.9 on every shipped body -->

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `gear` | in | enum | The [gear byte](glossary.md#gear-byte): N, D1 to D24, R, or P. With an automatic it works as a lever; with a manual it is the exact gear. |
| `gear` | out | enum | The gear actually engaged. P only where a park pawl is fitted; on the CVT, the range in use. |
| `gear_ratio` | out | ratio | The engaged gear's ratio, without the final drive. On the CVT it moves smoothly. 0 in N or P (Truck and tractor). |
| `gear_top` | out | count | The highest drive gear this vehicle has: 6 on a car, 16 on the tractor, 4 ranges on the CVT. A higher `gear` byte selects this one, so sloppyCAN's Control panel stops here. |
| `rpm` | out | rev/min | Engine speed: watch it drop at each upshift. |
| `status` | out | bitfield | Bit 3 is reverse, bit 4 neutral. |
<!-- contract/carlito_contract.json: gear (in and out), gear_ratio, gear_top, rpm, status bits 3 and 4; gear_top = Drivetrain.top_gear: sedan_spec.tres 6 gear_ratios, tractor-kenney_spec.tres 16, tractor-cvt_spec.tres 4 cvt_range_tops -->

## Scenarios

- [Pulling away at full throttle](forces.md#example-pulling-away): first gear, and a strong push.
- [Full throttle at 150 km/h](forces.md#example-high-gear): a higher gear, and a weaker push.

## Related

- [Kinds of gearbox](gearbox-kinds.md): what is inside a manual, an automatic, a CVT and the
  others.
- [The engine](engine.md): the torque the gears multiply.
- [Clutch and torque converter](coupling.md): what slips while the gears change and the vehicle
  pulls away.
- [Glossary](glossary.md): every term on this page.
