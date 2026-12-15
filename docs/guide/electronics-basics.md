[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Electrical and electronic engineering basics

<p class="lead">This page introduces the electrical signals, sensors, computers and actuators used in vehicles.</p>

*This chapter is in progress. Its first section covers rotational sensing.*

<!-- Planned sections for editorial review: voltage, current, resistance, power and ground;
resistors, diodes, transistors, fuses and relays; sensor types; analogue and digital
signals, frequency and PWM; actuators; ECUs and feedback; CAN and LIN; diagnostics
and fail-safe operation. -->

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
