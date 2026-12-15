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

As explained in [Tyres and grip](tyres.md#the-coefficient-of-friction), the tyres limit how
hard a car can brake. Most cars have brakes powerful enough to lock the wheels even on
dry asphalt. On ice, even gentle braking can lock a wheel.

Pressing the brake pedal harder makes the brakes squeeze the discs harder, but does not
necessarily make the car slow down faster. Maximum braking performance is usually
achieved at the tyres' grip limit, not at the brakes' maximum capacity.

Look again at the [grip curve](slip.md#the-grip-curve): beyond the peak, the tyre starts
sliding and loses grip. It may seem counterintuitive, but easing off the brake allows
the wheel to turn again, bringing the tyre back towards its peak grip and restoring
its ability to steer.

![The grip curve from the slip chapter, with ABS keeping braking slip near the peak and a fully locked wheel without ABS at 80% of peak braking force.](img/abs-grip-curve.svg "Hard braking beyond the tyre's grip limit.")

ABS (anti-lock braking system) does this automatically by briefly reducing brake
pressure when a wheel is about to lock, even if the driver keeps pressing the pedal.
During normal braking, ABS does not intervene.

### Steering and stability

When the front wheels lock, they slide along the road regardless of where they point.
Turning the steering wheel has little effect. If the rear wheels lock, the rear of the
car can swing sideways and the car may spin.

ABS keeps the wheels turning so that the driver can still steer while braking hard.
The tyres must still [share their grip between braking and turning](slip.md#sharing-grip-between-braking-and-turning).

![Both drivers steer left while braking hard. With locked front wheels, the car continues largely straight towards an obstacle. With ABS, the wheels continue rolling and the car can steer around it in this example.](img/abs-steering.svg "Both drivers steer left while braking hard.")

### Braking distance

In the example above, a locked tyre produces only 80% of the maximum braking force.
From 90 km/h on dry asphalt, this means about 38 metres with all four wheels locked
instead of 30 metres with ideal ABS.

Remember that [brakes turn movement into heat](brakes.md#brakes-turn-movement-into-heat).
When a wheel locks, its brake disc stops rotating and the heat is generated instead
by the tyre sliding against the road.

Before ABS, drivers were taught **cadence braking**: repeatedly pressing and releasing
the brake pedal to regain grip and steering control. A more effective but difficult
technique is **threshold braking**: adjusting pedal pressure to brake as hard as possible
without locking the wheels. ABS can do this more effectively because it controls each
wheel independently, whereas the driver has only one brake pedal for all four wheels.

With modern four-wheel ABS, the driver should instead press the brake pedal firmly and
keep it pressed during an emergency stop.

<span class="sources">[Pennsylvania driver's manual: emergencies](https://www.pa.gov/agencies/dmv/driver-services/pennsylvania-drivers-manual/online-drivers-manual/special-circumstances-and-emergencies)</span>

<details><summary>Braking on gravel and deep snow</summary>

On loose gravel or deep snow, a locked wheel can push a wedge of material ahead of itself.
This can produce more resistance than a rolling tyre and sometimes shorten stopping distance
compared with ABS. However, locked front wheels are difficult to steer. Maintaining
directional control is a primary purpose of ABS; it does not guarantee a shorter stop on
every surface.

</details>

<span class="sources">[NHTSA evaluation of ABS on different surfaces](https://crashstats.nhtsa.dot.gov/Api/Public/ViewPublication/808206)</span>

### How ABS works

A [wheel-speed sensor](electronics-basics.md#speed-and-position-measurement) at each
wheel measures how fast it is turning. The ABS computer compares these readings
to detect wheels that are about to lock.

As explained in [Brakes](brakes.md#the-pedal), pressing the brake pedal operates the
master cylinder, which pressurises the brake fluid. In a car with ABS, the pressure
passes through a hydraulic modulator before reaching the wheel brakes.

![Two hydraulic braking systems compared. In the older design, the master cylinder supplies the wheel brakes directly. In the modern design, the ABS computer receives wheel-speed signals and operates the hydraulic modulator to regulate the pressure at each wheel brake.](img/abs-hydraulic-layout.svg "ABS adds individual brake-pressure control to the hydraulic braking system. The two independent hydraulic safety circuits and brake booster are omitted for clarity.")

When a wheel is about to lock, the computer closes or opens valves in the modulator
to hold or reduce brake pressure at that wheel. When it regains grip, pressure builds
again. This can happen many times per second, independently at each wheel.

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


## Traction control

While ABS prevents the wheels from locking during braking, traction control (TC)
prevents the driven wheels from spinning excessively during acceleration. Both systems
rely on the same principle: keeping the tyres near the peak of the grip curve.

TC uses the same wheel-speed sensors as ABS to detect excessive wheelspin. This can
happen even when the driver keeps the accelerator steady, for example when a driven
wheel crosses a patch of ice.

Unlike ABS, which acts on the brakes, TC can also ask the engine's electronic control
unit (ECU) to reduce engine torque. In an electric vehicle, TC can similarly request
a reduction in motor torque. This avoids wasting energy and wearing the brakes.

However, reducing engine torque also affects the wheels that still have grip. If only
one driven wheel is spinning, TC can instead apply its brake.

Why does braking a wheel help the car accelerate? Remember that an
[open differential](differentials.md#torque-at-the-wheels) delivers approximately equal
torque to both wheels. Braking the spinning wheel provides extra resistance, allowing
the differential to deliver more torque to both wheels. As counterintuitive as it may
seem, braking one wheel can therefore improve the vehicle's overall acceleration.

Traction control may also be called **ASR** (*anti-slip regulation*).

<details><summary>When increasing engine torque improves braking</summary>

Another counterintuitive effect is that increasing engine torque can sometimes improve
braking. When a driver abruptly releases the accelerator or selects a lower gear on a
slippery surface, [engine braking](engine.md#friction-and-engine-braking) can cause the
driven wheels to slide.

Some vehicles have **engine drag torque control**, which briefly increases engine torque
to reduce engine braking. This allows the tyres to recover grip, improving vehicle
stability and potentially increasing deceleration.

</details>

<span class="sources">[Volkswagen on ASR and electronic differential locking](https://www.volkswagen-newsroom.com/en/the-new-polo-international-driving-presentation-3102/download#page=44)</span>

## Stability control

ABS and TC work by keeping tyre slip under control during braking and acceleration.
However, this is not enough to prevent understeer or oversteer.

<details><summary>Why ABS and TC are not enough</summary>

Differences in weight distribution, tyre stiffness and suspension design can cause the
front and rear tyres to develop different slip angles, even within their grip limits
(see [Understeer and oversteer](understeer.md)).

Furthermore, ABS and TC primarily control longitudinal slip. Even when both systems
are working correctly, the tyres can still lose sideways grip because neither system
directly controls lateral slip.

Imagine a car coasting through a bend when its rear tyres encounter a patch of ice:

- ABS does not intervene because there is no excessive braking slip.
- TC does not intervene because there is no excessive acceleration slip.
- ESC intervenes because the rear tyres have lost sideways grip and the vehicle is
  rotating more than expected.

</details>

Electronic stability control (ESC) monitors the movement of the vehicle as a whole
and intervenes when its actual behaviour deviates significantly from its expected
response to the driver's steering inputs.

The computer uses the steering angle and estimated road speed to predict how quickly the
vehicle should rotate in a bend. A yaw-rate sensor measures its actual rotation, while a
lateral acceleration sensor measures how strongly it accelerates sideways. Together, these
measurements help the controller detect whether the vehicle is responding as intended.

<details><summary>How the vehicle measures its own rotation</summary>

ESC combines measurements from several sensors to compare the driver's intentions with
the vehicle's actual movement.

| Sensor | Measurement |
| --- | --- |
| [Steering-angle sensor](electronics-basics.md#steering-angle-sensors) | How far and in which direction the driver has turned the steering wheel |
| [Wheel-speed sensors](electronics-basics.md#speed-and-position-measurement) | How fast the individual wheels are rotating |
| [Yaw-rate sensor](electronics-basics.md#yaw-rate-sensors) | How quickly the vehicle rotates about its vertical axis |
| [Lateral acceleration sensor](electronics-basics.md#accelerometers) | How strongly the vehicle accelerates sideways |

</details>

### Corrective braking

ESC can help the vehicle turn more or less by creating a **corrective turning moment**
(also called a yaw moment). Braking a wheel on one side creates a force away from the
vehicle's centre. Like a rower who drags one oar in the water, the vehicle tends to
rotate towards the braked side.

![Two cars in a left bend. The outer front brake creates a clockwise corrective moment against oversteer; the inner rear brake creates an anticlockwise corrective moment against understeer.](img/esc.svg "Typical corrective braking during oversteer and understeer.")

- During [oversteer](understeer.md), the vehicle rotates too much. In a left bend,
  ESC may brake the right front wheel to oppose that rotation.
- During understeer, the vehicle rotates too little. In a left bend, ESC may brake
  the left rear wheel to help rotate it into the bend.

Why choose the front wheel in one case and the rear wheel in the other? Excessive
understeer and oversteer requiring ESC intervention are often caused by the front
or rear tyres approaching their sideways grip limits. Since tyres
[share their grip between braking and turning](slip.md#sharing-grip-between-braking-and-turning),
ESC generally prefers to brake a wheel on the other axle. The resulting reduction
in sideways force at that wheel can also help correct the vehicle's rotation.

However, this is not a fixed rule. ESC may still brake the other wheel on the same
side, or several wheels simultaneously, depending on the available grip and the
corrective turning moment required.

ESC can also ask the engine or motor to reduce driving torque. When the driver is
accelerating, this leaves more of the driven tyres' grip available for cornering.
Braking can also help by reducing vehicle speed. Although braking consumes some of
the tyres' available grip and can potentially worsen understeer or oversteer, slowing
down reduces the sideways force needed to follow the bend. ESC must therefore balance
these two effects when selecting which wheels to brake and how hard.

While ABS only regulates brake pressure when the driver brakes, ESC can also generate
brake pressure independently, even when the driver is not pressing the brake pedal.
In a hydraulic system, a pump or other pressure source supplies the pressure needed
for the intervention.

<span class="sources">[Bosch on electronic stability control](https://www.bosch-mobility.com/en/solutions/braking-systems/electronic-stability-program/) · [Toyota on vehicle stability control](https://jdmfsm.info/Auto/Japan/Toyota/Corolla/E170%20Corolla%20Auris%20%282012-2019%29/2012-2018%20Corolla%20Auris%20NRE180%20ZRE181%20NDE180%20Service%20Manual%20General%20%28N00015%29/N00015/manual/ncf/contents/NM100000000407C.html) · [Brake force allocation example](https://patents.google.com/patent/US6122584A/en) · [Chalmers University: Vehicle Dynamics Compendium, section 4.6.2.1](https://research.chalmers.se/publication/520229/file/520229_Fulltext.pdf#page=323) · [Polytechnic University of Turin: ESC wheel selection and lateral force, pp. 3–4](https://iris.polito.it/retrieve/e384c42e-157a-d4b2-e053-9f05fe0a1d67/2011%20VSD%20esc%20skf_PORTO.pdf#page=4)</span>

<details><summary>Beyond braking: torque vectoring and active steering</summary>

Braking the left wheels and applying more driving torque to the right wheels can
both create a turning moment towards the left. Conventional ESC uses the brakes
because it can control them individually, whereas an ordinary engine and open
differential cannot independently increase the driving torque at one wheel.

**Active torque vectoring** uses additional drivetrain hardware, such as an
[active torque-vectoring differential](differentials.md#active-torque-vectoring-differentials)
or independently controlled electric motors, to vary the
driving torque between wheels. For example, supplying more driving torque to the
outer rear wheel during a left bend can help counter understeer. Unlike selective
friction braking, redistributing driving torque can create a turning moment without
necessarily slowing the vehicle down.

**Active steering** can also help stabilise a vehicle by adjusting the actual front
or rear wheel angles. For example, an active front steering system can add a small
countersteering correction during oversteer.

These systems can work alongside ESC, but require hardware beyond conventional
brake-based stability control. All of them still depend on the grip available at
the tyres.

<span class="sources">[Review of torque vectoring control](https://www.mdpi.com/2075-1702/12/3/160) · [BMW on active torque distribution](https://newsroom.bmwgroup.com/americas/the-first-ever-bmw-x6-sports-activity-coupe--introducing-the-all-new-bmw-x6-xdrive35i-and-x6-xdrive50i/) · [BMW on active steering](https://www.press.bmwgroup.com/usa/article/detail/T0015266EN_US/a-revolution-in-driving-pleasure-bmw-reinvents-steering?language=en_US)</span>

</details>

### How do the three work together?

Suppose a driver brakes in a left bend and the tail swings out. ESC requests additional
braking on the right front wheel to oppose the rotation. If that wheel approaches lock-up,
ABS limits its pressure. When the driver accelerates out of the bend, traction control
can limit wheelspin while ESC continues monitoring the vehicle's direction.

<!-- docs/sources.md § Stability control, R140 6.3 [178] -->

## Roll stability on trucks

A high load raises a truck's centre of gravity. A truck with a high centre of gravity may
begin to roll over before its tyres slide (see [Weight transfer and rollover](weight-transfer.md#wheel-lift-and-rollover)).

On trucks, ESC can incorporate two functions: **directional stability control**, which
we have just described, and **roll stability control**, which aims to prevent the vehicle
from tipping over. A truck can follow the intended path and still be travelling too fast
for the bend.

![A truck approaching rollover in a left bend, followed by the roll stability system applying the brakes and reducing drive torque. As the truck slows, outward load transfer decreases.](img/truck-roll-stability.svg "Roll stability control reduces speed before the inner wheels lift.")

The controller monitors sideways acceleration and other measurements to estimate rollover
risk. It can reduce drive torque and apply the truck's brakes, and where appropriate the
trailer brakes. Reducing speed is particularly effective because sideways acceleration
in a bend is proportional to the square of speed: at half the speed, the same bend
requires only a quarter of the sideways acceleration.

Unlike directional stability control, which primarily uses selective braking to
correct vehicle rotation, roll stability control aims to reduce vehicle speed.
It can therefore apply the brakes to all wheels simultaneously.

The system aims to intervene before significant wheel lift develops. It cannot guarantee
that a heavily loaded or abruptly steered vehicle will remain upright.

<details><summary>Why roll stability control may brake wheels selectively</summary>

As the inner wheels become unloaded, they can transmit very little braking force.
Applying more braking pressure to the outer wheels can make better use of the
available grip. However, unequal braking forces also create a turning moment.
Braking the outer wheels more strongly can make the truck turn less sharply,
reducing sideways acceleration but potentially causing it to run wide. An integrated
ESC system can coordinate directional and roll stability interventions to balance
these objectives.

Some systems also briefly apply the inner wheel brakes to assess rollover risk.
If these wheels slow down unusually quickly, the computer can infer that they
are becoming unloaded and intervene before the vehicle tips over.

</details>

<details><summary>Independent trailer stability control</summary>

A semi-trailer may have its own roll stability controller integrated into its electronic
brake system. This is particularly useful because the trailer's load and centre of gravity
can be very different from those of the towing vehicle.

The trailer's own wheel-speed and lateral acceleration sensors, and in some systems load
information, help it assess its rollover risk more directly. It can apply its own brakes
to slow the combination even without a braking request from the driver.

![Separate rear views of the same tractor and loaded trailer in a bend. The tractor remains stable while the trailer leans outwards and nearly unloads its inner wheels. The trailer detects the risk and applies its own brakes.](img/trailer-roll-stability.svg "The trailer may approach rollover even when the tractor remains stable and the driver has not noticed the danger.")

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
