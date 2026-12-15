[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Implements and the PTO

<p class="lead">This page explains the five ways a tractor carries, pulls and powers its tools,
and the forces each one brings.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge no" title="No implements">Car</span>
<span class="badge some" title="The garbage truck's PTO drives its refuse body; the tipper semi-trailer's PTO raises it">Truck</span>
<span class="badge yes" title="Four implements and a trailer, on the hitch, the PTO, the hydraulics and the implement bus">Tractor</span>
</div>

A plough hangs from the tractor when it crosses a road. A trailer rolls behind on its own wheels.
Look between the rear tyres and you can see where each one attaches.

## Five connections

Farm tools are called [implements](glossary.md#implement). A tractor can have both a drawbar
and a three-point hitch, but a tool normally uses **one or the other**.

1. **Three-point hitch.** Two lower arms and a top link pull a mounted tool and let the tractor
   lift it clear of the ground.
2. **Drawbar.** A trailer pivots at **one attachment point** low on the tractor.
   The trailer's own wheels carry most of its weight.

<span class="sources">[Farmtrac 6045 operator's manual, mounted and trailed equipment](https://tractormanualz.com/wp-content/uploads/2020/08/Farmtrac-6045-Operators-Manual.pdf#page=45)</span>

The other three connections supply power or carry messages. Either kind of tool can use them.

3. **Power take-off (PTO).** A rotating shaft drives moving parts such as a mower's blades.
4. **Hydraulic remote.** Oil flows through hoses to move a piston, for example to tip a trailer.
5. **Implement bus (ISOBUS).** A cable carries commands to the tool and readings back to the cab.

![Rear of a tractor with two lower arms and a top link around the PTO, a drawbar below and separate connections for oil and data.](img/five-connections.svg "A mounted mower uses the three-point hitch and the PTO. A tipping trailer can use the drawbar and a hydraulic hose.")

<figure>
<img src="img/anatomy/tractor-drawbar.jpg" alt="A green drawbar projects below and between the two lower arms on a John Deere tractor">
<figcaption>Find the pin hole in the low, flat drawbar. The two arms above it belong to the hitch. Photo: Peter Mooney, CC BY-SA 2.0, <a href="https://commons.wikimedia.org/wiki/File:John_Deere_3050,_three-point_linkage,_PTO_and_swinging_drawbar.jpg">Wikimedia Commons</a>.</figcaption>
</figure>
<figure>
<img src="img/anatomy/tractor-hitch.jpg" alt="Two lower arms reach back from an orange tractor, with the adjustable top link stowed upright">
<figcaption>The top link folds up between jobs. Photo: This user loves Krittaya., public domain, <a href="https://commons.wikimedia.org/wiki/File:Three-point_linkage_of_a_Kubota_tractor.jpg">Wikimedia Commons</a>.</figcaption>
</figure>
<figure>
<img src="img/anatomy/tractor-pto.jpg" alt="Close view of the ridges along the short PTO output shaft">
<figcaption>The ridges on the PTO stub fit matching grooves inside the shaft coupling. Photo: bdk, CC BY-SA 3.0, <a href="https://commons.wikimedia.org/wiki/File:Zapfwelle_eines_Traktors_-_power_take-off_of_a_tractor.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

## The drawbar

We have already compared the drawbar with the fifth wheel in
[Trailer couplings](towing.md#drawbar). Here we look more closely at how the drawbar
connects an implement to the tractor.

The tractor's drawbar is the low bar with a hole in it. The bar reaching forward from the
trailer is also called a drawbar. Its end forms a ring, or **eye**. One upright
pin passes through the eye to join the two.

![Isometric view of a blue towing eye between the two arms of a tractor fork. An orange pin passes vertically through all three holes.](img/drawbar-eye.svg "The fork arms are spaced apart here to reveal the eye. The two arms hold one pin, so the trailer has one attachment point.")

That single joint can allow [three kinds of movement](towing.md#two-bodies-and-a-joint).

- **Yaw.** In a turn, the eye swings left or right around the upright pin.
- **Pitch.** As the tractor crests a hill, the trailer can still point uphill. It tilts
  about a side-to-side axis through the joint.
- **Roll.** When one trailer wheel drops into a rut, the trailer can lean about the
  length of the drawbar while the tractor stays level.

The pin provides the turning axis. How far the trailer can pitch and roll depends on the
room for the eye to tilt in the hitch and whether the coupling has a swivel.
<span class="sources">[UN Regulation 147, agricultural couplings and hitch rings](https://unece.org/fileadmin/DAM/trans/main/wp29/wp29regs/2020/R147e.pdf#page=34)</span>

Each view below tests one movement at the same requested angle. The orange dot marks the
single joint. In this example the trailer can swing much farther than it can tilt or lean.
The limits vary with the hitch.

<div class="widget" data-widget="drawbar"></div>
<!-- Carlito farm tipper limits: src/vehicles/tractor/drawbar.gd SWING_MAX_DEG, PITCH_LIMIT_DEG, ROLL_LIMIT_DEG -->

## The three-point hitch

A plough designed for a [three-point hitch](glossary.md#hitch) uses **all three points**.
The tractor raises the two lower arms to lift it. The top link controls how far it tips.

Try the same angle with one, two and three points below to see why the third matters.
The first two settings are thought experiments. With one pivot the plough can swing sideways.
Two lower links keep it facing ahead, but it can still tip about the line between them.
The top link completes the triangle.

<div class="widget" data-widget="hitch-points"></div>

### What if the tool needs to tilt?

Think of a door. You can bolt its frame firmly to a wall and still swing the door on its
hinges. A mower can work the same way. **All three links hold the mounting frame. The
cutting deck hinges on that frame.** If the deck were welded directly to the frame,
the two would have to move together.

In this simplified mower, watch the three orange attachment points as you move the sliders.
The tractor holds the hitch still throughout.

<div class="widget" data-widget="mower-joints"></div>

- **Pitch.** A pin across the frame lets the green arm swing up and down over a ridge.
  The arm carries the whole deck with it.
- **Roll.** A second pin runs along the arm. The blue deck can rock around it, raising
  one edge and lowering the other while the arm stays still.

Each independent rotation is one **rotational degree of freedom**. Here the deck has two.
Some front mowers use these movements to keep the cut even over uneven ground.
<span class="sources">[Fendt Slicer front mower suspension](https://www.fendt.com/au/geneva-assets/widget/28392/347551-fendtslicer-2301-en-web-v4.pdf#page=9)</span>

The joint can also be part of the hitch itself. A close-fitting upright pin acts as a
hinge for **yaw**. A swivel in the drawbar can add **roll**. Some planters even come with
a purpose-built **two-point hitch** for the tractor's lower arms. That option is part of
the planter's design. A three-point implement still needs its top link.
<span class="sources">[UN Regulation 147, drawbar couplings](https://unece.org/fileadmin/DAM/trans/main/wp29/wp29regs/2020/R147e.pdf#page=34) · [John Deere 1775NT planter hitch options](https://www.deere.com/assets/pdfs/region-4/industries/government-and-military-sales/contracts/price-pages/agricultural/Planting_Seeding_Less%20PUKs_01Feb2024.pdf#page=479)</span>

### The tool's weight

<figure>
<img src="img/tractor-plough-hitch.jpg" alt="A tractor carrying a multi-furrow plough clear of the field">
<figcaption>Much of the plough hangs well behind the rear tyres. Photo: JohannesErwinEugen.R, CC BY-SA 3.0, <a href="https://commons.wikimedia.org/wiki/File:Agrostar_6.61_mit_pflug.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

The rear axle acts as a pivot. The farther back the tool's centre of mass sits, the more
weight comes off the front tyres. The rear tyres take that extra load as well as the weight
of the tool itself. The drawing shows how the axle loads change on level ground with the
tool raised and all four wheels on the ground.

<div class="widget" data-widget="implement-load"></div>

Extra load on the rear tyres can [keep them from spinning](forces.md#example-tractor-wheels-spin)
on a climb. But the lighter the front tyres get, the less grip they have for steering.
If [the front lifts](forces.md#example-tractor-front-lifts), the driver loses steering altogether.
Farmers often fit front weights to counterbalance a heavy tool. Once the tool is lowered,
the ground can support part of its weight.

## Draft: pulling through the soil

A plough cutting through the ground holds the tractor back hard, because the soil resists being
cut and turned over. That pull is called the [draft](glossary.md#draft). It depends on:

- **The tool and its width.** A wider plough turns over a wider strip of soil.
- **The depth.** A cut twice as deep moves twice as much soil, so it takes about twice the pull.
- **The soil.** Farmers call clay heavy: its fine particles stick together, so it is harder to cut
  than sand.
- **The speed.** A faster plough meets more soil each second and throws it aside faster.
  For a mouldboard plough, the extra pull rises with the **square of speed**. Doubling speed
  quadruples that extra pull. The force needed just to cut and turn the soil is still there,
  so the total rises less than fourfold.

The agricultural machinery standard estimates the draft *D* in newtons. For a plough, enter
speed *S* in km/h, cut width *W* in metres and depth *d* in centimetres. The soil factor *F*
depends on the soil texture, and *A*, *B* and *C* depend on the tool.
<span class="sources">[ASAE D497.5, §4.1 and Table 1](https://www.tractoresymaquinas.com/wp-content/uploads/2021/07/ASABE_D497.5.pdf#page=3)</span>

<div class="formula"><math display="block">
  <mi>D</mi><mo>=</mo><mi>F</mi><mo>×</mo><mo>(</mo><mi>A</mi><mo>+</mo><mrow><mi>B</mi><mi>S</mi></mrow>
  <mo>+</mo><mrow><mi>C</mi><msup><mi>S</mi><mn>2</mn></msup></mrow><mo>)</mo><mo>×</mo><mi>W</mi><mo>×</mo>
  <mi>d</mi>
</math></div>

The mouldboard plough in the example below has no linear term (*B* = 0). For tools with
*C* = 0, the extra pull rises linearly with speed instead.

Example — a 1.42 m mouldboard plough in medium-textured soil (*F* = 0.70, *A* = 652, *B* = 0,
*C* = 5.1) at 7 km/h and 25 cm deep.

<div class="formula"><math display="block">
  <mn>0.70</mn><mo>·</mo><mo>(</mo><mn>652</mn><mo>+</mo><mn>5.1</mn><mo>·</mo>
  <msup><mn>7</mn><mn>2</mn></msup><mo>)</mo><mo>·</mo><mn>1.42</mn><mo>·</mo><mn>25</mn><mo>≈</mo>
  <mrow><mn>22.4</mn><mtext> kN</mtext></mrow>
</math></div>
<!-- plough.gd RATED_DRAFT_N 22410, SHARE_DEPTH_M 0.25, DRAFT_SHAPE (652, 0, 5.1) -->

<details><summary>Compare shallower and faster passes</summary>

At 7 km/h and 12.5 cm deep.

<div class="formula"><math display="block">
  <mrow><mn>22.4</mn><mtext> kN</mtext></mrow><mo>×</mo>
  <mfrac><mrow><mn>12.5</mn><mtext> cm</mtext></mrow><mrow><mn>25</mn><mtext> cm</mtext></mrow></mfrac>
  <mo>≈</mo><mrow><mn>11.2</mn><mtext> kN</mtext></mrow>
</math></div>

At 10 km/h and 25 cm deep.

<div class="formula"><math display="block">
  <mrow><mn>22.4</mn><mtext> kN</mtext></mrow><mo>×</mo>
  <mfrac><mrow><mn>652</mn><mo>+</mo><mn>5.1</mn><mo>·</mo><msup><mn>10</mn><mn>2</mn></msup></mrow><mrow><mn>652</mn><mo>+</mo><mn>5.1</mn><mo>·</mo><msup><mn>7</mn><mn>2</mn></msup></mrow></mfrac>
  <mo>≈</mo><mrow><mn>28.9</mn><mtext> kN</mtext></mrow>
</math></div>

</details>

Draft is a force that the tyres must answer, since the tractor can only pull as hard as its tyres
can push on the field. For example, a tractor pressing on the ground with 50,000 newtons (all four
wheels driven), on a
field where the tyres have a μ of 0.5, can pull at most about 25,000 newtons before its wheels spin.
A plough that needs more than that cannot be pulled, however strong the engine (see
[the coefficient of friction](tyres.md#the-coefficient-of-friction)).

Draft makes the engine work harder, so its speed drops a little on its governor, and it makes the
rear tyres slip more. With an open differential, one rear wheel can spin away while the other
barely turns, since the differential gives both wheels the same torque and a wheel on loose soil
can take little. The farmer can then lock the differential or engage front-wheel drive, so that
more wheels share the push.

## The PTO

<figure>
<img src="img/pto-shaft-guard-topper.jpg" alt="A blue field mower standing on grass, with a yellow shaft in a protective guard running from its gearbox to the end that connects to a tractor">
<figcaption>A PTO shaft on a field mower, inside its yellow guard. Photo: Elliott Brown, CC BY 2.0, <a href="https://commons.wikimedia.org/wiki/File:Port_Agric_Cutlet_Topper_at_Baddesley_Clinton.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

The [PTO](glossary.md#pto) (power take-off) is a splined shaft at the back of the tractor, geared
to the engine. It drives a tool's own machinery (the tines of a power harrow, the blades of a
mower, the disc of a spreader, etc.).

Suppose a mower needs **540 rpm** at the shaft. The driver selects the 540 rpm PTO gear
(another common choice is 1,000 rpm). This fixes the ratio between engine and shaft. If the
engine slows by 10%, the shaft slows by 10% too, from 540 to 486 rpm.

**How do you keep the blades up to speed?** The driver sets the hand throttle to the engine
speed that gives 540 rpm at the shaft. In thicker grass the [all-speed governor](glossary.md#all-speed-governor)
adds fuel to keep the engine near that speed. If the load is too great, both speeds fall.
Shifting down lets the mower tackle less grass each second and gives the engine a chance to recover.

**How do you mow more slowly?** A separate set of gears drives the wheels. A lower gear lets
the tractor cover less ground each second while the blades keep turning just as fast. Easing
off the throttle would slow the blades too. At a fixed engine speed a stepped gearbox gives
one wheel speed per gear, so you cannot pick a speed halfway between two gears. That's one
reason tractors have so many gears. A continuously variable transmission can also give you
the speeds in between.
<span class="sources">[Land Pride mower manual](https://cdn-assets.landpride.com/ari/attach/lp/public/manuals/310-302m.pdf#page=14) · [Case IH tractor transmissions](https://www.caseih.com/en/cis/our-innovations/transmission-technology)</span>

The **PTO switch** engages or disengages the shaft. The speed selector sets the gear ratio
and the hand throttle sets the engine speed the governor tries to maintain.

Use the shaft torque *T* in N·m and the shaft speed *n* in rpm to get the power *P* at
the PTO in watts.

<div class="formula"><math display="block">
  <mi>P</mi><mo>=</mo><mi>T</mi><mo>×</mo><mi>n</mi><mo>×</mo>
  <mfrac><mrow><mn>2</mn><mi>π</mi></mrow><mn>60</mn></mfrac>
</math></div>

Example — a tool taking 500 N·m at 540 rpm.

<div class="formula"><math display="block">
  <mrow><mn>500</mn><mtext> N·m</mtext></mrow><mo>×</mo>
  <mfrac><mrow><mn>540</mn><mo>×</mo><mn>2</mn><mi>π</mi></mrow><mn>60</mn></mfrac><mtext> rad/s</mtext>
  <mo>≈</mo><mrow><mn>28</mn><mtext> kW</mtext></mrow>
</math></div>

<details><summary>Why a PTO shaft is guarded</summary>

A turning shaft grips whatever touches it: a loose sleeve or a bootlace can wind round it and pull
the person in, and the engine does not stop. This is why a PTO shaft is covered with a guard (often
yellow, so that it is seen) that stays still while the shaft turns inside it, and why a tractor
should only be left with the PTO switched off.

</details>

## The hydraulic remote

The [hydraulic remote](glossary.md#hydraulic-remote) lets the driver move part of a tool from
the cab. On a spreader, for example, a hydraulic cylinder (also called a ram) opens and closes
the gate at the bottom of the hopper.

Moving a lever operates the tractor's **selective control valve** (SCV). On a double-acting
cylinder, the valve sends oil from the pump through one hose to push a piston along the
cylinder. The piston rod slides out and opens the gate. Oil on the other side of the piston
returns through a second hose. Reverse the flow and the rod pulls the gate shut.
<!-- https://literature.enerpac.com/pdf/L14004711H_EN_SFP_series.pdf#page=6 §4.4 -->

![A valve routes oil through one hose to the left of a piston. The rod extends to the right as oil returns through the other hose.](img/hydraulic-remote.svg "The red hose supplies oil and the blue hose carries it back. Move the lever the other way and the hoses swap jobs.")

At the same pressure, a wider piston gives the oil more area to press on, so the rod pushes harder.

<div class="formula"><math display="block">
  <mtext>Push</mtext><mo>=</mo><mtext>pressure</mtext><mo>×</mo><mtext>piston area</mtext>
</math></div>

Example — oil at 200 bar (20 N/mm²) pushes on a 5 cm piston (about 2,000 mm²).

<div class="formula"><math display="block">
  <mrow><mn>20</mn><mtext> N/mm²</mtext></mrow><mo>×</mo><mrow><mn>2,000</mn><mtext> mm²</mtext></mrow>
  <mo>≈</mo><mrow><mn>40</mn><mtext> kN</mtext></mrow>
</math></div>

The engine drives the pump, so the pump stops supplying oil when the engine stops.

## The implement bus

[ISOBUS](glossary.md#isobus) is a CAN network for farm machinery. Plug in a tool and its
controller claims a network address and identifies its device class, such as 5 for fertiliser.
It can then send a description of its buttons, gauges and menus to a compatible screen in the
cab, the **Universal Terminal**. The screen draws the controls and tells the tool which button
the driver presses. Swap tools and the same screen can show a different set of controls, even
for another maker's machine.
<span class="sources">[AEF ISOBUS functions](https://www.aef-online.org/aef-tour/) · [AgIsoStack++ terminal client](https://isobus-plus-plus.readthedocs.io/en/latest/api/virtual%20terminal/client.html)</span>

<figure>
<img src="img/anatomy/tractor-isobus.jpg" alt="A CCI 200 terminal on its main menu, with six keys down each side of the display and a rotary knob at the top right">
<figcaption>A CCI 200 terminal in the cab. This is its home screen. The keys beside the screen can take on different jobs for each tool. Photo: Competence Center ISOBUS e.V., CC BY-SA 3.0 DE, <a href="https://commons.wikimedia.org/wiki/File:CCI200_Terminal.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

- On a **fertiliser spreader** with weighing scales, the driver can set how many kilograms to
  apply per hectare and see how much fertiliser remains in the hopper.
- On a **sprayer**, the driver can switch off sections of the boom to avoid spraying the same
  strip twice. With compatible automatic section control, the tractor and sprayer can use a
  GPS and a map of the area already sprayed to do this as the boom passes over a treated strip.

<span class="sources">[Amazone spreader weighing system](https://amazone.net/en/products-digital-solutions/agricultural-technology/fertilising-technology/trailed-spreader/pro-weighing-system-with-torque-measuring-system-1443608) · [AEF section control](https://www.aef-online.org/aef-tour/)</span>

## On the trucks

PTOs are common on trucks that lift, tip or compact loads, such as tippers, garbage trucks and
trucks with cranes. On a garbage truck the PTO can drive a hydraulic pump to lift and empty
bins while the truck stands still. The engine may run above idle to keep the pump turning
fast enough.

**Does a semi usually have one?** A road tractor hauling an ordinary box trailer generally
has no need for a PTO. A tractor hauling a [tipper semi-trailer](truck.md#moving-loads)
often has a *wet kit*. The tractor carries a PTO, a pump and an oil tank. Hoses run to the
trailer, where the oil pushes a cylinder out to raise the body.
<span class="sources">[Parker Chelsea truck PTO applications](https://www.parker.com/Literature/Chelsea%20Products%20Division/Sales%20Literature%20PDFs%20-%20Chelsea%20SA/HY25-0193-B1_US_272F%20Series.pdf) · [Muncie Power wet kits for tipping trailers](https://munciepower.com/company/blog_detail/wet_line_kits_for_dump_trailers_two_line_vs_three_line)</span>

## What Carlito simulates

The plough's extra draft rises with the square of speed up to 10 km/h. The power harrow's
rises linearly up to 9 km/h. Above those speeds the speed contribution stays constant.
<!-- src/vehicles/tractor/implements/{plough,harrow}.gd DRAFT_SHAPE and tractor_telemetry.gd -->

The tractor's hand throttle preset requests about 2,043 engine rpm for either PTO gear.
The implement bus reports the connection and device class. The simulation omits the
Universal Terminal and automatic section control.
<!-- TractorTelemetry.PTO_RATED_RPM, implement_connected and implement_type -->

The parameters the simulator uses for this, and where each is set, are listed in
[How the simulation works](simulation.md#implements-and-the-pto):

- **Simulation-wide**:
  - [PTO speed](simulation.md#pto-speed) (`PTO_RATED_RPM`)
- **Per implement**:
  - [Weight](simulation.md#weight) (`MASS_KG`, `MASS_CENTRE`)
  - [Working depth](simulation.md#working-depth) (`SHARE_DEPTH_M`, `TINE_DEPTH_M`)
  - [Draft](simulation.md#draft) (`RATED_DRAFT_N`, `DRAFT_SHAPE`)
  - [PTO power](simulation.md#pto-power) (`PTO_RATED_KW`, `PTO_SHAPE`, `CUT_KW`)
- **Per vehicle**:
  - [Hitch speed](simulation.md#hitch-speed) (`hitch_travel_time`)
  - [PTO mode speed](simulation.md#pto-mode-speed) (`pto_mode_rpm`)
- **Per level**:
  - [Soil](simulation.md#soil)

<details><summary>Simplification list</summary>

- **No draft control**: a real hitch can raise and lower itself to keep the draft steady. The
  simulated one stays where it is put.
- **Draft only in fields.** It acts only while the plough or the harrow is lowered into ploughable
  field, and follows a standard agricultural engineering formula.
  <!-- TractorVehicle._apply_draft: rating × working depth × soil × ASABE D497's speed factor; "In soil" is Surface.FIELD -->
- **Fixed connections.** The plough and the harrow work 25 and 10 cm deep. Every carried tool is on
  the implement bus, and the farm tipper is not.
  <!-- ImplementBase.tool_depth: plough 0.25 m, harrow 0.10 m; docs/tractor.md: drawbar trailer "0 none (no bus claim)" -->
- **No emptying spreader**: the hopper stays full, however long it spreads.
- **No crop, no yield**: the plough leaves no furrow and the mower cuts nothing.
- **No front weights.** With the plough or the harrow raised, the front axle carries only about a
  fifth of the weight, at the edge of what tractor makers recommend.
  <!-- docs/tractor.md Weight table: front share raised, plough 20.4 %, harrow 19.2 % -->
- **No cables or pins**: a carried tool is attached the moment it is chosen.
<!-- docs/tractor.md: "Not modelled: draft control (the Ferguson hitch), a spreader that empties, ... front ballast as an attachment"; CLAUDE.md non-goals: crop growth, yield -->

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `hitch_pos` | in | % | Where to put the hitch, 0 lowered, 100 raised (Tractor). |
| `hitch_pos_actual` | out | % | Where the hitch is, as it moves towards the request (Tractor). |
| `draft_force` | out | % | The draft, as a share of the plough's rated draft. A real force, reported (Tractor). |
| `pto` | in | flag | Engage the PTO (Tractor and truck). |
| `pto_state` | out | flag | The PTO is engaged and the engine is running (Tractor and truck). |
| `pto_mode` | in | enum | 540 or 1000 (Tractor). |
| `pto_rpm` | out | rev/min | The shaft's speed, following the engine's (Tractor). |
| `scv_flow` | in | % | How far the hydraulic remote is open (Tractor). |
| `implement_connected` | out | flag | A tool has claimed an address on the implement bus (Tractor). |
| `implement_type` | out | enum | The tool's device class (Tractor). |
| `engine_load` | out | % | Rises with draft and PTO load (Truck and tractor). |
| `axle_load` | out | kg | The rear axle's load, which a raised tool increases (Truck and tractor). |
<!-- contract/carlito_contract.json: hitch_pos, hitch_pos_actual, draft_force, pto, pto_state, pto_mode, pto_rpm, scv_flow, implement_connected, implement_type, engine_load, axle_load -->

## Scenarios

- [Carrying a raised implement](forces.md#example-tractor-implement): weight moves to the rear wheels.
- [Steep climb, no implement](forces.md#example-tractor-wheels-spin): the rear wheels spin.
- [Steep climb with an implement](forces.md#example-tractor-front-lifts): the front lifts.

## Related

- [Glossary](glossary.md): every term on this page.
- [The engine](engine.md): the governor that holds the PTO's speed.
- [Towing](towing.md): the drawbar and the trailer it pulls.
- [Differentials and four-wheel drive](differentials.md): the diff lock and front drive the
  plough needs.
