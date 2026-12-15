[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Implements and the PTO

<p class="lead">This page explains how tractors attach, carry and power agricultural machinery,
how the machinery affects the tractor's grip, and how the operator controls it from the cab.</p>

<div class="badges" role="group" aria-label="Vehicle families in Carlito">
<span class="badge no" title="No implements">Car</span>
<span class="badge some" title="PTO-powered refuse body and tipping semi-trailer">Truck</span>
<span class="badge yes" title="Four mounted implements and a drawbar trailer">Tractor</span>
</div>

The same tractor can plough a field, mow grass or haul a trailer simply by
changing the machinery attached to it. Agricultural tools designed to work
with a tractor are called [implements](glossary.md#implement).

<span id="five-connections"></span>

## How implements connect to the tractor

A plough needs to be pulled through the soil, a mower needs its blades to turn,
and a tipping trailer needs something to raise its body. A tractor provides
several different connections so that each machine can receive the forces, power
and commands it needs.

![Rear of a tractor showing the three-point hitch (the three blue links grouped by a dashed triangle), drawbar, PTO shaft, hydraulic couplers and ISOBUS socket.](img/five-connections.svg)

| Connection | What passes through it | Example |
| --- | --- | --- |
| Three-point hitch | Pulling, lifting and other mechanical forces between tractor and implement | Carrying and pulling a plough |
| Drawbar | Mechanical forces between tractor and trailed machine | Pulling a trailer on its own wheels |
| Power take-off (PTO) | Rotational mechanical power from the tractor | Turning a mower's blades |
| Hydraulic remote | Power from the tractor through pressurised, flowing oil; oil returns to the tractor | Raising a tipping body |
| Implement bus (ISOBUS) | Digital messages in both directions and electrical power from the tractor | Setting and monitoring a fertiliser application rate |

The first two connections attach the machine to the tractor. Mounted implements
normally use the three-point hitch; trailed implements normally use the drawbar.
The other connections operate the machine. A round baler, which gathers cut
grass or straw and rolls it into a cylindrical bale, can use all four of the
connections appropriate to a trailed machine: the drawbar to pull it, the PTO
to drive its rollers and pickup, hydraulics to open its rear door and ISOBUS
to report when a bale is ready.

## Mechanical connections

### The drawbar

<figure>
<img src="img/anatomy/tractor-drawbar.jpg" alt="A green drawbar projects below and between the two lower arms on a John Deere tractor">
<figcaption>The drawbar projects from the centre below the PTO and the two lower hitch arms. Photo: Peter Mooney, CC BY-SA 2.0, <a href="https://commons.wikimedia.org/wiki/File:John_Deere_3050,_three-point_linkage,_PTO_and_swinging_drawbar.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

A conventional agricultural drawbar is a strong steel bar, mounted low on the
tractor. The trailed machine has a forward-projecting bar (also called a drawbar)
which may end in a ring called a **towing eye**. In a pin coupling, a vertical pin
passes through the eye and joins the two machines. The example below uses a fork
which supports the pin above and below the eye.

![A vertical pin passing through a towing eye between the upper and lower parts of a tractor coupling.](img/drawbar-eye.svg)

The tractor pulls on the pin and the pin pulls on the eye. Most of the trailed
machine's weight is supported by its own wheels, although some machines impose a
substantial vertical load on the tractor too. The pin allows the machine to turn
relative to the tractor, so its wheels can follow a different path through a
corner.

As explained in [Trailer couplings](towing.md#two-bodies-and-a-joint), the joint may
also permit pitch (for example when crossing a ridge) and roll (when the machine's
wheels run at different heights). The permitted movements depend on the coupling:
the pin provides the vertical axis for turning (yaw), while clearance around
the eye or additional swivel joints can permit other rotations.

The widget tests each rotation separately. Its angle limits are those of Carlito's
farm trailer, not universal limits for agricultural couplings.

<div class="widget" data-widget="drawbar"></div>
<!-- Carlito farm tipper limits: src/vehicles/tractor/drawbar.gd SWING_MAX_DEG, PITCH_LIMIT_DEG, ROLL_LIMIT_DEG -->

<span class="sources">[UN Regulation 147, agricultural couplings and hitch rings](https://unece.org/fileadmin/DAM/trans/main/wp29/wp29regs/2020/R147e.pdf#page=34)</span>

### The three-point hitch

<figure>
<img src="img/anatomy/tractor-hitch.jpg" alt="Two lower arms reach back from an orange tractor, with the adjustable top link stowed upright">
<figcaption>The two lower links are connected by lift rods to the upper lifting arms. The adjustable top link is stowed above them. Photo: This user loves Krittaya., public domain, <a href="https://commons.wikimedia.org/wiki/File:Three-point_linkage_of_a_Kubota_tractor.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

A mounted plough must follow the tractor more closely than a trailer. It needs
to remain aligned with the tractor as it cuts the soil, and the tractor must
be able to lift it at the end of the field.

A [three-point hitch](glossary.md#hitch), also called a three-point linkage, has
two lower arms extending backwards from the tractor and a shorter, adjustable
link above them. All three attach to the implement's mounting frame. The joints
at the ends of the links allow them to change angle as the implement is lifted.

The three attachment points keep the implement aligned with the tractor.
The widget below illustrates why fewer attachment points would not provide
the same constraint.

<div class="widget" data-widget="hitch-points"></div>

The widget holds the attachment points in place to isolate the effect of their
number. In practice, the three links can pivot at their ends, allowing the
implement to move slightly off-centre and change its orientation. Adjustable
stabilisers limit this freedom of movement.

#### Raising and lowering the implement

The three-point hitch is raised by a hydraulic cylinder supplied with
pressurised oil from an engine-driven pump (see
[The hydraulic remote](#the-hydraulic-remote)).

In a conventional linkage, the cylinder moves a lever on a shaft running
across the tractor's rear housing. This shaft, called the **rockshaft**,
carries two lifting arms which turn with it. Short lift rods connect these
arms to the lower hitch links. As the lifting arms rise, they pull the rods
upwards, pivoting the lower links and lifting the implement.

![Side views of the same three-point linkage in its lowered and raised positions. Extending the hydraulic cylinder rotates the rockshaft and raises the lift arm, lift rod and lower link. The top link guides the implement as it rises.](img/hitch-lift-chain.svg)

The operator uses a lever or an electronic hitch control to select a
linkage position. Once the arms reach that position, the control system
stops the oil flow. Trapping oil in the cylinder prevents the implement's
weight from pushing the piston back. On many tractors, lowering the hitch
simply allows the oil to leave the cylinder, so the implement descends under
its own weight rather than being forced into the ground.

Adjusting the length of the top link tilts the implement forwards or
backwards. Adjusting the length of a lift rod raises or lowers one side of
the implement relative to the other. For example, a plough with several
blades needs to be correctly angled and levelled so that each blade cuts
into the soil at the same depth.

The mounting points move along arcs rather than vertically in straight lines.
Consequently, lifting the hitch can change the angle of the implement even
when the top link has not been adjusted.

<span class="sources">[John Deere — rockshaft and three-point hitch controls](https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/legacy/cceomview/omlvu25575_h2/Output/OMLVU25575_H27.html) · [John Deere — planter hitch options](https://www.deere.com/assets/pdfs/region-4/industries/government-and-military-sales/contracts/price-pages/agricultural/Planting_Seeding_Less%20PUKs_01Feb2024.pdf#page=479)</span>

<span id="what-if-the-tool-needs-to-tilt"></span>

#### Following uneven ground

If a mower were held at a fixed angle relative to the tractor, its blades
could cut too close to the ground on a ridge or leave tall grass in a hollow.
Some mowers therefore have movable joints between their mounting frame and
the cutting deck (the part containing the blades). Skids or wheels on the
deck can ride along the ground while the three-point hitch holds the frame.

In this example, a transverse pin lets the green arm pitch up and down. A
second pin, running along the arm, lets the deck roll from side to side. The
deck can follow the ground with less dependence on the tractor's own angle.

<div class="widget" data-widget="mower-joints"></div>

Neither rotation in this example requires a motor or a hydraulic cylinder.
As the mower's wheels or skids follow the ground, the deck tilts freely
around its two joints. These two independent rotations are called
rotational **degrees of freedom**.

Other mower designs use springs or hydraulic suspension systems to help
the deck follow uneven ground.

The three-point hitch itself can also allow the whole implement to rise
over a bump without the operator commanding it to lift. This is a form of
**float**. A similar principle is used in hydraulic control valves, as
explained under [The hydraulic remote](#the-hydraulic-remote).

<span class="sources">[Fendt — Slicer front mower suspension](https://www.fendt.com/au/geneva-assets/widget/28392/347551-fendtslicer-2301-en-web-v4.pdf#page=9)</span>

<span id="the-tools-weight"></span>

### Weight on the tractor's axles

A heavy implement changes the loads on the tractor's axles, not just its total
weight. Applying the principle of [levers and balance](mechanical-basics.md#levers-and-balance),
the rear axle acts like the pivot of a seesaw: the weight of an implement
behind it tends to lift the front of the tractor, reducing the load on the
front tyres.

The rear tyres must now support the implement's weight **and** the load removed
from the front tyres. For example, a 1,000 kg implement centred 1.5 m behind
the rear axle of a tractor with a 2.5 m wheelbase removes the equivalent of
1,000 × 1.5 ÷ 2.5 = 600 kg from the front axle. The rear axle gains the
equivalent of 1,600 kg. The total increases by only 1,000 kg.

<div class="widget" data-widget="implement-load"></div>

Try moving the implement farther behind the axle without changing its mass.
Its leverage increases, so the front axle becomes lighter still. The widget
shows changes in axle loads, not the total load on either axle, and assumes
level ground with all wheels in contact.

Extra rear axle load can help a rear-wheel-drive tractor transmit more pulling
force, but reducing the front axle load leaves less grip for steering and, on
a four-wheel-drive tractor, less grip for driving at the front. When climbing
a hill or pulling hard, the front can become lighter still. If the front
wheels lift clear of the ground, they can no longer generate a sideways
force to steer the tractor.

When a heavy rear-mounted implement leaves too little weight on the front
axle, front ballast (weights fitted at the front of the tractor) can restore
the load needed for steering and traction. Fitting weights ahead of the front axle can add
more load to the front tyres than the weights themselves weigh, just as a
rear implement does at the rear. The photograph below shows a tractor
carrying both a raised plough and front ballast. Excessive ballast, however, can overload
the tyres and axles and increase soil compaction.
When an implement is lowered onto its own wheels or rollers, the ground can
support part of its weight instead of the tractor.

<span class="sources">[Penn State Extension — tractor stability and instability](https://extension.psu.edu/tractor-stability-and-instability)</span>

<figure>
<img src="img/tractor-plough-hitch.jpg" alt="A tractor carrying a multi-furrow plough clear of the field">
<figcaption>A raised reversible plough extends far behind the rear axle. Front ballast is visible ahead of the front wheels. Photo: JohannesErwinEugen.R, CC BY-SA 3.0, <a href="https://commons.wikimedia.org/wiki/File:Agrostar_6.61_mit_pflug.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

### Draft: pulling through the soil

The reversible plough pictured above is a type of mouldboard plough.
A blade called a **share** cuts underneath a strip of soil, while a curved
surface called the **mouldboard** lifts and turns it over, burying vegetation
and crop residues. The soil resists these movements, pulling backwards on
the plough. This resistance to forward motion is called
[draft](glossary.md#draft).

The tractor's engine transmits torque through the transmission to the driven
wheels. The tyres push backwards on the soil; the soil pushes the tractor
forwards. The hitch transmits that forward pull to the plough.

Three main factors affect draft:

- **Width and depth:** draft increases approximately in proportion to the
  cross-sectional area of soil being cut (width × depth).
- **Soil conditions:** compaction, roots, soil texture and moisture affect
  cutting resistance.
- **Speed:** a common engineering model for mouldboard ploughs includes a
  component of draft that increases with the square of ground speed.

<span class="sources">[ASAE D497.5 — agricultural machinery management data](https://www.tractoresymaquinas.com/wp-content/uploads/2021/07/ASABE_D497.5.pdf#page=3)</span>

#### Grip and engine power

The power needed to pull an implement is the pulling force multiplied by
ground speed. Since draft generally increases with speed, ploughing faster
can demand considerably more engine power.

Selecting a [lower gear](gearbox.md#choosing-a-gear) can have two advantages:
increasing the available wheel torque and reducing draft by allowing the
tractor to work more slowly.

If [tyre grip](tyres.md) remains the limiting factor, the operator can engage
[four-wheel drive or the differential lock](differentials.md#the-tractors-diff-lock-and-front-wheel-drive)
to make better use of the available grip, reduce the working depth or use a
more suitable implement. Some [wheel slip](slip.md) is normal when pulling
on soil; excessive slip wastes energy and disturbs the ground.

Draft can also change how the tractor's weight is distributed between its
front and rear wheels. When an implement pulls backwards at the drawbar
while the soil pushes forwards at the tyres' contact patches, the difference
in height between these forces creates a torque that tends to lift the front
of the tractor.

![A tractor facing left. The drawbar force points backwards, to the right, while the force from the ground at the rear tyre points forwards, to the left. A clockwise arrow shows the nose-up torque.](img/draft-weight-transfer.svg)

This effect is separate from the weight of the implement itself. A lower
drawbar reduces this leverage. With a three-point hitch, the geometry of the
linkage and the direction of the forces transmitted through it also matter.

<span class="sources">[Penn State Extension — drawbar leverage and rear overturn](https://extension.psu.edu/tractor-stability-and-instability)</span>

#### Position control and draft control

The hitch's position control maintains a selected linkage position relative to
the tractor. This works well for carrying an implement or when a consistent
linkage height is needed. It does not necessarily maintain a constant depth
below the soil surface, especially on uneven ground.

During ploughing, the tool might encounter a patch of harder soil. At the same
depth, the required pull rises, the engine slows or the tyres begin to spin.
Many tractors can automatically adjust the depth of the implement in response
to the pulling force. This is called **draft control**.

Depending on the design, a spring mechanism or electronic force sensors
measure the load acting on the top link or the lower links. The operator
sets the desired draft or adjusts how strongly the hitch responds to it.
If the measured pull becomes too great, the control system sends oil to the
lift cylinder, raising the implement slightly. The shallower cut reduces
the draft. When the resistance falls again, the hitch lets the implement
descend towards its working position.

![Two tractors working the same patch of harder soil. With position control, the plough stays at its original depth and draft rises. With draft control, the plough cuts more shallowly and the draft arrow is shorter. The dashed line marks the original cutting depth.](img/position-draft-control.svg "In the same harder soil, position control holds the hitch position while draft control reduces cutting depth. Orange arrows represent soil resistance.")

This makes the tractor's workload more consistent without the operator having
to adjust the hitch every time the soil changes. The trade-off is that working
depth may vary. Many tractors allow the operator to combine draft and position
control or limit the depth, rather than choosing between constant pull and
constant position alone.

<span class="sources">[John Deere — load/depth mix and draft control](https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/omview/omar112280/128) · [New Holland — electronic draft control and lower-link sensing](https://www.manualslib.com/manual/926989/New-Holland-T6010.html?page=181)</span>

## Powering implements

### The PTO

A plough can work simply by being pulled through the soil. A mower, on the
other hand, needs its blades to spin much faster than the tractor's wheels,
and it may need them to keep spinning while the tractor is stationary.
Rather than giving every implement its own engine, tractors can transmit
rotational power directly from their engine to the implement.

<figure>
<img src="img/anatomy/tractor-pto.jpg" alt="Close view of the ridges along the short PTO output shaft">
<figcaption>The ridges on the tractor's output shaft engage matching grooves in the implement's coupling. Photo: bdk, CC BY-SA 3.0, <a href="https://commons.wikimedia.org/wiki/File:Zapfwelle_eines_Traktors_-_power_take-off_of_a_tractor.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

The [power take-off (PTO)](glossary.md#pto) is a short rotating output shaft,
usually at the back of the tractor. Its ridges, called **splines**, transmit
torque to a detachable driveshaft. A gearbox or other drive mechanism on the implement transmits the rotation
to its working parts: a mower's blades, a fertiliser spreader's discs or a
powered cultivator's tines.

On tractors with an independent PTO, a separate clutch connects the PTO
drive to the engine. The operator can engage the shaft with the PTO switch
while the tractor is stationary, or disengage it while continuing to drive.

<details><summary>PTO clutch arrangements</summary>

- **Transmission-driven PTO:** the PTO and the wheels share the main clutch.
  Disengaging the clutch interrupts power to both.
- **Live PTO:** a common arrangement uses a two-stage clutch. Pressing the
  main clutch pedal partway down disengages drive to the wheels, while pressing
  it fully also disengages the PTO.
- **Independent PTO:** a separately controlled clutch, often a hydraulically
  operated wet multi-plate clutch, lets the operator engage or disengage the
  PTO independently of the wheel drive.

<span class="sources">[TractorData — PTO drive arrangements](https://www.tractordata.com/articles/technical/pto.html)</span>

</details>

<figure>
<img src="img/pto-shaft-guard-topper.jpg" alt="A blue field mower standing on grass, with a yellow shaft in a protective guard running from its gearbox to the end that connects to a tractor">
<figcaption>The mower's guarded driveshaft connects the tractor's PTO to the gearbox on the cutting deck. Photo: Elliott Brown, CC BY 2.0, <a href="https://commons.wikimedia.org/wiki/File:Port_Agric_Cutlet_Topper_at_Baddesley_Clinton.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

As the tractor raises an implement or turns with a trailed machine, the angle
and distance between the tractor's PTO and the implement's input shaft can
change. The driveshaft accommodates both movements.

A **universal joint** at each end allows rotation to be transmitted between
shafts pointing in different directions. Between these joints, two metal
tubes with matching non-circular profiles slide inside one another. This
**telescoping shaft** can change length while continuing to transmit torque.

![A PTO driveshaft shown aligned and extended, then angled and shortened. Universal joints pivot at the ends while the inner tube slides farther into the outer tube. A cross-section shows two nested square profiles. An exploded detail shows the two perpendicular yokes and the four pivot pins of the universal-joint cross; the protective guard is not shown.](img/pto-driveshaft.svg)

A protective guard surrounds the rotating components and is designed to
remain stationary. Without it, the rotating shaft could catch clothing
and wind it around itself.

#### Shaft speed and engine speed

Common rear PTO speeds are **540 rpm** and **1,000 rpm**. These refer to
the output shaft, not the engine or the blades. The implement's own gearing
determines the speed of its working parts.

The operator selects the appropriate PTO ratio (if the tractor offers a
choice) and uses the hand throttle to set the engine speed which produces
the specified shaft speed. A mark on the tachometer or a digital PTO speed
display helps the operator reach it. Keeping the PTO at its intended speed
is one reason tractors use [engine speed control rather than torque control](engine.md#what-the-accelerator-asks-for).

A faster shaft can transmit the same power with less torque, reducing the
twisting stress on the driveshaft. This is one reason higher-power implements
often use a 1,000 rpm PTO rather than a 540 rpm PTO. The shaft, coupling and
implement must all be designed for the selected speed.

<details><summary>Economy PTO</summary>

Some tractors also offer a 540E (economy) setting. A different gear ratio
allows the shaft to turn at 540 rpm while the engine runs more slowly.
For example, the John Deere 6R 120 reaches 540 rpm at 1,967 engine rpm in
the standard setting and at 1,496 engine rpm in economy mode. The implement
runs at the same speed in either case.

This can reduce fuel use and noise when the implement needs relatively little
power, but the engine may not be able to deliver its full rated power at that
lower speed.

<span class="sources">[John Deere 6R 120 — rated PTO speeds](https://www.deere.com/en-us/products-solutions/tractors/utility-tractors/6r-120-tractor-mdhhquw)</span>

</details>

#### Ground speed and working speed

When a mower enters thick grass, its blades need more torque to cut the
extra material. The operator can select a lower driving gear so that less
grass reaches the mower each second. The engine and PTO can continue to turn
at their intended speeds, because the ratio driving the wheels is separate
from the ratio driving the PTO.

This need to choose a suitable ground speed while maintaining the working
speed of the implement is one reason tractors have many closely spaced
gears. A [tractor CVT](gearbox-kinds.md#the-tractors-power-split-cvt) lets the
operator vary ground speed continuously while holding engine speed nearly
constant.

A tractor working with a powered implement therefore has two simultaneous
demands on its engine: power to move across the field and power to drive the
implement. A power harrow, for example, breaks up soil to prepare a seedbed.
Unlike an unpowered plough, it both resists being pulled through the soil
and requires PTO power to drive its rotating tines.

<span class="sources">[Land Pride — rotary mower operator's manual](https://cdn-assets.landpride.com/ari/attach/lp/public/manuals/310-302m.pdf#page=14) · [Case IH — tractor transmission technology](https://www.caseih.com/en/cis/our-innovations/transmission-technology)</span>

### The hydraulic remote

The hydraulic system that lifts the three-point hitch can also supply power
to external machinery. A trailer needs to raise its tipping body; a large
sprayer needs to fold and unfold the long arms (booms) that carry its nozzles.
Both can use oil supplied by the tractor.

The tractor's engine drives a pump which moves oil from a reservoir.
A **hydraulic remote** is an external connection to that system. A
control valve inside the tractor directs the flow to one or more hoses
connected to the implement.

A hydraulic cylinder contains a piston attached to a rod. Oil entering
the chamber behind the piston pushes it along the cylinder and extends
the rod, while oil on the other side of the piston leaves through a
return hose. The moving rod can lift a load or operate a mechanism. A
cylinder which can be powered in both directions is a **double-acting
cylinder**.

![A valve sends oil from the pump into one chamber of a cylinder, extending its rod as oil returns to the tank from the other chamber.](img/hydraulic-remote.svg)

The operator moves a lever or an electronic control to operate the
**selective control valve (SCV)**. Moving it in the opposite direction
reverses the connections to the pump and reservoir, retracting the rod.
In neutral, a typical cylinder control valve closes both connections
to the cylinder, trapping the oil and holding the piston in place. Some valves also have a float position, which allows oil to
move to and from both chambers so that an external force can move
the cylinder.

A tipping trailer may instead use a **single-acting cylinder**. Oil
extends the cylinder to raise the body; the body comes down under its
own weight when the valve lets oil return to the tank. It does not
need a second powered stroke.

#### Pressure and flow

Pressure and flow are different. The pump supplies oil, but the pressure
needed to move the piston depends on the load resisting it. A heavily
loaded trailer requires more pressure to begin lifting than an empty one.
The flow rate (the volume of oil delivered each second) determines how
quickly the piston moves.

At the same pressure, a larger piston can push harder because the oil
acts over a larger area. But at the same flow rate it moves more slowly:
the larger cylinder needs more oil for every centimetre of travel.

The same relationship explains why a typical double-acting cylinder
pushes harder than it pulls. On the rod side, the rod itself occupies
part of the piston's area. Oil acting on this smaller area produces less
force at the same pressure, but the piston retracts faster at the same
flow rate.

Two tractors with similar maximum hydraulic pressure may therefore move
the same implement at different speeds because their pumps supply different
flow rates. If a load demands more pressure than the system can supply,
the cylinder cannot move it; a relief valve or pressure-regulating pump
limits the pressure.

A hydraulic motor can convert the same oil flow into continuous rotation,
for example to turn a fan on a seed drill. Unlike a PTO shaft, the hoses
can be routed around moving joints without needing a rotating mechanical
connection.

<span class="sources">[John Deere — selective control valve flow adjustment, float and implement connections](https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/omview/omar162529/113)</span>

<span id="on-the-trucks"></span>

### PTOs on trucks

The idea of sharing one engine between vehicle propulsion and working
machinery also applies to commercial vehicles. Trucks with cranes,
tipping bodies or refuse compactors often use a PTO to drive a
hydraulic pump. A refuse truck, for example, can lift a bin and
compact its contents while standing still. The engine may be held
above idle to supply enough hydraulic flow.

Unlike a farm tractor, a road-going tractor unit hauling an ordinary
box semi-trailer generally has no need for a PTO. One hauling a
[tipper semi-trailer](truck.md#moving-loads) may have a **wet kit**:
a PTO, hydraulic pump, oil reservoir and connections to the trailer.
The pump sends oil through hoses to the trailer's cylinder, which
raises the tipping body. The trailer receives hydraulic power through the hoses, not through a
rotating shaft crossing the fifth wheel.

<span class="sources">[Parker Chelsea — truck PTO applications](https://www.parker.com/Literature/Chelsea%20Products%20Division/Sales%20Literature%20PDFs%20-%20Chelsea%20SA/HY25-0193-B1_US_272F%20Series.pdf) · [Muncie Power — wet kits for tipping trailers](https://munciepower.com/company/blog_detail/wet_line_kits_for_dump_trailers_two_line_vs_three_line)</span>

## Electronic control of implements

<span id="the-implement-bus"></span>

### ISOBUS

Mechanical and hydraulic connections supply the energy that does the
work. Modern implements can also contain sensors, electric actuators
and electronic control units. These need electrical power and a way
to exchange commands and measurements with the tractor.

[ISOBUS](glossary.md#isobus) is a standardised communication system for
agricultural machinery (ISO 11783), based on the CAN network technology
also used inside cars and trucks (see [Electronics basics](electronics-basics.md)). The rear ISOBUS socket
contains wires for both electrical power and digital communication.
The electrical supply can power controllers, sensors and suitable
actuators. Heavy mechanical work generally still uses the PTO or
hydraulic system.

When a compatible implement is connected, its controller claims an
address on the network and can identify what kind of equipment it
belongs to. It can send a description of its interface (buttons,
menus and indicators) to a display in the cab, called a **Universal
Terminal (UT)**. The terminal draws the interface and sends the operator's input back to
the implement controller. For instance, pressing a button to close a
spreader's gate sends a message, not the power needed to move the gate.
The implement controller interprets that message and operates the
appropriate actuator.

<figure>
<img src="img/anatomy/tractor-isobus.jpg" alt="A CCI 200 terminal on its main menu, with six keys down each side of the display and a rotary knob at the top right">
<figcaption>A CCI 200 Universal Terminal. The keys beside the screen can take on different functions for each implement. Photo: Competence Center ISOBUS e.V., CC BY-SA 3.0 DE, <a href="https://commons.wikimedia.org/wiki/File:CCI200_Terminal.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

Instead of installing a different control box for every new implement,
the operator can use the same terminal for a mower, spreader or
sprayer, including machines from different manufacturers, provided
they support the required ISOBUS functions.

### Controlling the work

A fertiliser spreader provides a useful example of the distinction
between power and information. Fertiliser falls from a hopper onto rotating discs, which throw it out
across a wide strip of ground. The PTO can drive the discs while an
electrically or hydraulically operated metering gate controls how much
fertiliser falls onto them. The operator enters a
target application rate in kilograms per hectare on the terminal.

If the tractor drives faster, the spreader covers more ground each
second. To apply the same amount per hectare, a suitable rate
controller must increase the amount of fertiliser released each
second. It uses a ground speed measurement and the target rate to
calculate the required flow for the working width of the spreader.
For example, at twice the ground speed and the same working width,
twice as much fertiliser must be released each second. Some spreaders
weigh the hopper and use its decreasing weight to estimate the amount
dispensed and correct the metering if necessary.

A sprayer with compatible automatic section control uses satellite positioning and a record of the area already treated.
As individual parts of the boom cross onto a treated area, the system
closes the valves supplying those sections. When the nozzles reach
untreated ground again, the valves reopen. This reduces overlapping
passes and unnecessary application of chemicals.

<details><summary>When the implement controls the tractor</summary>

ISOBUS includes functions beyond the Universal Terminal. A **Task
Controller** can record work or control application rates and sections
on compatible equipment. **Tractor Implement Management (TIM)** allows
a compatible implement to request selected tractor functions, with the
necessary authorisation and support on both machines. For example, a round baler can request that the tractor stop when its
bale chamber is full. The baler can then complete the wrapping and
discharge sequence without the operator manually coordinating every step.

<span class="sources">[AEF — Tractor Implement Management](https://www.aef-online.org/aef-tim/) · [KUHN — automatic baling cycle](https://www.kuhn.com/en/hay-forage/balers/round-balers/variable-chamber-round-balers/kuhn-baler-automation)</span>

An ISOBUS plug alone does not guarantee all these functions. The
devices involved must support the particular function being used.

</details>

<span class="sources">[AEF — ISOBUS functionalities](https://www.aef-online.org/aef-tour/) · [Erich Jaeger — ISO 11783-2 connector and pin assignments](https://www.erich-jaeger.com/fileadmin/content/03_Service/Downloads/03_Agricultural%20Vehicles/03_Posters/EJH_-_Poster_-_Information_on_ISOBUS_en.pdf) · [Amazone — spreader weighing and metering](https://amazone.net/en/products-digital-solutions/agricultural-technology/fertilising-technology/trailed-spreader/pro-weighing-system-with-torque-measuring-system-1443608)</span>

## What Carlito simulates

Carlito's two [farm tractors](tractor.md) can carry four mounted implements
or pull a tipping trailer. The tools have different effects on the tractor:

| Machine | Mechanical connection | Other connections in Carlito | Effect of operating it |
| --- | --- | --- | --- |
| Plough | Three-point hitch | ISOBUS | Draft when lowered into soil |
| Power harrow | Three-point hitch | PTO, ISOBUS | Draft and additional engine load from the driven tines |
| Rotary mower | Three-point hitch | PTO, ISOBUS | Engine load when lowered with the blades driven |
| Fertiliser spreader | Three-point hitch | PTO, hydraulic remote, ISOBUS | Engine load from the spinning disc; hydraulic gate movement |
| Farm tipper | Drawbar | Hydraulic remote | Trailer load and tipping body movement |

The mounted implements add their carried mass to the tractor. The plough
and harrow produce draft at the hitch, rather than simply reducing engine
power by a fixed amount. The force affects acceleration, tyre slip and
engine load through the vehicle physics. The power required by PTO-driven
implements is modelled separately as a load on the engine when the PTO
is engaged.

The plough's draft model uses a quadratic speed term up to 10 km/h; the
harrow uses an estimated linear speed relationship up to 9 km/h. The speed
contributions are held constant beyond those ranges. The plough's maximum
working depth is 25 cm and the harrow's is 10 cm. Raising the hitch reduces
the modelled working depth and, consequently, the draft.

The hand throttle's PTO preset requests about 2,043 engine rpm for either
PTO gear. The shaft speed follows engine speed and the selected ratio.
The hydraulic remote operates the spreader gate or farm trailer's tipping
body. The simulation disables the commanded flow when the engine is not
running; it does not model oil pressure or individual valves.

The implement bus reports the connected implement's device class. Carlito
does not simulate a Universal Terminal, automatic section control or TIM.

The model's parameters and their definitions are listed in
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
  - [Truck PTO mode speed](simulation.md#pto-mode-speed) (`pto_mode_rpm`)
- **Per level**:
  - [Soil](simulation.md#soil)

<details><summary>Simplification list</summary>

- **No draft control:** the simulated hitch follows the requested position, rather than
  adjusting it automatically in response to draft.
- **Draft only in fields:** it acts when a plough or harrow is lowered into ploughable soil
  and the tractor moves. The force fades to zero at very low speeds.
  <!-- TractorVehicle._apply_draft: rating × working depth × soil × ASABE D497's speed factor; "In soil" is Surface.FIELD -->
- **Fixed connections:** every carried implement is on the implement bus, and the farm
  tipper is not. The physical connection is not negotiated over the bus.
  <!-- ImplementBase.tool_depth: plough 0.25 m, harrow 0.10 m; docs/tractor.md: drawbar trailer "0 none (no bus claim)" -->
- **No emptying spreader**: the hopper stays full, however long it spreads.
- **No crop, no yield**: the plough leaves no furrow and the mower cuts nothing.
- **No adjustable front ballast:** the player cannot add front weights as an attachment. With
  the plough or harrow raised, the measured front axle share is about a fifth of the total.
  <!-- docs/tractor.md Weight table: front share raised, plough 20.4 %, harrow 19.2 % -->
- **No cables or pins**: a carried tool is attached the moment it is chosen.
- **Simplified ground following:** the drawn implement can rise over uneven ground, but this
  visual movement does not change the calculated weight support or working depth.
- **Simplified PTO and hydraulics:** PTO load is represented as crankshaft torque; the remote
  controls a modelled movement rather than a complete hydraulic circuit.
<!-- docs/tractor.md: "Not modelled: draft control (the Ferguson hitch), a spreader that empties, ... front ballast as an attachment"; CLAUDE.md non-goals: crop growth, yield -->

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `hitch_pos` | in | % | Where to put the hitch, 0 lowered, 100 raised (Tractor). |
| `hitch_pos_actual` | out | % | Where the hitch is, as it moves towards the request (Tractor). |
| `draft_force` | out | % | Applied draft as a percentage of the plough's rated draft, capped at 100% (Tractor). |
| `pto` | in | flag | Engage the PTO (Tractor and truck). |
| `pto_state` | out | flag | The PTO is engaged and the engine is running (Tractor and truck). |
| `pto_mode` | in | enum | 0 = 540 rpm, 1 = 1,000 rpm (Tractor). |
| `pto_rpm` | out | rev/min | Shaft speed based on engine speed and selected ratio; zero when disengaged (Tractor). |
| `scv_flow` | in | % | Hydraulic remote command; 0–100% (Tractor). |
| `implement_connected` | out | flag | An attached implement declares an ISOBUS connection; no address-claim exchange is simulated (Tractor). |
| `implement_type` | out | enum | The declared implement device class; 0 if none is on the bus (Tractor). |
| `engine_load` | out | % | Delivered engine torque as a percentage of peak reference torque (Truck and tractor). |
| `axle_load` | out | kg | Rear axle load inferred from the suspension (Truck and tractor). |
<!-- contract/carlito_contract.json: hitch_pos, hitch_pos_actual, draft_force, pto, pto_state, pto_mode, pto_rpm, scv_flow, implement_connected, implement_type, engine_load, axle_load -->

## Scenarios

- [Carrying a raised implement](forces.md#example-tractor-implement): rear axle load increases and front axle load decreases.
- [Steep climb, no implement](forces.md#example-tractor-wheels-spin): the rear wheels spin.
- [Steep climb with an implement](forces.md#example-tractor-front-lifts): the front lifts.

## Related

- [Glossary](glossary.md): every term on this page.
- [The engine](engine.md): the governor that holds the PTO's speed.
- [Towing](towing.md): the drawbar and the trailer it pulls.
- [Differentials and four-wheel drive](differentials.md): how differential locks and front-wheel drive can help transmit pulling force.
