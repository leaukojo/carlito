# The engine

<p class="lead">This page explains how petrol and diesel engines work and what happens
when you press the accelerator.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="Petrol in most cars and vans, diesel in heavy vans">Car</span>
<span class="badge yes" title="Diesel">Truck</span>
<span class="badge yes" title="Diesel">Tractor</span>
</div>

## What's an engine

Petrol and diesel engines burn fuel with air. Some of that energy keeps the engine's
output shaft turning. Much of the rest leaves as heat. The [gearbox](gearbox.md) carries
the engine's power to the wheels.

![Fuel and air enter from the left. The engine turns a shaft to the right, and wavy lines show heat leaving at the upper right.](img/engine-overview.svg "The engine turns a shaft and gives off heat (mostly from burning fuel, with some from friction).")

<span id="units"></span><span id="torque-and-rpm"></span>

- [Torque](mechanical-basics.md#torque) tells you how hard the engine twists its output
  shaft. It’s measured in newton-metres (N·m).
- [RPM](mechanical-basics.md#rotational-speed) stands for revolutions per minute. At
  1,200 rpm, the shaft makes 1,200 full turns in a minute, or 20 every second.
- [Power](mechanical-basics.md#power-from-a-turning-shaft) is how fast the engine
  delivers energy through the shaft. It equals torque multiplied by the shaft’s
  rotational speed.

<span id="inside-the-engine"></span><span id="the-four-stroke-cycle"></span><span id="the-cylinder-and-the-four-stroke-cycle"></span>

## The basic element of the engine

Fuel burns in a round chamber called a **cylinder**. The hot gas pushes a **piston** down,
and a connecting rod turns that straight-line push into rotation at the crankshaft.

The illustration below shows a four-stroke engine. Drag the slider to see how it
turns the crankshaft through four phases.

<div class="widget" data-widget="engine-cycle"></div>

The inlet valve lets fresh air into the cylinder, and the exhaust valve lets burnt gases
out. See [the camshaft](#the-camshaft) for how they open and close, and
[the timing drive](#the-timing-drive) for how the engine keeps them in step with the piston.

<details id="how-many-cylinders-do-real-vehicles-have"><summary>How many cylinders do real vehicles have?</summary>

Each cylinder gives one push every two turns. Adding cylinders gives the crankshaft
more pushes in those same two turns. If the pushes are evenly spaced, a two-cylinder
engine gets a push every 360°, a four-cylinder engine every 180°, and a six-cylinder
engine every 120°. Some engines space their pushes unevenly.

| Cylinders | Real examples | Gap between evenly spaced pushes |
| --- | --- | --- |
| 2 | [Fiat 500 TwinAir](https://www.media.stellantis.com/em-en/fiat/press/fiat-500-and-500c-with-the-revolutionary-twinair-85-hp-two-cylinder-engine) city car | 360° |
| 3 | [Toyota GR Yaris](https://newsroom.toyota.eu/world-debut-of-the-new-toyota-gr-yaris-at-the-2024-tokyo-auto-salon/) car or [John Deere 1025R](https://www.deere.com/assets/pdfs/region-4/industries/government-and-military-sales/contracts/price-pages/commercial/Tractors_1000-4000_CUTs_EDITED_01Aug2023.pdf#page=21) compact tractor | 240° |
| 4 | [Toyota Corolla 2.0](https://pressroom.toyota.com/let-the-good-times-keep-on-rolling-in-the-2025-toyota-corolla/) car or [John Deere 6110M](https://www.deere.com/assets/pdfs/region-1/products/tractors/4p-tractor-6m-eng.pdf#page=4) farm tractor | 180° |
| 6 | [Volvo D13](https://www.volvotrucks.us/trucks/powertrain/2027-epa-powertrain/) heavy-truck engine or [John Deere 6175M](https://www.deere.com/assets/pdfs/region-1/products/tractors/4p-tractor-6m-eng.pdf#page=4) farm tractor | 120° |
| 8 | [Ford F-150 with the 5.0-litre V8](https://www.ford.com/trucks/f150/models/xlt/) pickup | 90° |
| 12 | [Ferrari 12Cilindri](https://www.ferrari.com/content/dam/ferrari-fcom/old/pdf/CS_Ferrari_12Cilindri_gbr.pdf) sports car | 60° |
| 16 | [Bugatti Chiron](https://newsroom.bugatti.com/en/press-releases/bugatti-w16-engine-the-last-of-its-kind) sports car | 45° |

</details>

<details id="engine-displacement"><summary>Engine displacement: how engine size is measured</summary>

Engine size is commonly expressed in cubic centimetres (cc) for motorcycles and smaller engines, and in litres (L) for cars and larger engines. Both units measure the engine's **[displacement](glossary.md#engine-displacement)**: the total volume swept by all its pistons as they move from the top to the bottom of their cylinders.

One litre equals 1,000 cc.

| Vehicle | Typical displacement |
|---|---:|
| Small motorcycle | 125 cc |
| Small city car | 1,000 cc (1 L) |
| Family car | 2,000 cc (2 L) |
| American V8 pickup | 5,000 cc (5 L) |
| Heavy truck | 13,000 cc (13 L) |

In a 2.0-litre four-cylinder engine, each piston sweeps a volume of 500 cc.

Larger cylinders, longer piston strokes or more cylinders can increase displacement. A larger displacement generally allows an engine to take in more air, burn more fuel and produce more torque.

However, displacement alone does not determine power. A [turbocharger](glossary.md#turbocharger) can force more air into smaller cylinders, allowing a smaller engine to produce as much power as a larger one.

</details>

<details id="what-about-two-stroke-engines"><summary>What about two-stroke engines?</summary>

Some small engines, like the ones in many chainsaws, finish the cycle in one trip down
and one trip up. In a typical two-stroke petrol engine, fresh air and fuel come in while
burned gas leaves near the bottom of the downstroke. That gives one power stroke per
turn of the crankshaft. The illustration above shows the four-stroke cycle, which is
common in cars, trucks and tractors.

</details>

When combustion fails to occur correctly in a cylinder, it is called a
**[misfire](glossary.md#misfire)**. The cylinder produces little or no useful torque
during that cycle. Repeated misfires can cause irregular engine speed, vibration,
loss of power and increased emissions. Possible causes include a faulty spark plug,
incorrect fuel delivery or insufficient compression.

The type and grade of fuel an engine uses influence its design, power and fuel efficiency. See [Types of fuel](fuel.md#types-of-fuel).

<details id="knock"><summary>What is engine knock?</summary>

In a petrol engine, the spark ignites the air–fuel mixture near the spark plug. As the flame spreads through the combustion chamber, the mixture burns progressively, producing a smooth rise in pressure that pushes the piston down.

Under certain conditions, the pressure and temperature become high enough to cause the remaining mixture to ignite spontaneously before the flame reaches it. This sudden release of energy disrupts the normal pressure rise and generates intense pressure waves inside the cylinder. The resulting metallic sound is known as **[knock](glossary.md#knock)**. Severe or prolonged knocking can damage the engine.

See [Petrol grades and octane](fuel.md#petrol-grades-and-octane) for how fuel affects the risk of knock.

</details>

<span id="starting-changing-speed-and-stopping"></span>

## Starting

When you start the engine, the battery powers a small electric **[starter motor](auxiliary.md#battery-and-alternator)**
(it makes the whirring sound you hear before the engine catches, especially in older cars).
It turns the crankshaft and pushes the pistons through their first compression strokes.
On a cold morning, the battery gives less power and thicker oil makes the engine harder to turn,
so the car can struggle to start. That's also why a car with a flat battery cannot start its
engine anymore.
Once the engine can keep itself turning by burning fuel, the starter switches off.

<span id="idle-and-the-key"></span>

## Idling

[Idle](glossary.md#idle) is the slow speed the engine tries to hold while you’re stopped
with your foot off the accelerator. The maker sets a target RPM high enough for the
engine to run smoothly and low enough to save fuel. If the target is too low, the engine
may shake or stall when it has to work a little harder. Many engines idle a little faster
until they warm up.

**Idle control** keeps the engine near that target. The engine’s computer watches the
RPM with sensors. If it drops, the computer asks for more torque. If it rises, the
computer asks for less (even if you do not touch the pedal).

At a steady idle, the engine makes just enough torque to overcome its own friction and
run whatever it’s driving. Even with nothing else to drive, it still burns fuel to
overcome friction, move air and pump oil. Much of that fuel’s energy leaves as heat in
the exhaust or through the [cooling system](cooling.md). See [Fuel](fuel.md#idling-and-driving) for a comparison with driving. An ideal shaft with no load or friction
would need no power to keep spinning.

Some commercial trucks use a higher working engine speed while stationary to supply
power to their equipment through a [PTO](implements.md#ptos-on-trucks).

<details id="how-did-older-cars-idle"><summary>How did older cars idle?</summary>

**Petrol**

Many older petrol cars set idle with a screw that holds the throttle slightly open.
Some have a device that opens the throttle a little farther when the air conditioning
comes on, so the extra load doesn’t make the engine slow down as much.

![A screw rests against the throttle arm and holds the throttle flap slightly open. A small amount of air passes through the gap.](img/idle-screw.svg "The idle screw leaves a small opening for air.")

<span class="sources">[Idle settings in a 1984 Chevrolet service manual](https://charm.li/Chevrolet/1984/Camaro%20V8-305%205.0L%20VIN%20H%204-bbl/Repair%20and%20Diagnosis/Powertrain%20Management/Fuel%20Delivery%20and%20Air%20Induction/Idle%20Speed/Adjustments/Idle%20Speed/)</span>

**Diesel**

Many older diesels use a mechanical **governor** to hold idle speed. The engine spins
a pair of weights. If RPM drops, a spring moves the weights inward and a linkage makes
the injection pump give the engine more fuel. If RPM rises, the weights swing farther
out and the linkage cuts back the fuel. This helps the engine stay near its idle speed
as the load changes.

![When RPM falls, the spring moves the spinning weights inward and the injection pump supplies more fuel. When RPM rises, the weights swing outward and the pump supplies less fuel.](img/mechanical-governor.svg "A mechanical governor adjusts the fuel when engine speed changes.")

<span class="sources">[How a governor works in the U.S. Department of Energy handbook](https://www.energy.gov/sites/default/files/2026-04/DOE-HDBK-1018-93_VOL1.pdf#page=54)</span>

<!-- Mechanical diesel idle control https://www.nhtsa.gov/sites/nhtsa.gov/files/documents/13638_diesel_icereport_100518-v4-tag.pdf#page=24 -->

</details>

<span id="what-does-the-accelerator-control"></span>

## Changing speed

In many cars and road trucks, the accelerator asks for more or less torque. In a modern
diesel truck, the engine’s computer mainly changes how much fuel it injects. Most modern
petrol cars use **electronic fuel injection** too. The computer controls how much air
goes in and tells the injectors how much fuel to spray. Depending on the engine, they
spray it into the air passage leading to the cylinder or straight into the cylinder.

<details id="why-petrol-and-diesel-engines-control-power-differently"><summary>Why petrol and diesel engines control power differently</summary>

In a conventional petrol engine, a spark ignites a mixture of air and fuel. The
proportions of air and fuel must remain within a suitable range for reliable combustion.
To reduce engine power, a throttle valve restricts the incoming air, and the amount
of fuel injected is reduced accordingly.

In a diesel engine, fuel is injected into hot, compressed air. Combustion can take
place even with a large excess of air in the cylinder. Engine power can therefore
be controlled by varying the amount of fuel injected without restricting the
incoming air.

This difference has two important consequences:

- **Fuel efficiency:** diesel engines waste less energy drawing air past a partially
  closed throttle when operating at low power.
- **[Engine braking](#engine-braking):** this restriction also affects how strongly
  the engine slows the vehicle when the accelerator is released.

Some modern diesel engines also have throttle valves, but these are primarily used
for emissions control and other functions rather than controlling engine power.

</details>

<details id="why-do-trucks-use-diesel-and-racing-cars-use-petrol"><summary>Why do trucks use diesel and racing cars use petrol?</summary>

Diesel engines are generally more [fuel-efficient](fuel.md#how-much-is-burned) than petrol engines and are often designed to produce considerable torque at low engine speeds. However, producing more [torque](mechanical-basics.md#torque) does not necessarily mean producing more [power](mechanical-basics.md#power-from-a-turning-shaft): rotational speed matters too.

Consider two hypothetical engines operating at their maximum-power speeds:

| | Diesel engine | Petrol engine |
|---|---:|---:|
| Engine speed | 4,000 rpm | 8,000 rpm |
| Torque | 400 Nm | 300 Nm |
| Power | 168 kW | 251 kW |

Despite producing less torque, the petrol engine delivers 50% more power because it rotates twice as fast.

Diesel engines generally operate at lower speeds because the fuel must mix with hot, compressed air and burn within a short time. They also tend to be heavier because their components must withstand high cylinder pressures.

For trucks and tractors, fuel efficiency, durability and sustained power are more important than keeping the engine light. For racing cars, producing as much power as possible from a relatively small, lightweight engine is particularly valuable.

There are exceptions. The diesel-powered Audi R10 TDI won the 24 Hours of Le Mans in 2006. In endurance racing, fuel efficiency is a competitive advantage because it allows the car to travel farther between refuelling stops.

<span class="sources">[Audi: Le Mans win accelerates TDI development](https://www.audi.com/en/media-releases/le-mans-win-accelerates-tdi-development-8268) · [24 Hours of Le Mans: the Audi R10 TDI](https://www.24h-lemans.com/en/news/30-cars-and-90-years-of-the-24-hours-of-le-mans-8-30-the-audi-r10-tdi-2006-9436)</span>

</details>

<details id="how-did-older-engines-control-fuel"><summary>How did older engines control fuel?</summary>

In older diesels, the pedal worked a mechanical linkage that helped set how much fuel
the injection pump delivered. In older petrol cars, the pedal opened a flap called the
**throttle**. A **carburettor** (also spelled **carburetor**) mixed petrol with the
incoming air.

The carburettor holds a little petrol in a bowl. Air speeds up through a narrow passage,
where its pressure drops. The higher pressure over the fuel in the bowl pushes petrol
through a tiny opening called a **jet**. The air carries the fuel on to the engine.
Opening the throttle lets more air through, which draws more fuel from the bowl.

![Air enters from the left and speeds up in a narrow passage. Fuel rises from a bowl through the fuel jet and joins the airflow. The mixture passes the throttle flap on its way to the engine.](img/carburettor.svg "How a carburettor mixes petrol with air.")

<!-- Carburettor metering https://www.faa.gov/sites/faa.gov/files/04_amtp_ch2.pdf#page=11
     Electronic pedal and mixture control https://www.bosch-mobility.com/en/solutions/air-management/accelerator-pedal-module/
     Gasoline fuel delivery https://www.epa.gov/system/files/documents/2026-02/420r26001.pdf#page=61
     Injection locations https://afdc.energy.gov/vehicles/how-do-gasoline-cars-work
     Mechanical and electronic diesel controls https://www.nhtsa.gov/sites/nhtsa.gov/files/documents/13638_diesel_icereport_100518-v4-tag.pdf#page=24 -->

</details>

<span id="engine-load"></span>

**Engine load** describes how hard an engine has to work to turn whatever is connected to it. Engine speed alone does not tell us how heavily an engine is loaded.

For example, a car travelling uphill at 2,000 RPM requires more engine torque than the same car travelling on level ground at 2,000 RPM in the same gear. The engine must burn more fuel to produce this additional torque.

RPM rises when the engine makes more torque than it takes to turn its own parts and
whatever it’s driving. RPM holds steady when those two amounts match and falls when
the engine makes too little torque. That’s why the same pedal position can give a
different RPM on a hill than on level ground. The [rev limiter](glossary.md#rev-limiter)
sets how fast the engine can spin under its own power.

<details id="what-changes-the-load"><summary>What changes the load?</summary>

- **Air conditioning.** In many cars the [accessory belt](#accessory-belt) drives the **compressor**.
  It takes torque to squeeze the fluid that carries heat out of the cabin, even while
  the car is stopped.
- **Electrical equipment.** The cabin fan and lights use electricity. The
  [alternator](glossary.md#alternator) turns power from the engine into electricity.
  When it supplies more power, it takes more torque to turn at the same speed.
- **Hills.** A steeper climb needs more torque to hold the same road speed. On a descent,
  gravity helps move the car.
- **Acceleration and weight.** Speeding up takes extra torque. Passengers, luggage and
  a trailer make the car harder to speed up or pull uphill.
- **Air resistance.** Faster driving or a headwind makes it harder to push through the air.
- **Tyres and the road.** Soft ground or low tyre pressure makes the wheels harder to roll.
- **Gear and clutch.** The gear changes how much torque the engine needs to give the
  wheels the same twist. In neutral or with the clutch pedal pressed, the engine is
  disconnected from the wheels.
- **Work equipment.** Running a mower on a tractor or a lifting pump on a truck gives
  the engine something else to turn.

</details>

Let go of the accelerator and the engine makes less torque. In neutral (load disconnected),
friction slows it back to idle. In gear, the moving wheels can keep the engine turning
as the vehicle slows.

When you switch the engine off at a standstill, fuel stops flowing and friction brings
the crankshaft to a stop.

<span id="stopping-or-stalling"></span><span id="what-makes-an-engine-stall"></span>

## Stalling

An engine **stalls** when it slows too much to keep itself turning. It usually happens
by accident, with the ignition still on.

When you’re learning to pull away in a manual car, it’s easy to lift the
[clutch](coupling.md#the-friction-clutch) pedal too quickly or press the accelerator
too lightly. As the clutch grips, the engine takes on the load of moving the car.
If the engine makes too little torque for that load, RPM drops. If it drops too far,
the flywheel can no longer carry the pistons through compression between power strokes.

## The torque curve

A [torque curve](glossary.md#torque-curve) is a graph of how hard the engine can twist at
each RPM when you press the accelerator all the way down. The more fresh air a cylinder
takes in, the more fuel it can burn for a stronger push on the piston.

Each curve ends at the engine’s **redline**, the highest RPM it’s designed to run at.

<div class="widget" data-widget="torque-curve"></div>

<div class="widget-limits" hidden>

The graph shows four Carlito engines with the pedal all the way down. It joins a few
points with straight lines. The power shown is what the engine makes before parts such
as fans and pumps use some of it. The RPM readout in Carlito can go past redline when
the wheels drive the engine that fast.

</div>

- At **low RPM**, some air can get pushed back out if the inlet valve stays open after
  the piston starts moving up. At higher RPM, the faster incoming air has more momentum,
  so it can keep flowing in until the valve closes. A [turbocharger](glossary.md#turbocharger)
  may also supply less extra air at low speed.
- In the **middle of the range**, the air passages and [valve timing](#the-timing-drive) often help the
  cylinders fill better. Many engines make their strongest twist here. In the same
  gear, more engine torque gives the wheels a harder push.
- At **high RPM**, the valves spend less time open on each stroke, so less air may get
  in. As parts move faster through thin layers of oil (the crankshaft in its bearings,
  the piston rings against the cylinder walls), the oil can create more drag. The engine also
  has to move air through narrow passages more quickly (doubling the air speed can
  take about four times the pressure difference). These losses can use up more torque.
  Power can keep rising for a while even as torque falls because the crankshaft is
  turning faster.
- Near the redline, the pistons and other moving parts are working close to their
  speed limit. The [rev limiter](glossary.md#rev-limiter) reduces the engine’s own push,
  often by cutting fuel.

The wheels can drive the engine **past redline** if you select too low a gear at speed,
or if the vehicle gains enough speed downhill while in a low gear. Cutting fuel takes
away the engine’s push, and the wheels can still force it to turn faster. That can
damage a real engine.

<!-- Cylinder filling and valve timing https://ocw.mit.edu/courses/2-61-internal-combustion-engines-spring-2017/resources/mit2_61s17_lec8/
     Engine friction https://ocw.mit.edu/courses/2-61-internal-combustion-engines-spring-2017/resources/mit2_61s17_lec19/
     Turbo behaviour at low engine speeds https://www.garrettmotion.com/wp-content/uploads/2021/08/Garrett-Motion_Installer_Connect_Course_Notes_Level-1.pdf#page=4
     Wheel-driven over-rev https://techinfo.honda.com/rjanisis/pubs/om/tl0404/TL0404O00176B.pdf#page=3 -->

<details id="what-is-a-turbocharger"><summary>What is a turbocharger?</summary>

A **turbocharger** recovers some of the energy in the exhaust gas as it leaves the engine.

Exhaust gas spins a wheel called a **turbine**. The turbine turns a shaft that drives
another wheel called a **compressor** at the same speed. The shaft carries the turning
power, and the exhaust and fresh air flow through separate passages. The compressor
squeezes fresh air into the engine so it can burn more fuel in each power stroke.

A turbocharger sits near the engine, with one side connected to the exhaust and the
other to the air intake. Turbochargers are common on diesel trucks and tractors, and
many petrol cars use them too.

<figure>
<img src="img/turbocharger.svg" alt="Hot exhaust from the engine spins the turbine. A shared shaft turns the compressor, which takes in fresh air and sends compressed air to the engine.">
<figcaption>Exhaust gas turns the <a href="#garrett-turbocharger">turbine</a>, which drives the compressor.</figcaption>
</figure>

At low engine RPM, there are fewer exhaust pulses each second. The exhaust flow
often has less energy to spin the turbine, so the compressor raises the air pressure
by less. After you press the accelerator, the turbo can also take a moment to spin
faster and build that extra pressure, called **boost**.

<!-- Turbocharger layout and operation https://www.garrettmotion.com/knowledge-center-category/oem/basic/
     Exhaust flow at low RPM and response time https://www.garrettmotion.com/it/knowledge-center-category/turbo-replacement/turbo-lag-causes-effects-and-solutions/ -->

</details>

<details id="how-do-engines-differ"><summary>How do car, truck and tractor engines differ?</summary>

Heavy truck and larger tractor engines often have more [displacement](#engine-displacement)
than car engines, allowing them to produce more torque at low RPM. The
[number of cylinders](#how-many-cylinders-do-real-vehicles-have) alone does not tell us
how large an engine is: a four-cylinder tractor can have much larger cylinders
than a four-cylinder car.

These engines often have a longer stroke, too. Their pistons travel farther on each
turn, so lower RPM keeps piston speeds down. The extra torque lets them make high
power even at those lower speeds.

<!-- Torque, displacement and shaft power https://eaglepubs.erau.edu/introductiontoaerospaceflightvehicles/chapter/reciprocating-engine-propeller/
     Truck stroke and displacement https://www.volvotrucks.us/trucks/powertrain/d13/
     Car stroke and displacement https://www.toyota.com/content/dam/toyotaowners/digital-owners-manual-v2/en/om12q05u/chapter/ch09se010401.html
     Car cylinder counts, Figure 4.4 https://nepis.epa.gov/Exe/ZyPURL.cgi?Dockey=P101HVIJ.TXT
     Three-cylinder compact tractors https://www.deere.com/assets/pdfs/region-4/industries/government-and-military-sales/contracts/price-pages/commercial/Tractors_1000-4000_CUTs_EDITED_01Aug2023.pdf#page=21
     Four- and six-cylinder farm tractors https://www.deere.com/assets/pdfs/common/products/tractors/jd1448-6r-brochure-2021.pdf#page=10
     Truck torque at low RPM https://www.volvotrucks.us/trucks/powertrain/d13tc/
     Tractor displacement and rated engine speed https://www.deere.ca/assets/pdfs/region-4/products/row-crop-tractors/4867854-8-series-tractor.pdf#page=28 -->

</details>

<details id="how-fast-do-real-engines-spin"><summary>How fast do real engines spin?</summary>

Different engines are designed to work at very different speeds. A heavy truck engine
can pull a loaded trailer while spinning at less than 2,000 rpm. A sports car engine
may spin at 9,000 rpm, and some racing engines can reach nearly 20,000 rpm.

| Engine / vehicle | Idle (rpm) | Most torque (N·m) | Maximum engine speed (rpm) |
| --- | --- | --- | --- |
| [Cummins X15](https://mart.cummins.com/imagelibrary/data/assetfiles/0070491.pdf) (heavy truck diesel) | 600–700 | [Up to 2,779](https://www.cummins.com/en-apac/engines/products/x15-stage-v) | 2,100 (governed) |
| [Porsche 911 GT3 Cup](https://newsroom.porsche.com/en_US/motorsport/porsche-911-gt3-cup-new-model-season-2021-premiere-23202.html) (2021 race car) | — | 470 | 8,750 |
| [Ferrari 12Cilindri](https://www.ferrari.com/content/dam/ferrari-fcom/old/pdf/CS_Ferrari_12Cilindri_gbr.pdf) (V12 sports car) | — | 678 | 9,500 |
| [Gordon Murray T.50](https://www.gordonmurray.com/press/t50-global-reveal) (V12 supercar) | — | 479 | 12,100 |
| [BMW S 1000 RR](https://www.press.bmwgroup.com/global/article/detail/T0403947EN/the-new-bmw-s-1000-rr?language=en) (2023 superbike) | — | 113 | 14,600 |
| [Honda Formula 1 V8](https://global.honda/jp/technical-review/PDF/F1-SP2/F1-SP2.pdf) (2007 race car) | — | — | About 19,000 (regulatory limit) |

An engine does not necessarily need more torque to make more power. It can also make
more power by spinning faster. This is one reason racing engines are often designed
to reach much higher RPM than truck or tractor engines.

</details>

<span id="the-crank-is-a-spinning-mass"></span>

<span id="the-throttle-and-the-pedal-map"></span>

## What the accelerator asks for

In many **cars and road trucks**, the pedal asks for **torque**. A light press lets
you inch forward, and a deeper press gives you a stronger push when you want to pick
up speed. If a loaded truck starts to slow on a hill with your foot steady, you can
press farther for more engine torque or shift down for more push at the wheels.

A [pedal map](glossary.md#pedal-map) tells the engine how much torque to aim for at
each pedal position. At the same RPM, the two maps below both ask for full torque at
full pedal. At half pedal, the gentler map asks for a quarter of the available
torque and the quicker one asks for three quarters.

On many geared **tractors**, the foot or hand throttle sets a target **engine RPM**.
A mower needs a steady blade speed even when it hits thicker grass. The tractor’s
[governor](#the-tractors-governor) adds fuel when RPM dips and eases off again as the
load lightens. With a torque pedal, you’d have to press farther yourself to keep the
mower spinning at the same speed. Some tractors have a separate travel pedal for
ground speed.


![Two example curves plot requested torque against pedal position. At half pedal, the gentle curve asks for 25 percent and the quicker curve asks for 75 percent. Both reach 100 percent at full pedal.](img/pedal-map.svg "Example pedal maps at a fixed engine RPM.")

<!-- Electronic pedal and torque requests https://www.bosch-mobility.com/en/solutions/air-management/accelerator-pedal-module/
     Diesel torque request and fuel control https://openecu.com/wp-content/uploads/2022/09/Diesel_Strategy_Overview.pdf#page=7
     Off-highway speed governing https://www.perkins.com/en_GB/products/engine-performance/machine-speed-control.index.html
     Foot and hand throttle on geared tractors and travel pedals on hydrostatic tractors https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/legacy/cceomview/omlvu12593_f1/Output/OMLVU12593_F15.html -->

## The tractor's governor

The [hand throttle](glossary.md#hand-throttle) sets a working RPM with your foot off
the pedal. On many geared tractors you can press the pedal to raise that setting
temporarily. Release it and the hand throttle sets the target again.

With [droop](glossary.md#droop), RPM settles a little lower while the load is heavier,
even if the engine has torque to spare. That small drop can help keep the governor
from repeatedly overcorrecting. RPM rises toward the setting as the load eases.

![Engine RPM over time after a sustained increase in load. Both curves dip. The curve without droop returns to its starting RPM. The curve with droop settles below its starting RPM.](img/governor-droop.svg "Example RPM responses to the same increase in load.")

<details><summary>Why do tractors use droop?</summary>

Droop helps keep the engine from repeatedly speeding up and slowing down when the
load changes. In thick grass, the engine can give the mower more torque and settle
at a slightly lower RPM. The change in sound lets the driver hear that the tractor
is working harder.

<!-- Speed stability https://www.woodward.com/products/wp-content/uploads/sites/3/2024/08/26260_NEW.pdf#page=19
     Operator feedback https://media.kubota.io/uploads/M100GX%C2%B7M110GX-M126GX%C2%B7M135GX-Tractor-Operator-Manual.pdf#page=72 -->

</details>

<!-- Hand and foot throttles https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/legacy/cceomview/omlvu12593_f1/Output/OMLVU12593_F15.html -->

<details id="understanding-the-engine-load-gauge"><summary>Understanding the engine load gauge</summary>

Many trucks and tractors display engine load as a percentage. This helps the driver see how much of the engine's available capability is being used.

When a tractor encounters harder soil while ploughing, its governor supplies more fuel to maintain the working RPM. The engine produces more torque, and the load reading rises even though the hand throttle has not moved.

Manufacturers calculate this percentage in different ways. It should not be confused with accelerator position or fuel consumption.

See [Fuel](fuel.md#measuring-fuel-consumption-in-agricultural-work) for how engine load affects fuel consumption.

</details>

<span id="friction-and-engine-braking"></span>

## Engine braking

When you let go of the accelerator in gear, the wheels keep turning the engine through
the gearbox. The roles swap and the engine becomes the load. It takes effort to turn
its moving parts and, in a petrol engine, to draw air past the nearly closed throttle.
On level ground that effort uses up some of the car’s energy of motion. Downhill,
gravity can keep supplying energy as the car rolls.

The slowing you feel is [engine braking](glossary.md#engine-braking). It usually feels
stronger in a lower gear because the engine spins faster at the same road speed and
the lower gear multiplies the braking torque at the wheels.

Engine braking also differs between petrol and diesel engines:

- **Petrol engines:** when the accelerator is released, the throttle nearly closes,
  restricting the flow of air into the engine. The pistons must work against the low
  pressure in the intake, absorbing energy from the moving vehicle.
- **Diesel engines:** engine power is normally controlled by varying the amount of
  fuel injected rather than restricting the incoming air. When fuel injection stops,
  air can still enter the cylinders relatively freely, resulting in less pumping
  resistance.

This is why conventional diesel engines generally provide less natural engine
braking than comparable petrol engines.

In neutral, the wheels are free to roll without turning the engine, so you lose that
slowing effect. Many modern engines also stop using fuel while the wheels keep the engine
turning above idle. In neutral, the engine needs fuel to keep itself idling.

Shifting to neutral downhill might seem to save fuel because the engine turns more
slowly, but staying in gear can use less fuel because injection cuts out.

<!-- Fuel cut-off when slowing down https://www.lowimpact.org/wp-content/uploads/5984-EST-A4-ecodriving-guide_v6.pdf#page=3
     Engine braking downhill https://www.gov.uk/guidance/the-highway-code/general-rules-techniques-and-advice-for-all-drivers-and-riders-103-to-158#rule-122 -->

<details id="when-can-coasting-save-fuel"><summary>When can coasting in neutral save fuel?</summary>

On level ground, neutral can let the car roll farther before it needs power again.
If engine braking would make you slow down enough to need to accelerate again, rolling
farther can save more fuel than the engine burns at idle.
<span class="sources">[European eco-driving curriculum](https://www.cieca.eu/sites/default/files/documents/projects_and_studies/d74_blueprint_for_a_harmonised_ecodriving_curriculum_for_driving_school_education_and_driver_license_testing.pdf#page=16) ·
[Energy Saving Trust guide to efficient driving](https://www.lowimpact.org/wp-content/uploads/5984-EST-A4-ecodriving-guide_v6.pdf#page=3)</span>


</details>

## Limits: the rev limiter and the speed governor

There are two limiters in a vehicle:

- The [rev limiter](glossary.md#rev-limiter) reads **engine RPM**. As the engine reaches
  its limit, the computer can cut fuel or interrupt the spark to stop it revving higher
  under its own power. In a low gear downhill, the wheels can still turn the engine past
  redline.
- The road-speed [governor](glossary.md#governor) reads **vehicle speed**. It can reduce
  fuel injection as the vehicle approaches its set speed, even if the accelerator stays
  down. Gravity can still carry the vehicle past that speed downhill. Some vehicles have
  a separate downhill speed control that can apply the brakes.

<!-- Rev limiter fuel and spark cut https://www.bosch-motorsport.com/media/catalog_content/downloads_catalog/pdf_catalog/operation_manual_328258699_engine_control_unit_ms_7-8.pdf#page=24
     Fuel cut for engine or vehicle overspeed https://www.fordservicecontent.com/ford_content/catalog/motorcraft/2002_vill_00_010_0.pdf#page=15
     Downhill overspeed with a drive limiter https://www.fordservicecontent.com/Ford_Content/Catalog/owner_information/2KF012720AA_2022.02_en_.pdf#page=152
     Brake-assisted downhill control https://www.volvocars.com/en-ca/support/car/v60-cross-country/19w17/article/f1df148bc7f01a62c0a81f6f0b6b960e/6ad2ed5cc7f4dc58c0a81f6f114e051a/754ebd3f8e0b2cfbc0a8015102d981f8/ -->

## The camshaft

The inlet and exhaust valves must open and close at the right moments in the four-stroke
cycle. In most engines, a **camshaft** operates them mechanically. It is a rotating shaft
with specially shaped bumps called **cam lobes**.

As a lobe turns towards a valve, it pushes the valve open against a spring. As the lobe
turns away, the spring pushes the valve back against its **seat**, sealing the cylinder.
The cam can act through a sliding part called a tappet, as shown below, or through a
lever called a rocker arm.

Turn the cam with the slider. Notice how the spring compresses as the valve opens.

<div class="widget" data-widget="camshaft"></div>

A camshaft can carry several lobes along its length. Each lobe operates a valve or a
group of valves. The lobes point in different directions around the shaft so the valves
open at different moments, even though the whole shaft turns together.

<details id="cylinder-head-cutaway"><summary>See the mechanism in a real cylinder head</summary>

<!-- Valve labels https://pt.wikipedia.org/wiki/V%C3%A1lvula_(motor)#Constitui%C3%A7%C3%A3o_e_funcionamento -->
<figure>
<a class="image-link" href="img/engine-gallery/cylinder-head-valves.jpg" target="_blank" rel="noopener" aria-label="Open the cylinder head photo"><img src="img/engine-gallery/cylinder-head-valves.jpg" width="596" height="447" loading="lazy" alt="Two angled valves in a cutaway cylinder head, with numbered arrows pointing to the valves, springs and cams."></a>
<figcaption>Cylinder head cutaway: <span>valve head <b>(1)</b></span>, <span>stem <b>(2)</b></span>, <span>spring <b>(3)</b></span>, <span>tappet <b>(4)</b></span>, <a href="#the-camshaft">cam <b>(5)</b></a>, <span>valve seat <b>(6)</b></span> and <span>valve guide <b>(7)</b></span>. The guide keeps the valve stem aligned as it slides. Photo by Stahlkocher, annotated by AntoniusJ, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Cabe%C3%A7a_de_motor_vista_em_corte_V%C3%A1lvulas.JPG">Wikimedia Commons</a>.</figcaption>
</figure>

</details>

<details id="camshaft-arrangements"><summary>Camshaft arrangements: OHV, SOHC and DOHC</summary>

Engine designers can place the camshaft in the engine block or in the cylinder head,
above the valves.

- **OHV** (*overhead valve*), the usual name for a pushrod engine: the valves sit
  above the piston, as in the other two arrangements, but the camshaft sits in the
  block. Each cam lobe lifts a tappet and a long **pushrod**, which tilts a rocker arm
  to push the valve down.
- **SOHC** (*single overhead camshaft*): one camshaft per cylinder head operates both
  the inlet and exhaust valves, often through rocker arms.
- **DOHC** (*double overhead camshaft*): two camshafts per cylinder head, usually one
  for the inlet valves and the other for the exhaust valves. An engine with two rows
  of cylinders, such as a V6, can therefore have four camshafts.

![Three schematic engine cross-sections show a camshaft in the block operating a valve through a pushrod and rocker arm, one overhead camshaft operating two valves through rocker arms, and two overhead camshafts operating the valves through tappets.](img/engine-camshaft-arrangements.svg "Three ways of operating overhead valves. Only one valve is shown in the pushrod example.")

A pushrod engine can be more compact because it does not need camshafts in the
cylinder heads. However, the extra moving parts between the camshaft and the valves
make it harder to control their motion at very high engine speeds. Overhead
camshafts shorten this path. A DOHC layout also makes it easier to arrange several
valves around the combustion chamber and control the inlet and exhaust valves
independently, at the cost of more parts and larger cylinder heads.

Pushrod engines are still used in many heavy-duty diesels and some large petrol V8s.
Overhead-cam engines are common in passenger cars. All three arrangements can be
designed for different numbers of valves per cylinder.

<span class="sources">[TVS Motor on valve train arrangements](https://www.tvsmotor.com/media/blog/ohv-sohc-and-dohc-valve-trains-how-they-work-and-their-respective-pros-and-cons/) · [Camshaft and valvetrain engineering](https://www.epi-eng.com/piston_engine_technology/valvetrain_technology_1.htm)</span>

</details>

## The timing drive

During one [four-stroke cycle](#the-four-stroke-cycle), the crankshaft turns twice,
but each valve normally opens just once. The camshaft therefore makes one turn for
every two turns of the crankshaft. At 3,000 engine rpm, it turns at 1,500 rpm.

A **timing drive** connects the two shafts. In a belt-driven engine, the toothed
pulley on the camshaft has twice as many teeth as the pulley on the crankshaft.
Each turn of the crankshaft moves enough belt to turn the camshaft halfway round.

The angular positions of the two shafts relative to each other matter just as much
as their speeds. At the end of the compression stroke, both valves must be closed
so combustion can build pressure. One crankshaft turn later, at the end of the
exhaust stroke, the piston is in the same position but the camshaft has turned
another half-turn, ready for the next intake stroke. The points in the cycle
at which the valves open and close are called **valve timing**.

Move the slider through two crankshaft turns. The right-hand view shows just
the inlet valve of one cylinder, opening during the intake stroke. Real engines
often open and close their valves a little before or after the stroke boundaries.

<div class="widget" data-widget="timing-drive"></div>

Engines use several types of timing drive:

- **Timing belt:** a toothed flexible belt reinforced with strong fibres. It is
  light and quiet, but ages and usually needs replacement at specified intervals.
- **Timing chain:** a metal chain running on toothed wheels called sprockets.
  It usually runs in engine oil and can last a long time, but its joints,
  guides and tensioner (the part that takes up slack) can wear.
- **Timing gears:** meshing gears keep the shafts in step. They are durable
  and commonly used in heavy-duty diesels, but can add weight and noise.

<span class="sources">[Haynes on timing drives](https://us.haynes.com/blogs/tips-tutorials/beginners-guide-what-timing-belt-chain) · [CDX on engine geartrains](https://courses.cdxlearning.online/mod/book/tool/print/index.php?id=55296)</span>

<details id="variable-valve-timing"><summary>Variable valve timing (VVT)</summary>

As explained in [The torque curve](#the-torque-curve), keeping the inlet valve open
after the intake stroke can improve cylinder filling at high engine speeds but
allow air to flow back out at low speeds. **Variable valve timing (VVT)** lets the
engine adjust when its valves open and close according to its speed and load.

One common method uses a **camshaft phaser** built into the timing pulley or
sprocket. The outer part is driven by the belt or chain, while the inner part is
attached to the camshaft. The engine computer controls a valve that directs
pressurised engine oil into chambers between these parts. The oil turns the inner
part a few degrees relative to the outer part.

Turning the camshaft ahead of its usual position **advances** the valve timing
(the valve opens and closes earlier). Turning it back **retards** the timing.
Once the adjustment is made, the camshaft still turns at half the crankshaft's speed.

A camshaft phaser shifts the whole opening period without changing how far the valve
opens or how many degrees of crankshaft rotation it stays open for.

<div class="widget" data-widget="variable-valve-timing"></div>

Adjusting valve timing can improve torque and fuel efficiency. By varying the timing
of one camshaft relative to the other, engines with separate inlet and exhaust
camshafts can also adjust **valve overlap**, the period when both valves are open
around the end of the exhaust stroke. This can help control emissions. The best
setting depends on the engine's speed and load.

<span class="sources">[Toyota VVT-i service description](https://charm.li/Toyota/2005/Camry%20V6-3.0L%20%281MZ-FE%29/Repair%20and%20Diagnosis/Engine%2C%20Cooling%20and%20Exhaust/Engine/Camshaft%2C%20Lifters%20and%20Push%20Rods/Variable%20Valve%20Timing%20Actuator/Description%20and%20Operation/) · [Review of variable valve actuation](https://www.mdpi.com/2076-3417/10/4/1216)</span>

</details>

<details id="when-valve-timing-is-lost"><summary>What happens when valve timing is lost?</summary>

A timing belt does not have to break for the valves to fall out of step with the
pistons. A loose belt or chain can jump one or more teeth on a pulley or sprocket.
Wear at the joints of a timing chain can also gradually increase its length and
alter the valve timing. Even a small timing error can reduce power or make the
engine run unevenly.

If a belt breaks, the crankshaft may keep turning while the camshaft stops. In many
engines, an open valve extends into space that the piston occupies when it reaches
the top of its stroke. Correct timing keeps the two apart. If the timing error is
large enough, a rising piston can hit an open valve, bending the valve or damaging
the piston. This design is called an **interference engine**.

In a non-interference engine, there is enough clearance to avoid that collision.
Incorrect timing can still prevent the engine from running. This is why the
manufacturer's timing-belt replacement schedule and regular engine maintenance matter.

<span class="sources">[Haynes on interference engines](https://au.haynes.com/blogs/tips-tutorials/what-is-an-interference-engine) · [Porsche service manual on timing belt faults](https://charm.li/Porsche/1987/924%20S%20L4-2479cc%202.5L/Repair%20and%20Diagnosis/Engine%2C%20Cooling%20and%20Exhaust/Engine/Timing%20Components/Timing%20Belt/Fundamentals%20and%20Basics/General%20Information/) · [Timing chain wear and timing errors](https://www.underhoodservice.com/timing-chain-service/)</span>

</details>

## Other parts in and around the engine

<span id="accessory-belt"></span>

The **accessory belt**, often visible outside the engine, drives equipment such as
the alternator and air-conditioning compressor. A **serpentine belt** winds around
several pulleys to drive them together. A spring-loaded **tensioner pulley** keeps
the belt tight enough to grip. Unlike the [timing drive](#the-timing-drive),
the accessory drive does not need to keep the shafts at precise angles relative to each other.

![A single accessory belt runs around the crankshaft pulley, alternator and air-conditioning compressor. A tensioner pulley presses against the back of the belt.](img/engine-accessory-drive.svg "Example of a serpentine accessory belt.")

- **Engine block and cylinder head.** The block contains the cylinders. The head closes
  them at the top and usually holds the valves. The **head gasket** seals the joint around
  the cylinders and the passages where oil and coolant flow.
- **[Radiator](cooling.md#the-radiator-and-the-coolant).** Coolant picks up heat as a pump moves it through the block and head.
  Air flowing over the radiator's fins carries that heat away, and the cooler coolant
  returns to the engine. See [Engine cooling](cooling.md) for how the thermostat and
  fan help control engine temperature.
- **Oil pump, filter and sump.** In a typical engine, oil collects in the sump, a pan
  underneath the engine. The pump sends it through a filter and on to moving parts.
  A thin film of oil keeps surfaces like the crankshaft and its bearings from rubbing.
- **Glow plugs.** Many diesels use these small electric heaters to warm the combustion
  chamber so fuel ignites more readily during a cold start.
  Cold weather can also cause problems before the fuel reaches the cylinders, as wax
  crystals can block the fuel filter. This is why [winter grades of diesel](fuel.md#diesel-grades-and-cetane) exist.
- **Engine mounts.** The mounts attach the engine to the vehicle. A flexible layer,
  often made of rubber, limits how much vibration reaches the cabin.

![A diesel cutaway shows the head and its gasket above the cylinder, a glow plug reaching into the combustion chamber, and a rubber mount on each side. Arrows trace oil from the sump through the pump and filter to the crankshaft bearing.](img/engine-cutaway-systems.svg "Oil collects below the engine and circulates through its moving parts. The drawing shows one cylinder of a diesel engine.")

- **Air and exhaust passages.** The air filter catches dust before it reaches the engine.
  The **intake manifold** distributes air to the cylinders, and the **exhaust manifold**
  collects gas leaving them. On many turbocharged engines, an **intercooler** cools the
  compressed air before it reaches the intake manifold.

- **Exhaust gas recirculation (EGR).** An EGR valve lets some exhaust gas flow back into
  the intake. Mixing it with fresh air can lower the peak combustion temperature so
  the engine produces fewer nitrogen oxides (NOₓ).
- **Oxygen sensors.** These measure how much oxygen remains in the exhaust. On many
  petrol engines, the sensor before the catalytic converter helps the engine computer
  adjust how much fuel to inject. A sensor after the converter helps check whether
  the converter is working.
- **Catalytic converter.** As exhaust passes through it, coated surfaces speed up
  chemical reactions that reduce pollutants. A typical petrol three-way converter
  treats carbon monoxide, unburned hydrocarbons and nitrogen oxides.
- **Muffler and tailpipe.** The muffler, also called a **silencer**, quiets the
  pulses of sound in the exhaust. The tailpipe is the final pipe that carries the
  gas out of the vehicle.

![Fresh air passes through the filter, turbo compressor and intercooler to the intake manifold. Exhaust from the cylinders joins in the exhaust manifold. A dashed branch sends some exhaust back to the intake through the EGR valve. The rest flows through the turbine, past oxygen sensors on either side of the catalytic converter, then through the muffler and out the tailpipe.](img/engine-air-path.svg "One turbocharged petrol layout. The EGR valve branches off before the turbine. The catalytic converter and muffler sit farther along the exhaust pipe.")

<!-- Accessory drive https://www.gatesconnect.com/content/gates/au/en/innovations-and-solutions/automotive-and-on-highway-solutions/protect-the-ride.html
     Head gasket https://www.felpro.com/content/dam/marketing/North-America/felpro/pdfs/article-bulletins/Fel-Pro%20TechTip_How%20to%20Prepare%20an%20Engine%20Surface%20for%20Gasket%20Installation.pdf#page=1
     Oil circuit https://workshop-heroes.mahle.com/en/article/running-smoothly
     Intake and charge-air cooling https://www.garrettmotion.com/knowledge-center-category/oem/basic/
     Exhaust gas recirculation https://pmc.ncbi.nlm.nih.gov/articles/PMC3973853/
     Oxygen sensors https://www.boschaftermarket.com/xrm/media/images/country_specific/sg/services_and_support_6/downloads_18/lambda_sensors.pdf#page=4
     Three-way catalytic converter https://www.bosch.com/stories/the-history-of-the-bosch-lambda-sensor/
     Muffler and tailpipe https://www.walkerexhaust.com/support/exhaust-101/how-to-choose-the-right-muffler.html
     Glow plugs https://www.denso-am.eu/products/ignition/glow-plug
     Engine mounts https://vibracoustic.com/en/nvh-solutions/light-vehicle-products/motor-mounts/ -->

## What Carlito simulates

<details><summary>What’s simpler in Carlito</summary>

- Carlito prevents [stalling](#stalling) by adding fuel at idle
  or opening the clutch to disconnect the engine from the gearbox.
- Carlito starts the engine at idle when you select Ignition. A real engine usually
  needs a starter motor. A real key switch can also have a separate radio setting.
- All Carlito petrol cars share one pedal map for torque. The diesel vans, trucks
  and semis request fuel in step with the pedal (half pedal asks for half fuel).
  The geared tractor’s pedal sets a target engine RPM. The CVT tractor’s pedal sets
  a target ground speed.
- Carlito’s tractors wait for the foot pedal to move off, even with hand throttle set.
- The engine gives you power as soon as you ask for it. Some real engines take a
  moment to build power.
- A cold engine makes the same power as a warm one. Running too fast or too hot
  does not damage the engine in Carlito.

</details>

[How the simulation works](simulation.md#the-engine) lists the engine settings for Carlito,
including the torque curve, idle speed, engine braking and speed limits.

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `accel` | in | % | How far you press the accelerator, from 0 to 100. |
| `key` | in | enum | The key setting: Lock, On or Ignition. |
| `hand_throttle` | in | % | The tractor’s hand throttle setting, from idle (0) to top engine rpm (100). |
| `rpm` | out | rev/min | How many turns the crankshaft makes in a minute. |
| `throttle` | out | % | The pedal amount applied. It can read 100 even when a limiter cuts fuel. |
| `engine_load` | out | % | J1939-style engine torque percentage (truck and tractor). See the calculation below. |
| `speed_limit` | out | km/h | The governor’s road-speed setting. Zero means there is no limit set. |
| `fuel_rate` | out | L/h | How much fuel the engine is using, in litres per hour. |
<!-- contract/carlito_contract.json: accel, key, hand_throttle, rpm, throttle, engine_load, speed_limit, fuel_rate -->

<details><summary>How Carlito calculates engine load</summary>

The `engine_load` signal is a J1939-style torque percentage: the full-load curve torque at the current RPM multiplied by the controller's delivered fuel fraction, divided by the engine's peak reference torque and expressed as a percentage. This excludes the separate motoring term in the crank torque calculation.

</details>

## Scenarios

- [Pulling away in first gear](forces.md#example-pulling-away)
- [Pressing the accelerator all the way down at 150 km/h](forces.md#example-high-gear)
- [Driving a truck at its speed limit](forces.md#example-truck-governed)

## Related

- [Gearbox and shifting](gearbox.md)
- [Clutch and torque converter](coupling.md)
- [Tyres and grip](tyres.md)
- [Glossary](glossary.md)

## Gallery

Select a photo to open it in a new tab.

<figure>
<a class="image-link" href="img/engine-gallery/bmw-inline-six-block.jpg" target="_blank" rel="noopener" aria-label="Open the BMW cylinder block photo"><img src="img/engine-gallery/bmw-inline-six-block.jpg" width="960" height="680" loading="lazy" alt="Six circular bores in a straight row across the top of a bare engine block."></a>
<figcaption>BMW N52 engine block. Each <a href="#the-basic-element-of-the-engine">piston</a> slides inside one of the six bores. Photo by 160SX, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:BMW_6-cylinder_block_Al-Mg.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="image-link" href="img/engine-gallery/porsche-carburettor.jpg" target="_blank" rel="noopener" aria-label="Open the Porsche carburettor photo"><img src="img/engine-gallery/porsche-carburettor.jpg" width="960" height="638" loading="lazy" alt="A cutaway carburettor with blue intake passages beside a brass float."></a>
<figcaption>Porsche <a href="#how-did-older-engines-control-fuel">triple carburettor</a>. The brass float sits in the bowl between the air passages. The throttle flap is at the bottom of the left passage. Photo by BerndB, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Porsche-carburetor-cutaway.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<figure id="garrett-turbocharger">
<a class="image-link" href="img/engine-gallery/garrett-turbocharger.jpg" target="_blank" rel="noopener" aria-label="Open the Garrett turbocharger photo"><img src="img/engine-gallery/garrett-turbocharger.jpg" width="960" height="720" loading="lazy" alt="Two yellow wheels joined by a horizontal shaft inside a turbocharger housing cut open and painted red along the cut."></a>
<figcaption>Garrett AiResearch <a href="#what-is-a-turbocharger">turbocharger</a> from a Valmet diesel. The exhaust turbine on the left and the compressor on the right share a shaft. Photo by Tommi Nummelin, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Sectioned_Garrett_AiResearch_turbocharger.JPG">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="image-link" href="img/engine-gallery/gaz-21-engine.jpg" target="_blank" rel="noopener" aria-label="Open the GAZ-21 engine photo"><img src="img/engine-gallery/gaz-21-engine.jpg" width="960" height="700" loading="lazy" alt="Side of a restored petrol engine, with a black starter motor below the ignition distributor and a glass-bowl fuel pump to its left."></a>
<figcaption>GAZ-21 petrol engine. The black <a href="#starting">starter motor</a> sits low on the side, below the distributor and beside the glass-bowl fuel pump. Photo by DL24, <a href="https://creativecommons.org/publicdomain/zero/1.0/">CC0 1.0</a>, <a href="https://commons.wikimedia.org/wiki/File:GAZ-21_engine_restored_left.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="image-link" href="img/engine-gallery/subaru-flat-four.jpg" target="_blank" rel="noopener" aria-label="Open the Subaru flat-four photo"><img src="img/engine-gallery/subaru-flat-four.jpg" width="960" height="560" loading="lazy" alt="Side view of a low, wide Subaru engine on the left attached to a cutaway transmission on the right."></a>
<figcaption>Subaru FA20F petrol engine and <a href="gearbox-kinds.md#the-cvt-no-steps-at-all">transmission</a>. The engine on the left is a flat-four, with two cylinders lying horizontally on each side of the crankshaft. Photo by TTTNIS, <a href="https://creativecommons.org/publicdomain/zero/1.0/">CC0 1.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Subaru_FA20F_cutaway_02.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="image-link" href="img/anatomy/tractor-engine.jpg" target="_blank" rel="noopener" aria-label="Open the AGCO Sisu engine photo"><img src="img/anatomy/tractor-engine.jpg" width="500" height="375" loading="lazy" alt="A tractor diesel engine with a yellow cut surface exposing a silver piston and the parts below it."></a>
<figcaption>AGCO Sisu Power 49 AWI four-cylinder tractor diesel. The yellow cut surface exposes a <a href="#the-basic-element-of-the-engine">piston</a> in its cylinder on the right. Photo by Tommi Nummelin, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:AGCO_Sisu_Power_49_AWI_diesel_engine_cutaway.JPG">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="image-link" href="img/engine-gallery/man-v8-diesel.jpg" target="_blank" rel="noopener" aria-label="Open the MAN V8 diesel photo"><img src="img/engine-gallery/man-v8-diesel.jpg" width="960" height="627" loading="lazy" alt="Three exposed diesel cylinders with the middle piston higher than its neighbours and a fuel injector pointing down above each one."></a>
<figcaption>MAN TGX truck diesel V8 cutaway. The three exposed pistons sit at different heights, each below a <a href="#changing-speed">fuel injector</a>. Photo by Olivier Cleynen, resized, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Cutaway_of_a_MAN_V8_Diesel_engine.jpg">Wikimedia Commons</a>.</figcaption>
</figure>
