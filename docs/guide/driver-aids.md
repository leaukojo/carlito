[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# ABS, traction and stability control

<p class="lead">This page explains how ABS, traction control and stability control work.</p>

<div class="badges" role="group" aria-label="Vehicle families in Carlito">
<span class="badge yes" title="In Carlito: ABS, traction and stability control on road cars and vans; one racing car has only traction control, the other none">Car</span>
<span class="badge yes" title="In Carlito: ABS, traction and stability control on trucks, with roll stability; ABS and roll control on semi-trailers">Truck</span>
<span class="badge no" title="In Carlito: the farm tractors have no electronic aids; the driver operates the differential lock and front drive">Tractor</span>
</div>

A driver can press the brake or accelerator pedal and turn the steering wheel, but cannot
adjust each wheel brake independently. Electronic control systems can do this, or adjust
the engine or motor torque, much faster than a driver could.

| System | What it detects | How it intervenes |
| --- | --- | --- |
| Anti-lock braking (ABS) | A wheel approaching lock-up during braking | Regulates brake pressure |
| Traction control (TC) | Excessive wheelspin under power | Reduces drive torque, brakes a spinning wheel, or both |
| Electronic stability control (ESC) | Unwanted vehicle rotation | Applies individual brakes and, when necessary, reduces drive torque |

Although they have different purposes, these three functions are usually implemented in a
single electronic control unit, commonly called the ABS/ESC module. They share wheel-speed
sensors and brake-pressure control hardware, and communicate with other vehicle computers
when necessary.

All three systems rely on the same physical principle: a tyre can only transmit a limited
force to the road. Beyond a certain amount of [slip](slip.md#the-grip-curve), increasing
brake or drive torque can actually reduce the force transmitted by the tyre.

These systems cannot increase the grip available between the tyres and the road. Instead,
they regulate braking and driving forces to make better use of it.

- **ABS** prevents the driver from braking harder than the available tyre grip allows.
- **TC** prevents the driver from accelerating harder than the available tyre grip allows.
- **ESC** helps prevent the vehicle from rotating more or less than intended by the driver, for example when the front or rear tyres lose sideways grip during a turn.

## ABS

In most passenger cars, the brakes are powerful enough to lock the wheels even on
dry asphalt with good tyres. On a wet road, less brake pressure may be needed to lock
a wheel, and on ice, even gentle braking can be enough.

A locked wheel stops rotating while the vehicle is still moving. Its tyre slides along
the road instead of rolling. Anti-lock braking (ABS) prevents sustained wheel lock-up
by regulating brake pressure at individual wheels, helping the driver brake effectively
while retaining steering control and vehicle stability.

ABS does not intervene during ordinary braking when none of the wheels is approaching
lock-up. It may intervene, however, even under steady pedal pressure if a wheel crosses
a slippery patch of road.

### Braking distance

A tyre usually produces its greatest braking force when the wheel is still rotating,
but slightly more slowly than it would if rolling freely. On most paved surfaces,
keeping the tyres near their peak grip can therefore shorten the braking distance
compared with sliding on locked wheels.

During normal braking, most of the vehicle's kinetic energy is converted into heat
by the brakes. When the wheels lock, the brake discs stop rotating, and the remaining
energy is instead dissipated through friction between the tyres and the road.
According to our example [grip curve](slip.md#the-grip-curve), a fully locked wheel
produces only 80% of the maximum braking force.

![Two identical cars brake in a straight line from 90 km/h on dry asphalt. The car with ideal ABS travels approximately 30 metres before stopping; the car sliding on four locked wheels travels approximately 38 metres. Both distances are measured from the same starting point.](img/abs-braking-distance.svg "Illustrative calculation with a peak friction coefficient of 1.05. Reaction distance is not included.")

A car without ABS can also brake effectively if the driver controls pedal pressure
well enough to avoid locking the wheels. ABS does this automatically at individual
wheels. The actual difference in braking distance depends on the tyres, the road
surface and how well the wheels' slip is controlled.

<details><summary>Braking on gravel and deep snow</summary>

On loose gravel or deep snow, a locked wheel can push a wedge of material ahead of itself.
This can produce more resistance than a rolling tyre and sometimes shorten stopping distance
compared with ABS. However, locked front wheels are difficult to steer. Maintaining
directional control is a primary purpose of ABS; it does not guarantee a shorter stop on
every surface.

</details>

### Steering and stability

A tyre that is sliding because its wheel is locked has little ability to generate
a sideways force in response to steering. If the front wheels lock, turning the
steering wheel has little effect on the direction in which the car slides. If the rear
wheels lock, the rear of the car can swing sideways and the car may begin to spin.

By preventing sustained lock-up, ABS allows the driver to steer while braking hard,
although braking and turning still share the same limited tyre grip.

![Both drivers steer left while braking hard. With locked front wheels, the car continues largely straight towards an obstacle. With ABS, the wheels continue rolling and the car can steer around it in this example.](img/abs-steering.svg "When the front wheels lock, the car continues sliding largely in its original direction, even if the driver turns the steering wheel. ABS prevents sustained wheel lock, allowing the tyres to continue producing the sideways forces needed to steer.")

<span class="sources">[NHTSA evaluation of ABS on different surfaces](https://crashstats.nhtsa.dot.gov/Api/Public/ViewPublication/808206)</span>

### How ABS works

A [wheel-speed sensor](electronics-basics.md#speed-and-position-measurement) mounted near each
wheel hub measures how quickly the wheel is rotating and sends this information to the ABS
computer. The computer compares wheel speeds and how quickly they change to estimate the
vehicle's speed and detect when a wheel is approaching lock-up.

Pressing the brake pedal operates the **[master cylinder](brakes.md#the-pedal)**, which
pressurises the brake fluid. In older cars without ABS, this pressure was transmitted to
the wheel brakes without electronic regulation. In most modern cars, an ABS hydraulic
modulator sits between the master cylinder and the wheel brakes.

![Two hydraulic braking systems compared. In the older design, the master cylinder supplies the wheel brakes directly. In the modern design, the ABS computer receives wheel-speed signals and operates the hydraulic modulator to regulate the pressure at each wheel brake.](img/abs-hydraulic-layout.svg "ABS adds individual brake-pressure control to the hydraulic braking system. The two independent hydraulic safety circuits and brake booster are omitted for clarity.")

When a wheel approaches lock-up, the computer uses electrically operated valves in the
modulator to reduce or hold the pressure at that brake, even if the driver continues
pressing the pedal. As the wheel recovers, the computer allows pressure to build again.
This cycle can repeat many times per second, independently at each wheel.

Heavy trucks use the same principle, but regulate compressed air instead of hydraulic
fluid (see [Brakes](brakes.md)).

<span class="sources">[Bosch on ABS](https://www.bosch-mobility.com/en/solutions/braking-systems/antilock-braking-system/)</span>

<details><summary>Inside the ABS hydraulic modulator</summary>

The ABS computer controls two electrically operated valves for each independently
controlled wheel brake. An **inlet valve** allows pressurised brake fluid from the master
cylinder to reach the brake. An **outlet valve** allows fluid to leave the brake circuit
and enter a small temporary storage chamber called an accumulator.

By opening and closing these valves, the computer can increase, hold or reduce the
pressure at the wheel brake even while the driver keeps the pedal pressed. Select
each of the three states to see what happens to the fluid.

<div class="widget" data-widget="abs-modulator"></div>

The accumulator temporarily stores the released brake fluid. An electric **return pump**
moves this fluid back to the line between the master cylinder and the inlet valve,
freeing space in the accumulator so that pressure can be reduced again during subsequent
ABS cycles. The rapid operation of the valves and pump can cause the brake pedal to
vibrate during ABS operation.

<span class="sources">[Honda Fit service manual: ABS modulator operation](https://www.jdmfsm.info/Auto/Japan/Honda/Fit/GD%20Fit%20Jazz%20%282002-2005%29/2002%20Jazz%20Fit%20GD%20Service%20Manual/site/d/saa2e06d10600000000caat10.html)</span>

</details>

<details><summary>Braking on surfaces with different grip</summary>

A car may have its left wheels on ice and its right wheels on dry asphalt. The wheels on
the slippery side can lock while those on the other side still have grip.

![A car braking with its left wheels on ice and right wheels on asphalt. Longer backwards force arrows on the asphalt show the greater available braking force.](img/abs-split-grip.svg "Braking on a split-grip surface.")

ABS can reduce pressure at the wheels on ice while retaining more braking force at the
wheels on asphalt. Unequal braking forces also tend to rotate the vehicle towards the
side with better grip. A real ABS may build pressure more gradually on that side to
balance stopping distance against directional stability.

</details>

<details><summary>Before ABS: pumping the brakes</summary>

Before ABS, drivers were taught a technique called cadence braking: repeatedly pressing
and releasing the brake pedal to prevent sustained wheel lock-up and regain steering control.

This can be considered the manual predecessor to ABS. However, releasing the pedal reduces
braking pressure at all four wheels, including those that still have grip. ABS can regulate
each wheel independently and much faster than a human driver.

With modern four-wheel ABS, the driver should instead press the brake pedal firmly and
keep it pressed during an emergency stop.

<span class="sources">[Pennsylvania driver's manual: emergencies](https://www.pa.gov/agencies/dmv/driver-services/pennsylvania-drivers-manual/online-drivers-manual/special-circumstances-and-emergencies)</span>

</details>


## Traction control

Traction control limits excessive slip during acceleration. The same wheel-speed sensors
used for ABS can detect a driven wheel turning much faster than expected for the vehicle's
speed. On a patch of ice, a driven wheel may spin even with the accelerator held steady.

If the driver requests more torque than the tyres can transmit, the system can ask the
engine or electric motor to reduce its torque. This brings the tyres back towards a more
useful amount of slip. If just one driven wheel is spinning, applying its brake can also
help the other wheel transmit more driving force through an open differential.

Traction control may also be called **ASR** (*anti-slip regulation*).

<details><summary>How braking one wheel helps the other</summary>

An ordinary [open differential](differentials.md) delivers approximately equal torque to
both wheels on an axle. If one tyre is on ice, the torque it can transmit to the road may
be very small. The wheel on dry asphalt consequently receives very little torque too,
even though it could transmit much more.

Suppose the tyre on ice can transmit only 100 N·m before spinning excessively, while the
other could transmit 1,000 N·m. With no intervention, each wheel receives approximately
100 N·m. If traction control applies 400 N·m of braking torque to the spinning wheel, the
differential can deliver 500 N·m to each wheel, provided the engine supplies enough torque.
At the spinning wheel, 400 N·m is opposed by the brake and 100 N·m is transmitted to the
road. The other wheel can use the full 500 N·m.

The effect resembles a limited-slip differential: more driving torque reaches the wheel
with grip. A brake-based system, however, dissipates energy as heat in the slipping
wheel's brake.

</details>

<details><summary>Preventing wheel slip during engine braking</summary>

When a driver abruptly releases the accelerator or selects a lower gear on a slippery
surface, engine braking can slow the driven wheels so much that they begin to slide.
Some vehicles have engine drag torque control, which can briefly increase engine torque
to reduce the braking effect at the driven wheels (see [the engine](engine.md#friction-and-engine-braking)).

</details>

<span class="sources">[Volkswagen on ASR and electronic differential locking](https://www.volkswagen-newsroom.com/en/the-new-polo-international-driving-presentation-3102/download#page=44)</span>

## Stability control

ABS and traction control monitor the slip of individual wheels. Electronic stability
control (ESC) also monitors the movement of the vehicle as a whole.

While cornering, a car's rear tyres may cross a patch of ice while its front tyres remain
on dry asphalt. The sudden loss of rear grip can cause the tail to slide outwards, even
when the driver is neither braking nor accelerating.

The computer uses the steering angle and estimated road speed to predict how quickly the
vehicle should rotate in a bend. A yaw-rate sensor measures its actual rotation, while a
lateral acceleration sensor measures how strongly it accelerates sideways. Together, these
measurements help the controller detect whether the vehicle is responding as intended.

<details><summary>How the vehicle measures its own rotation</summary>

| Sensor | Measurement |
| --- | --- |
| Steering-angle sensor | How far and in which direction the driver has turned the steering wheel |
| Wheel-speed sensors | How fast the individual wheels are rotating |
| Yaw-rate sensor | How quickly the vehicle rotates about its vertical axis |
| Lateral acceleration sensor | How strongly the vehicle accelerates sideways |

Yaw is the rotation you would see when looking down on the roof of a car as it turns.
A modern yaw-rate sensor typically contains a tiny vibrating structure whose motion
changes when it rotates. An accelerometer measures the effect of acceleration on a
small internal mass.

</details>

### Corrective braking

Braking a wheel on one side of a vehicle creates a force that acts away from its centre.
Like a rower who drags one oar in the water, the vehicle tends to rotate towards the
braked side. ESC uses this effect to create a corrective turning moment.

![Two cars in a left bend. The outer front brake creates a clockwise corrective moment against oversteer; the inner rear brake creates an anticlockwise corrective moment against understeer.](img/esc.svg "Typical corrective braking during oversteer and understeer.")

- During [oversteer](understeer.md), the tail swings out and the vehicle rotates too much.
  ESC may brake the outer front wheel to oppose that rotation.
- During understeer, the vehicle runs wide and rotates too little. ESC may brake the inner
  rear wheel to help rotate it into the bend.

These are typical strategies, not fixed rules: the controller chooses the wheels and
brake pressures according to the situation and available grip. It can also reduce drive
torque to leave more of the tyres' available grip for cornering.

Unlike basic ABS, ESC can build brake pressure even when the driver is not pressing the
brake pedal. In a hydraulic system, a pump or other pressure source supplies the pressure
needed for the intervention.

Select a wheel in the following diagram to see how an individual braking force creates
a turning moment.

<div class="widget" data-widget="esc-moment"></div>

<div class="widget-limits" hidden>

This is a top-view force diagram, not a simulation of a moving vehicle. It assumes straight
wheels and a backwards braking force. Real wheel angles, sideways tyre forces, available
grip and weight transfer also influence the turning moment.

</div>

<span class="sources">[Bosch on electronic stability control](https://www.bosch-mobility.com/en/solutions/braking-systems/electronic-stability-program/)</span>

### How do the three work together?

Suppose a driver brakes in a left bend and the tail swings out. ESC requests additional
braking on the right front wheel to oppose the rotation. If that wheel approaches lock-up,
ABS limits its pressure. When the driver accelerates out of the bend, traction control
can limit wheelspin while ESC continues monitoring the vehicle's direction.

<!-- docs/sources.md § Stability control, R140 6.3 [178] -->

## Roll stability on trucks

A high load raises a truck's centre of gravity. A truck with a high centre of gravity may
begin to roll over before its tyres slide (see [Weight transfer and rollover](weight-transfer.md#wheel-lift-and-rollover)).

Directional stability control helps a truck follow the driver's intended path. Roll
stability control has a different objective: reducing the risk of rollover. A truck can
follow the intended path and still be travelling too fast for the bend.

The controller monitors sideways acceleration and other measurements to estimate rollover
risk. It can reduce drive torque and apply the truck's brakes, and where appropriate the
trailer brakes. Reducing speed is particularly effective because sideways acceleration
in a bend is proportional to the square of speed: at half the speed, the same bend
requires only a quarter of the sideways acceleration.

The system aims to intervene before significant wheel lift develops. It cannot guarantee
that a heavily loaded or abruptly steered vehicle will remain upright.

<details><summary>Independent trailer stability control</summary>

A semi-trailer may have its own roll stability controller integrated into its electronic
brake system. This is particularly useful because the trailer's load and centre of gravity
can be very different from those of the towing vehicle.

The trailer's own wheel-speed and lateral acceleration sensors, and in some systems load
information, help it assess its rollover risk more directly. It can apply its own brakes
to slow the combination even without a braking request from the driver.

European braking regulations require rollover control on many large air-suspended trailers.

<!-- docs/sources.md § Stability control, R13 5.2.2.23 [179]; R13 Annex 21 2.2.2(a) [179] -->

</details>

## The dashboard lamps

![A button showing a car with two wavy skid marks and OFF below it, beside an amber ABS warning lamp in a circle.](img/esc-off.svg "The stability-control OFF button and ABS warning lamp.")

Most road cars have no ABS switch. The skidding-car **OFF** button usually changes the
traction or stability control settings, not ABS. The functions vary by vehicle: on some
Hyundais, a brief press limits traction control and a longer press disables both traction
and stability control. ABS remains active.

<details><summary>Why traction control can be temporarily disabled</summary>

On normal roads, including icy roads, these systems should remain enabled. When a vehicle
is stuck in deep snow or mud, however, some wheelspin may help it move through loose
material. Traction control may reduce torque just when the driver needs it.

If the owner's manual permits it, temporarily reducing traction control may help free
the vehicle. Restore the normal setting once the vehicle is free. Some off-road vehicles
offer dedicated modes that allow more wheelspin without disabling all the aids.

<span class="sources">[Hyundai owner's manual: ESC settings](https://ownersmanual.hyundai.com/full_webhelp/MEa/2026/en_US/idde8129c14df.html)</span>

</details>

### What lights up?

On real dashboards, several lamps light briefly at start-up as a system check. After that,
these are common meanings. The same skidding-car symbol may be used for both traction and
stability control.

| Real vehicle | Meaning |
| --- | --- |
| Skidding car, flashing | Traction or stability control is intervening. |
| Skidding car, steady | May indicate a fault or disabled function; consult the owner's manual. |
| Skidding car with OFF | Traction or stability control has been limited or switched off. |
| ABS, steady | Possible ABS fault; have the system checked. |
| Trailer ABS, steady | Possible trailer ABS fault. |

<span class="sources">[Hyundai owner's manual: dashboard indicators](https://ownersmanual.hyundai.com/full_pdf/NX4OB/2026/en_US#page=88)</span>

**Carlito's dashboard** uses letters. ESC flashes during an intervention and stays lit when
switched off. TC lights for the traction-control off switch. Neither switch disables ABS.
On the cab-over semi, **ABS** lights while the trailer's ABS is working. On the conventional
semi, **TRLR ABS** repeats the lamp signal sent by sloppyCAN.

<!-- src/ui/dashboard.gd LAMP_COMPUTED, LAMP_INPUT_FIELDS and contract/carlito_contract.json trailer_abs, trailer_abs_lamp -->

## What Carlito simulates

The parameters the simulator uses for this, and where each is set, are listed in
[How the simulation works](simulation.md#abs-traction-and-stability-control):

- **Simulation-wide**:
  - [Target slip](simulation.md#target-slip) (`ABS_SLIP`, `TCS_SLIP`)
  - [Stability control's limits](simulation.md#stability-controls-limits) (`MIN_SPEED`,
    `ROLL_SHARE`)
- **Per vehicle**:
  - [Which aids are fitted](simulation.md#which-aids-are-fitted) (`abs_equipped`, `tcs_equipped`,
    `esc_equipped`)
  - [Stability control's reference](simulation.md#stability-controls-reference)
    (`esc_reference_k`, `esc_laden_kg`, `esc_laden_k`)
  - [Roll stability](simulation.md#roll-stability) (`esc_roll_lift_g`, `trailer_roll_equipped`,
    `trailer_roll_lift_g`)

<details><summary>Simplification list</summary>

- **Ideal aids, no pulsing.** The simulated ABS knows the true road speed and holds each wheel
  smoothly at the peak (a slip of 0.12), so it does a little better than a real one. Traction
  control does the same.
  <!-- wheel.gd ABS_SLIP, TCS_SLIP 0.12: "An honest model of an ideal ABS: it knows the true road speed and holds the slip without cycling" -->
- **Traction control only takes drive away.** It never brakes a wheel.
  <!-- RayWheel.tcs_take: "TC removes drive, never brakes" -->
- **Calibrated in advance.** Like a real unit, ESC works from what sensors would see rather than
  from the true slide. How the car should turn comes from that car's own steady handling, worked
  out in advance. It does nothing below 20 km/h or in reverse, and roll stability steps in at 70 %
  of the lift point measured for each truck and load.
  <!-- StabilityControl header, MIN_SPEED, ROLL_SHARE 0.7; GroundDriveSpec.esc_reference_k, esc_roll_lift_g -->
- **No simulated failures.** See [the dashboard lamps](#the-dashboard-lamps) for what the lights show.
- **No brake assist** that adds pedal for a panicking driver.
- **No aid follows a fitted tyre's own peak**: all tyres share one curve, so the aids always aim
  at the same slip.

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `tcs_off` | in | flag | Switches traction control off (Car). |
| `esc_off` | in | flag | Switches stability control off, and traction control with it (Car and truck). |
| `status` | out | bitfield | Bit 7: stability control acting. Bit 8: its brake-lamp request. Bit 9: a fitted ESC switched off. Bit 10: yaw braking. Bit 11: roll stability braking. |
| `trailer_abs` | out | flag | The trailer's ABS is holding a wheel back, reported by the trailer (Truck). |
| `trailer_vdc` | out | flag | The trailer's roll control is braking it (Truck). |
| `slip` | out | ratio, two values | Each axle's mean slip, along the wheels and sideways together. Under ABS or traction control in a straight line it sits near 0.12 (Car, truck, tractor). |
<!-- contract/carlito_contract.json: tcs_off, esc_off, status bits 7-11, trailer_abs, trailer_vdc, slip -->

## Scenarios

- [Emergency stop](forces.md#example-emergency-stop) and [without ABS](forces.md#example-stop-without-abs): what ABS adds.
- [Pulling away](forces.md#example-pulling-away) and [on snow without traction control](forces.md#example-wheelspin): what traction control prevents.
- [Full truck turning too fast](forces.md#example-truck-lifts-wheel): what roll stability prevents.

## Related

- [Slip and the grip curve](slip.md): how grip changes as a tyre slides.
- [Brakes](brakes.md): the hardware they work through.
- [Understeer and oversteer](understeer.md): the slides stability control catches.
- [Glossary](glossary.md): every term on this page.
