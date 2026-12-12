# Other couplings

<p class="lead">This page continues <a href="coupling.md">Clutch and torque converter</a>
with three alternatives for getting a vehicle moving.</p>

The **wet multi-plate clutch** and the **centrifugal clutch** both use
[friction](coupling.md#the-friction-clutch). One squeezes a stack of plates together,
and the other presses shoes against a drum. The **magnetic powder clutch** uses a
magnetic field to make grains of powder grip one another.

## Wet multi-plate starting clutch

A **wet multi-plate clutch** uses a stack of plates that run in oil. Every other plate
has tabs around its rim that fit into a drum driven by the engine. The plates in between
have teeth around their centre that fit onto the gearbox input hub.

As the vehicle pulls away, a piston squeezes the stack. The plates slip at first, then
grip and turn together. The oil carries away the heat from slipping.
<span class="sources">[How a hydraulic wet clutch works](https://patents.google.com/patent/US7789209B2/en)</span>

![The engine turns the drum and the orange plates. A piston presses them against the blue plates connected to the gearbox hub.](img/wet-multiplate-clutch.svg "The white marks move together once the clutch grips. The gaps are exaggerated.")

A driver can operate a wet clutch with a pedal. In the Mercedes-AMG GT Coupé, a computer
controls it. Its low rotational inertia lets the engine pick up revs quickly, but the
clutch can't multiply torque at launch the way a [torque converter](coupling.md#add-a-stator) can.
<span class="sources">[University of Kentucky on tractor clutches](https://publications.ca.uky.edu/files/4cb02po.pdf#page=34) ·
[Mercedes-AMG on the GT Coupé's starting clutch](https://media.mercedes-benz.com/en/article/a2d225e1-816a-462c-b78a-071ae23a6031)</span>

## Centrifugal clutch

On a scooter such as the Yamaha Nouvo, the engine spins a hub inside a drum connected to
the rear wheel. At idle, springs hold the **shoes** on the hub clear of the drum. Open the
throttle and the hub spins faster. Centrifugal force moves the shoes outward until they
rub against the drum and start turning the rear wheel.

Why doesn't the engine [stall](glossary.md#stall) when you stop? As you close the throttle
and brake, the hub slows down. The outward force on the shoes weakens until the springs
pull them clear of the drum. The rear wheel can now stop without dragging the engine
to a halt.
<span class="sources">[Yamaha's scooter specifications](https://global.yamaha-motor.com/news/2002/0424/nouvo.html) ·
[How a centrifugal clutch engages](https://patents.google.com/patent/US8613351B2/en)</span>

![Two end views show a drum around a spinning hub. At idle, the shoes sit clear of the drum. At higher speed they move outward against the drum.](img/centrifugal-clutch.svg "As the hub speeds up, the shoes move outward and drive the drum by friction.")

A centrifugal clutch gives scooter makers an inexpensive way to automate the clutch.
The shoes and springs do the work without sensors, a computer or a separate motor
to move the shoes. That makes stop-and-go traffic easier for the rider, who can
pull away and stop using just the throttle and brake.

The drawback is less control when pulling away. With a clutch pedal, a driver can
let the engine build up more revs before engaging the clutch on a steep hill. With a
centrifugal clutch, the springs and the weight of the shoes set the speed at which
the shoes start to grip. If the engine is still making little torque at that point,
the scooter can be slow to pull away uphill.

## Magnetic powder clutch

In the Subaru Justy ECVT, a fine magnetic powder fills the gap between the two sides of
the clutch. With the current off, the grains move past one another easily. The engine
side can turn while the gearbox side stands still.

As the car pulls away, the controller sends current through a coil. Its magnetic field
draws the grains into tiny chains across the gap. The chains resist sliding, so the
engine side pulls the gearbox side along. More current strengthens the field and lets
the clutch carry more torque.
<span class="sources">[ATRA's Subaru Justy technical bulletin](https://atracom.blob.core.windows.net/bulletins/1992/aug/atb122.pdf#page=1) ·
[How the powder forms chains](https://ntrs.nasa.gov/api/citations/19710001584/downloads/19710001584.pdf#page=21)</span>

![In a magnified section of the gap, loose grains line up in chains when the coil carries current. The blue gearbox surface then moves with the orange engine surface.](img/magnetic-powder-clutch.svg "Imagine looking at a tiny stretch of the two rims. The stripes show how fast each surface moves past you.")

**Why did Subaru use it?** In the late 1980s, Subaru wanted a compact automatic
transmission that would use less fuel in a small car. The powder clutch let the Justy's
computer control how gently or firmly the car pulled away simply by varying the current
as the driver pressed the accelerator.
<span class="sources">[Subaru's 1988 paper on the Justy transmission](https://saemobilus.sae.org/papers/ecvt-electro-continuously-variable-transmission-880481) ·
[ATRA on clutch control](https://atracom.blob.core.windows.net/bulletins/1992/aug/atb122.pdf#page=3)</span>

**What were the drawbacks?** The clutch couldn't multiply torque when starting from
rest. The Justy also needed sliding electrical contacts called **brushes** to carry
current to the spinning coil. They wore down as they rubbed against the rotating rings.
<span class="sources">[ATRA on the Justy's brushes and clutch current](https://atracom.blob.core.windows.net/bulletins/1992/aug/atb122.pdf#page=2)</span>

For the 1998 Pleo, Subaru switched to a [torque converter](coupling.md#torque-converter)
with a lock-up clutch. Subaru said the converter made starts smoother and gave the car
more pull just after setting off because it could multiply torque.
<span class="sources">[Subaru's Pleo launch announcement (Japanese)](https://www.subaru.co.jp/news/archives/98_10_12/10_09_a.html)</span>

**Where is it used today?** Machines that wind paper or wire onto rolls still use
powder clutches. As the roll grows, it takes more torque to keep the same tension.
The controller can increase the current to keep the pull steady.
<span class="sources">[Mitsubishi Electric on powder clutches for winding](https://tr-fa.mitsubishielectric.com/fa/plp/drv/electromagnetic-clutch/brake?redirect_from_legacy=1)</span>

## Related

- [Clutch and torque converter](coupling.md) explains why a vehicle needs a coupling.
- [Dual clutch](coupling.md#dual-clutch) shows how two clutches share the gears.
- [Kinds of gearbox](gearbox-kinds.md) shows where wet clutch packs also help change gears.
- [What Carlito simulates](coupling.md#what-carlito-simulates) covers the coupling settings and signals.
