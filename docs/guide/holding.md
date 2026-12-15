[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Holding still

<p class="lead">This page explains why a stationary vehicle can slide on a slope, how hill-start
assist and auto hold work, and the limits of a transmission's parking lock.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="Hill-start assist, auto hold, parking brake and parking pawl">Car</span>
<span class="badge yes" title="Hill-start assist and spring parking brakes">Truck</span>
<span class="badge yes" title="Hill hold on some powershifts; active standstill on some CVTs">Tractor</span>
</div>

## How hard the slope pulls

A 20% slope rises 20 metres for every 100 metres measured horizontally. This is an angle
of about 11°. A 100% slope is 45°, not vertical.

On a slope, part of the vehicle's weight pulls it downhill and the rest presses it
against the road. On a 20% slope, the downhill force is one fifth of the force pressing
the vehicle against the road.

### The tyre holds first

Locking the wheels does not necessarily stop the vehicle from moving. The tyres must
also have enough grip to resist the downhill force. If all the wheels are held, a 20%
slope requires a [coefficient of friction](tyres.md#the-coefficient-of-friction) of at
least 0.20, assuming the tyres all have the same coefficient.

A parking brake that holds only the rear wheels cannot make use of the front tyres'
grip. If the rear wheels carry half the load, they need a coefficient of at least 0.40
to hold the same slope.

<div class="widget" data-widget="holding-slope"></div>

<div class="widget-limits" hidden>

The car is already stationary, the brakes are strong enough to hold all four wheels, and
each tyre carries one quarter of the load. The widget uses Carlito's
[tyre and ground values](surfaces.md#how-the-class-changes-grip-and-drag). Real ice varies.
Weight distribution, tipping and stopping distance are not modelled.

</div>

<details><summary>Does a heavier vehicle slide sooner?</summary>

Doubling the mass doubles both the downhill force and the available grip if the
coefficient of friction remains constant. The steepest slope the tyres can hold
therefore remains the same, although the brakes must resist twice the torque.

In reality, [tyre load sensitivity](slip.md#a-tyre-pressed-harder-grips-more-but-not-in-proportion)
can reduce the coefficient as the load increases. Compare the two ends of the mass slider
on ice at a 12% grade, with and without load sensitivity enabled.

</details>

## Rolling back on a hill start

When starting uphill, there may be a moment between releasing the brake and developing
enough driving torque to move forward. Even an automatic's
[creep](coupling.md#creep) may not be enough on a steep slope.

In a manual car, the driver can use the handbrake to hold the vehicle while gradually
engaging the [clutch](coupling.md#the-friction-clutch), then release the handbrake as
the engine begins to pull the car uphill.

### Hill-start assist

Hill-start assist keeps the service brakes applied briefly after the driver releases
the brake pedal. The brakes are released as the vehicle pulls away or after a short
timeout, usually a few seconds. In many cars, the function uses the same hydraulic
valves introduced in [How ABS works](driver-aids.md#how-abs-works).

<span class="sources">[Mazda on hill launch assist](https://owners-manual.mazda.com/gen/en/mazda6/mazda6_8eb2eo14k/contents/05050300.html) ·
[Mitsubishi's electronic brake control system](https://www.jdmfsm.info/Auto/Japan/Mitsubishi/Eclipse%20Cross/GK%20Eclipse%20Cross%20%282018%29/2018%20Eclipse%20Cross%20GK%20Service%20Manual/tablet/M2/html/M235500010083200ENG.html)</span>

### Auto hold

Auto hold also keeps the brakes applied after the driver releases the pedal, but is
designed for longer stops, including on level roads. At a red light, for example,
the driver can leave an automatic car in D without keeping a foot on the brake.

The function is usually enabled with a button. The brakes release when the driver
accelerates, and some systems automatically transfer the hold to the electric parking
brake after a prolonged stop or when the ignition is switched off.

<span class="sources">[Mazda on AUTOHOLD](https://owners-manual.mazda.com/gen/en/cx-5/cx-5_8hd5ee18k/contents/05050700.html)</span>

### The tractor's hill hold

Some [powershift](gearbox-kinds.md#the-powershift) tractors, such as the Valtra N and T
Series, can remain stationary on a hill in a driving mode without the operator
keeping a foot on the brake or clutch pedal. This is useful when repeatedly stopping
and starting during field or loader work.

<span class="sources">[Valtra on its powershift HillHold function](https://www.valtra.com/blog/technology/what-exactly-is-the-powershift-revolution.html)</span>

### Active standstill on a CVT tractor

A [power-split CVT](gearbox-kinds.md#the-tractors-power-split-cvt) can do something
quite different. Its mechanical and hydraulic paths can turn at speeds that cancel
each other at the output. The engine keeps running while the transmission holds the
tractor stationary. Changing the transmission ratio lets it move away smoothly.

<span class="sources">[Fendt on active stop control](https://www.fendt.com/uk/agricultural-machinery/tractors/fendt-200-vario)</span>

<details><summary>Does active standstill consume fuel?</summary>

A stationary wheel delivers no mechanical [power](mechanical-basics.md#power-from-a-turning-shaft),
even when it exerts considerable torque. Its rotational speed is zero.

Inside the CVT, however, components may still be turning, and the hydraulic pump
must compensate for internal leakage. Holding a heavy load can require higher
hydraulic pressure, increasing these losses. The engine supplies the energy, which
is dissipated as heat.

<span class="sources">[Power losses in a tractor's hydrostatic transmission](https://www.mdpi.com/2077-0472/15/22/2325)</span>

</details>

## Parking

Hill-start assist, auto hold and active standstill are intended for temporary stops.
For parking, vehicles use mechanisms designed to hold them without a running engine.

### The park pawl

The [parking pawl](gearbox-kinds.md#the-parking-pawl) in an automatic transmission
locks its output shaft, rather than the individual wheels.

As explained in the [open differential](differentials.md#the-open-differential)
section, locking the differential's carrier does not prevent its two wheels from
turning in opposite directions. On a front-wheel-drive car parked on a slope, if one
front tyre is on ice, it can slide and turn backwards while the other rolls downhill.
The parking pawl remains engaged throughout.

![Two driven wheels viewed from the same side. Both move downhill to the right. The tyre on dry road rolls clockwise while the tyre on ice slips and turns anticlockwise.](img/park-on-ice.svg "The pawl stays engaged even as the car moves downhill.")

Both front wheels could also slide downhill without turning at all if neither tyre
has enough grip.

### The handbrake and spring brakes

The [parking brake](brakes.md#the-handbrake) usually holds the rear wheels of a car.
On a front-wheel-drive car, using it together with Park allows all four tyres to
help hold the vehicle, and applying it before releasing the foot brake reduces the
load on the pawl.

A manual car has no parking pawl. Leaving it in a low gear with the clutch engaged
adds resistance from the stopped engine, providing a backup to the parking brake.

Most heavy trucks instead rely on [spring parking brakes](brakes.md#air-and-spring-brakes),
which remain applied without a supply of compressed air.

<span class="sources">[The Highway Code on parking on hills](https://www.gov.uk/guidance/the-highway-code/waiting-and-parking-238-to-252)</span>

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
- [Kinds of gearbox](gearbox-kinds.md): the transmissions that can hold a vehicle stationary.
