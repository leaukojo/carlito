[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Mechanical engineering basics

<p class="lead">This page explains force, motion, torque and power using examples from vehicles
and everyday machines.</p>

## Force, mass and weight

A [force](glossary.md#newton) is a push or a pull. It has a size, measured in newtons (N), and a
direction. Several forces can act on an object at once. Their sum is the **net force**. Two equal
forces on the same object in opposite directions give zero net force.

**Mass**, measured in kilograms (kg), tells you how much an object resists a change in its
motion. **Weight** is the force of gravity on that mass. On Earth, gravity pulls with about
9.8 N per kilogram, so a 10 kg bag weighs about 98 N. The bag has the same mass on the Moon
and weighs less there. The [centre of mass](glossary.md#centre-of-mass) is the balance point.
A high centre of mass helps explain why a tall vehicle can [tip over](weight-transfer.md#wheel-lift-and-rollover).

## Speed and acceleration

Speed tells you how fast something moves. Velocity includes its direction. **Acceleration**
is how quickly velocity changes, measured in metres per second per second (m/s²). If a car's
speed rises by 2 m/s every second, it is accelerating at 2 m/s². Slowing down is acceleration
too. So is taking a bend at steady speed, because the car changes direction.

One **g** is about 9.8 m/s², the acceleration of a falling object near Earth's surface when
air resistance is small. A car braking at 1 g loses about 35 km/h of speed per second.

## Newton's laws of motion

1. **Inertia.** With zero net force, an object stays still or keeps moving at the same speed
   and in the same direction. A car cruising at a steady speed has a forward push from its
   driven tyres that balances the forces holding it back.
2. **Force and acceleration.** Net force equals mass × acceleration. The same push accelerates
   a loaded shopping trolley less than an empty one. To give a 1,000 kg car an acceleration of
   2 m/s², the net force must be 2,000 N.
3. **Action and reaction.** When one object pushes on another, the second pushes back equally
   hard in the opposite direction. As a driven tyre pushes the road backwards, the road pushes
   the tyre forwards. Those forces act on different objects.

See how these forces add up in [Forces on a vehicle](forces.md).

## Friction

**Friction** acts along the place where two surfaces touch. It resists them sliding past
each other. A box can stay on a gently tilted board because friction holds it still. Tilt the
board further and the box can begin to slide. Friction still acts against the slide as it moves.
The same principle lets a tyre push on a road that it is gripping. [Tyres and grip](tyres.md#grip-comes-from-friction)
shows what happens where the rubber meets the road.

## Torque

[Torque](glossary.md#torque) measures how strongly a force tries to turn something. With a
spanner, a push at right angles to the handle gives **torque = force × distance from the nut**.
A 20 N push at 0.25 m gives 5 newton-metres (N·m). The same push twice as far from the nut gives
twice the torque.

![Two spanners turn identical nuts. The same force pushes on each handle, farther from the nut on the longer handle.](img/spanner-torque.svg "The same push gives a stronger twist with a longer handle.")

On a fixed axis, a net torque changes how fast something rotates. A wheel can turn at a steady
rate when the torque driving it balances the torque resisting it.

### Levers and balance

A **lever** is a rigid object that can turn around a pivot. A seesaw is a
lever with a pivot between its two ends. The weight of each rider produces
a torque in the opposite direction to that of the other rider.

Two riders of different masses can balance if the lighter rider sits
farther from the pivot. For example, a 20 kg rider sitting 2 m from the
pivot balances a 40 kg rider sitting 1 m away. The lighter rider exerts
half the force but has twice the leverage, so the two torques are equal.

![A level seesaw with a 20 kg rider two metres to the left of the pivot and a 40 kg rider one metre to the right. The opposite torques balance.](img/seesaw-balance.svg)

For a horizontal seesaw with vertical forces, the rule for balance is
**force × distance on one side = force × distance on the other side**.
Since weight is proportional to mass, the masses can be used in place
of the weights when comparing the two sides under the same gravity.

The same principle applies to a beam supported at two points. Moving a
load along the beam changes how much weight each support carries, even
though the total weight stays the same. This is why the position of a
load matters as much as its mass when considering the
[loads on a tractor's axles](implements.md#weight-on-the-tractors-axles).

## Rotational speed

A **shaft** is a rod that carries rotation and torque. Its rotational speed is often given
in **revolutions per minute** (rpm). At 900 rpm it makes 900 full turns in a minute, or 15 each
second. A turn is 360 degrees, or 2π radians. One radian marks off a piece of the circle's edge
as long as its radius. To convert rpm to radians per second, multiply by 2π and divide by 60.

A toy car's wheels can spin fast in the air and stop on thick carpet. A tractor's wheels can
turn slowly while pulling a heavy trailer. Rotational speed tells you how fast a wheel turns.
Torque tells you how hard it twists.

## Work, energy and power

A force does **work** when it moves something. If you push in the direction of motion, the
work equals the force times the distance. A 20 N push over 2 m transfers 40 joules (J) of energy.
**Power** is how fast work is done. One watt (W) is one joule per second. A kilowatt is 1,000 W,
and one mechanical horsepower is about 0.75 kW.

### Energy of motion

Anything that moves has **kinetic energy**. For the motion of a whole object, it equals half its
mass times its speed squared. Doubling the speed gives four times the energy. For example, a
1,000 kg car at 100 km/h (about 28 m/s) has about 400,000 J of energy from its forward motion.

<div class="formula"><math display="block">
  <mfrac><mn>1</mn><mn>2</mn></mfrac><mo>×</mo><mrow><mn>1,000</mn><mtext> kg</mtext></mrow><mo>×</mo>
  <msup><mrow><mo>(</mo><mrow><mn>28</mn><mtext> m/s</mtext></mrow><mo>)</mo></mrow><mn>2</mn></msup>
  <mo>≈</mo><mrow><mn>400,000</mn><mtext> J</mtext></mrow>
</math></div>

### Power from a turning shaft

Power rises with torque or rotational speed when the other stays the same. For torque *T*
in newton-metres and rotational speed *n* in rpm, power *P* in watts is

<div class="formula"><math display="block">
  <mi>P</mi><mo>=</mo><mi>T</mi><mo>×</mo><mi>n</mi><mo>×</mo>
  <mfrac><mrow><mn>2</mn><mi>π</mi></mrow><mn>60</mn></mfrac>
</math></div>

## Heat transfer

Heat naturally flows from hotter objects to colder ones. The greater the temperature difference, the faster heat can be transferred under otherwise identical conditions.

There are three main ways in which heat is transferred:

- **Conduction:** heat travels through a material. For example, the handle of a metal spoon becomes hot when the spoon is left in hot water. Metals generally conduct heat well.
- **Convection:** heat is transferred between a surface and a moving liquid or gas. Blowing air over a hot object helps cool it by continually replacing the warmed air with cooler air.
- **Radiation:** energy travels as electromagnetic waves, without requiring a material to carry it. This is how the Sun warms the Earth and why you can feel the heat of a fire from a distance.

Engineers can increase heat transfer by increasing the exposed surface area, choosing materials that conduct heat well, or increasing the flow of air or liquid.

These principles explain the design of [engine radiators](cooling.md#the-radiator-and-the-coolant), ventilated [brake discs](brakes.md#heat-and-fade) and many other vehicle components.

## Refrigeration and heat pumps

Heat naturally flows from hotter objects to colder ones. A refrigerator or air conditioner does the opposite: it uses energy to move heat from a cooler space to warmer surroundings.

### The refrigeration circuit

When water evaporates from wet skin, it absorbs heat, making the skin feel cooler. When a vapour condenses into a liquid, it releases heat. The temperature at which a liquid boils also depends on its pressure: reducing the pressure lowers its boiling temperature, while increasing the pressure raises it.

A refrigeration circuit uses these properties by circulating a fluid called a **refrigerant**. Its pressure changes as it passes through four components:

1. In the **evaporator**, low-pressure refrigerant boils at a temperature below that of the space being cooled, absorbing heat as it changes into vapour.
2. The **compressor** compresses the vapour, increasing its pressure and temperature.
3. In the **condenser**, the hot refrigerant releases heat to its surroundings and condenses into liquid at high pressure.
4. The **expansion valve** restricts the flow of refrigerant, lowering its pressure and temperature. Some of the liquid evaporates as its pressure falls, and the cold mixture returns to the evaporator.

The compressor requires energy to maintain the pressure difference. The condenser releases both the heat absorbed at the evaporator and the energy supplied to the compressor. This is why the back or sides of a refrigerator can feel warm while its interior remains cold.

[ILLUSTRATION PLACEHOLDER] Refrigeration circuit with evaporator, compressor, condenser and expansion valve; distinguish high- and low-pressure sides and show heat entering and leaving.

### Heating with a heat pump

The same principle can be used for heating. An air conditioner cools a room by moving heat outside; a reversible air conditioner can also heat the room by moving heat in the opposite direction. Even cold outside air contains thermal energy. The refrigerant can absorb some of that energy if its evaporation temperature is lower than the outside temperature.

An **electric resistance heater** converts electrical energy directly into heat. For every 1 kWh of electricity it consumes, it produces approximately 1 kWh of heat.

A **heat pump** instead uses electricity to move heat. Under favourable conditions, it might consume 1 kWh of electricity and absorb another 2 kWh of heat from outside, delivering 3 kWh of heat indoors. It has not created extra energy: it has moved energy that was already present outside.

[ILLUSTRATION PLACEHOLDER] Compare resistance heating with heat-pump heating using energy arrows; show electrical input, outside heat absorbed and heat delivered indoors.

The greater the temperature difference between the cold and warm sides, the more difficult it generally becomes to move heat between them. This is one reason heat pumps tend to be less efficient when the outside temperature falls.

See [Air conditioning](climate-control.md#air-conditioning) and [Heat pumps](climate-control.md#heat-pumps) for vehicle applications.

<span class="sources">[US Department of Energy: air conditioning](https://www.energy.gov/energysaver/air-conditioning)</span>

## Gears and gear ratios

A **gear** is a wheel with teeth around its edge. When two gears fit together, or mesh, the
teeth of one push on the teeth of the other. The two gears in the drawing turn in opposite
directions. Each full turn of the gear with 10 teeth moves the gear with 30 teeth a third of
a turn. The input makes three turns for each output turn, so the **gear ratio** is 3 to 1.

![A small gear with 10 teeth meshes with a big gear with 30 teeth. They turn in opposite directions.](img/gear-pair.svg "A gear pair with a ratio of 3 to 1.")

If the small gear spins at 3,000 rpm with 10 N·m of torque, the large one turns at 1,000 rpm
with about 30 N·m. The output turns three times slower and twists three times harder, with
the same power in an ideal gear pair. A real pair loses a little power to friction.
See [Gearbox and shifting](gearbox.md#what-a-gear-does) for how a vehicle uses this trade.

## Planetary gears

A pair of ordinary gears connects two shafts at a fixed speed ratio. A **planetary gear
set** connects three rotating members instead. It can combine power from two shafts into
one, split power from one shaft between two, or act as a fixed-ratio gear if one member
is held still.

<div class="figure-row planetary-views">
<figure>
<img src="img/planetary-parts.svg" alt="Front view of a planetary gear set. Three green planet gears mesh with the central orange sun gear and the inner teeth of the outer ring gear. The blue carrier joins the three planet pins.">
</figure>
<figure>
<img src="img/planetary-shafts.svg" alt="Isometric view of the orange sun shaft connected to the sun gear and the blue carrier shaft connected to the carrier. Three green planet gears mesh with the sun and the outer ring gear.">
</figure>
</div>

The **sun gear** sits in the middle. The **planet gears** mesh with it and with the
**ring gear**, which has teeth facing inwards. Each planet spins on a pin attached to
the **carrier**, a frame that joins the pins. When the carrier turns, the planets
travel around the sun as well as spinning on their own pins.

The sun, ring and carrier can each be connected to a shaft or drum centred on the
same axis. The side view shows the sun and carrier shafts; the ring can have its own
connection, for example through a hollow sleeve around another shaft. None of these
three members is inherently the input or the output.

### How the three speeds are related

Imagine turning the sun while holding the ring still. The planets cannot simply spin
in place: their teeth must roll along the inside of the ring. As they travel around
the sun, they carry the carrier with them. If the ring also turns, its motion changes
how quickly the planets travel around the sun.

The set in the illustration has a 30-tooth sun and a 90-tooth ring. Its carrier's
speed is a weighted average of the sun and ring speeds: the ring has three times as
many teeth, so its speed has three times as much influence.

**Carrier speed = (sun speed + 3 × ring speed) ÷ 4**

Choose which member's speed to calculate and adjust the other two. Negative speeds
mean rotation in the opposite direction.

<div class="widget" data-widget="planetary-drive" data-layout="basics"></div>

### Combining and splitting power

Suppose two motors drive the sun and ring in the same direction while the carrier
drives a load. In an ideal gear set turning at steady speeds, the torque applied to
the ring must be three times the torque applied to the sun. The gear teeth exert
forces at different distances from the central axis, giving the ring three times
the leverage. The carrier delivers the sum of the two torques.

| Member | Speed | Torque | Power |
| --- | ---: | ---: | ---: |
| Sun (input) | 2,000 rpm | 100 N·m | 20.9 kW |
| Ring (input) | 1,000 rpm | 300 N·m | 31.4 kW |
| Carrier (output) | 1,250 rpm | 400 N·m | 52.4 kW |

The two input powers add up to the output power (allowing for rounding). The
input torques cannot be chosen independently at steady speed: their proportions
are determined by the tooth counts. In practice, friction reduces the power delivered
to the load slightly.

The same mechanism can work the other way round. Drive the carrier and take power
from the sun and ring. Their torques are still in the same proportions, but the
division of power depends on how fast each turns. If one shaft stops, it can still
exert torque, but it transfers no power because it is not moving.

### Obtaining fixed gear ratios

Holding one member still leaves only one possible output speed for each input speed.
For the same gear set:

- Hold the ring and drive the sun at 4 rpm: the carrier turns at 1 rpm in the
  same direction, giving a 4:1 reduction.
- Hold the sun and drive the ring at 4 rpm: the carrier turns at 3 rpm,
  giving a 4:3 reduction.
- Hold the carrier and drive the sun at 3 rpm: the ring turns at −1 rpm,
  giving a −3:1 reverse ratio. Swapping input and output gives −1:3.
- Connect the sun and ring so they turn together: the carrier must turn at
  the same speed. This gives a 1:1 ratio, with no relative movement between the gears.

Swapping input and output in a reduction produces an overdrive: the output turns
faster than the input, but delivers less torque.

<span class="sources">[Planetary gear speed and torque relationships](https://www.sciencedirect.com/topics/engineering/planetary-gear) · [Planetary gear arrangements and ratios](https://mechanics.ju.se/MachineElements/planetary-gears.html)</span>

[Automatic gearboxes](gearbox-kinds.md#the-automatic-gearbox) use clutches and brakes
to select these arrangements. [Tractor power-split CVTs](gearbox-kinds.md#the-tractors-power-split-cvt)
and [hybrid e-CVTs](gearbox-kinds.md#the-hybrid-e-cvt) instead make use of the ability
to combine or split power while varying the relative speeds.

## Universal joints

A rigid shaft can transmit rotation between two machines, but their shafts
may not always point in the same direction. A **universal joint** connects
them while allowing the angle between them to change.

Each shaft ends in a fork-shaped fitting called a **yoke**. A rigid
cross-shaped component between the yokes has four cylindrical pins. Each
yoke holds two opposite pins in bearings. The cross itself does not bend:
each yoke can pivot around its pair of pins, like a hinge. The two hinge
axes are perpendicular to each other, so the combined movement allows
the shafts to articulate in different directions.

When one shaft turns, its yoke drives the cross, which in turn drives the
other yoke. The bearings allow the necessary pivoting motion while the
joint continues to transmit torque.

[ILLUSTRATION PENDING]

Universal joints are used in vehicle driveshafts and in the
[driveshaft connecting a tractor's PTO to an implement](implements.md#the-pto).

## Freewheeling and one-way clutches

On a bicycle, pedalling forward drives the rear wheel. Stop pedalling and the wheel can keep
rolling while the pedals stay still. The wheel **freewheels** because it can turn faster than the
part driving it. A **one-way clutch**, also called an **overrunning clutch**, locks when its two
parts try to turn one way relative to each other and releases when they try to turn the other
way. Both parts can be turning in the same direction, as when the rear wheel overtakes the
sprocket.

Some bicycle hubs use a ratchet whose pawls click over the teeth when the wheel overruns. A
**sprag clutch** uses small cam-shaped pieces between two smooth rings. The cams stand taller
across the gap when tipped one way, so they wedge and hold the rings together. Tipped the other
way, they sit lower in the gap and let the rings move past each other. Other one-way clutches
use rollers that wedge against ramps.
<span class="sources">[Formsprag's diagrams of both designs](https://www.formsprag.com/-/media/Project/Altramotion/shared/files/Literature/brand/formsprag-clutch/catalogs/mcc-p-7043-fc-en-us-web.pdf#page=6)</span>

![Two close-ups of a sprag between a fixed lower ring and an upper ring. A rightward push on the upper ring tips the sprag upright so it wedges. With leftward motion, the sprag leans over and the upper ring can move past it.](img/sprag-clutch.svg "The view flattens a short stretch of the two rings to show how a sprag tips.")

The [engine starter](engine.md#starting-changing-speed-and-stopping) uses this principle. The
starter motor drives a small gear that turns the engine. As soon as the engine fires, it can spin
that gear faster than the starter drives it. The clutch lets the gear overrun, protecting the
starter motor until the gear pulls out of mesh.
<span class="sources">[DENSO's starter overview](https://www.denso-am.eu/products/rotating-electrics)</span>

A [torque converter stator](coupling.md#let-the-stator-turn-one-way) uses the same principle with
one ring fixed. The clutch holds the stator when oil pushes it backwards and lets it turn when
the oil pushes it forwards.

## Pumps and compressors

[TODO: Explain how pumps move fluid and the relationship between pressure, flow and power.]

[TODO: Explain centrifugal and positive-displacement pumps.]

[TODO: Illustrate centrifugal, gear, gerotor, piston, diaphragm and regenerative turbine pumps, with automotive applications.]

[TODO: Explain priming, including removing trapped air from diesel fuel systems using manual or electric priming pumps, cavitation, running dry, blocked outlets and pressure relief.]

[TODO: Explain the difference between pumps and compressors.]

[TODO: Explain how some positive-displacement pumps can also operate as hydraulic motors.]

## Hydraulics

A hydraulic pump moves liquid through a system of pipes or hoses. Since oil
is nearly incompressible, it can transmit force and motion to a mechanism
some distance away. In a hydraulic cylinder, the oil acts on a piston
attached to a rod. A valve directs the oil into or out of the cylinder,
allowing the rod to move.

### Pressure and flow

Pressure determines how much force the oil exerts on a given area. A pump
supplies oil, but the pressure needed to move a piston depends on the load
resisting it. Lifting a heavily loaded trailer requires more pressure than
lifting an empty one. The flow rate (the volume of oil delivered each
second) determines how quickly a piston of a given size moves.

At the same pressure, a larger piston can push harder because the oil acts
over a larger area. But at the same flow rate, it moves more slowly because
it needs more oil for every centimetre of travel.

In a typical double-acting cylinder, oil can act on either side of the
piston. The rod occupies part of the area on one side. At the same supply
pressure and with negligible return pressure, the cylinder therefore
exerts less force when retracting than when extending. At the same flow
rate into the cylinder, it retracts faster, because the smaller chamber
area requires less oil for the same distance of travel.

A relief valve or pressure-regulating pump limits the system pressure.
If the load demands more pressure than the system can supply, the
cylinder cannot move it.

[ILLUSTRATION PENDING]

See [The hydraulic remote](implements.md#the-hydraulic-remote) for how a
tractor uses hydraulic cylinders and motors to power its implements.
