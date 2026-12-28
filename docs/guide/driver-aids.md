[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# ABS, traction and stability control

<p class="lead">The anti-lock braking system (ABS) helps you steer while braking.
Traction control (TC) limits wheelspin as you accelerate. Electronic stability control (ESC)
helps the car follow the bend when it starts to slide.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="ABS, traction and stability control on every road car and van; one racing car has only traction control, the other nothing">Car</span>
<span class="badge yes" title="ABS, traction control and stability control on every truck, with roll stability; ABS and roll control on the semi-trailers">Truck</span>
<span class="badge no" title="None: a farm tractor's driver works the diff lock and front drive by hand">Tractor</span>
</div>

A tyre grips best just before it starts to slide. A driver braking hard on a wet road cannot feel
where that point is for each of four tyres, let alone hold them all there. How does a modern car
manage it?

## When do the aids step in?

On a dry road, you can drive all day without any of the three stepping in. They keep watching
even when they have nothing to correct. What matters is how much grip you ask for compared with
[how much the tyres have](slip.md#the-grip-curve).

Imagine crossing a patch of black ice. Even with your foot steady on the pedal, a driven wheel
can start spinning as you accelerate, so TC cuts power. If you're braking gently instead, the
same drop in grip can bring a wheel close to locking and trigger ABS. In a bend, the rear tyres
might reach the ice while the front tyres are back on dry road. The tail starts to swing out
and ESC can step in even if you're pressing neither pedal.

None of the three can add grip. The tyres have to
[share what they have between braking and turning](slip.md#sharing-grip-between-braking-and-turning).

## ABS

A locked wheel stops turning while the car is still moving. Turn the steering wheel and the
locked front tyres keep sliding in much the same direction. To steer again, they need to roll.

![Four wheel-speed sensors report to the ABS unit, which can adjust brake pressure separately at each wheel.](img/abs-sensors.svg "How ABS can ease one brake while the other three keep braking.")

Each sensor measures **how fast its wheel turns**. The [ABS](glossary.md#abs) computer uses those
readings to estimate how fast the car is moving. If one wheel slows much faster than the car,
the computer opens a valve to reduce pressure at that brake. As the wheel picks up speed again,
the computer builds pressure back up. It can repeat this many times a second.
<!-- https://www.bosch-mobility.com/en/solutions/braking-systems/antilock-braking-system/ -->

### Why did drivers learn to pump the brakes?

Before ABS, drivers were often taught to press and release the brake pedal repeatedly in a skid.
Each release gave locked wheels a chance to roll again, so the driver could steer. The drawback
was that lifting off eased **all four** brakes, even on wheels that still had grip.

**In an emergency stop with four-wheel ABS, press hard and hold the pedal down.** Steer where
you want to go. You may hear a rattle or feel the pedal pulse as ABS works. Keep the pressure
on so the system can adjust each brake. Pumping the pedal interrupts that braking.
<!-- https://www.pa.gov/agencies/dmv/driver-services/pennsylvania-drivers-manual/online-drivers-manual/special-circumstances-and-emergencies -->

### How far does the car travel?

Compare two hard stops from 100 km/h. Both speeds below are **car speeds over the road**.
Without ABS, all four wheels lock in this example. Move the time slider to see how fast that
car is still sliding when the car with ABS stops. The distances show how far each car has
travelled by that instant. The friction force is the backwards push
of the road on all four tyres together. The bars show that force in kilonewtons (kN)
while each car is braking. They stay on screen after the cars stop.

<div class="widget" data-widget="abs-stop"></div>

<div class="widget-limits" hidden>

This example uses the 1,150 kg sedan on level ground. Ideal ABS holds the tyres at peak grip.
Locked tyres slide at 80% of that peak on [Carlito's grip curve](slip.md#the-grip-curve).
Both stops start with full braking. The calculation leaves out reaction time, air drag,
rolling resistance and limits on brake force.
<!-- widgets/abs-stop.js -->

</div>

On pavement, keeping the tyres near peak grip usually shortens the stop. On loose gravel or
deep snow, a locked wheel can push up a wedge of material that slows the car even faster.
The main benefit of ABS is that you can still [steer while braking](forces.md#example-emergency-stop).

## Traction control

Traction control limits wheelspin as you accelerate. It steps in
when the driver asks for more than the tyre can take
([see the forces](forces.md#example-pulling-away)). A spinning wheel has passed the peak of the grip
curve, so it pushes less and the car accelerates less, and on ice or mud it digs itself in. The
system sees it the same way ABS does: a driven wheel turning much faster than the car is moving
(compared with the other wheels) is spinning. Depending on the vehicle, it reduces the engine's
torque, brakes the spinning wheel, or both. You may also see traction
control called **ASR**, short for *anti-slip regulation*.
<!-- Volkswagen Polo, Safety https://www.volkswagen-newsroom.com/en/the-new-polo-international-driving-presentation-3102/download#page=44 -->

Braking one spinning wheel helps for a second reason. The ordinary
[differential](differentials.md) sends the same torque to both driven wheels, so a wheel on ice
can only take a tiny torque, and the wheel on grip gets no more than that. Putting a brake on the
spinning wheel makes it able to take more torque, and the other wheel gets the same extra. For
example, if the wheel on ice spins as soon as it gets 100 N·m (newton-metres), the wheel on dry
road also gets only 100 N·m, although it could use 1,000. Brake the spinning wheel with 400 N·m,
and it now takes 100 + 400 = 500 N·m before it spins, so the wheel on dry road gets 500 N·m too,
five times as much push.

Some systems also prevent engine braking from making the driven wheels slide on a slippery road
(see [the engine](engine.md#friction-and-engine-braking)).

## Stability control

![Two cars turning left, seen from above. The first is spinning: its tail swings out, and stability control brakes its outer front wheel. The second is running wide: it turns too little, and stability control brakes its inner rear wheel.](img/esc.svg "Stability control braking one wheel.")

[Stability control](glossary.md#stability-control) (ESC) watches the whole vehicle rather than one
wheel. From the steering and the speed, it works out how fast the vehicle should be turning. It
compares this with how fast it really is turning (measured by sensors), and steps in when the two
differ too much.

How can braking one wheel turn a whole car? A braked wheel pulls on its own side of the car, like
a rower who drags one oar in the water: the car swings towards the braked side. So the system picks the
wheel whose pull turns the car the way it needs.

- If the car turns **too much**, with its tail swinging out (oversteer), ESC brakes the outer
  front wheel. That pulls the nose back out of the turn.
- If the car turns **too little** and runs wide (understeer), ESC brakes the inner rear wheel.
  That pulls the nose into the turn.
- In both cases, it can also reduce the engine's torque, which slows the car and gives the tyres
  more grip to spare.

### How do the three work together?

In many cars, one electronic control unit (ECU) runs all three functions. You may hear it
called the **ABS/ESC module** or the **ESP unit** (electronic stability program). It shares
wheel-speed readings and brake valves across all three jobs and can ask the engine computer
to reduce torque.
<!-- https://www.bosch-mobility.com/en/solutions/braking-systems/electronic-stability-program/ -->

Suppose you brake in a left bend and the tail swings out. ESC wants more braking on the right
front wheel to straighten the car. If that wheel starts to lock, ABS limits the pressure there.
Both are working at once. Accelerate out of the bend and TC can limit wheelspin while ESC
still checks whether the car is [turning as intended](understeer.md).
<!-- docs/sources.md § Stability control, R140 6.3 [178] -->

### Roll stability on trucks

A truck can roll over before its tyres slide, because its load sits high above the ground (see
[Weight transfer and rollover](weight-transfer.md#wheel-lift-and-rollover)). So the stability
control of a truck has a second job, called
[roll stability control](glossary.md#roll-stability-control). When the sideways acceleration gets
close to what would lift a wheel, it brakes the truck (and its trailer) and cuts the fuel.

Slowing down is the right answer because the sideways acceleration in a bend depends on the speed
squared. For example, a truck that takes a bend at half the speed needs only a quarter of the
sideways acceleration. The system has to act before a wheel lifts, because once a wheel is off the
ground the truck is already close to going over.

Semi-trailers can also have their own roll control, in their own brake system (European rules
require it on most large trailers with air suspension). It reads the trailer's own sensors and
brakes the trailer by itself, whatever the truck in front is doing. Why does the trailer need its
own? The truck in front cannot feel the trailer's wheels going light; only the trailer's own
sensors can.
<!-- docs/sources.md § Stability control, R13 5.2.2.23 [179]: "roll-over control on air-sprung O3/O4 trailers with up to 3 axles" (recorded there as sourced; not reopened for this page) -->
<!-- R13 Annex 21 2.2.2(a) [179], docs/sources.md: the trailer reads "the tyres' vertical force (or at least lateral acceleration and wheel speeds)" -->


## The dashboard lamps

![A button showing a car with two wavy skid marks and OFF below it, beside an amber ABS warning lamp in a circle.](img/esc-off.svg "Two common dashboard symbols. Only the one on the left is a button.")

### Can I switch ABS off?

Most road cars have no ABS switch. The skidding-car **OFF** button usually changes traction
or stability control. For example, on some Hyundais a brief press limits traction control
and a longer press disables both TC and ESC. ABS stays on.

Leave the aids on for normal driving, including on icy roads. If you're stuck in deep snow
or mud, traction control can cut power just when you need a little wheelspin to get moving.
If your owner's manual allows it, use the button briefly to get free, then switch the aids
back on. Check the manual for what a press does in your car.
<!-- https://ownersmanual.hyundai.com/full_webhelp/MEa/2026/en_US/idde8129c14df.html -->

### What lights up?

On **real dashboards**, several lamps light briefly at start-up as a check. After that,
these are common meanings. Some cars use the same skidding-car symbol for TC and ESC.

| Real vehicle | What the driver sees |
| --- | --- |
| Skidding car | Flashes when TC or ESC intervenes. A steady light can indicate a fault. |
| Skidding car with OFF | Traction or stability control has been limited or switched off. |
| ABS | A light that stays on warns of a possible ABS fault. Have the system checked. |
| Trailer ABS | A persistent warning on a truck can indicate a fault in the trailer's ABS. |
<!-- https://ownersmanual.hyundai.com/full_pdf/NX4OB/2026/en_US#page=88 -->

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
  out in advance. ESC uses the full speed across the ground while the vehicle moves nose first.
  Below 20 km/h, or when the vehicle moves exactly sideways or backwards, yaw braking stops
  immediately, even in a forward gear. Truck roll stability steps in at 70 % of the lift point
  measured for each truck and load. Its brakes release gradually.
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
