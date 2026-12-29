# Holding still

<p class="lead">This page explains how vehicles are held stationary during temporary stops
and when parked.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="Hill-start assist, auto hold, parking brake and parking pawl">Car</span>
<span class="badge yes" title="Hill-start assist and spring parking brakes">Truck</span>
<span class="badge yes" title="Active standstill on some CVTs; parking brakes">Tractor</span>
</div>

At a red light, the driver can hold the car still by pressing the brake pedal.
Some cars can do this automatically. When parking, the vehicle must remain
stationary even after the engine has been switched off.

<span id="how-hard-the-slope-pulls"></span><span id="the-tyre-holds-first"></span>

## Holding a vehicle on a slope

A car parked on an icy hill can slide downhill even with all four wheels locked.
As with [braking](brakes.md#the-tyre-grip-limit), the tyres must have enough grip
to transmit the required force to the road.

As the slope becomes steeper, two things happen:

- Gravity pulls the vehicle downhill more strongly.
- The vehicle presses less firmly against the road, reducing the grip available to its tyres.

The vehicle therefore needs more grip to stay still, precisely when it has less grip available.

A 20% slope rises 20 metres for every 100 metres measured horizontally.
On such a slope, the force pulling the vehicle downhill is 20% of the force
pressing it against the road. To hold the vehicle with all four wheels locked,
the tyres therefore need a [coefficient of friction](tyres.md#the-coefficient-of-friction)
of at least 0.20, assuming the same coefficient at every wheel.

If the parking brake holds only the rear wheels and they carry half the load,
the required coefficient doubles to 0.40.

Interestingly, this does not depend on the mass of the vehicle. Doubling its
mass doubles the force pulling it downhill, but also doubles the force pressing
its tyres against the road. The two effects cancel each other out.
In practice, however, the coefficient of friction can decrease as the load
increases, as we saw when discussing
[tyre load sensitivity](slip.md#a-tyre-pressed-harder-grips-more-but-not-in-proportion).

The brakes must still be strong enough to hold the wheels. Doubling the vehicle's
mass doubles the braking torque needed to hold it on the same slope, assuming
the same wheel size. If the brakes cannot hold, the vehicle rolls downhill.
If the tyres cannot grip, it slides.

The widget below illustrates these effects, ignoring tyre load sensitivity for simplicity.

<div class="widget" data-widget="holding-slope"></div>

<span id="rolling-back-on-a-hill-start"></span>

## Temporary stops

The transmission does not have to be shifted to neutral at every red light. See [Waiting at a red light](fuel.md#waiting-at-a-red-light) for how fuel consumption and transmission load differ in manual and automatic cars.

### Hill-start assist

When starting uphill, a car may roll backwards as the driver moves their foot
from the brake to the accelerator. In a manual car, the handbrake can hold the
car until the [clutch](coupling.md#the-friction-clutch) begins to transmit enough
torque to move uphill.

**Hill-start assist** does this automatically by maintaining brake pressure
for a few seconds after the driver releases the pedal. It is usually another
function of the [ABS/ESC module](driver-aids.md), using the same computer,
sensors and hydraulic valves. In most passenger cars it operates automatically,
without a dedicated button.

<span class="sources">[Mazda on hill launch assist](https://owners-manual.mazda.com/gen/en/cx-5/cx-5_8hy1eo20a/contents/05050300.html) ·
[Bosch on additional ESP functions](https://www.bosch-mobility.com/en/solutions/braking-systems/esp-value-added-functions/)</span>

### Auto hold

Unlike hill-start assist, **auto hold** is designed to hold the vehicle throughout
a temporary stop, even on level ground. It also prevents an automatic car
from [creeping](coupling.md#creep) while in D.

The function is usually enabled with a button and releases the brakes when
the driver moves off. Like hill-start assist, auto hold typically uses the
ABS/ESC module to maintain brake pressure. Some systems transfer the hold to
the electric parking brake after a prolonged stop or when the engine is switched off.

![A black button labelled AUTO HOLD with a small indicator light above the lettering.](img/auto-hold.svg "Auto hold button.")

<span class="sources">[Mazda on AUTOHOLD](https://www.mazdausa.com/static/manuals/2023/cx-5/contents/05050700.html?hw=hold&kw=hold)</span>

### Active standstill on a CVT tractor

Some tractors equipped with a [power-split CVT](gearbox-kinds.md#the-tractors-power-split-cvt)
can hold themselves stationary without applying the brakes. By adjusting the speed of the
hydraulic motor, the transmission makes the two inputs to the planetary gearset rotate in
opposite directions at speeds that cancel each other out. The output shaft remains
stationary while the engine continues to run.

This is called **active standstill**. Since the transmission can continuously adjust the
tractor's speed down to zero, the operator can stop, remain stationary and move away
without having to coordinate the brakes with the transmission.

This is particularly useful in agriculture, where tractors frequently work on slopes,
pull heavy trailers or implements, and perform tasks such as front-loader work that
require repeated stops and changes of direction. Active standstill allows the operator
to concentrate on manoeuvring and operating the implement while the transmission
prevents unwanted rollback.

<span class="sources">[Fendt on active stop control](https://www.fendt.com/uk/agricultural-machinery/tractors/fendt-200-vario)</span>

<details><summary>Where does the engine's power go during active standstill?</summary>

In the planetary gearset arrangement described in the gearbox chapter, the mechanical
branch drives the gearset while the hydraulic branch resists its rotation. This is somewhat
similar to driving through one gearbox while applying [engine braking](engine.md#engine-braking) through another.

However, rather than dissipating the absorbed energy as heat, the hydraulic motor acts
as a pump and returns energy to the input shaft through the hydraulic circuit.
This is called **power recirculation**.

As the tractor moves faster within this gear range, less power circulates internally.
Eventually, the hydraulic shaft can reverse its direction, allowing both branches to
deliver power to the wheels.

This recirculation is not perfectly efficient: friction and hydraulic losses generate
heat and increase fuel consumption. For longer stops, applying the parking brake
avoids these transmission losses.

<span class="sources">[Power flow and recirculation in a hydromechanical tractor transmission](https://www.mdpi.com/2071-1050/15/14/10809) ·
[Power losses in a tractor's hydrostatic transmission](https://www.mdpi.com/2077-0472/15/22/2325)</span>

</details>

## Parking

<span id="the-handbrake-and-spring-brakes"></span>

Unlike the systems used during temporary stops, the [parking brake](brakes.md#the-handbrake)
is designed to hold the vehicle even when the engine is switched off. Heavy trucks
generally use [spring brakes](brakes.md#air-and-spring-brakes), which remain applied
even without compressed air.

In a manual car, leaving the transmission in gear provides additional resistance to
rolling because the wheels must overcome the stopped engine's compression. First
and reverse gears are particularly effective because of their high reduction ratios.

<span id="the-park-pawl"></span>

In most automatic cars, selecting P engages a [parking pawl](gearbox-kinds.md#the-parking-pawl),
which locks the transmission's output shaft. On a front-wheel-drive car, combining
Park with the rear parking brake allows all four tyres to contribute to holding
the vehicle. Applying the parking brake before releasing the brake pedal also
prevents the vehicle's weight from loading the parking pawl unnecessarily.

<details><summary>First or reverse when parking on a slope?</summary>

Both first and reverse gears resist movement in either direction. Many manufacturers
recommend selecting first gear when facing uphill and reverse when facing downhill.
However, in both cases, if the vehicle rolls downhill, the wheels will force the
engine to rotate backwards.

This can be a problem in certain engines, where the timing belt or chain tensioning
mechanism is designed for normal engine rotation. Rotating the engine backwards
can cause the belt or chain to jump a tooth and potentially damage the engine.

Manufacturers' recommendations differ, so the appropriate gear depends on the vehicle.
Regardless of the gear selected, the parking brake remains the primary means of
holding the vehicle.

<span class="sources">[The Highway Code on parking on hills](https://www.gov.uk/guidance/the-highway-code/waiting-and-parking-238-to-252) ·
[Ford's parking instructions](https://www.fordservicecontent.com/Ford_Content/vdirsnet/OwnerManual/Home/Content?ProcUid=G1521671&Uid=G1601061&buildtype=web&countryCode=USA&div=f&languageCode=en&userMarket=GBR&vFilteringEnabled=False&variantid=2933) ·
[Mazda's manual transmission instructions](https://www.mazdausa.com/static/manuals/2025/mazda3/contents/65740200.html) ·
[Porsche service manual on reverse engine rotation](https://charm.li/Porsche/2005/Cayenne%20%289PA%29%20V6-3.2L/Repair%20and%20Diagnosis/Engine%2C%20Cooling%20and%20Exhaust/Engine/Service%20and%20Repair/Overhaul/Timing%20Chains/Removing%20Timing%20Chains/)</span>

</details>

<details><summary>Why Park alone may not be enough</summary>

Imagine a front-wheel-drive car parked on a slope in P, without the parking
brake applied.

As explained in the [open differential](differentials.md#the-open-differential)
section, the differential transmits approximately equal torque to both wheels.
If one front tyre is on ice, the holding torque at both wheels is limited by
the grip of that tyre, even if the other is on dry asphalt.

If the slope is steep enough, the wheel on asphalt can roll downhill while
the wheel on ice slides and rotates in the opposite direction. The two wheels
rotate at equal speeds in opposite directions, so the transmission's output
shaft remains stationary and the parking pawl remains engaged.

This is the same [limitation of the open differential](differentials.md#torque-at-the-wheels)
that can prevent a vehicle from accelerating when one driven wheel is on ice.
In one case, the lack of grip prevents the vehicle from moving; in the other,
it prevents the vehicle from staying still.

![Top view of a car moving downhill with one front tyre on ice, followed by side views showing the two front wheels rotating in opposite directions.](img/park-on-ice.svg "The pawl stays engaged even as the car moves downhill.")

</details>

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
