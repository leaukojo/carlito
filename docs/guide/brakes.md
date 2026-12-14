[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Brakes

<p class="lead">This page explains how brakes turn speed into heat and fade when hot, the
handbrake, and a truck's retarder and air brakes.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="Disc brakes (drums at the rear of the pickups and SUVs), a handbrake on the rear">Car</span>
<span class="badge yes" title="Air brakes with spring parking brakes, plus a retarder; the trailers brake too">Truck</span>
<span class="badge yes" title="Wet disc brakes in the rear axle's oil">Tractor</span>
</div>

## Brakes turn movement into heat

Start with a **dry disc brake**, the kind on the front wheels of most cars. A caliper squeezes
a pad against each face of a disc that turns with the wheel. The rubbing slows the wheel and
heats the pads and disc. The road pushes backwards on the tyre to slow the car.

Take the 1,000 kg car at 100 km/h from [Energy of motion](mechanical-basics.md#energy-of-motion).
Putting all 400,000 J into 10 kg of steel would warm it by about 80 °C. At twice the speed,
the car has four times as much energy to shed. Braking at the same force removes
the same amount of energy per metre, so the car also needs about four times the braking distance.

### Brake hardware

- A **drum brake** uses two curved shoes that push out against the inside of a drum. The drum
  turns with the wheel and encloses the parts that rub, so they get less cooling airflow than an
  exposed disc. Trucks can use either drums or discs.
  <span class="sources">[FMCSA on drum and disc brakes](https://www.fmcsa.dot.gov/carrier-safety/carrier-safety-resources/motorcoach-brake-systems-and-safety-technologies)</span>
- **Racing pads** still squeeze a dry disc. Some pad compounds keep their friction at the higher
  temperatures reached when a racing car brakes hard lap after lap.
  <span class="sources">[Brembo racing pad compounds](https://www.brembo.com/en/solutions/for-your-car/rb-pads?sc_lang=en)</span>
- A **wet multi-disc brake**, as used on some farm tractors, squeezes a stack of discs inside a
  housing. The discs that turn with the axle rub against plates held by the housing. Oil bathes
  the stack and carries heat away from it.
  <span class="sources">[John Deere axle manual](https://studylib.net/doc/27689055/john-deer--jdaxles-700-series) ·
  [Coalinga College tractor brake guide](https://workforce.libretexts.org/Courses/Coalinga_College/Tractor_Operations_(AG14)/03:_Tractor_Drive_Control_and_Auxiliary_Systems/3.12:_Brake_Systems-_Controlling_Momentum)</span>

![Four drawings show pads squeezing a dry disc, curved shoes pushing out inside a drum, the friction layer on a racing pad, and axle discs clamping against fixed plates in an oil-filled housing.](img/brake-hardware.svg "The surfaces that rub in disc and drum brakes.")

<details><summary>Photos of disc and drum brakes</summary>

<div class="figure-row">
<figure>
<img src="img/brake-disc-caliper.jpg" alt="A car's front disc brake with the wheel removed. A flat metal disc sits on the hub, and a caliper straddles its edge.">
<figcaption>A disc brake with the wheel off. Photo: Riley from Christchurch, New Zealand, CC BY 2.0, <a href="https://commons.wikimedia.org/wiki/File:Alarm_bells!_(25681917701).jpg">Wikimedia Commons</a>.</figcaption>
</figure>
<figure>
<img src="img/drum-brake-shoes-backplate.jpg" alt="A mechanic lying beside a jacked-up wheel hub with the brake drum removed. Two curved shoes and their return springs sit on the round backing plate.">
<figcaption>A drum brake with the drum off. Photo: Theo van Haren Noman / Anefo, CC0, <a href="https://commons.wikimedia.org/wiki/File:Automontage_Fordgarage,_Bestanddeelnr_901-0686.jpg">Wikimedia Commons</a>.</figcaption>
</figure>
</div>

</details>

### The tyre grip limit

Brakes apply [torque](mechanical-basics.md#torque) to resist wheel rotation. Healthy brakes can
usually ask for more force than the tyres can deliver, even on a dry road. The limit at each
tyre is about its load times μ, the [coefficient of friction](tyres.md#the-coefficient-of-friction).
Once the tyres reach their grip limit, pressing harder tends to lock the wheels or make ABS step
in (see [the forces in an emergency stop](forces.md#example-emergency-stop)).

This is why road vehicles rarely brake at much more than 1 [g](glossary.md#units): with a μ of
about 1, the tyres cannot pull the vehicle back by more than about its own weight. On ice, with a
μ of about 0.1 (for example), the limit is about a tenth of that, however good the brakes.

### Front and rear

When a car brakes, [weight transfer](weight-transfer.md#why-weight-moves) gives the front tyres
more grip and the rear tyres less. The split of braking force is called
[brake bias](glossary.md#brake-bias), and it usually favours the front.

In a hard stop without ABS, a locked tyre skids and loses most of its sideways grip.
If the front wheels lock first in a bend, the steering loses its effect and the car runs wide.
If the rear wheels lock first, the front tyres still pull the nose into the bend, while
the tail slides out and the car can spin. This is why keeping the rear wheels from locking
first helps the car stay stable.
[Understeer and oversteer](understeer.md#which-end-lets-go-first).
<span class="sources">[Brake force distribution study](https://ietresearch.onlinelibrary.wiley.com/doi/full/10.1049/iet-est.2019.0039)</span>

On some pickups, a **load-sensing proportioning valve** uses a linkage to the rear axle to
read the height of the rear suspension. Cargo compresses the springs and moves the linkage
so the valve allows higher rear brake pressure than it does with an empty bed.
<span class="sources">[Lexus technical training on load-sensing valves](https://gt4.mwp.id.au/Toyota%20Manuals/Mechanics%20Training/Toyota%20-%20Brakes%20-%2008%20Hydraulic%20Control.pdf#page=9)</span>

**Electronic brake-force distribution** uses wheel-speed sensors and the valves in the
[ABS](driver-aids.md#abs) unit. If the rear wheels start slowing too much relative to the
fronts, the controller can hold or reduce rear pressure while front pressure rises. A loaded
rear axle can do more braking before it reaches that point.
<span class="sources">[Continental's description of electronic brake-force distribution](https://patents.google.com/patent/US7322660B2/en)</span>

![Two cars entering the same left bend, marked by dotted lines. With its front wheels locked, the first car travels nearly straight. With its rear wheels locked, the second car points more into the bend as its tail slides out.](img/brake-axle-lock.svg "Which wheels lock first changes how the car slides.")

### The pedal

In a typical hydraulic system, pressing the pedal builds brake pressure. Pressing harder
builds more, and the booster adds force to help your foot. The pedal and booster determine
how much pressure builds for a given pedal position. How quickly the car then slows also
depends on its mass and how much grip the tyres have.
<span class="sources">[Bosch's guide to brake boost and pedal feel](https://www.bosch-mobility.com/en/solutions/braking-systems/ibooster/)</span>

## The handbrake

The [handbrake](glossary.md#handbrake) holds the vehicle still when parked, including on a slope.
A conventional cable lever usually works the rear wheels only. It pulls on the brakes
mechanically, outside the hydraulic circuit that [ABS](driver-aids.md#abs) controls.
<span class="sources">[HELLA's guide to handbrake cables](https://www.hella.com/techworld/uk/technical/brakes/brake-line-and-hand-brake-cables/)</span>

The handbrake holds by friction. With enough engine force, a front-wheel-drive car can pull
itself forward on its front tyres and drag the braked rears.

A **handbrake turn** uses that rear-wheel slide to swing the tail out and rotate the car
sharply. Some drift drivers use a brief handbrake pull to start a **drift**, a controlled
slide. Once the lever is released, throttle keeps the driven rear tyres slipping and steering
controls the car's angle. Some competition cars use a separate hydraulic handbrake.
<span class="sources">[Formula DRIFT's guide to competition hardware](https://news.formulad.com/2019/fd-news/10-car-mods-used-for-professional-drifting/) ·
[Engineering survey of drift entry and sustained slides](https://www.mdpi.com/2673-9909/5/2/33)</span>

<figure>
<img src="img/car-oversteer-wet.jpg" alt="A car drifting on a wet track with its tail swung out and its body angled away from its path">
<figcaption>A drift demonstration on a wet track. Photo: Raimond Spekking, CC BY-SA 4.0, <a href="https://commons.wikimedia.org/wiki/File:Mercedes_AMG_CLS_55_-_Demonstration_of_drifting_1b.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

## One brake, two ways to apply it

On many cars, the pedal and the handbrake lever use the same rear pads. The pedal sends fluid
pressure to a piston in the caliper. The lever pulls a steel cable that moves the piston
through a mechanical linkage. If the pedal heats the pads and disc, the handbrake uses the
same hot surfaces. A truck can share its wheel brakes in much the same way, with air pressure
for the pedal and a spring for parking.
<span class="sources">[ATE's combined-caliper diagram](https://www.ate-brakes.com/media/1759/ate_svb15.pdf#page=12)</span>

A cable provides a simple mechanical route that works independently of the foot brake.
The lever pulls progressively, and its ratchet clicks into place to hold the pull after
you let go. The assisted foot brake gives finer control while moving and works all four wheels.
<span class="sources">[U.S. light-vehicle brake standard, parking brake requirements](https://www.govinfo.gov/content/pkg/CFR-2024-title49-vol6/xhtml/CFR-2024-title49-vol6-sec571-135.html)</span>

![A rear disc brake seen edge on. A solid fluid line from the pedal and a dashed cable from the handbrake lever both reach the caliper. The caliper holds orange pads on both sides of the grey disc.](img/brake-two-ways.svg "The pedal's fluid and the lever's cable act on one brake.")

<details><summary>When the handbrake has its own brake</summary>

Some cars use a **drum-in-hat** parking brake. The raised centre of the rear disc forms a small
drum. The foot brake clamps pads around the outer disc, and the parking brake spreads a
separate pair of shoes inside the drum. The foot brake makes heat at the outer disc. Some
of that heat can reach the parking shoes through the metal the two brakes share.
<span class="sources">[ATE's drum-in-hat diagram](https://www.ate-brakes.com/media/1759/ate_svb15.pdf#page=13)</span>

![A rear brake from the side with the centre opened to show two curved parking shoes. The foot brake caliper grips the outer disc while the parking shoes push outward against the inside wall of the central drum.](img/brake-drum-in-hat.svg "The parking shoes sit inside the centre of the rear disc.")

Another layout mounts a second, smaller caliper with its own pads on the rear disc just for
parking.
<span class="sources">[Wilwood's two-caliper layout](https://www.wilwood.com/PDF/Flyers/fl572.pdf#page=2)</span>

</details>

## Heat and fade

### Where the energy goes

In a firm stop on level ground using friction brakes alone, most of the energy goes straight
into the wheel brakes. The tyres transmit the force that slows the vehicle. With ideal, lossless rolling,
the contact point is momentarily still against the road, so that force produces no tyre heat.
Real tyres warm even while coasting. The rubber flexes where it meets the road and gives back
only part of the energy as it springs back. That loss is part of rolling resistance.
<span class="sources">[OpenStax on rolling motion](https://openstax.org/books/university-physics-volume-1/pages/11-1-rolling-motion) ·
[National Academies on tyre rolling resistance](https://www.nationalacademies.org/read/11620/chapter/5)</span>

Under hard braking the wheel turns more slowly than it would in pure rolling. This
[braking slip](slip.md#slip-ratio-along-the-wheel) puts more heat into the tyre and road. Once
a wheel locks, its disc or drum stops turning. The rubbing surfaces of that brake stop producing
heat while the skidding tyre and road take that wheel's share of the braking energy. Other wheels
can still turn and heat their brakes.
<span class="sources">[Study of tyre energy losses under braking](https://link.springer.com/article/10.1007/s11012-025-01983-7)</span>

Air drag also takes energy, especially at high speed. In a gentle slowdown, drag and rolling
resistance can account for more of the energy because the brakes do less work per metre. With
[engine braking](engine.md#engine-braking) or a [retarder](#the-retarder), some of the energy
heats the engine or the retarder's cooling system. With regenerative braking, some goes back
into the battery and some warms the electrical system. A full or cold battery may accept less,
so the wheel brakes may have more work to do.
<span class="sources">[Tesla Model 3 owner's manual on regenerative braking](https://www.tesla.com/ownersmanual/model3/en_us/GUID-3DFFB071-C0F6-474D-8A45-17BE1A006365.html)</span>

<div class="widget" data-widget="brake-energy-split"></div>

<div class="widget-limits" hidden>

Each case shows where 100 kJ goes, with example shares for air drag, rolling resistance and any
auxiliary brake. All braking wheels use the same slip, and wheel inertia is ignored. Of the energy
left after air drag, the slip fraction goes to tyre and road scrub. Rolling losses fall with wheel
speed in this model. Regeneration combines stored energy and electrical losses. These are
illustrative energy balances. They do not predict stopping distance or brake temperature.

</div>

### What fade changes

Air flowing past a hot brake carries heat away. Cooling takes time. With closely spaced stops or
minutes of continuous braking, heat can build up faster than the brake can shed it.

A hot lining can lose friction, so the same pedal pressure produces less braking torque. This
loss is called [brake fade](glossary.md#brake-fade). On drum brakes, the metal drum can also
expand away from the shoes, reducing their effective grip. Braking can recover as the hardware
cools, although severe overheating can damage it.
<span class="sources">[California Commercial Driver Handbook, §5.4.5](https://www.dmv.ca.gov/portal/file/california-commercial-driver-handbook-pdf/#page=112)</span>

Fade reduces the **maximum torque** the brake can deliver. If the hot brakes can still make the
tyres reach their grip limit, the shortest braking distance stays about the same. Once the
brakes fall below that limit, even full pedal leaves some grip unused. The vehicle slows less
and needs more distance to stop.

<details><summary>Example with a tyre grip limit of 8 kN</summary>

Suppose cold brakes can deliver 12 kN of force at the tyres. The road can take 8 kN, so 8 kN
sets the limit. If the hot brakes can still deliver 10 kN, you can still reach 8 kN. If they
fade to 6 kN, the best you can get is 6 kN. From the same speed, that means about a third more
braking distance (8 ÷ 6), assuming constant force and ignoring air drag.

</details>

![A graph shows the maximum brake torque as a share of cold torque, with a separate curve for drums, road disc pads, racing pads and wet discs. Each curve drops as temperature rises past its fade threshold.](img/brake-fade.svg "Example fade curves from Carlito, with cold brake torque set to 1.")
<!-- BrakeThermal PAD, RACE, DRUM, WET curves -->

### Long descents

A vehicle going downhill at steady speed loses height without losing speed, so the energy
released by gravity must go somewhere. Drag, rolling resistance and any auxiliary braking take
their shares. The wheel brakes turn the rest into heat for as long as they are applied
([see the forces](forces.md#example-truck-downhill)).

<div class="formula"><math display="block">
  <mtext>Energy gained</mtext><mo>=</mo><mtext>mass</mtext><mo>×</mo><mi>g</mi><mo>×</mo>
  <mtext>height lost</mtext>
</math></div>

Here *g* is the strength of gravity, about 10 N/kg.

For a loaded truck descending 500 m, the calculation is

<div class="formula"><math display="block">
  <mrow><mn>40,000</mn><mtext> kg</mtext></mrow><mo>×</mo><mrow><mn>10</mn><mtext> N/kg</mtext></mrow>
  <mo>×</mo><mrow><mn>500</mn><mtext> m</mtext></mrow><mo>=</mo><mrow><mn>200</mn><mtext> MJ</mtext></mrow>
</math></div>

<details><summary>Compare the descent with a stop from 90 km/h</summary>

For the same truck, the energy of one stop from 90 km/h (25 m/s) is

<div class="formula"><math display="block">
  <mfrac><mn>1</mn><mn>2</mn></mfrac><mo>×</mo><mrow><mn>40,000</mn><mtext> kg</mtext></mrow><mo>×</mo>
  <msup><mrow><mo>(</mo><mrow><mn>25</mn><mtext> m/s</mtext></mrow><mo>)</mo></mrow><mn>2</mn></msup>
  <mo>=</mo><mrow><mn>12.5</mn><mtext> MJ</mtext></mrow>
</math></div>

That makes the descent equivalent to 16 such stops.

</details>

Modern passenger cars can still fade on a long descent. Vented discs help shed heat, and some
cars can compensate for early fade by adding brake pressure. The brakes can still overheat if
the driver holds the pedal down for long enough. In a combustion car, a lower gear gives more
engine braking and reduces the heat the wheel brakes have to handle.
<span class="sources">[Brembo on disc ventilation](https://www.brembo.com/en/news-archive/ford-car-braking-solutions) ·
[Hyundai Tucson owner's manual on descents](https://ownersmanual.hyundai.com/full_webhelp/NX4/2025/en_GN/idb86669fc73d.html) ·
[Tesla Model 3 owner's manual on hydraulic fade compensation](https://www.tesla.com/ownersmanual/model3/en_us/GUID-3DFFB071-C0F6-474D-8A45-17BE1A006365.html)</span>

A loaded semi can still overheat its brakes too. Air disc brakes handle repeated braking heat
better than drums, whose expansion adds to fade. A suitable low gear increases the braking
effect of the engine, and a retarder can take more of the load where fitted. The pedal brakes
then have more capacity for slowing the truck when needed.
<span class="sources">[Bendix on air disc heat management](https://www.bendix.com/media/en/2025/releases/bendix-tech-tips-getting-the-most-from-your-air-disc-brakes.pdf) ·
[California Commercial Driver Handbook, §5.4.6](https://www.dmv.ca.gov/portal/file/california-commercial-driver-handbook-pdf/#page=112)</span>

<details><summary>Other ways a truck loses speed</summary>

- **Exhaust brakes.** Some trucks restrict the exhaust flow, so the engine has to work harder to
  push the gas out. This increases engine braking.
  <span class="sources">[Pacbrake on exhaust brake operation](https://pacbrakeoem.com/products/brakes/fixed-orifice-exhaust-brakes/operation/)</span>
- **Runaway truck ramps.** On some mountain roads, a steep gravel bed rises beside the road.
  The loose gravel and the slope slow a truck that enters after losing braking power.
  <span class="sources">[Federal Highway Administration on truck escape ramps](https://safety.fhwa.dot.gov/cmv_rtc/cmv_rtc.pdf#page=25)</span>

</details>

### Repeated stops

<div class="widget" data-widget="brake-energy"></div>

<div class="widget-limits" hidden>

The vehicles are the simulator's `sedan`, `race`, `garbage-truck` and `tractor-kenney`, with
their own brake split, the heat each brake holds and its kind of brake. All the energy of motion
goes into the brakes in proportion to the front and rear brake forces. The model ignores cooling
between stops and treats each brake as one lump of metal at one temperature. For the tractor,
that temperature is the temperature of the oil its brakes sit in. Masses above each vehicle's
own are for exploring.
<!-- widgets/brake-energy.js: brake_bias_front, brake_heat_capacity(_rear), brake_fade_curve(_rear) of each spec; BrakeThermal curves -->

</div>

### The handbrake on a hot brake

When the handbrake shares the rear brakes, it applies the same hot pads or shoes. Its ability to
hold the vehicle can suffer too. Commercial driver guidance warns that applying the parking
brakes when they are very hot can damage them.
<span class="sources">[Oregon Commercial Driver Manual](https://www.oregon.gov/odot/DMV/Pages/Online_CDL_Manual_2/Section_5.aspx)</span>

Brake fluid can also boil on a long descent. A pedal normally pushes on nearly incompressible
fluid, which carries the pressure to the brakes. Vapour bubbles compress, so the pedal can feel
soft or sink while the brakes apply less force. A cable handbrake bypasses the fluid, but its
holding force still depends on the condition of the pads or shoes it applies.
<span class="sources">[Brembo on brake fluid and vapour lock](https://www.brembo.com/en/solutions/for-your-car/brake-fluid-car)</span>

<details><summary>What happens if you select Park while moving?</summary>

A [park pawl](holding.md#the-park-pawl) is a metal catch that drops into a toothed wheel on the
driveline to hold the vehicle after it stops. The catch carries the load through metal teeth, so
lining fade does not affect it. In a mechanically selected system, the catch can bounce over the
spinning teeth. If it does engage while the vehicle is moving, it locks the driveline abruptly and
the shock can damage the transmission.
<span class="sources">[Honda parking lock study](https://www.jstage.jst.go.jp/article/hondatechnicalreview/18/1/18_2006_18_1_20/_supplement/_download/18_2006_18_1_20_1.pdf#page=4) ·
[Honda transmission manual](https://techinfo.honda.com/rjanisis/pubs/OM/PR9898/PR9898O00132A.pdf#page=7)</span> ·
[Park pawl diagram](gearbox-kinds.md#the-parking-pawl)

On a shift-by-wire vehicle, pressing P sends a request to the controller. The controller can
refuse it while the vehicle is moving. Some Hondas, for example, ask the driver to stop first.
<span class="sources">[Honda owner's manual](https://techinfo.honda.com/rjanisis/pubs/OM/AH/BT6N1919OM/enu/BT6N1919OM.PDF#page=89)</span>

Some Park buttons also have a separate emergency function. On the Tesla Model 3, holding Park
while driving commands the wheel brakes to slow the car.
<span class="sources">[Tesla Model 3 owner's manual](https://www.tesla.com/ownersmanual/model3/en_us/GUID-3DFFB071-C0F6-474D-8A45-17BE1A006365.html)</span>

</details>

## The retarder

A [retarder](glossary.md#retarder) is an extra brake in a truck's driveline that takes work off
the wheel brakes on long descents. In a common oil-filled design, two bladed wheels face one
another. The **rotor** turns with the driveline and throws oil outwards. The fixed **stator**
slows the oil and sends it back towards the rotor. Pushing the oil around that loop resists the
driveline's rotation. The oil heats up and the truck's cooling system takes that heat away.
<span class="sources">[Driventic's retarder cutaway and operation](https://www.driventic.com/products/truck/retarder)</span>

Brake torque depends on rotor speed and how much oil is in the chamber. Torque falls as the
rotor slows, so the wheel brakes finish the stop. The retarder acts through the driven wheels.
On a semi, that means the heavy trailer still pushes on the tractor unit.
<span class="sources">[Driventic on retarder torque](https://www.driventic.com/products/truck/retarder)</span> ·
[Towing and trailer brakes](towing.md#trailer-brakes)

![In a cutaway of an oil retarder, the rotor on the driveline faces the stator fixed to the housing. Oil flows out through the rotor and back through the stator. The truck's cooling system removes heat from the oil.](img/oil-retarder.svg "Oil circulates between the rotating and fixed blades.")

## Air and spring brakes

Big trucks brake with air pressure. Air suits trucks for two reasons: a compressed-air system can
give a lot of force, and a trailer can be joined to it with a simple hose. A compressor driven by
the engine fills tanks (usually one for each brake circuit), and the brake pedal lets that air into
the brakes. Each press draws some air out. Holding the pedal down costs nothing more, but pumping
it drains the tanks faster than the compressor refills them.

A truck's parking brakes are [spring brakes](glossary.md#spring-brake): strong springs that put
the brakes on, held off by air. This makes them fail-safe. Why? Because the brakes are on unless
air pushes the springs back, a pipe that breaks or a compressor that stops leaves the truck braked
and not free to roll. A warning comes on when the air is low, and if it keeps falling, the springs
apply the brakes and stop the truck.

![A brake chamber cut open. A coil spring on the left pushes a piston and rod out to the right, towards the brake. Air let in through a port on top fills the chamber on the right and pushes the piston back against the spring.](img/air-brake-chamber.svg "A spring brake chamber, cut open.")

## What Carlito simulates

The parameters the simulator uses for this, and where each is set, are listed in
[How the simulation works](simulation.md#brakes):

- **Simulation-wide**:
  - [Pedal shape](simulation.md#pedal-shape) (`BRAKE_HALF_PEDAL_G`)
  - [Fade curves](simulation.md#fade-curves)
- **Per vehicle**:
  - [Brake torque](simulation.md#brake-torque) (`brake_torque`)
  - [Front and rear split](simulation.md#front-and-rear-split) (`brake_bias_front`)
  - [Brakes on the front axle](simulation.md#brakes-on-the-front-axle)
    (`brake_engages_front_axle`)
  - [Handbrake](simulation.md#handbrake) (`handbrake_torque`)
  - [Brake heat](simulation.md#brake-heat) (`brake_heat_capacity`, `brake_cooling_g0`,
    `brake_cooling_g1`, `brake_emissivity`, `brake_radiating_area`, `brake_fade_curve`, and their
    `_rear` versions)
  - [Retarder](simulation.md#retarder) (`retarder_equipped`, `retarder_rating_nm`)

<details><summary>Simplification list</summary>

- **One lump of metal per brake.** The heat in is the braking torque times how fast the wheel
  turns; the air takes it away in proportion to how much hotter than the air the brake is, more
  the faster the vehicle moves, and a disc also radiates heat, which counts most when very hot.
  This is a simple model.
  <!-- RayWheel.heat_brake; BrakeThermal.loss_w: (g0 + g1 * speed) * (T - ambient) + emissivity * sigma * A_r * (T^4 - ambient^4); drums: emissivity 0 -->
- **One pedal shape.** On every vehicle, half the pedal asks for about half a g.
  <!-- WheelDrive.brake_application, BRAKE_HALF_PEDAL_G 0.5 -->
- **Fixed fade curves**, one for each kind of brake (the ones drawn above).
- **Parking figures are for cold brakes**, such as the slope the law requires.
- **No air pipes, valves or leaks**: two tanks that fill and empty, with the warning at 5 bar and
  the spring brakes at 3.
  <!-- contract air_primary warn 5.0; TruckTelemetry.AIR_SPRING_BRAKE_BAR 3 bar -->
- **No adjustable brake bias**, and no proportioning valve that changes the split with load.
- **No brake wear or failure** apart from the air running out on a truck.
- **No exhaust brake.** The trucks' auxiliary brake is the retarder.
- **No smoke or glowing discs**: brake heat shows only in the numbers.
- **No fluid fade.** There is no brake fluid, so no soft pedal, and the handbrake never outlasts
  the foot brake.
- **No separate handbrake shoes.** The handbrake always shares the foot brake's lining.
- **No shrinking disc.** A disc clamped while hot shrinks as it cools, which can loosen a parked
  caliper's grip. The simulation does not model it.

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `brake` | in | % | The foot brake. Half pedal is about half a g; full pedal is the whole hardware. |
| `handbrake` | in | flag | The parking brake: the rear wheels, or a truck's spring brakes. It fades with its brake. |
| `brake_temp` | out | °C | The hottest friction brake on the vehicle, from the heat model. Its warning, 260 °C, is late for a drum and early for a disc. |
| `retarder` | in | % | The retarder request (Truck). |
| `retarder_state` | out | % | The retarder's torque as actually applied, after it fades at low speed (Truck). |
| `air_primary`, `air_secondary` | out | bar | The two brake tanks. Warning at 5 bar; the spring brakes apply below 3 (Truck). |
| `brakeLamp` | in | flag | The stop lamps, set by sloppyCAN (Car, truck, tractor). |
| `status` | out | bitfield | Bit 5 is the handbrake. |
<!-- contract/carlito_contract.json: brake, handbrake, brake_temp (warn 260), retarder, retarder_state, air_primary / air_secondary (warn 5.0), brakeLamp, status bit 5 -->

## Scenarios

- [Emergency stop](forces.md#example-emergency-stop): the tyres set the limit.
- [Full truck braking down a hill](forces.md#example-truck-downhill): the brakes work all the way down.
- [Parked on a hill](forces.md#example-parked-on-a-hill): the brakes hold against the slope.

## Related

- [Glossary](glossary.md): every term on this page.
- [Slip and the grip curve](slip.md): why the tyre, not the brake, usually sets the stopping distance.
- [ABS, traction and stability control](driver-aids.md): the systems that work the brakes for the driver.
- [Holding still](holding.md): the handbrake, the park pawl and the other ways a vehicle stays put.
- [Towing](towing.md): how a trailer's brakes share the stop.
