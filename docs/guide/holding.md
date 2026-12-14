[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Holding still

<p class="lead">This page explains the ways a vehicle is held still on a slope, from the tyre
itself to the gearbox's parking lock.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="Hill-start assist, auto hold, the park pawl, the handbrake">Car</span>
<span class="badge yes" title="Hill-start assist, auto hold, spring brakes; no park pawl">Truck</span>
<span class="badge yes" title="The powershift's hill hold and park pawl, or the CVT's active standstill">Tractor</span>
</div>

On a slope, gravity constantly pulls a vehicle downhill, so something has to hold it whenever it
stops. What does, and why is it sometimes not enough?

## How hard the slope pulls

Picture a road that rises 20 metres for every 100 metres **measured horizontally**. That's a
20 % slope, or about 11.3°. Even a 100 % slope is only 45°, because the rise then equals the
horizontal distance.

Gravity pulls straight down. We can split that pull into two forces, one along the road and
one at right angles to it. As the road gets steeper, the downhill pull grows and the force
pressing the tyres into the road shrinks.

<div class="formula"><math display="block">
  <mtext>Downhill pull</mtext><mo>=</mo><mtext>weight</mtext><mo>×</mo><mi>sin</mi><mo>(</mo>
  <mtext>slope angle</mtext><mo>)</mo>
</math></div>

<div class="formula"><math display="block">
  <mtext>Force into the road</mtext><mo>=</mo><mtext>weight</mtext><mo>×</mo><mi>cos</mi><mo>(</mo>
  <mtext>slope angle</mtext><mo>)</mo>
</math></div>

On that 20 % slope, the downhill pull is exactly one fifth of the force into the road.
For every 1,000 N pressing the tyres into the road, the road must push uphill on them with 200 N.

## The tyre holds first

How can a tyre grip when the wheel is still? As the car settles against its brakes, the rubber
touching the road bends a little, like a stiff spring. The tyre pushes downhill on the road
and the road pushes uphill on the tyre. The same bending lets a
[rolling tyre grip](slip.md#a-tyre-needs-slip-to-grip).

The tyre can only hold what the brake holds
([see the forces](forces.md#example-parked-on-a-hill)). If the slope's pull is more than the brake
can take, the wheels turn against it. If it is more than the tyres can take, the vehicle slides
with its wheels locked.

The most uphill force the road can exert is the force into the road times
[the coefficient of friction](tyres.md#the-coefficient-of-friction), μ. With all four wheels
held, a 20 % slope needs **μ of at least 0.20**. At exactly 0.20 there's no grip to spare.
Try the same icy hill on all-season tyres and then on studded winter tyres.
The dashed vertical line shows the car's full weight.

<div class="widget" data-widget="holding-slope"></div>

<div class="widget-limits" hidden>

This is a car already at rest. The brakes can hold all four wheels and each tyre carries a
quarter of the load. The example uses the sedan's tyres as a starting point and Carlito's
[tyre and ground values](surfaces.md#how-the-class-changes-grip-and-drag). Real ice varies.
The figure leaves out weight transfer, tipping and the distance needed to stop a moving car.

</div>

**Does a heavier car slide sooner?** If μ stays fixed, doubling the mass doubles both the
downhill pull and the available grip. The steepest slope stays the same, though the brakes
have to hold twice as hard.

Tyres can lose a little μ as the load increases. This is called
[load sensitivity](slip.md#a-tyre-pressed-harder-grips-more-but-not-in-proportion).
In Carlito's car model, doubling the load on a tyre from its usual value gives about 1.8 times
the grip. The downhill pull still doubles.

Try **12 % on ice with all-season tyres**. At 1,150 kg the car just holds. Raise the mass to
2,300 kg and it slides. Untick **Let μ vary with tyre load** and it holds again.

If the parking brake holds only the rear wheels, only their share of the load helps resist
the pull on the whole car. With half the load on those wheels, the same 20 % slope would need
twice the grip per newton of load, or μ of 0.40.

## Rolling back on a hill start

When the driver moves their foot from the brake to the accelerator, the brakes can let go
before the engine pushes hard enough. In that gap the vehicle
[rolls back](forces.md#example-hill-start).

An automatic's [creep](glossary.md#creep) can be enough to balance the pull on a gentle
slope. A steeper hill can overcome it.

In a manual, the [clutch](coupling.md) passes on the engine's push. With a handbrake, the driver
can keep the car still while both feet are busy. In first gear, the driver adds a little
accelerator and lifts the clutch pedal to the point where the clutch starts to bite. As the
car starts to pull against the handbrake, the driver eases the handbrake off and finishes
letting the clutch out while moving away.

<span class="sources">[Drive NZ on manual hill starts](https://drive.govt.nz/restricted-licence/skills/parking-turning-around-and-hills/hill-driving-manual)</span>

### Hill-start assist

[Hill-start assist](glossary.md#hill-start-assist) keeps the foot brake on for a moment after the
driver releases it. It lets go as soon as the engine's drive is enough to hold the vehicle on the
slope, or when its timer runs out (after a second or a few seconds, depending on the vehicle). The
timer is there so that the brake never stays on for good if the driver does not pull away.

It usually relies on the same hardware as ABS and stability control, which can already brake each
wheel without the driver's foot.

### Auto hold

[Auto hold](glossary.md#auto-hold) also works on the flat. At a red light, for example, it
keeps an automatic in D from creeping forwards when the driver lifts off the brake. On a hill
it can keep the car from rolling back through the whole wait. The brakes release as the driver
accelerates away.

The driver can often switch the feature on and off. An indicator shows when the brakes are
actually holding the car. Some systems need a firm enough press on the pedal before they take over.

<span class="sources">[Ford's guide to using auto hold](https://www.fordservicecontent.com/Ford_Content/Catalog/owner_information/CG3980en-202507-20260212125750.pdf#page=237)</span>

### The tractor's hill hold

Some tractors with a powershift have their own hill hold. The tractor holds itself whenever it
stands still in gear with the accelerator up. There is no timer: it lets go once the accelerator
is pressed and the clutch has taken up enough to carry the slope.

### Active standstill on a CVT tractor

In a [power-split CVT](gearbox-kinds.md#the-tractors-power-split-cvt), gears and a hydraulic
motor can turn at just the right speeds to cancel each other at the output. The engine runs
and the transmission holds the tractor still. This is
[active standstill](glossary.md#active-standstill). To pull away, the gearbox changes the
motor speed so the output starts to turn.

**Does it burn fuel?** Yes, even at idle. A steeper hill takes more torque to hold, but the
[power](mechanical-basics.md#work-energy-and-power) delivered at the wheels is torque times
turning speed. With the wheels still, that comes to zero on any hill.

Inside the gearbox, parts still turn against friction. A little oil also leaks past the
pump and motor parts inside the hydraulic circuit. The pump has to replace that flow under
pressure. Holding a heavier load can take more pressure and cost extra fuel. The energy lost
ends up as heat.

<span class="sources">[Where a tractor's hydrostatic drive loses power](https://www.mdpi.com/2077-0472/15/22/2325)</span>

## Parking

### The park pawl

Stop the car before [selecting P](driving-basics.md#automatic-gear-selector).
In a typical automatic, a steel catch called the [park pawl](glossary.md#park-pawl) fits
between two teeth on the gearbox output and locks it. See
[the pawl in and out of Park](gearbox-kinds.md#the-parking-pawl).

Imagine a front-wheel-drive car with an [open differential](differentials.md#the-open-differential).
The pawl holds the **average** speed of the two front wheels at zero. To roll downhill together
they would both have to turn the same way. With both tyres gripping the road, P keeps the car still.

What if just one front tyre is on ice? An ideal open differential gives both wheels the same
holding torque, so the tyre on dry ground can hold only as much as the one on ice. If the
slope pulls harder than the pair can hold, the dry wheel can roll downhill while the one on
ice spins the other way just as fast. The average is still zero.

![Two front wheels viewed from the same side. Both move downhill to the right. The tyre on dry road rolls clockwise while the tyre on ice slips and turns anticlockwise.](img/park-on-ice.svg "The pawl stays engaged even as the car moves downhill.")

There is a simpler way to slide. If both front tyres run out of grip, they can skid downhill
without turning at all. Facing uphill makes this more likely because the rear wheels carry
more of the load, and P on this car leaves them free to roll.

### The handbrake and spring brakes

The [handbrake](brakes.md#the-handbrake) usually holds the two rear wheels directly. On our
front-wheel-drive car, using it with P brings all four tyres into play. Some four-wheel drives
can do that with the handbrake alone. On the Willys MB, a single brake on the rear output of
the transfer case acts through both axles when four-wheel drive links them. Trucks often park
with [spring brakes](brakes.md#air-and-spring-brakes) and have no pawl.
<span class="sources">[Willys MB manual, sections XXIII and XXVII](https://www.govinfo.gov/content/pkg/GOVPUB-W-0a65af7e43e49e4126a777e69bc7fe4f/html/GOVPUB-W-0a65af7e43e49e4126a777e69bc7fe4f.htm)</span>

**Why use both?** It is tempting to skip the handbrake when P already holds. But if the car
settles against the pawl on a hill, the load can make it hard to shift out of P. Setting the
handbrake before releasing the foot brake helps keep that load off the pawl.
<span class="sources">[Cadillac owner's manual, torque lock](https://contentdelivery.ext.gm.com/bypass/gma-content-api/resources/sites/GMA/content/staging/MANUALS/0/MA376/en_US/2.0/2k08dts.pdf#page=106)</span>

The backup works the other way too. A handbrake can be applied too lightly or
[lose grip when hot](brakes.md#the-handbrake-on-a-hot-brake). P gives a second hold.
In a manual car left in a low gear with the clutch up, the wheels have to turn the stopped
engine to roll. That resistance helps the handbrake.
<span class="sources">[The Highway Code, rule 252](https://www.gov.uk/guidance/the-highway-code/waiting-and-parking-238-to-252)</span>

**Can a handbrake still freeze on?** Yes. Water from wet roads or melting snow can freeze
in the brake mechanism overnight, leaving it stuck when the driver releases the handbrake.
Follow the car's winter parking instructions. For example, if freezing is likely,
[Kia's 2025 manual](https://ownersmanual.kia.com/full_webhelp/SP2/2025/en_US/topics/chapter5_9_10.html)
calls for securing the car in P and blocking the rear wheels before releasing the parking brake.

## What Carlito simulates

The parameters the simulator uses for this, and where each is set, are listed in
[How the simulation works](simulation.md#holding-still):

- **Simulation-wide**:
  - [Grip at rest](simulation.md#grip-at-rest) (`STICK_DEFLECTION`, `STICK_SPEED`)
  - [Park pawl speed](simulation.md#park-pawl-speed) (`PAWL_ENGAGE_SPEED`)
- **Per vehicle**:
  - [Hill-start assist](simulation.md#hill-start-assist) (`hill_hold`, `hill_hold_s`)
  - [Park pawl](simulation.md#park-pawl) (`park_pawl_torque`)
  - [Handbrake](simulation.md#handbrake) (`handbrake_torque`)

<details><summary>Simplification list</summary>

- **A simple spring at rest.** The give of a still tyre is a spring of about 2 cm in each patch,
  which fades in below a slow walking pace.
  <!-- wheel.gd STICK_DEFLECTION 0.02 m, STICK_SPEED 0.5 m/s -->
- **Parking brakes sized to one slope.** Each vehicle's parking brake, cold, holds it fully
  loaded on a 20 % slope, or on an 18 % one if it weighs more than 3.5 tonnes.
  <!-- BrakeSizing.PARK_GRADE_LIGHT 0.20, PARK_GRADE_HEAVY 0.18, LIGHT_MASS_KG 3500 (its comments: UN R13-H and UN R13; docs/sources.md records R13-H as not opened) -->
- **No electronic parking brake button**, and no automatic handbrake when the engine stops.
- **No P from local controls.** Only sloppyCAN can select it.
- **No roll-away warning**: a vehicle left in neutral on a hill just rolls.
- **Hill-start assist's slope.** It reads the slope from the ground under the wheels, not the
  body's tilt, so a car squatting under acceleration is not taken for one on a hill. It leaves
  rolling resistance out, so it lets go slightly late, never early.
  <!-- hill_hold.gd: "The grade is the wheels' contact plane, never body pitch"; drive_holds: "Rolling resistance is left out: the hold lets go late, never early" -->
- **Powershift hill hold.** Carlito uses the tractor's brakes to stand in for a hold inside
  the gearbox.
- **CVT standstill.** Carlito holds the drive axle up to the gearbox's torque limit. It leaves
  out the extra fuel that hydraulic leakage can cost while holding a load.
  <!-- Drivetrain.standstill_hold, _process_cvt and WheelDrive.standstill_lock -->
- **No auto hold over CAN.** It is off while sloppyCAN is connected, which has to implement its
  own.
  <!-- InputRouter.auto_hold; pause_menu.gd AUTO_HOLD_HELP -->

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `gear` | in | enum | 254 is P: the park pawl, where one is fitted. A truck reads it as N. |
| `gear` | out | enum | P only while a pawl is engaged; N where a P request found none. |
| `handbrake` | in | flag | The parking brake on the rear wheels, or a truck's spring brakes. |
| `status` | out | bitfield | Bit 5 is the handbrake; bit 2 clears when the vehicle stops moving. |
<!-- contract/carlito_contract.json: gear (in, out), handbrake, status bits 2 and 5 -->

Hill-start assist and auto hold have no signal of their own.

## Scenarios

- [Parked on a hill](forces.md#example-parked-on-a-hill): the brakes hold the car.
- [Hill start with both pedals released](forces.md#example-hill-start): the car rolls back.
- [Full truck starting uphill](forces.md#example-truck-uphill): the drive needed to pull away.

## Related

- [Glossary](glossary.md): every term on this page.
- [Clutch and torque converter](coupling.md): creep, and why a clutch does not hold.
- [Brakes](brakes.md): the handbrake and the trucks' spring brakes.
- [Kinds of gearbox](gearbox-kinds.md): the CVT that holds a tractor with a ratio of zero.
