[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Position, heading and distance

<p class="lead">This page explains how a vehicle determines its position, direction, speed and distance travelled, and how its computers measure the motion of its body.</p>

<div class="badges" role="group" aria-label="Vehicle families in Carlito">
<span class="badge yes" title="Position, heading, speed, distance and motion">Car</span>
<span class="badge yes" title="As for cars, plus engine hours">Truck</span>
<span class="badge yes" title="As for trucks, plus separate wheel and ground speeds">Tractor</span>
</div>

A navigation system needs to know where the vehicle is on a map. A speedometer needs to know how fast it is moving. A stability control system needs to know how quickly the vehicle is turning. These are different measurements, and no single sensor is ideal for all of them.

## Where it is: GPS

A satellite navigation receiver can determine its position almost anywhere on Earth without sending a signal of its own. It listens to satellites whose positions are known.

The satellites of the Global Positioning System ([GPS](glossary.md#gps)) orbit about 20,200 km above the Earth. Each carries precise clocks and broadcasts radio signals containing timing information and data from which the receiver calculates the satellite's position. The signals travel at the speed of light. If the receiver knows when a signal was sent and when it arrived, it can calculate how far the signal travelled.

One distance measurement tells the receiver that it is somewhere on a sphere surrounding the satellite. A second measurement restricts its possible positions to the circle where two spheres intersect. A third generally leaves two possible points in three-dimensional space. For a receiver near the Earth's surface, one of those points can usually be ruled out.

![Three satellites and three circles representing the possible receiver positions at the measured distances. All three circles meet at the receiver in this simplified two-dimensional view.](img/gps-circles.svg)

The principle of finding a position from distances to known points is called **trilateration**.

### Correcting the receiver's clock

The satellites carry atomic clocks. A car's receiver does not need one: it uses an electronic clock based on a quartz oscillator. The difficulty is that this clock is not synchronised perfectly with the satellite clocks.

Light travels about 300 metres in one microsecond (one millionth of a second). If the receiver's clock is one microsecond ahead of satellite time, it thinks each signal has been travelling for one microsecond longer than it really has. Every satellite therefore appears 300 metres too far away. Crucially, the receiver's clock adds the **same error** to all the measured distances. These apparent distances are called **pseudoranges**.

Consider a flat, two-dimensional version of the problem. If the clock is correct, the three distance circles meet at the receiver. If the clock is wrong, the circles may still cross in pairs, but not at a common point. Suppose the computer guesses that the clock is ahead by a certain amount. It subtracts the corresponding distance from all three radii. If the circles still disagree, the guess is wrong. When the correct amount has been subtracted, the three circles meet and reveal both the receiver's position and its clock error.

<div class="widget" data-widget="gps-clock"></div>

In this flat example, the receiver must find three unknowns: two position coordinates and one clock offset. In the real, three-dimensional problem there are four unknowns: three position coordinates (including height) and the clock offset. Each satellite provides one distance measurement, so a fourth suitably placed satellite supplies the missing information. There is no special clock satellite: all four measurements participate in the same calculation.

Real receivers solve the equations numerically rather than drawing circles. They repeatedly estimate the position and clock offset, compare the predicted signal travel times with the measurements and refine both estimates. As new measurements arrive, the receiver can continue correcting for clock drift. Atmospheric delays, reflected signals and other errors mean that the measurements will not fit together perfectly; additional satellites help the receiver find a better solution.

GPS is one of several **global navigation satellite systems (GNSS)**. Galileo, GLONASS and BeiDou are other examples. Many modern receivers use signals from several of these systems.

<span class="sources">[ESA: an intuitive approach to GNSS positioning](https://gssc.esa.int/navipedia/index.php/An_intuitive_approach_to_the_GNSS_positioning) · [ESA: code-based positioning](https://gssc.esa.int/navipedia/index.php/Code_Based_Positioning_%28SPS%29) · [ESA: clock modelling](https://gssc.esa.int/navipedia/index.php/Clock_Modelling)</span>

### Satellite geometry and positioning accuracy

The number of visible satellites is not the only thing that matters. If they are all in the same part of the sky, moving the receiver sideways may change their measured distances very little. A small error in those distances can therefore produce a large error in the calculated position. Satellites spread across the sky provide measurements from different directions, making it easier to locate the receiver accurately.

This effect is called **dilution of precision (DOP)**. Horizontal dilution of precision (HDOP) describes how the satellite geometry affects the accuracy of the horizontal position. A lower HDOP is generally better; it is a dimensionless factor, not a distance error in metres.

A vehicle in a narrow canyon may still receive enough satellite signals to calculate a position, but the surrounding walls restrict the visible sky and can make that position less reliable. If too few satellites remain visible, it may lose its position fix altogether.

<span class="sources">[ESA: positioning error and dilution of precision](https://gssc.esa.int/navipedia/index.php/Positioning_Error)</span>

### Latitude and longitude

A position on Earth is commonly expressed using two angles: latitude (north or south of the equator) and longitude (east or west of the prime meridian through Greenwich, London).

A degree of latitude corresponds to roughly 111 km on the Earth's surface. A degree of longitude corresponds to roughly the same distance at the equator, but a shorter distance nearer the poles, where the lines of longitude converge. Near Paris, a degree of longitude covers only about 73 km.

Five decimal places of latitude allow positions about one metre apart to be written down. This does not mean that a receiver actually knows its position to within a metre. The precision with which a number is stored and the accuracy of the measurement are separate things.

In Carlito, the world's origin corresponds to a position in Paris. Moving east or west changes longitude, and moving north or south changes latitude.

<div class="widget" data-widget="latlon-map"></div>

### Accuracy and agricultural guidance

A position error of a few metres may be acceptable for showing a car on a road map. It is much less useful to a tractor that needs to drive beside its previous pass through a field without leaving an untreated strip or covering the same ground twice.

Precision farming systems can use correction information from reference receivers at known locations. Since a reference receiver knows where it actually is, its satellite measurements help identify errors that nearby machines experience as well. A technique called **real-time kinematic positioning (RTK)** also compares the phase of the satellite radio waves, making much finer distance measurements possible. Under suitable conditions, systems using these techniques can achieve centimetre-level positioning.

Accurate positioning allows a guidance computer to follow a planned line across a field. The computer can send corrections to the steering system, and the operator can concentrate on the implement. Position information can also help compatible implements avoid applying seed or fertiliser twice in the same area (see [Implements and the PTO](implements.md)).

<span class="sources">[GPS.gov: accuracy and error sources](https://www.gps.gov/gps-accuracy) · [John Deere: precision agriculture and guidance](https://www.deere.com/en-us/products-solutions/technology-solutions/precision-ag-technology/precision-essentials)</span>

<details><summary>How a navigation system carries on in a tunnel</summary>

Satellite signals may be blocked in tunnels or reflected by nearby buildings. Some navigation systems combine satellite positioning with measurements from the vehicle itself.

Starting from the last known position, wheel rotations provide an estimate of distance travelled, and a gyroscope measures changes in direction. The system can therefore continue estimating its position even when no satellite signals are available. This method is called [dead reckoning](glossary.md#dead-reckoning).

Small errors in wheel speed and heading accumulate as the journey continues. Satellite measurements, when available again, help correct the accumulated error. A road map can also help the navigation system identify which road the vehicle is most likely following.

</details>

## Heading

The [heading](glossary.md#heading) is the compass direction in which the vehicle points: 0° for north, 90° for east, 180° for south and 270° for west.

Heading and direction of travel are not necessarily the same. A car pointing north while reversing travels south. A car sliding sideways on ice can move in almost any direction while its nose continues to point elsewhere. Even during ordinary cornering, the tyres develop [slip angles](slip.md#slip-angle-across-the-wheel), so the vehicle's movement need not be exactly aligned with its body.

A satellite receiver with a single antenna can determine the direction in which the antenna is moving, called the **course over ground**. This does not tell it which way the vehicle points when stationary, reversing or sliding sideways.

There are several ways of measuring heading:

- An electronic compass measures the Earth's magnetic field. Its reading must be corrected for the difference between magnetic north and true north, and nearby steel or electrical equipment can disturb it.
- A gyroscope measures changes in orientation. Starting from a known heading, the computer can keep track of subsequent turns, but small measurement errors accumulate over time.
- A satellite navigation system with two antennas at known positions on the vehicle can determine the direction of the line between them. This allows it to measure heading even while the vehicle is stationary.

### Combining sensors

A navigation computer can use several sensors together rather than relying on any one of them. This is called **sensor fusion**.

![A navigation computer combines wheel rotation and inertial measurements to predict movement, then corrects the estimate using satellite measurements when available.](img/navigation-sensor-fusion.svg)

The computer starts from its last estimate of the vehicle's position and heading. Between satellite measurements, it uses wheel rotation to estimate how far the vehicle has moved, a gyroscope to track turns, and accelerometers to help estimate changes in motion and orientation. When new satellite measurements arrive, the computer compares them with its prediction. It uses the difference to correct its estimate, allowing for the uncertainty of each measurement.

For example, a car travelling through a tunnel can continue estimating its position from its own sensors. If its wheel-speed estimate is slightly wrong, the estimated distance gradually becomes wrong too. When the car emerges, satellite measurements help correct that error. Conversely, a satellite position that suddenly jumps to the other side of a street can be treated with suspicion if the other sensors show no corresponding movement.

Many systems use a mathematical technique called a **Kalman filter** or a related method to make these predictions and corrections. The particular sensors and algorithms depend on the vehicle. A single-antenna GNSS receiver's direction of travel is not automatically the vehicle's heading.

<span class="sources">[u-blox: automotive dead reckoning](https://www.u-blox.com/en/technologies/automotive-dead-reckoning-technology)</span>

<span class="sources">[VectorNav: dual-antenna GNSS heading](https://www.vectornav.com/solutions/gnss-compassing) · [VectorNav: satellite and inertial navigation](https://www.vectornav.com/resources/inertial-navigation-primer/theory-of-operation/theory-gpsins)</span>

## Speed

When a tyre rolls without slipping, each complete revolution moves the vehicle forward by approximately one tyre circumference. If a wheel turns twice as fast, the vehicle is moving twice as fast, provided its effective rolling circumference remains the same.

A vehicle can therefore estimate its road speed by measuring wheel rotation. The sensors already used by ABS are particularly useful for this purpose (see [Speed and position measurement](electronics-basics.md#speed-and-position-measurement)). Modern vehicles can compare several wheel speeds rather than relying on a single wheel.

The problem is that a rotating wheel is not necessarily moving over the ground at the speed suggested by its rotation. A spinning wheel can turn rapidly while the vehicle barely moves, and a locked wheel can stop turning while the vehicle continues sliding. A navigation receiver can provide an independent speed measurement, using the satellite signals rather than the wheels.

### Why tractors measure two speeds

A tractor pulling a plough needs its tyres to exert a large force on the soil. The driven wheels turn faster than the tractor advances, partly because the soil and tyres deform and partly because the tyres may slide through the soil.

The operator needs to know how much of that wheel rotation is being lost to slip. The tractor can compare two measurements:

- **Wheel speed** is the speed calculated from the driven wheels' rotation and their effective rolling circumference.
- **Ground speed** is how fast the tractor is actually advancing. It can be measured independently using satellite navigation or a radar directed at the ground.

If the wheels turn as though the tractor were travelling at 10 km/h but it actually travels at 8.5 km/h, it covers only 85% of the distance it would cover without slip. An agricultural wheel-slip display using this convention reports 15% slip.

This definition uses wheel speed as the reference, rather than ground speed as in the general [slip ratio](slip.md#slip-ratio-along-the-wheel) used elsewhere in the guide. Both compare the same two speeds, but their percentages are not interchangeable.

### Ground-speed radar

An ambulance siren sounds higher-pitched as it approaches and lower-pitched as it moves away. The movement changes the frequency of the waves reaching the listener. This is called the **Doppler effect**.

A ground-speed radar uses the same principle with radio waves. A sensor mounted on the tractor transmits microwaves diagonally towards the ground and receives some of the reflected signal. As the tractor moves towards or away from the patch of ground in its beam, the frequency of the returning signal changes. The faster the tractor moves, the larger the frequency shift.

![Side view of a tractor travelling forwards. A ground-speed radar under the chassis directs a beam diagonally forwards towards the soil and receives the reflected microwaves.](img/ground-speed-radar.svg)

The radar measures motion along the direction of its beam. Because its mounting angle is known, it can convert that measurement into an estimate of forward ground speed on level ground. Unlike wheel-based speed, this reading does not depend on how quickly the tyres are rotating. Changes in the sensor's angle or the nature of the reflecting surface can affect the reading.

Ground speed also matters to the implement. A seed drill or fertiliser spreader must adjust the amount it applies to the area actually covered, not the number of times the tractor's wheels have turned. Excessive slip can otherwise cause the machine to apply too much material per metre travelled.

<span class="sources">[DICKEY-john: Radar III ground-speed sensor](https://dickey-john.com/products/sensors/speed-sensors/radar-iii-speed-sensor/) · [John Deere: selecting the speed source](https://displaysimulator.deere.com/onscreen_help/4640/current/en/seedstar/advanced_settings_information_and_settings_speed.htm)</span>

<span class="sources">[John Deere: wheel and ground speed sources](https://displaysimulator.deere.com/onscreen_help/4640/current/en/seedstar/diagnostics_machine_speeds.htm) · [John Deere: effect of speed source on seed population](https://displaysimulator.deere.com/onscreen_help/4640/current/en/seedstar/advanced_settings_information_and_settings_speed.htm)</span>

### Why a speedometer can read high

A road vehicle's speedometer normally displays the magnitude of its speed, not whether it is moving forwards or backwards. The computer can use a signed longitudinal speed separately: positive forwards and negative backwards.

Many road vehicle speedometers intentionally indicate a slightly higher speed than the vehicle's actual speed. UN Regulation No. 39 requires the indicated speed not to be lower than actual speed under its specified approval test conditions, and limits how much higher it may be. Manufacturers therefore allow a margin for differences in tyre rolling circumference and other measurement errors. The rule does not guarantee an accurate reading under every possible condition or after fitting tyres of a different size.

<span class="sources">[UN Regulation No. 39: speedometer and odometer equipment](https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX%3A42025X1902)</span>

## Distance and time

An [odometer](glossary.md#odometer) records the accumulated distance travelled by a vehicle. A wheel-based odometer counts rotations and adds a predetermined distance for each revolution.

A larger tyre travels farther in one revolution, so it needs fewer revolutions to cover the same road. If the computer still assumes the original, smaller circumference, the odometer underestimates the distance. A smaller or worn tyre has the opposite effect. Wheelspin can also add rotations without adding the corresponding distance. A speedometer calculated from those same rotations and the same calibration would be affected in the same direction.

<div class="widget" data-widget="odometer"></div>

<div class="widget-limits" hidden>

The widget models an odometer calibrated for a 72 cm diameter tyre and counting rotations of one wheel over 100 m. It assumes a constant rolling circumference and constant wheelspin. Its wheelspin percentage uses road speed as the reference, as in [Slip ratio](slip.md#slip-ratio-along-the-wheel), rather than the agricultural convention above. It does not include the deliberate offset of a real speedometer or comparisons between multiple wheels.

Carlito's vehicle odometer uses body velocity instead of wheel rotations (see [What Carlito simulates](#what-carlito-simulates)).

</div>

### Electronic odometers

Modern odometers do not need a mechanical cable connecting the transmission to the dashboard. The computer can obtain a speed or distance signal from the ABS controller or another control unit over the vehicle's communication network, and store the accumulated distance in non-volatile memory so it survives when the vehicle is switched off.

Using several wheel speeds lets the computer reject some misleading readings. During wheelspin in a two-wheel-drive car, for instance, the non-driven wheels may provide a better estimate of road speed than the driven wheels. ABS and traction control already need to identify wheels that are spinning or locking. This information can help estimate vehicle speed, but does not mean that every odometer specifically compensates for slip. If all the wheels slip together, their rotation alone cannot reveal the true speed.

GNSS can provide an independent speed or distance estimate and help calibrate wheel-based measurements in some systems. It is not necessarily a good sole source for a lifetime odometer: signals can be unavailable in tunnels or garages, and small changes in an inaccurate position estimate can falsely imply motion even while parked. The navigation system and the official odometer need not use the same calculation.

The tyre-size effect illustrated above is real for a wheel-based system with unchanged calibration. Fitting a substantially different rolling circumference can introduce a systematic error in the recorded mileage. It can also affect other vehicle systems that rely on speed. The odometer is therefore a calibrated instrument, not an independent measurement of absolute distance; approved tyre sizes and appropriate calibration matter. Deliberately misrepresenting a vehicle's mileage is a separate issue from normal measurement error.

<span class="sources">[Mercedes-Benz service information: calculating travel distance from wheel sensors](https://emdi.app/en/documents/gf5430p3041rq) · [UN Regulation No. 39: speedometer and odometer equipment](https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX%3A42025X1902)</span>

Distance is not always a useful measure of how much a vehicle has worked. A tractor powering a stationary pump, for example, may not move at all for several hours. Many working vehicles therefore have an [hour meter](glossary.md#hour-meter) as well as an odometer. See [Engine hours](auxiliary.md#engine-hours) for how operating time is used to schedule maintenance.

## Acceleration and turning

Wheel speeds tell a computer about the rotation of the wheels. They cannot directly tell it whether the vehicle's body is sliding sideways, rolling or rotating unexpectedly. Sensors that respond to the body's motion provide that information.

Accelerometers and gyroscopes are often combined in an **inertial measurement unit (IMU)**. One measures the effect of forces on a suspended mass, while the other measures rotation by detecting how rotation affects a vibrating structure.

![Two simplified inertial sensor mechanisms. The accelerometer housing accelerates to the right while a suspended mass deflects to the left relative to the housing. In the gyroscope, a mass vibrating horizontally is deflected sideways when the sensor rotates.](img/imu-sensors.svg)

### Acceleration

When a car brakes, the occupants tend to continue moving forwards until the seat belt or another part of the car slows them down. An [accelerometer](glossary.md#accelerometer) uses the same principle on a much smaller scale: a tiny suspended mass moves relative to the sensor housing when the housing accelerates. Electronics measure that movement (see [Accelerometers](electronics-basics.md#accelerometers)).

The direction of the measurement matters. A longitudinal sensor measures along the vehicle's length, a lateral sensor measures across it, and a vertical sensor measures upwards and downwards relative to the body. With forwards defined as positive, braking from 100 km/h to a standstill in four seconds corresponds to an average longitudinal acceleration of about −7 m/s², or a deceleration of 7 m/s² (about 0.7 g).

A vehicle can accelerate sideways even when its speedometer reading is constant. In a bend, its direction of travel is changing, so the tyres must exert a sideways force to turn it. This is the force you feel through the seat when cornering. See [Speed and acceleration](mechanical-basics.md#speed-and-acceleration).

<details><summary>Why an accelerometer reads 1 g while standing still</summary>

An accelerometer does not directly measure the rate at which its velocity changes relative to the Earth. It measures the effect of forces other than gravity on its suspended mass.

When a sensor is sitting on a table, gravity pulls its tiny mass downwards while the suspension holds it up. The resulting deflection produces a reading of about 1 g along its upward measurement axis, even though its position is not changing.

If the whole sensor is dropped, gravity accelerates both the housing and the suspended mass downwards together. Ignoring air resistance, the suspension no longer needs to support the mass, so the accelerometer reads zero.

On a slope, part of the 1 g reading lies along the vehicle's longitudinal axis. A stationary car pointing up a 10° slope would report about +1.7 m/s² along its forward axis, as though it were accelerating forwards on level ground.

The computer cannot simply subtract a fixed number: the contribution changes as the body pitches and rolls. If it wants to know how the vehicle's velocity is actually changing, it must estimate the direction of gravity relative to the sensor and remove the corresponding contribution from each axis in software.

A gyroscope can track changes in orientation, while other measurements such as wheel speed and GNSS help distinguish acceleration from tilt. When the vehicle is stationary, the accelerometer itself provides a useful gravity reference. This is another application of [sensor fusion](#combining-sensors).

<span class="sources">[VectorNav: attitude and accelerometer measurements](https://www.vectornav.com/resources/inertial-navigation-primer/theory-of-operation/theory-ahrs)</span>

</details>

### Turning

A gyroscope measures the rate at which its housing rotates (see [Yaw-rate sensors](electronics-basics.md#yaw-rate-sensors)). A vehicle can rotate about three axes:

| Rotation | What happens |
| --- | --- |
| [Yaw](glossary.md#yaw) | The nose turns left or right, as seen from above. |
| [Pitch](glossary.md#pitch) | The nose rises or dips, for example under acceleration or braking. |
| [Roll](glossary.md#roll) | One side of the vehicle rises relative to the other, for example during cornering. |

The yaw rate describes how quickly the vehicle turns, not how far it has already turned. A car can be pointing east and have a yaw rate of zero. A car spinning on ice may have a large yaw rate even if its forward speed is almost zero.

[Electronic stability control](driver-aids.md#stability-control) uses the steering angle and estimated road speed to work out how quickly the vehicle should be turning. It compares that expected behaviour with measurements of yaw rate and lateral acceleration, and can brake individual wheels to correct an unwanted rotation. In this application the computer needs to know how the car is turning, not whether it is heading north or south.

## Impacts

A collision can change a vehicle's velocity in a very short time. The shorter the time over which the vehicle stops, the greater the deceleration and the forces needed to stop its occupants.

For example, a car travelling at 50 km/h that stops over half a metre undergoes a deceleration averaging about 20 g over that distance (assuming constant deceleration). That is far greater than the deceleration experienced during ordinary braking.

This is one reason why the structure of a car is designed to deform in a collision. By increasing the distance and time over which the occupants slow down, deformation can reduce the forces acting on them.

Airbag controllers use acceleration measurements and other sensors to detect and assess collisions. They must distinguish a severe crash from events such as a hard bump in the road. Whether and which airbags deploy depends on the direction, severity and development of the crash and on the design of the restraint system, not simply on exceeding one acceleration threshold.

<span class="sources">[NHTSA: airbag activation and crash characteristics](https://www.nhtsa.gov/vehicle-safety/air-bags)</span>

<details><summary>How airbag systems avoid unintended deployment</summary>

An airbag is a safety device that must perform two apparently opposite tasks: deploy very quickly when needed, and never deploy just because the vehicle encounters a pothole or an electronic fault.

Crash algorithms examine the direction, duration and development of the acceleration pulse, not just its largest instantaneous value. A short shock may produce a high acceleration without changing the vehicle's velocity very much. Sensors in different parts of the car can provide additional information about the nature of the impact.

The electronics also need protection against their own failures. Depending on the design, an independent **safing** function checks whether the conditions for deployment are plausible before the controller can activate the restraints. Separate monitoring circuitry and redundant processing can reduce the chance that a single fault will cause an unintended activation.

The controller runs diagnostic checks on sensors, wiring, electronics and firing circuits. If it detects a fault, it can illuminate the airbag warning lamp. A reserve of electrical energy, usually stored in capacitors, allows the system to operate for a short time if the vehicle's normal electrical supply is interrupted during the crash.

These are examples of **functional safety**: designing the complete system so that faults do not easily lead to dangerous behaviour. The exact architecture and deployment decisions vary between vehicles.

<span class="sources">[HELLA: airbag system design and diagnostics](https://www.hella.com/techworld/sg/technical/car-electronics-and-electrics/car-airbag-system/) · [NXP: airbag reference platform](https://community.nxp.com/t5/NXP-Designs-Knowledge-Base/RDAIRBAGPSI5-Airbag-Reference-Platform/ta-p/1119765) · [NXP: airbag power supply and safing](https://www.nxp.com/products/power-management/pmics-and-sbcs/12-v-24-v-and-48-v-sbc-solutions/airbag-power-supply-and-psi5-sensor-interface%3AMC33789)</span>

</details>

## What Carlito simulates

Carlito already knows the position, orientation and velocity of each vehicle body from the physics simulation. Many of the readings that a real vehicle must estimate using sensors can therefore be calculated directly.

| Reading | How Carlito obtains it |
| --- | --- |
| Position | Converts the world's horizontal coordinates to latitude and longitude near Paris. |
| Heading | Calculates the compass direction from the body's forward axis. |
| Speed and odometer | Uses the component of body velocity along the forward axis. The odometer accumulates its magnitude over time. |
| Tractor wheel and ground speeds | Calculates wheel speed from mean rear-axle rotation and tyre radius; ground speed is the magnitude of longitudinal body velocity. |
| Tractor wheel slip | Calculates driving slip from the two speeds, using wheel speed as the reference. |
| Engine hours | Accumulates time with the key in Ignition. |
| Acceleration and yaw rate | Calculates acceleration from the change in body velocity; reads rotation rate from the physics simulation. |
| Impact | Detects large changes in velocity and retains a fading indication of their magnitude. |

<details><summary>Model parameters and limitations</summary>

- The world is flat, with north along negative Z and east along positive X. Its origin is mapped to latitude 48.8566° and longitude 2.3522°. Ground vehicles obtain their position directly from the simulation, without modelling satellite reception, receiver errors, magnetic compass measurements or dead reckoning. Their reported position is unaffected by tunnels or other obstructions. Drones additionally model satellite visibility using 16 rays cast towards different parts of the sky. Canyon walls and other obstacles can block these rays, reducing the satellite count, degrading the modelled HDOP and causing loss of GNSS fixes and GPS-dependent flight modes. Actual satellite signals, pseudoranges and clock corrections are not simulated.
- The speedometer displays the magnitude of longitudinal body velocity rather than a wheel-based estimate. Sideways motion alone does not contribute to the reading or odometer. There is no deliberate speedometer over-reading. The odometer is unaffected by errors in tyre-size calibration or by wheelspin alone.
- Tractor wheel slip is limited to 0–100% and reported as zero during braking slip or when wheel speed is zero. The wheel and ground speed signals are unsigned.
- The reported accelerations are changes in world velocity projected onto the vehicle's axes, not the specific force measured by a physical accelerometer. A stationary vehicle therefore reads zero even on a slope; a freely falling body whose velocity changes under gravity would instead have a downward kinematic acceleration.
- The odometer and engine hour meter reset when the vehicle respawns.
- The impact detector uses the magnitude of the change in velocity per unit time, in any direction. A value of at least 25 m/s² (about 2.5 g) triggers an indication. The retained value decays by 40 m/s² per second unless a larger qualifying spike occurs. This is not a model of an airbag deployment algorithm.

See [simulation parameters](simulation.md#position-heading-and-distance).

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `lat`, `lon` | out | deg | Latitude and longitude around the Paris origin. |
| `posX`, `posZ` | out | m | Position in the simulator's horizontal coordinates. |
| `heading` | out | deg | Direction the nose points: 0 north, 90 east. |
| `speed` | out | m/s | Signed longitudinal body speed, negative when moving backwards. |
| `kmh` | out | km/h | Magnitude of longitudinal speed, for the speedometer. |
| `wheel_speed`, `ground_speed` | out | km/h | Rear-wheel-based speed and longitudinal ground speed (tractor). |
| `wheel_slip` | out | % | Driving slip relative to wheel speed (tractor). |
| `odo` | out | km | Accumulated longitudinal distance since the last spawn. |
| `engine_hours` | out | h | Time with the key in Ignition (truck and tractor). |
| `accLong`, `accLat` | out | m/s² | Kinematic acceleration along and across the vehicle. |
| `yaw` | out | rad/s | Rotation rate about the body's up axis. |
| `impact` | out | m/s² | Retained magnitude of an acceleration spike, fading with time. |
| `ground` | out | flag | Whether all wheels are in contact with the ground. |

## Related

- [Electrical and electronic engineering basics](electronics-basics.md): how rotation and motion sensors work.
- [Mechanical engineering basics](mechanical-basics.md): velocity, acceleration and forces.
- [Slip and the grip curve](slip.md): the difference between wheel rotation and movement over the ground.
- [ABS, traction and stability control](driver-aids.md): how vehicle computers use motion measurements.
- [Implements and the PTO](implements.md): controlling work performed by agricultural machinery.
- [Electrical supply and instruments](auxiliary.md): instrument readings, warning lamps and engine hours.
- [Glossary](glossary.md).
