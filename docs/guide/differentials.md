[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Differentials and four-wheel drive

<p class="lead">This page explains how a differential lets two driven wheels turn at different
speeds, and what that costs in grip.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="An open or limited-slip diff on every driven axle; a centre diff on the four-wheel-drive cars">Car</span>
<span class="badge yes" title="An open diff on the driven rear axle">Truck</span>
<span class="badge yes" title="A lockable rear diff and engageable front-wheel drive">Tractor</span>
</div>

One shaft from the engine can drive both wheels on an axle. In a corner, those two wheels need
different speeds to roll freely. The differential lets them do both.

![The gearbox drives an open differential on one axle. The differential drives both wheels, and in a left turn the inner wheel turns more slowly than the outer wheel.](img/differential-overview.svg "An open differential on the driven axle of a two-wheel-drive vehicle in a left turn.")

## Why wheels need to turn at different speeds

<div class="widget" data-widget="diff-turn"></div>

<div class="widget-limits" hidden>

The drawing uses the wheelbase, tracks and steering limits of Carlito's saloon, semi and farm
tractor. Speed is measured at the middle of the rear axle. Both modes follow the same low-speed
turn. With a differential, the tyres roll freely. With a solid axle, both driven tyres share the
average of their free-rolling tread speeds. The marks show where the tread scrubs along the road.
The drawing holds the turn radius fixed even though a real vehicle can run wider.
<!-- widgets/diff-turn.js header: GroundDriveSpec.wheel_positions, max_steer_deg -->

</div>

When two people walk round a corner arm in arm, the one on the outside has to take longer steps.
Wheels are the same. In a slow turn, they roll round the same centre. With equal-size tyres, the
outside wheel must spin faster to cover its longer path in the same time.

<div class="formula"><math display="block">
  <mfrac><mtext>outer wheel speed</mtext><mtext>inner wheel speed</mtext></mfrac><mo>=</mo>
  <mfrac><mtext>outer path radius</mtext><mtext>inner path radius</mtext></mfrac>
</math></div>

Take a tight turn with a 5 m inner path radius and a 6.5 m outer path radius.

<div class="formula"><math display="block">
  <mfrac><mrow><mn>6.5</mn><mtext> m</mtext></mrow><mrow><mn>5</mn><mtext> m</mtext></mrow></mfrac>
  <mo>=</mo><mn>1.3</mn>
</math></div>

The outer wheel spins 30 % faster. The difference is much smaller on a wide motorway bend.
[Ackermann steering](steering.md#two-wheels-two-circles-ackermann-steering) points
the front wheels along those different paths by steering the inner wheel through a larger angle.
It sets the direction of the wheels. The differential accommodates their different rolling
speeds, even on a rear axle where neither wheel steers.

An undriven pair can roll freely. A pair joined by a solid shaft shares one speed, so at least
one tyre has to scrub along the road. That wears the tyres and makes the vehicle harder to turn.
A [differential](glossary.md#differential) passes drive to both wheels while letting each turn at
its own speed. Try both settings in the drawing at the same radius and vehicle speed.

Some toy slot cars use a solid rear axle with one gear driving both wheels. That keeps the drive
simple, and the guide slot keeps the car on its path as the rear tyres scrub in a bend.
<span class="sources">[Slot.It solid-axle kit](https://slotcarcorner.com/products/slot-it-kk15b-rear-axle-kit-for-scalextric-gt)</span>

Some early tractors dispensed with a differential too. The Fageol 9-12 drove both rear wheels
through separate hub clutches. To turn, the driver released the inside wheel's clutch so it could
slow down. A modern farm tractor can get the benefit of driving both wheels together for straight
pulling on soft ground by engaging its [diff lock](#the-tractors-diff-lock-and-front-wheel-drive).
With the lock engaged, the tyres scrub in a turn and the tractor tends to run wider.
<span class="sources">[Fageol 9-12](https://www.farmcollector.com/looking-back/hamilton-walking-tractor-zb0z2003zhur/) ·
[John Deere operator's manual](https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/legacy/cceomview/omm144042_d0/Output/OMM144042_D05.html)</span>

<details><summary>Does Carlito model rear-tyre scrub with the tractor's diff locked?</summary>

Yes. In a full-steering test on flat asphalt at 5 km/h, the standard tractor's rear-axle turning
radius grows from about 3.6 m with the diff open to 5.2 m with it locked. The test uses rear-wheel
drive and no implement.
With the lock engaged, both rear wheels turn at the same speed. The inside tread runs faster
than the road beneath it and the outside tread runs slower.

Try it with **K** to toggle the rear lock and **F6** to open the
[chassis view](chassis-view.md#arrows-and-bars-on-the-tyres). The double line across the rear axle
confirms the lock. In this turn, the inside slip bar points up and the outside bar points down.
At a crawl, the bars can be short. The stripes only appear once a tyre passes its grip peak.
Both tyres stay below that threshold in the test, even as they scrub.
<!-- Headless tractor-kenney circle at 60 Hz, MeasureRig.drive, mean of seconds 8–12 on flat asphalt. -->

</details>

## The final drive

The propeller shaft turns the pinion. The pinion drives the larger ring gear, which is bolted
to the differential carrier. In this 4:1 example the pinion turns four times per carrier turn,
and the two wheel speeds average to the carrier speed even in a corner.

<div class="widget" data-widget="final-drive"></div>

## The open differential

Inside the carrier, spider gears mesh with the two side gears, one connected to each wheel.
In a straight line, the carrier carries the spiders around with it and both side gears turn
at the carrier's speed. In a turn, the spiders also spin on the cross-pin, slowing one side
gear by the same amount they speed up the other. The average of the two wheel speeds still
matches the carrier's speed.

Compare **Straight ahead** and **Left turn** in the drawing. Step the rotation to see whether the
spider gears turn on the cross-pin as they travel around the axle.

<div class="widget" data-widget="diff-open"></div>

<figure>
<img src="img/differential-cutaway.jpg" alt="A car differential housing cut open, showing the bevel gears inside and the shafts running out to each side">
<figcaption>A differential cut open. Photo: DrJunge, CC BY-SA 3.0, <a href="https://commons.wikimedia.org/wiki/File:Differentialgetriebe2.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

In an ideal [open differential](glossary.md#open-differential), each spider gear pushes equally
on the two side gears. The wheels get equal torque even when they turn at different speeds.

It has one weakness. Once wheel speeds settle, the grip of the more slippery tyre limits how
much drive torque both wheels can use. If one wheel is on ice or off the ground, it can spin while
the other gets too little torque to move the vehicle.

For example, let each driven wheel be pressed onto the ground with 2,500 N, one on dry road (a μ
of 1) and one on ice (a μ of 0.1, see [Tyres and grip](tyres.md#the-coefficient-of-friction)).
The wheel on ice can push with only about 250 N before it slips. An open differential gives the
dry wheel the same torque. With equal-size tyres, that gives 250 N on dry road too, for about
500 N in all. The dry wheel has enough grip for 2,500 N on its own.

It is often said that an open differential "sends all the power to the wheel that spins". It
sends both wheels the same torque. The spinning wheel does take most of the power, but only
because it turns much faster (power is torque times speed), and that power goes into spinning the
tyre on the ice, not into moving the vehicle.

Open differentials are common in everyday cars because they are simple and let the wheels turn
freely in a corner. Brake-based [traction control](driver-aids.md#traction-control) can help on
ice. The brake on the spinning wheel adds resistance, and the open differential can now deliver
more torque to both sides. Only the tyre on the dry side can use that extra torque to push the car.
<span class="sources">[Eaton's open differential overview](https://www.eaton.com/br/en-us/products/differentials-traction-control/open-differential.html)</span>

## Limited-slip and Torsen-type differentials

A [limited-slip differential](glossary.md#limited-slip-differential) (LSD) still lets the wheels
turn at different speeds, but it resists the difference. A clutch-type LSD uses friction plates
to couple the outputs. In a preloaded design, springs press the plates together even before you
apply drive torque. That lets it send some torque to the wheel on the ground when the other is
lifted. A [Torsen](glossary.md#torsen) is also an LSD. Its helical gears generate friction under
load, so its ability to bias torque grows with the load the outputs can support.
<span class="sources">[Eaton clutch LSD](https://www.eaton.com/content/dam/eaton/products/differentials-traction-control/Eaton-Performance-Brochure-Web.pdf#page=14) ·
[Torsen's explanation](https://torsen.com/how-it-works/)</span>

A [torque bias ratio](glossary.md#bias-ratio) describes how much more torque the better-supported
output can receive. With a ratio of 2.5:1 and equal-size tyres, the wheel on dry road in the ice
example can push with up to 625 N while the ice wheel pushes with 250 N, for 875 N in all. A fully
locked axle can use both tyres' full grip, up to 2,750 N here if the engine supplies enough torque.
The lock also makes it harder to turn.
<span class="sources">[Torsen's bias ratio definition](https://torsen.com/faqs/what-is-tbr/)</span>

![Three pairs of bars show tyre force on ice and dry road. Open gives both tyres 250 N. A 2.5:1 bias allows 625 N on dry road. A lock allows the full 2,500 N on dry road.](img/differential.svg "One wheel on ice and one on dry road with enough drive torque to reach each limit.")

Set the left tyre's grip to zero to see what happens when it lifts. At zero load, the ideal Torsen
has nothing to multiply. Add brake torque on that side and watch how much drive torque each design
can now send to the right tyre. The brake supplies resistance at the shaft while the left tyre's
grip stays the same.
<span class="sources">[Torsen on brake load](https://torsen.com/ask-torsen-torque-bias-ratio-functional-questions/)</span>

<div class="widget" data-widget="diff-bias"></div>

<div class="widget-limits" hidden>

This is a steady traction-limit example with enough drive torque to reach the limits shown. It
models a fixed clutch preload and an ideal torque bias ratio. Actual clutch differentials can
also increase clamping force under load. Carlito models torque-dependent bias without a separate
clutch preload.

</div>

### Limited slip and traction control

An LSD is part of the driveline. It can keep more drive going to a tyre with grip, such as when
the inside tyre unloads as a sports car accelerates out of a corner or when a pickup has one
wheel on loose ground. An electronic [traction control system](driver-aids.md#traction-control)
uses wheel-speed sensors and responds to spin by reducing motor or engine torque, braking a
spinning wheel, or both. It is common on road cars and also used on trucks, where it is often
called ASR. A vehicle can have both systems. Braking a spinning wheel can help even a mechanical
LSD, as the drawing shows.
<span class="sources">[Eaton's LSD applications](https://www.eaton.com/content/dam/eaton/products/differentials-traction-control/Eaton-Performance-Brochure-Web.pdf#page=14) ·
[Bosch traction control](https://www.bosch-mobility.com/en/company/milestones/) ·
[WABCO truck traction control](https://www.zf.com/products/media/automotive/cv/literature_downloads_wna/truck_solutions/abs_maintenance_manuals_/MM0112_web.pdf#page=16)</span>

## From half-shaft to wheel

Each side of the differential drives its own half-shaft, which turns a wheel hub. In a common
design, ridges called **splines** on the shaft fit into matching grooves in the hub so the
shaft and hub turn together. The wheel bolts to the hub, which turns on a wheel bearing.
<span class="sources">[SKF wheel hub drawings](https://cdn.skfmediahub.skf.com/api/public/0941c5affd030090/pdf_preview_medium/SKF_Bearings_and_CR_Seals_Specification_Handbook_-_2018_pdf_preview_medium.pdf#page=225)</span>

With independent rear suspension, a wheel can rise over a bump while the differential stays
fixed to the body. The half-shaft changes angle as the wheel moves. A **constant-velocity joint**
(CV joint) lets the two sides of the joint turn at the same speed even at an angle. The joint
nearest the differential often also lets the shaft slide in and out as the distance to the hub
changes.
<span class="sources">[GKN's guide to half-shafts and CV joints](https://www.gknautomotive.com/globalassets/downloads/aftermarket-download-archive-files/driveshafts-technology/driveshafts_technology_spidan_gb.pdf#page=4)</span>

## Which wheels are driven

| Layout | Often found on | At the limit |
| --- | --- | --- |
| Front-wheel drive | Small and family cars | The front tyres both steer and drive, so they run out of grip first. |
| Rear-wheel drive | Sports and racing cars, vans, pickups, trucks, tractors | The tail can step out under power. |
| Four-wheel drive | SUVs, tractors with front drive engaged | The drive is spread over four tyres, which helps on loose ground. |

Why does a front-wheel-drive car run wide when it is accelerated hard out of a corner, while a
rear-wheel-drive one steps out at the tail? Under hard acceleration, weight moves to the rear
([see weight transfer](weight-transfer.md)), so the front tyres are pressed less, and a
front-wheel-drive car asks them to steer as well as drive. The rear tyres are pressed harder,
which suits driving, but on a rear-wheel-drive car they spend their grip on driving, and with
little left for turning the tail swings round (see
[Sharing grip](slip.md#sharing-grip-between-braking-and-turning)).

### The centre differential

In a turn, the fronts travel farther on average than the rears. On a four-wheel drive system that
uses a [centre differential](glossary.md#centre-differential), each axle differential lets its left
and right wheels differ in speed. The centre differential does the same for the front and rear
driveshafts. A Torsen-type centre differential can also bias torque towards the axle with more grip.

<div class="widget" data-widget="diff-centre"></div>

<div class="widget-limits" hidden>

The drawing uses one path per axle and equal tyre sizes and final-drive ratios. It shows the
shaft speeds needed to roll without slip. Locking the centre ties the shafts to one speed. The
amount of tyre scrub and driveline wind-up depends on grip and how much the driveline can twist.

</div>

Try a tighter turn and lock the centre. On firm ground, the shafts and gears can twist under the
load until a tyre scrubs. On loose ground, the surface gives more easily, and tying both axles
together lets the axle with grip keep pulling even if the other spins. Some full-time four-wheel
drive systems have a selectable centre lock for this reason.
<span class="sources">[Toyota full-time 4WD manual](https://www.toyota.com/content/dam/toyotaowners/digital-owners-manual-v2/en/om35c28u/chapter/ch04se050426.html)</span>

With three equal-split open differentials, one wheel on ice can still leave the vehicle stuck.
The axle with the slippery wheel can take little torque, so the centre sends little to the other
axle too. Four driven wheels help a vehicle get moving. Braking and turning already use all four
tyres' grip, whichever wheels the engine drives.

## The tractor's diff lock and front-wheel drive

A tractor works where grip is poor, so it has two controls that most cars do not.

- **The rear [diff lock](glossary.md#diff-lock).** When engaged, it joins the two rear wheels into
  one solid shaft. Both turn at the same speed whatever the grip, so the wheel with grip does the
  pulling. A locked axle scrubs its tyres in a turn, so it is meant for straight work in the field.
- **Front-wheel drive ([MFWD](glossary.md#mfwd)).** When engaged, it gears the front axle to the
  rear through a clutch, with no centre differential, so all four wheels drive. The whole
  tractor's weight then presses on driven tyres, so together they can push harder. The clutch
  holds the front and rear driveshafts to a fixed speed ratio. In a tight turn the front axle
  travels farther, which can wind up the driveline on firm ground.

Tractors often have brakes only on the rear axle. They can engage front-wheel drive when the foot
brake is pressed, so that the drive shaft brakes the front wheels too.

## What Carlito simulates

The standard saloon has an open diff and traction control. The hot hatchback has a limited-slip
front diff and traction control, and the futuristic racer has limited slip at the rear and centre
with no traction control. See [The cars](car.md) for the variants.

The parameters the simulator uses for this, and where each is set, are listed in
[How the simulation works](simulation.md#differentials-and-four-wheel-drive):

- **Per vehicle**:
  - [Driven axles](simulation.md#driven-axles) (`driven_front`, `driven_rear`,
    `front_axle_engageable`)
  - [Differential bias](simulation.md#differential-bias) (`diff_bias_front`, `diff_bias_rear`)
  - [Centre differential](simulation.md#centre-differential) (`centre_diff_bias`,
    `centre_diff_rigid`)
  - [Diff lock](simulation.md#diff-lock) (`rear_diff_lockable`)

<details><summary>Simplification list</summary>

- **No four-wheel-drive switch on the cars.** The four-wheel-drive cars always drive all four.
- **No low range** on the four-wheel-drive cars.
- **No viscous or electronically controlled differentials.** Each differential has one fixed bias
  ratio (2.5 for the limited-slip ones, 3 for the centre ones, 1 for the others).
  <!-- race, race-future diff_bias_rear 2.5; hatchback-sports diff_bias_front 2.5; suv, suv-luxury, race-future centre_diff_bias 3.0; default 1.0 -->
- **No gears inside.** A differential is simulated by what it does (equal torque, then a limited
  transfer to the slower side), not by its gears.
  <!-- differential.gd: "a friction coupling between its two outputs" -->

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `diff_lock` | in | flag | Asks for the rear diff lock (Tractor). |
| `diff_lock_state` | out | flag | The rear diff is actually locked, read from the driveline (Tractor). |
| `fwd_drive` | in | flag | Asks for front-wheel drive (Tractor). |
| `fwd_drive_state` | out | flag | The front axle is actually driven. Also true while the foot brake is down (Tractor). |
| `wheel_slip` | out | % | How far the rear wheels run ahead of the ground. A locked rear and front drive bring it down in mud (Tractor). |
| `slip` | out | ratio, two values | Each axle's mean slip. One wheel spinning on an open diff raises its axle's figure (Car, truck, tractor). |
<!-- contract/carlito_contract.json: diff_lock, diff_lock_state, fwd_drive, fwd_drive_state, wheel_slip, slip -->

## Scenarios

- [Power in a tight turn](forces.md#example-inner-wheel): the inner driven wheel reaches its limit first.
- [Steep climb in a tractor](forces.md#example-tractor-wheels-spin): the driven wheels run out of grip.

## Related

- [The engine](engine.md) and [Gearbox and shifting](gearbox.md): what drives the diff.
- [Slip and the grip curve](slip.md): why a spinning wheel grips less.
- [Steering and Ackermann](steering.md): why each front wheel is steered to its own circle.
- [Glossary](glossary.md): every term on this page.
