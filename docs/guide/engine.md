# The engine

<p class="lead">This page explains how petrol and diesel engines work and what happens
when you press the accelerator.</p>

<div class="badges"><span class="label">Which vehicles have this</span>
<span class="badge yes" title="Petrol in most cars and vans, diesel in heavy vans">Car</span>
<span class="badge yes" title="Diesel">Truck</span>
<span class="badge yes" title="Diesel">Tractor</span>
</div>

## What's an engine

An engine turns energy into motion. In a car, truck or tractor, its job is to keep a shaft
spinning. A **shaft** is a rod that carries that turning motion. The [gearbox](gearbox.md)
helps pass it on to the wheels.

Petrol and diesel engines get their energy by burning fuel with air. Some of that energy
keeps the shaft turning, and much of the rest leaves as heat.

![Fuel and air enter from the left. The engine turns a shaft to the right, and wavy lines show heat leaving at the upper right.](img/engine-overview.svg "The engine turns a shaft and gives off heat (mostly from burning fuel, with some from friction).")

**[RPM](glossary.md#rpm)** stands for *revolutions per minute*. It tells you how fast the
shaft spins. At 900 rpm, it makes 900 turns in a minute. **[Torque](glossary.md#torque)**
tells you how hard the engine twists the shaft.
A toy car's wheels can spin fast in the air and stop on thick carpet (high speed, low torque). A tractor's
wheels can turn slowly and still pull a heavy trailer (low speed, high torque).

**[Power](glossary.md#power)** tells you how much work the engine does each second.
**[Power](glossary.md#power)** is **torque × RPM**.


<span id="inside-the-engine"></span><span id="the-four-stroke-cycle"></span><span id="the-cylinder-and-the-four-stroke-cycle"></span>

## The basic element of the engine

Fuel burns in a round chamber called a **cylinder**. The hot gas pushes a **piston** down,
and a connecting rod turns that straight-line push into rotation at the crankshaft.

The illustration below shows a four-stroke engine. Drag the slider to see how it
turns the crankshaft through four phases.

<div class="widget" data-widget="engine-cycle"></div>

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

<details id="what-about-two-stroke-engines"><summary>What about two-stroke engines?</summary>

Some small engines, like the ones in many chainsaws, finish the cycle in one trip down
and one trip up. In a typical two-stroke petrol engine, fresh air and fuel come in while
burned gas leaves near the bottom of the downstroke. That gives one power stroke per
turn of the crankshaft. The illustration above shows the four-stroke cycle, which is
common in cars, trucks and tractors.

</details>

## Units

When you push at a right angle to a spanner handle, **torque = F × d**. **F** is how
hard you push (force), and **d** is the distance from the centre of the nut to where
you push. To give the nut the same twist, you have to push harder when your hand is
closer to the nut.

![Two spanners turn identical nuts. The same force F pushes down on each handle at a distance d from the nut's centre. Torque equals F times d, so the long handle gives the nut a stronger twist.](img/spanner-torque.svg "The same push gives a stronger twist with a longer handle.")

An engine's job is to generate power while using fuel efficiently (it does not generate an arbitrary torque with an arbitrary RPM).
Using the engine's power to move the car smoothly is the role of the [gearbox](gearbox.md), explained later in this guide.
Low gear gives the wheels more torque, so the car can pull hard at low speed. High gear
gives the wheels less torque and lets them turn faster.

**Engine speed** is measured in revolutions per minute (rpm). Multiply RPM by
  2π ÷ 60 to get radians per second (rad/s).
**Torque** is measured in newton-metres (N·m). For the spanner above, multiply
  force in newtons (N) by distance in metres (m).
**Power** is measured in watts (W) or kilowatts (kW). **Power (W) = torque (N·m) × RPM × 2π ÷ 60**.
  One kilowatt is 1,000 watts. One horsepower is about 0.75 kW.


## Starting, changing speed and stopping

When you start the engine, the battery powers a small electric **starter motor**
(it makes the whirring sound you hear before the engine catches, especially in older cars).
It turns the crankshaft and pushes the pistons through their first compression strokes.
On a cold morning, the battery gives less power and thicker oil makes the engine harder to turn, 
so the car can struggle to start. That's also why a car with a flat battery cannot start its 
engine anymore.
Once the engine can keep itself turning by burning fuel, the starter switches off.

<span id="what-does-the-accelerator-control"></span>

With the accelerator pedal, you ask for more or less torque. In a modern diesel, the
engine’s computer mainly changes how much fuel it injects. Most modern petrol cars use
**electronic fuel injection** too. The computer controls how much air goes in and tells
the injectors how much fuel to spray. Depending on the engine, they spray it into the
air passage leading to the cylinder or straight into the cylinder.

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

In most cars, the RPM you get depends on the torque the engine makes and the resistance
it has to overcome. The same pedal position can give different RPM.

The **load** is the torque needed to turn whatever the engine is driving. It changes
as you drive and as you switch equipment on or off. Turning on the air conditioning
adds load, so RPM can dip before the engine makes enough extra torque to catch up.

<details id="what-changes-the-load"><summary>What changes the load?</summary>

- **Air conditioning.** In many cars a belt from the engine drives the **compressor**.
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

<span id="idle-and-the-key"></span>

[Idle](glossary.md#idle) is the slow speed the engine tries to hold while you’re stopped
with your foot off the accelerator. The maker sets a target RPM high enough for the
engine to run smoothly and low enough to save fuel. If the target is too low, the engine
may shake and a small load can make it stall. Many engines idle a little faster until
they warm up.

**Idle control** keeps the engine near that target. The engine’s computer watches the
RPM with sensors. If it drops, the computer asks for more torque. If it rises, the computer asks for
less (even if you do not touch the pedal).

<details id="how-did-older-cars-idle"><summary>How did older cars idle?</summary>

**Petrol**

Many older petrol cars set idle with a screw that holds the throttle slightly open.
Some have a device that opens the throttle a little farther when the air conditioning
comes on, so the extra load doesn’t make the engine slow down as much.

![A screw rests against the throttle arm and holds the throttle flap slightly open. A small amount of air passes through the gap.](img/idle-screw.svg "The idle screw leaves a small opening for air.")

[Idle settings in a 1984 Chevrolet service manual](https://charm.li/Chevrolet/1984/Camaro%20V8-305%205.0L%20VIN%20H%204-bbl/Repair%20and%20Diagnosis/Powertrain%20Management/Fuel%20Delivery%20and%20Air%20Induction/Idle%20Speed/Adjustments/Idle%20Speed/)

**Diesel**

Many older diesels use a mechanical **governor** to hold idle speed. The engine spins
a pair of weights. If RPM drops, a spring moves the weights inward and a linkage makes
the injection pump give the engine more fuel. If RPM rises, the weights swing farther
out and the linkage cuts back the fuel. This helps the engine stay near its idle speed
as the load changes.

![When RPM falls, the spring moves the spinning weights inward and the injection pump supplies more fuel. When RPM rises, the weights swing outward and the pump supplies less fuel.](img/mechanical-governor.svg "A mechanical governor adjusts the fuel when engine speed changes.")

[How a governor works in the U.S. Department of Energy handbook](https://www.energy.gov/sites/default/files/2026-04/DOE-HDBK-1018-93_VOL1.pdf#page=54)

<!-- Mechanical diesel idle control https://www.nhtsa.gov/sites/nhtsa.gov/files/documents/13638_diesel_icereport_100518-v4-tag.pdf#page=24 -->

</details>

At a steady idle, the engine makes just enough torque to overcome its own friction and
run whatever it’s driving. In the interactive demo below, **0% extra load** means the
engine has only its own parts to turn. It still burns fuel to overcome friction, move
air and pump oil. Much of that fuel’s energy leaves as heat in the exhaust or through
the cooling system. An ideal shaft with no load or friction would need no power to keep spinning.

RPM rises when the engine makes more torque than it takes to turn its own parts and
whatever it’s driving. RPM holds steady when those two amounts match and falls when
the engine makes too little torque. That’s why the same pedal position can give a
different RPM on a hill than on level ground. The [rev limiter](glossary.md#rev-limiter)
sets how fast the engine can spin under its own power.

Let go of the accelerator and the engine makes less torque. In neutral (load disconnected), friction slows
it back to idle. In gear, the moving wheels can keep the engine turning as the vehicle
slows. When you switch the engine off at a standstill, fuel stops flowing and friction
brings the crankshaft to a stop.

### What makes an engine stall?

An engine **stalls** when it slows too much to keep itself turning. The crankshaft
stops even though the ignition is still on.

In a manual car, the [clutch](coupling.md) connects the engine to the wheels through
the gearbox. With the clutch pedal down, the engine can spin on its own. As you lift
the pedal, the clutch grips harder and can pass more torque to the wheels. This lets
the engine take on the load a little at a time.

A car’s **inertia** makes it resist changes in speed. Getting it moving quickly takes
a lot of torque. If the clutch grabs suddenly (or if the load rises sharply for another
reason), the engine may need more torque to hold its speed than it is making at that
moment. The spinning flywheel gives up some of its stored energy as RPM drops. If
the engine slows too far, the flywheel can no longer carry the pistons through
compression between power strokes, and the engine stalls.

<div class="widget" data-widget="engine-speed"></div>

<div class="widget-limits" hidden>

The starter spins the example engine with the extra load disconnected. Once the engine
is running, the illustration holds the load you set steady. Idle control can supply
only a limited amount of extra torque. Above idle, the illustration uses a simple
pedal-to-torque rule. A real engine’s available torque also changes with RPM, as the
torque curve below shows.

</div>

## The torque curve

A [torque curve](glossary.md#torque-curve) is a graph of how hard the engine can twist at
each RPM when you press the accelerator all the way down. The more fresh air a cylinder
takes in, the more fuel it can burn for a stronger push on the piston.

<div class="widget" data-widget="torque-curve"></div>

<div class="widget-limits" hidden>

The graph shows four Carlito engines with the pedal all the way down. It joins a few
points with straight lines. The power shown is what the engine makes before parts such
as fans and pumps use some of it. The graph ends at redline. The RPM readout in Carlito
can go past it when the wheels drive the engine that fast.

</div>

- At **low RPM**, some air can get pushed back out if the inlet valve stays open after
  the piston starts moving up. At higher RPM, the faster incoming air has more momentum,
  so it can keep flowing in until the valve closes. A [turbocharger](glossary.md#turbocharger)
  may also supply less extra air at low speed. With less torque available, the vehicle
  can feel slow to pick up speed in a high gear.
- In the **middle of the range**, the air passages and valve timing often help the
  cylinders fill better. Many engines make their strongest twist here. In the same
  gear, more engine torque gives the wheels a harder push.
- At **high RPM**, the valves spend less time open on each stroke, so less air may get
  in. As parts move faster through thin layers of oil (the crankshaft in its bearings,
  the piston rings against the cylinder walls), the oil can create more drag. The engine also
  has to move air through narrow passages more quickly (doubling the air speed can
  take about four times the pressure difference). These losses can use up more torque.
  Power can keep rising for a while even as torque falls because the crankshaft is
  turning faster.
- Near the **redline**, the pistons and other moving parts are working close to their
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

Exhaust gas spins a wheel called a **turbine**. The turbine turns a shaft that drives
another wheel called a **compressor** at the same speed. The shaft carries the turning
power, and the exhaust and fresh air flow through separate passages. The compressor
squeezes fresh air into the engine so it can burn more fuel in each power stroke.

A turbocharger sits near the engine, with one side connected to the exhaust and the
other to the air intake. Turbochargers are common on diesel trucks and tractors, and
many petrol cars use them too.

![Hot exhaust from the engine spins the turbine. A shared shaft turns the compressor, which takes in fresh air and sends compressed air to the engine.](img/turbocharger.svg "Exhaust gas turns the turbine, which drives the compressor.")

At low engine RPM, there are fewer exhaust pulses each second. The exhaust flow
often has less energy to spin the turbine, so the compressor raises the air pressure
by less. After you press the accelerator, the turbo can also take a moment to spin
faster and build that extra pressure, called **boost**.

<!-- Turbocharger layout and operation https://www.garrettmotion.com/knowledge-center-category/oem/basic/
     Exhaust flow at low RPM and response time https://www.garrettmotion.com/it/knowledge-center-category/turbo-replacement/turbo-lag-causes-effects-and-solutions/ -->

</details>

Compare how slowly the semi’s engine spins with how hard it can twist in Carlito. On
the saloon’s graph, look for the stretch where torque levels off while power keeps rising.

| Engine | Idle (rpm) | Most torque (N·m) | Redline (rpm) |
| --- | --- | --- | --- |
| Saloon (petrol) | 900 | 185 | 6,800 |
| Medium truck (diesel) | 700 | 1,000 | 2,900 |
| Semi truck (diesel) | 600 | 2,300 | 2,100 |
| Farm tractor (diesel) | 800 | 700 | 2,350 |
<!-- torque_curve, idle_rpm, redline_rpm in sedan_spec.tres, garbage-truck_spec.tres, semi_spec.tres and tractor-kenney_spec.tres -->

<span id="the-crank-is-a-spinning-mass"></span>

<span id="the-throttle-and-the-pedal-map"></span>

## What the accelerator asks for

In many **petrol cars**, a sensor tells the engine computer how far you’ve pressed
the accelerator. A [pedal map](glossary.md#pedal-map) is the rule the computer uses to
turn that reading into a torque request. It then adjusts the throttle flap and adds
fuel to match the air. In older cars, the pedal may pull a cable that opens the flap
directly.

The graph shows two example maps at the same engine RPM. Both ask for full torque
with the pedal all the way down. At half pedal, the gentler map asks for a quarter of
the available torque, and the quicker one asks for three quarters. A gentler map can
make it easier to move a little at a time in traffic.

![Two example curves plot requested torque against pedal position. At half pedal, the gentle curve asks for 25 percent and the quicker curve asks for 75 percent. Both reach 100 percent at full pedal.](img/pedal-map.svg "Example pedal maps at a fixed engine RPM.")

Many modern **diesel trucks** also turn pedal position into a torque request. The
computer mainly adjusts how much fuel it injects to make that torque. Road speed
depends on the gear and the load, and the [speed governor](#limits-the-rev-limiter-and-the-speed-governor)
can reduce drive as the truck approaches its speed limit.

On many geared **tractors**, the foot or hand throttle sets the engine RPM you want.
The [engine governor](#the-tractors-governor) measures RPM and adjusts fuel as the
load changes. Some tractors have a separate travel pedal, so you can change how fast
the tractor moves while the hand throttle keeps the engine at a steady speed.

From the driver’s seat, a car and a truck with this kind of pedal are similar. Press
farther and you ask for a stronger push, though a loaded truck may take longer to
pick up speed. A tractor’s engine-speed throttle feels more like choosing how fast
the engine should run. When the load increases, you can hear the engine slow a little
and then pick up again while you leave the throttle where it is.

<!-- Electronic pedal and torque requests https://www.bosch-mobility.com/en/solutions/air-management/accelerator-pedal-module/
     Diesel torque request and fuel control https://openecu.com/wp-content/uploads/2022/09/Diesel_Strategy_Overview.pdf#page=7
     Foot and hand throttle on geared tractors and travel pedals on hydrostatic tractors https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/legacy/cceomview/omlvu12593_f1/Output/OMLVU12593_F15.html -->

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

In neutral, the wheels are free to roll without turning the engine, so you lose that
slowing effect. Many modern engines also stop using fuel while the wheels keep the engine
turning above idle. In neutral, the engine needs fuel to keep itself idling.

## Limits: the rev limiter and the speed governor

- The [rev limiter](glossary.md#rev-limiter) reads **engine RPM**. It protects the engine
  from revving too high under its own power. In Carlito it cuts fuel at redline. In a
  low gear downhill, the wheels can still turn the engine past redline.
- The road-speed [governor](glossary.md#governor) reads **vehicle speed**. A fuel-cut
  governor reduces drive as the vehicle approaches its set speed, even if the pedal
  stays down. That’s how Carlito’s road governor works on vehicles with stepped gears.
  Gravity can still carry the vehicle past that speed downhill. Some real vehicles
  have a separate downhill speed control that can apply the brakes.

<!-- Downhill overspeed with a drive limiter https://www.fordservicecontent.com/Ford_Content/Catalog/owner_information/2KF012720AA_2022.02_en_.pdf#page=152
     Brake-assisted downhill control https://www.volvocars.com/en-ca/support/car/v60-cross-country/19w17/article/f1df148bc7f01a62c0a81f6f0b6b960e/6ad2ed5cc7f4dc58c0a81f6f114e051a/754ebd3f8e0b2cfbc0a8015102d981f8/ -->

## The tractor's governor

A tractor’s engine can drive a mower as well as the wheels. When the mower reaches thick
grass, it takes more effort to spin and the engine starts to slow down. The tractor’s
[governor](glossary.md#all-speed-governor) adds fuel to keep the engine close to the rpm you
set. When the mower reaches short grass again, the governor uses less fuel.

The pedal and the [hand throttle](glossary.md#hand-throttle) can each set the engine speed.
In Carlito, the tractor uses whichever asks for the higher RPM. On a real geared tractor,
the hand throttle can supply the engine speed for driving with your foot off the
accelerator. The gear selector and clutch control when and how the wheels are driven.
The same steady engine speed is useful for the [power take-off](glossary.md#pto), or PTO,
which passes power to a tool like the [mower](implements.md).

A governor with [droop](glossary.md#droop) lets RPM settle a little lower as the load
increases. The lower RPM lasts while the extra load stays on, even when the engine has
torque to spare. RPM rises toward the setting when the load eases.

Both curves below show the engine slowing when the load suddenly increases, like
when the mower reaches thick grass. The extra load stays on. A governor set up to
hold the original RPM brings it back up to that speed. With droop, the engine
recovers partway and settles a little lower.

![Engine RPM over time after a sustained increase in load. Both curves dip. The curve without droop returns to its starting RPM. The curve with droop settles below its starting RPM.](img/governor-droop.svg "Example RPM responses to the same increase in load.")

<details><summary>Why do tractors use droop?</summary>

Droop helps keep the engine from repeatedly speeding up and slowing down when the
load changes. In thick grass, the engine can give the mower more torque and settle
at a slightly lower RPM. The change in sound lets the driver hear that the tractor
is working harder.

<!-- Speed stability https://www.woodward.com/products/wp-content/uploads/sites/3/2024/08/26260_NEW.pdf#page=19
     Operator feedback https://media.kubota.io/uploads/M100GX%C2%B7M110GX-M126GX%C2%B7M135GX-Tractor-Operator-Manual.pdf#page=72 -->

</details>

In Carlito, if you set the tractor to 2,000 rpm, the governor reaches full fuel at
about 1,870 rpm. If the load keeps rising past what full fuel can handle, RPM can
fall further.

<!-- tractor-kenney_spec.tres governor_droop 0.07; full fuel at setting / (1 + droop) -->
<!-- Hand throttle on a geared tractor https://manualzz.com/doc/54221377/new-holland-boomer-41--boomer-47-operator-s-manual -->

## Other parts in and around the engine

- **Camshaft and timing drive.** A toothed **timing belt**, **timing chain** or set of
  gears connects the crankshaft to one or more camshafts. Raised lobes on each camshaft
  push the valves open, and springs close them. In a four-stroke engine, the drive
  turns each camshaft once for every two crankshaft turns and keeps the valves in
  step with the pistons.
- **Accessory belt.** A belt often visible outside the engine takes power from a
  crankshaft pulley to run equipment such as the alternator and air-conditioning
  compressor. A **serpentine belt** winds around several pulleys to drive them together.

![On the left, a timing belt loops around a large camshaft pulley above a smaller crankshaft pulley. On the right, a belt from the crankshaft loops around the alternator and air-conditioning compressor pulleys.](img/engine-belts.svg "The timing drive sets the camshaft’s rotation. The accessory drive takes power from the crankshaft to run equipment.")

- **Engine block and cylinder head.** The block contains the cylinders. The head closes
  them at the top and usually holds the valves. The **head gasket** seals the joint around
  the cylinders and the passages where oil and coolant flow.
- **Oil pump, filter and sump.** In a typical engine, oil collects in the sump, a pan
  underneath the engine. The pump sends it through a filter and on to moving parts.
  A thin film of oil keeps surfaces like the crankshaft and its bearings from rubbing.
- **Glow plugs.** Many diesels use these small electric heaters to warm the combustion
  chamber so fuel ignites more readily during a cold start.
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

<!-- Camshaft timing https://us.haynes.com/blogs/tips-tutorials/beginners-guide-what-timing-belt-chain
     Accessory drive https://www.gatesconnect.com/content/gates/au/en/innovations-and-solutions/automotive-and-on-highway-solutions/protect-the-ride.html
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

- Carlito prevents [stalling](#what-makes-an-engine-stall) by adding fuel at idle
  or opening the clutch to disconnect the engine from the gearbox.
- Carlito starts the engine at idle when you select Ignition. A real engine usually
  needs a starter motor. A real key switch can also have a separate radio setting.
- All Carlito petrol cars share one pedal map for torque. The diesel vans, trucks
  and semis request fuel in step with the pedal (half pedal asks for half fuel).
  The tractor’s accelerator sets a target engine RPM.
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
| `engine_load` | out | % | How hard the engine is twisting compared with its strongest twist at any rpm. Hauling a load or running a tool can raise it (truck and tractor). |
| `speed_limit` | out | km/h | The governor’s road-speed setting. Zero means there is no limit set. |
| `fuel_rate` | out | L/h | How much fuel the engine is using, in litres per hour. |
<!-- contract/carlito_contract.json: accel, key, hand_throttle, rpm, throttle, engine_load, speed_limit, fuel_rate -->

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
<a class="photo-enlarge" href="img/engine-gallery/bmw-inline-six-block.jpg" target="_blank" rel="noopener" aria-label="Open the BMW cylinder block photo"><img src="img/engine-gallery/bmw-inline-six-block.jpg" width="960" height="680" loading="lazy" alt="Six circular bores in a straight row across the top of a bare engine block."></a>
<figcaption>BMW N52 engine block. Each piston slides inside one of the six bores. Photo by 160SX, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:BMW_6-cylinder_block_Al-Mg.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<!-- Valve labels https://pt.wikipedia.org/wiki/V%C3%A1lvula_(motor)#Constitui%C3%A7%C3%A3o_e_funcionamento -->
<figure>
<a class="photo-enlarge" href="img/engine-gallery/cylinder-head-valves.jpg" target="_blank" rel="noopener" aria-label="Open the cylinder head photo"><img src="img/engine-gallery/cylinder-head-valves.jpg" width="596" height="447" loading="lazy" alt="Two angled valves in a cutaway cylinder head, with numbered arrows pointing to the valves, springs and cams."></a>
<figcaption>Cylinder head cutaway. The cam (5) presses the tappet (4) to open the valve. The spring (3) returns the valve head (1) to its seat (6). The stem (2) slides in the guide (7). Photo by Stahlkocher, annotated by AntoniusJ, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Cabe%C3%A7a_de_motor_vista_em_corte_V%C3%A1lvulas.JPG">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="photo-enlarge" href="img/engine-gallery/porsche-carburettor.jpg" target="_blank" rel="noopener" aria-label="Open the Porsche carburettor photo"><img src="img/engine-gallery/porsche-carburettor.jpg" width="960" height="638" loading="lazy" alt="A cutaway carburettor with blue intake passages beside a brass float."></a>
<figcaption>Porsche triple carburettor. The brass float sits in the bowl between the air passages. The throttle flap is at the bottom of the left passage. Photo by BerndB, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Porsche-carburetor-cutaway.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="photo-enlarge" href="img/engine-gallery/garrett-turbocharger.jpg" target="_blank" rel="noopener" aria-label="Open the Garrett turbocharger photo"><img src="img/engine-gallery/garrett-turbocharger.jpg" width="960" height="720" loading="lazy" alt="Two yellow wheels joined by a horizontal shaft inside a turbocharger housing cut open and painted red along the cut."></a>
<figcaption>Garrett AiResearch turbocharger from a Valmet diesel. The exhaust turbine on the left and the compressor on the right share a shaft. Photo by Tommi Nummelin, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Sectioned_Garrett_AiResearch_turbocharger.JPG">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="photo-enlarge" href="img/engine-gallery/gaz-21-engine.jpg" target="_blank" rel="noopener" aria-label="Open the GAZ-21 engine photo"><img src="img/engine-gallery/gaz-21-engine.jpg" width="960" height="700" loading="lazy" alt="Side of a restored petrol engine, with a black starter motor below the ignition distributor and a glass-bowl fuel pump to its left."></a>
<figcaption>GAZ-21 petrol engine. The black starter motor sits low on the side, below the distributor and beside the glass-bowl fuel pump. Photo by DL24, <a href="https://creativecommons.org/publicdomain/zero/1.0/">CC0 1.0</a>, <a href="https://commons.wikimedia.org/wiki/File:GAZ-21_engine_restored_left.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="photo-enlarge" href="img/engine-gallery/subaru-flat-four.jpg" target="_blank" rel="noopener" aria-label="Open the Subaru flat-four photo"><img src="img/engine-gallery/subaru-flat-four.jpg" width="960" height="560" loading="lazy" alt="Side view of a low, wide Subaru engine on the left attached to a cutaway transmission on the right."></a>
<figcaption>Subaru FA20F petrol engine and transmission. The engine on the left is a flat-four, with two cylinders lying horizontally on each side of the crankshaft. Photo by TTTNIS, <a href="https://creativecommons.org/publicdomain/zero/1.0/">CC0 1.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Subaru_FA20F_cutaway_02.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="photo-enlarge" href="img/anatomy/tractor-engine.jpg" target="_blank" rel="noopener" aria-label="Open the AGCO Sisu engine photo"><img src="img/anatomy/tractor-engine.jpg" width="500" height="375" loading="lazy" alt="A tractor diesel engine with a yellow cut surface exposing a silver piston and the parts below it."></a>
<figcaption>AGCO Sisu Power 49 AWI four-cylinder tractor diesel. The yellow cut surface exposes a piston in its cylinder on the right. Photo by Tommi Nummelin, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:AGCO_Sisu_Power_49_AWI_diesel_engine_cutaway.JPG">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="photo-enlarge" href="img/engine-gallery/man-v8-diesel.jpg" target="_blank" rel="noopener" aria-label="Open the MAN V8 diesel photo"><img src="img/engine-gallery/man-v8-diesel.jpg" width="960" height="627" loading="lazy" alt="Three exposed diesel cylinders with the middle piston higher than its neighbours and a fuel injector pointing down above each one."></a>
<figcaption>MAN TGX truck diesel V8 cutaway. The three exposed pistons sit at different heights, each below a fuel injector. Photo by Olivier Cleynen, resized, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Cutaway_of_a_MAN_V8_Diesel_engine.jpg">Wikimedia Commons</a>.</figcaption>
</figure>
