[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Electrical and electronic engineering basics

<p class="lead">This page introduces electrical energy, signals, sensors, computers and actuators used in vehicles.</p>

*This chapter is in progress.*

<!-- Planned sections for editorial review: voltage, current, resistance, power and ground;
resistors, diodes, transistors, fuses and relays; sensor types; analogue and digital
signals, frequency and PWM; actuators; ECUs and feedback; CAN and LIN; diagnostics
and fail-safe operation. -->

## Electromagnetic induction and generators

Moving a magnet past a coil of wire produces a voltage across the coil. The voltage changes as the magnetic field through the coil changes. This is called **electromagnetic induction**. It converts mechanical energy into electrical energy in a generator, and also provides the signal in some [rotation sensors](#speed-and-position-measurement).

### How the alternator generates electricity

A typical vehicle alternator contains a rotating electromagnet (the **rotor**) surrounded by stationary coils of wire (the **stator**). As the rotor turns, its north and south poles pass the coils in turn. The voltage across each winding repeatedly changes direction. This produces **alternating current (AC)** when the windings are connected to a load.

A typical alternator has three sets of stator windings, arranged so that their alternating voltages reach their peaks at different points during rotation. This is called three-phase AC.

A battery needs current flowing in one direction to charge it. Diodes, which allow current to flow predominantly in one direction, are arranged in a circuit called a **rectifier**. It converts the alternator's three-phase AC into **direct current (DC)**, which can charge the battery and supply the vehicle's electrical equipment.

### Voltage regulation

The faster the rotor turns, the greater the voltage the alternator can generate for the same magnetic field. However, the vehicle needs a suitable supply voltage even as the engine speed and electrical demand change.

A voltage regulator measures the supply voltage and adjusts the current flowing through the rotor's electromagnet. In a conventional alternator, this current reaches the rotating winding through brushes that press against two conductive rings (slip rings) on its shaft.

- If the supply voltage falls below its target, the regulator increases the field current, strengthening the magnetic field.
- If the supply voltage rises above its target, the regulator reduces the field current, weakening the magnetic field.

This is a feedback control loop, similar to the engine's [idle control](engine.md#idling): the controller measures the result and adjusts its input to bring that result towards a target.

![A belt turns the alternator rotor. The stationary windings supply three-phase alternating current to the rectifier. The rectifier supplies direct current to the battery and electrical consumers, while the voltage regulator measures the supply voltage and adjusts the rotor's field current.](img/alternator-regulation.svg)

See [Battery and alternator](auxiliary.md#battery-and-alternator) for how this system supplies electricity and charges the battery in a vehicle.

<span class="sources">[HELLA: alternator construction and operation](https://www.hella.com/techworld/sg/technical/car-electronics-and-electrics/starting-and-charging-system/checking-the-alternator/) · [DENSO: alternator operation and troubleshooting](https://www.denso-am.eu/news/alternator-troubleshooting)</span>

## Speed and position measurement

A vehicle's computers need to know how quickly its wheels and shafts are rotating.
The engine computer also needs to know the angular position of the crankshaft to time
fuel injection and, in a petrol engine, ignition.

A sensor can measure rotation without touching the rotating part. Two common designs
detect changes in a magnetic field.

![A toothed steel ring passing an inductive sensor produces an alternating voltage. A ring with alternating magnetic poles passing an active sensor produces a repeating electronic signal.](img/rotation-sensors.svg "Two ways of sensing rotation without physical contact.")

A traditional **inductive sensor** contains a magnet and a coil of wire. The passing
teeth of a steel ring change the magnetic flux through the coil, inducing an alternating
voltage. The frequency increases with rotational speed, and the signal generally becomes
stronger as the ring rotates faster.

An **active magnetic sensor** contains powered electronics. It can detect the alternating
north and south poles of a magnetic encoder ring, often integrated into a wheel bearing.
Hall-effect or magnetoresistive sensing elements detect changes in the magnetic field,
and the electronics convert them into a signal suitable for the computer. Depending on
the design, that signal may be encoded as changes in current rather than voltage. Active
sensors can measure very low rotational speeds more reliably than traditional passive
inductive sensors. Some can also report the direction of rotation.

<span class="sources">[HELLA on wheel-speed sensors](https://www.hella.com/techworld/en/technical/sensors-and-actuators/check-and-change-abs-and-wheel-speed-sensors/)</span>

### From pulses to rotational speed

If an encoder produces 48 pulses per revolution, a frequency of 480 pulses per second
means the wheel is turning 10 times per second, or 600 revolutions per minute (rpm).

For an ABS computer, this is normally enough: it needs to know how fast each wheel is
rotating, not which part of the tyre is touching the road. A conventional ABS tone ring
therefore has evenly spaced teeth and does not need a distinctive reference gap.
The controller can use the measured wheel speeds to detect excessive slip
(see [ABS](driver-aids.md#abs)).

### Measuring angular position

![Two toothed rings and their schematic pulse trains. The wheel-speed ring has uniformly spaced teeth; the crankshaft ring has two missing teeth, producing a longer interval between pulses.](img/rotation-reference.svg "Regular teeth measure speed; a reference gap also identifies angular position.")

A crankshaft sensor needs more information than wheel speed alone. If every tooth is
identical and evenly spaced, the computer cannot tell which tooth has just passed
the sensor. A common solution is to omit one or two teeth from a trigger wheel.
This creates a recognisable gap in the signal once per revolution, at a known
angle relative to the crankshaft.

After detecting the gap, the computer can count the subsequent teeth to determine
crankshaft position and use the time between them to calculate speed. Many four-stroke
engines also use a camshaft position sensor to distinguish the two crankshaft revolutions
in a complete engine cycle.

Not all engine position sensors use missing teeth. Other encoder patterns can provide
a reference too.

<span class="sources">[Bosch on crankshaft speed and position sensors](https://www.bosch-mobility.com/en/solutions/sensors/crankshaft-speed-sensor/) · [HELLA on crankshaft sensors](https://www.hella.com/techworld/en/technical/sensors-and-actuators/crankshaft-sensor/)</span>

### Steering-angle sensors

A steering-angle sensor measures the position of the steering wheel, rather than
just how fast it is turning. Since the wheel can turn more than one full revolution,
the sensor must also distinguish the different turns. For example, a position of
90° to the right is not the same as 450° to the right.

Some sensors use magnetic encoders and electronics to determine the absolute angle
over the full steering range. This tells the [stability control](driver-aids.md#stability-control)
computer how far and in which direction the driver has turned the steering wheel.

<span class="sources">[Bosch on steering-angle sensors](https://www.bosch-mobility.com/en/solutions/sensors/steering-angle-sensor/)</span>

## Measuring vehicle motion

Unlike the sensors above, these sensors measure the motion of the vehicle body
itself rather than the rotation of a wheel or shaft.

### Yaw-rate sensors

**Yaw** is the rotation you would see when looking down on the roof of a car as it
turns. A yaw-rate sensor measures how quickly the vehicle rotates about its vertical
axis, typically in degrees per second.

A modern sensor typically contains a tiny structure that vibrates back and forth.
When the sensor rotates, the moving structure experiences a sideways force (the
Coriolis effect). Electronics measure the resulting sideways vibration to determine
the rate and direction of rotation.

### Accelerometers

Imagine a small mass attached to springs inside a box. When the box accelerates,
the mass tends to stay where it was, so it moves relative to the box and stretches
or compresses the springs. The displacement indicates the acceleration along that axis.

A modern **accelerometer** uses a microscopic suspended mass and electronics to
measure this effect. A lateral acceleration sensor measures acceleration along the
sideways axis of the vehicle. Together with yaw rate and other measurements, this
helps [ESC](driver-aids.md#stability-control) determine how the vehicle is responding
to the driver's steering inputs.

<span class="sources">[Bosch on inertial measurement units](https://www.bosch-mobility.com/en/solutions/sensors/inertial-measurement-unit/) · [Clemson University on angular-rate sensors](https://cecas.clemson.edu/cvel/auto/sensors/angular-rate.html) · [In-vehicle sensor principles](https://onlinelibrary.wiley.com/doi/10.1002/9781118354179.auto175)</span>
