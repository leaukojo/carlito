[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Implements and the PTO

<p class="lead">This page explains how tractors attach, carry and power agricultural machinery,
how the machinery affects the tractor's grip, and how the operator controls it from the cab.</p>

<div class="badges" role="group" aria-label="Vehicle families in Carlito">
<span class="badge no" title="No implements">Car</span>
<span class="badge some" title="PTO-powered refuse body and tipping semi-trailer">Truck</span>
<span class="badge yes" title="Four mounted implements and a drawbar trailer">Tractor</span>
</div>

The same tractor can plough a field, mow grass or haul a trailer. The engine, wheels and cab remain the same: the farmer
changes the machinery attached to the tractor. These interchangeable agricultural
tools are called [implements](glossary.md#implement).

## Five connections

A plough needs to be pulled through the soil, a mower needs its blades to turn,
and a tipping trailer needs something to raise its body. A tractor provides
several different connections so that each machine can receive the forces, power
and commands it needs.

![Rear of a tractor showing the three-point hitch, drawbar, PTO shaft, hydraulic couplers and ISOBUS socket.](img/five-connections.svg)

| Connection | What passes through it | Example |
| --- | --- | --- |
| Three-point hitch | Pulling, lifting and other mechanical forces between tractor and implement | Carrying and pulling a plough |
| Drawbar | Mechanical forces between tractor and trailed machine | Pulling a trailer on its own wheels |
| Power take-off (PTO) | Rotational mechanical power from the tractor | Turning a mower's blades |
| Hydraulic remote | Power from the tractor through pressurised, flowing oil; oil returns to the tractor | Raising a tipping body |
| Implement bus (ISOBUS) | Digital messages in both directions and electrical power from the tractor | Setting and monitoring a fertiliser application rate |

The first two connections attach the machine to the tractor. Mounted implements
normally use the three-point hitch; trailed implements normally use the drawbar.
The remaining connections operate the machine. A trailed baler, for example, can
use the drawbar to follow the tractor, the PTO to drive its internal machinery,
hydraulics to open its rear door and ISOBUS to report when a bale is ready.

## The drawbar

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
substantial vertical load on the tractor too. Because there is only one attachment
point, the machine can turn relative to the tractor instead of being dragged
sideways whenever the tractor steers.

As explained in [Trailer couplings](towing.md#two-bodies-and-a-joint), the joint may
also permit pitch (for example when crossing a ridge) and roll (when the machine's
wheels run at different heights). The permitted movements depend on the coupling:
the pin provides a yaw axis, while clearance around the eye or additional swivel
joints can permit other rotations.

The widget tests each rotation separately. Its angle limits are those of Carlito's
farm trailer, not universal limits for agricultural couplings.

<div class="widget" data-widget="drawbar"></div>
<!-- Carlito farm tipper limits: src/vehicles/tractor/drawbar.gd SWING_MAX_DEG, PITCH_LIMIT_DEG, ROLL_LIMIT_DEG -->

<span class="sources">[UN Regulation 147, agricultural couplings and hitch rings](https://unece.org/fileadmin/DAM/trans/main/wp29/wp29regs/2020/R147e.pdf#page=34)</span>

## The three-point hitch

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

Why use three points? A single attachment lets a tool swing about the joint.
Two spaced lower attachment points restrain its rotation from side to side
when held in place, but still allow it to tip around the line joining them.
The third point, above that line, restrains this tipping motion. The top link
can transmit tension or compression, depending on the forces acting on the tool.

<div class="widget" data-widget="hitch-points"></div>

The widget holds the attachment points in place to isolate the effect of their
number. A real linkage is movable, and its lower arms can have some sideways
movement. Adjustable stabilisers limit that movement; purpose-built two-point
hitches also exist, for example on some planters.

### Raising and lowering the implement

An engine-driven hydraulic pump supplies oil to a lift cylinder inside or
alongside the tractor's rear housing. The cylinder turns a transverse shaft,
called the **rockshaft**, which carries two lifting arms. Short lift rods connect
these arms to the lower hitch links. As the cylinder moves, the lower links
swing upwards and lift the implement.

The operator uses a lever or an electronic hitch control to select a height.
The hitch can stop partway through its travel, rather than only at the top or
bottom. On many tractors, lowering relies on the implement's weight: the
hydraulic system allows oil to leave the lift cylinder instead of actively
pushing the tool into the ground.

The length of the top link determines the implement's fore-and-aft angle at a
given hitch height. Changing the length of an adjustable lift rod can level
the implement from side to side. These settings matter, for example, when
adjusting a plough so that its bodies work at the intended depth.

The mounting points move along arcs rather than vertically in straight lines.
Consequently, lifting the hitch can change the angle of the implement even
when the top link has not been adjusted.

<span class="sources">[John Deere — rockshaft and three-point hitch controls](https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/omview/omre41745/6) · [John Deere — planter hitch options](https://www.deere.com/assets/pdfs/region-4/industries/government-and-military-sales/contracts/price-pages/agricultural/Planting_Seeding_Less%20PUKs_01Feb2024.pdf#page=479)</span>

<span id="what-if-the-tool-needs-to-tilt"></span>

### Following uneven ground

A cutting deck which was rigidly attached to the tractor could scalp the grass
on a ridge or leave it too long in a hollow. Some mowers therefore have movable
joints between their mounting frame and the cutting deck. The three hitch
connections still hold the frame, but the deck can move relative to it.

In this example, a transverse pin lets the green arm pitch up and down. A
second pin, running along the arm, lets the deck roll from side to side. The
deck can follow the ground with less dependence on the tractor's own angle.

<div class="widget" data-widget="mower-joints"></div>

The two rotations are independent movements (two rotational **degrees of
freedom**). Other mower designs use suspension links, springs or hydraulic
systems to achieve similar ground-following behaviour. A hitch can also
allow upward movement when an implement rides over a raised patch of ground.

<span class="sources">[Fendt — Slicer front mower suspension](https://www.fendt.com/au/geneva-assets/widget/28392/347551-fendtslicer-2301-en-web-v4.pdf#page=9)</span>

<span id="the-tools-weight"></span>

### Weight on the tractor's axles

<figure>
<img src="img/tractor-plough-hitch.jpg" alt="A tractor carrying a multi-furrow plough clear of the field">
<figcaption>A raised reversible plough extends far behind the rear axle. Front ballast is visible ahead of the front wheels. Photo: JohannesErwinEugen.R, CC BY-SA 3.0, <a href="https://commons.wikimedia.org/wiki/File:Agrostar_6.61_mit_pflug.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

A heavy implement changes the loads on the tractor's axles, not just its total
weight. Imagine a seesaw resting on the rear axle: adding weight behind that axle
tends to lift the front of the tractor. As long as the front tyres remain on the
ground, the upward force from the ground on those tyres decreases.

The rear tyres must now support the implement's weight **and** the load removed
from the front tyres. A 1,000 kg implement centred 1.5 m behind the rear axle of
a tractor with a 2.5 m wheelbase, for example, adds the equivalent of 1,600 kg to
the rear axle while removing 600 kg from the front axle. The total increases by
only 1,000 kg.

<div class="widget" data-widget="implement-load"></div>

Try moving the implement farther behind the axle without changing its mass.
Its leverage increases, so the front axle becomes lighter still. The widget
shows changes in axle loads, not the total load on either axle, and assumes
level ground with all wheels in contact.

Extra rear axle load can help a rear-wheel-drive tractor transmit more pulling
force, but reducing the front axle load leaves less grip for steering and, on
a four-wheel-drive tractor, less grip for driving at the front. On a slope or
under heavy draft, the front can become lighter still. If the front wheels
lift clear of the ground, steering them no longer changes the tractor's direction.

Front ballast (weights fitted ahead of the front axle) counters the moment
created by a rear implement. The operator must also consider how much weight
the tyres and axles can carry: adding ballast indefinitely is not a solution.
When an implement is lowered onto its own wheels or rollers, the ground can
support part of its weight instead of the tractor.

<span class="sources">[Penn State Extension — tractor stability and instability](https://extension.psu.edu/tractor-stability-and-instability)</span>

## Draft: pulling through the soil

A mouldboard plough cuts a strip of soil with a blade called a share, then lifts
and turns the strip over with a curved surface called the mouldboard. The soil
resists these movements, pulling backwards on the plough. This resistance to
forward motion is called [draft](glossary.md#draft).

The tractor's engine transmits torque through the transmission to the driven
wheels. The tyres push backwards on the soil; the soil pushes the tractor
forwards. The hitch transmits that forward pull to the plough.

Several factors determine how hard a plough is to pull:

- **Width and depth:** a wider or deeper cut generally requires more force,
  because the plough must cut and displace more soil.
- **Soil conditions:** compacted soil, roots, soil texture and moisture affect
  the force needed to break the soil apart. Even within one field, the draft
  can change considerably.
- **Speed:** a faster plough also has to accelerate the displaced soil more
  rapidly. For a mouldboard plough, a common empirical model includes a
  speed-independent term and a term proportional to the square of speed.
  This is an estimate for field operating speeds, not a universal law.

<span class="sources">[Michigan State University Extension — draft requirements by soil and implement](https://www.canr.msu.edu/resources/bulletin-e-3515-used-farm-equipment-markets-planning-the-purchase) · [ASAE D497.5 — agricultural machinery management data](https://www.tractoresymaquinas.com/wp-content/uploads/2021/07/ASABE_D497.5.pdf#page=3)</span>

### Grip and engine power

Ploughing faster requires the engine to do more work each second even if the
pulling force stays the same. If the draft itself increases with speed, the
required power rises faster still.

A tractor may have enough engine power but not enough tyre grip. The wheels
then spin faster without producing the extra pulling force needed to keep the
plough moving. Selecting a lower gear can help if the engine cannot sustain
the current speed, but it cannot create more tyre grip by itself. On soft soil,
the tyres can also sink and displace soil as they roll and slip.

The operator can engage [four-wheel drive or the differential lock](differentials.md)
to make better use of the grip available at the different wheels, reduce
working depth, or use a more suitable implement. Some wheel slip is normal
when pulling on soil; excessive slip wastes energy and disturbs the ground.

The draft force also affects the axle loads. The plough pulls backwards at
the hitch while the soil pushes forwards at the tyres' contact patches. The
two forces act at different heights and can produce a moment tending to
raise the front of the tractor. This effect is separate from the weight of the
implement, and depends on the height and direction of the pulling force.
A low drawbar reduces the leverage of a horizontal pull.

<span class="sources">[LSU AgCenter — ballasting and weight transfer](https://www.lsuagcenter.com/topics/lawn_garden/ornamentals/equipment/compact_tractors/ballasting-compact-utility-tractors)</span>

### Position control and draft control

The hitch's position control maintains a selected linkage position relative to
the tractor. This works well for carrying an implement or when a consistent
linkage height is needed. It does not necessarily maintain a constant depth
below the soil surface, especially on uneven ground.

During ploughing, the tool might encounter a patch of harder soil. At the same
depth, the required pull rises, the engine slows or the tyres begin to spin.
Many tractors have a control function called **draft control**.

A mechanical sensing mechanism or electronic force sensors in the linkage
detect the increase in pulling force. The control system operates the hydraulic
lift, raising the implement slightly. The shallower cut reduces the draft.
When the resistance drops again, the hitch can lower the implement towards
its working position.

This makes the tractor's workload more consistent without the operator having
to adjust the hitch every time the soil changes. The trade-off is that working
depth may vary. Many tractors allow the operator to combine draft and position
control or limit the depth, rather than choosing between constant pull and
constant position alone.

<span class="sources">[John Deere — load/depth mix and draft control](https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/omview/omar112280/128)</span>

## The PTO

A plough can work simply by being pulled through the soil. A mower, on the
other hand, needs to spin its blades even when the tractor is standing still.
Rather than giving every implement its own engine, tractors can transmit
rotational power directly from their engine to the implement.

<figure>
<img src="img/anatomy/tractor-pto.jpg" alt="Close view of the ridges along the short PTO output shaft">
<figcaption>The ridges on the tractor's output shaft engage matching grooves in the implement's coupling. Photo: bdk, CC BY-SA 3.0, <a href="https://commons.wikimedia.org/wiki/File:Zapfwelle_eines_Traktors_-_power_take-off_of_a_tractor.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

The [power take-off (PTO)](glossary.md#pto) is a short rotating output shaft,
usually at the back of the tractor. Its ridges, called **splines**, transmit
torque to a detachable driveshaft. Gears and bearings inside the implement
then transmit the rotation to its working parts: a mower's blades, a
fertiliser spreader's discs or a powered cultivator's tines.

<figure>
<img src="img/pto-shaft-guard-topper.jpg" alt="A blue field mower standing on grass, with a yellow shaft in a protective guard running from its gearbox to the end that connects to a tractor">
<figcaption>The mower's guarded driveshaft connects the tractor's PTO to the gearbox on the cutting deck. Photo: Elliott Brown, CC BY 2.0, <a href="https://commons.wikimedia.org/wiki/File:Port_Agric_Cutlet_Topper_at_Baddesley_Clinton.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

The driveshaft typically has universal joints so that it can transmit rotation
at an angle, and telescoping sections so that its length can change as the
hitch moves or the trailed machine turns. The protective guard is designed to
remain stationary around the rotating shaft; exposed rotating parts could wind
clothing around the shaft.

### Shaft speed and engine speed

Common rear PTO speeds are **540 rpm** and **1,000 rpm**. These refer to
the output shaft, not the engine or the blades. The implement's own gearing
determines the speed of its working parts.

The operator selects the PTO ratio required by the implement and then sets
the engine speed that produces the specified shaft speed. At a fixed ratio,
a 10% reduction in engine speed also reduces shaft speed by 10%. The engine's
[governor](engine.md) adds fuel as the load increases, to keep the engine close
to the selected speed. If the engine cannot meet the load, both speeds fall.

At the same transmitted power, a faster shaft needs less torque: it makes more
revolutions each second. This is one reason a 1,000 rpm PTO is useful for
higher-power implements. The shaft, coupling and implement must all be designed
for the selected speed.

<details><summary>Economy PTO and older drive systems</summary>

Some tractors also offer a 540E (economy) setting. A different gear ratio
allows the shaft to turn at 540 rpm while the engine runs more slowly.
This can reduce fuel use and noise when the implement needs relatively little
power, but the engine may not be able to deliver its full rated power at that
lower speed.

On a modern tractor with an independent PTO, a separate clutch allows the
operator to engage or disengage the shaft without stopping the wheels.
Older transmission-driven PTOs may stop when the main clutch is disengaged.
Other older tractors have a two-stage clutch which allows the wheel drive to
be disengaged before the PTO drive.

<span class="sources">[John Deere 5067E — economy PTO (Ag-Power dealer)](https://ag-power.com/new-equipment/Agriculture/Tractors/Utility-Tractors/5E-Utility-Tractors/5067e-utility-tractor) · [TractorData — PTO drive arrangements](https://www.tractordata.com/articles/technical/pto.html)</span>

</details>

### Ground speed and working speed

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

The PTO switch, PTO speed selector, hand throttle and transmission controls
therefore have distinct jobs. Changing the PTO setting is not equivalent to
changing the driving gear or the throttle.

<span class="sources">[Land Pride — rotary mower operator's manual](https://cdn-assets.landpride.com/ari/attach/lp/public/manuals/310-302m.pdf#page=14) · [Case IH — tractor transmission technology](https://www.caseih.com/en/cis/our-innovations/transmission-technology)</span>

## The hydraulic remote

Not every part of an implement needs to rotate. A trailer needs to raise
its tipping body; a large sprayer needs to fold and unfold its boom.
Both can use the tractor's hydraulic system.

The tractor's engine drives a pump which moves oil from a reservoir.
A **hydraulic remote** is an external connection to that system. A
control valve inside the tractor directs the flow to one or more hoses
connected to the implement.

A cylinder (also called a hydraulic ram) contains a piston attached to a
rod. Oil entering one chamber pushes the piston and extends the rod,
while oil in the other chamber leaves through a return hose. The moving
rod can lift a load or operate a mechanism. A cylinder with a hose on
each side of its piston can be powered in both directions: this is a
**double-acting cylinder**.

![A valve sends oil from the pump into one chamber of a cylinder, extending its rod as oil returns to the tank from the other chamber.](img/hydraulic-remote.svg)

The operator moves a lever or an electronic control to operate the
**selective control valve (SCV)**. Moving it in the opposite direction
reverses the connections to the pump and reservoir, retracting the rod.
In neutral, a typical cylinder control blocks both work ports to hold
the load. Some valves also have a float position, which allows oil to
move to and from both chambers so that an external force can move
the cylinder.

A tipping trailer may instead use a **single-acting cylinder**. Oil
pushes the piston out to raise the body; the body comes down under its
own weight when the valve lets oil return to the tank. It does not
need a second powered stroke.

### Pressure and flow

Pressure and flow are different. The oil pressure acting on the piston
creates force; the rate at which oil enters the cylinder determines
how quickly the piston moves. A heavier load requires more pressure
to move, whereas moving a given load faster requires more flow.

At the same pressure, a larger piston can push harder because the oil
acts over a larger area. But at the same flow rate it moves more slowly:
the larger cylinder needs more oil for every centimetre of travel.

This explains why two tractors with the same maximum hydraulic pressure
can lift a load of the same weight with the same cylinder, yet take very
different times to do so. The pump's flow capacity and the valve's
flow setting matter as well as pressure. If a load demands more pressure
than the system can supply, the cylinder stops moving; a relief valve or
pressure-regulating pump limits the pressure.

A hydraulic motor can convert the same oil flow into continuous rotation,
for example to turn a fan on a seed drill. Unlike a PTO shaft, the hoses
can be routed around moving joints without needing a rotating mechanical
connection.

<span class="sources">[John Deere — selective control valve flow adjustment, float and implement connections](https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/omview/omar162529/113)</span>

## The implement bus

Mechanical and hydraulic connections supply the energy that does the
work. Modern implements can also contain sensors, electric actuators
and electronic control units. These need electrical power and a way
to exchange commands and measurements with the tractor.

[ISOBUS](glossary.md#isobus) is a standardised communication system for
agricultural machinery (ISO 11783), based on CAN. The rear ISOBUS socket
contains wires for both electrical power and digital communication.
The electrical supply can power controllers, sensors and suitable
actuators. Heavy mechanical work generally still uses the PTO or
hydraulic system.

When a compatible implement is connected, its controller claims an
address on the network and can identify what kind of equipment it
belongs to. It can send a description of its interface (buttons,
menus and indicators) to a display in the cab, called a **Universal
Terminal (UT)**. The terminal draws the interface and sends the
operator's input back to the implement controller. The implement
controller, not the display itself, decides how to operate the
machine.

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
between power and information. Its discs can be driven by the PTO
while an electrically or hydraulically operated metering gate
controls how much fertiliser falls onto them. The operator enters a
target application rate in kilograms per hectare on the terminal.

If the tractor drives faster, the spreader covers more ground each
second. To apply the same amount per hectare, a suitable rate
controller must increase the amount of fertiliser released each
second. It uses a ground speed measurement and the target rate to
calculate the required flow. Some spreaders use weighing sensors
to estimate the amount actually dispensed and adjust the metering.

A sprayer with compatible automatic section control uses the tractor's
position and a map of the area already treated to switch individual
boom sections on and off. This reduces overlapping passes and
prevents unnecessary application of chemicals.

<details><summary>When the implement controls the tractor</summary>

ISOBUS includes functions beyond the Universal Terminal. A **Task
Controller** can record work or control application rates and sections
on compatible equipment. **Tractor Implement Management (TIM)** allows
a compatible implement to request selected tractor functions, with the
necessary authorisation and support on both machines. For example,
a baler can coordinate a request to stop the tractor while a bale is
wrapped or discharged.

An ISOBUS plug alone does not guarantee all these functions. The
tractor, terminal and implement must support the particular
function being used.

</details>

<span class="sources">[AEF — ISOBUS functionalities](https://www.aef-online.org/aef-tour/) · [Erich Jaeger — ISO 11783-2 connectors](https://www.erich-jaeger.com/en/products/standards/isobus-connectors-for-agricultural-machinery) · [Amazone — spreader weighing and metering](https://amazone.net/en/products-digital-solutions/agricultural-technology/fertilising-technology/trailed-spreader/pro-weighing-system-with-torque-measuring-system-1443608)</span>

## On the trucks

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
raises the tipping body. There need not be a rotating shaft across
the fifth wheel.

<span class="sources">[Parker Chelsea — truck PTO applications](https://www.parker.com/Literature/Chelsea%20Products%20Division/Sales%20Literature%20PDFs%20-%20Chelsea%20SA/HY25-0193-B1_US_272F%20Series.pdf) · [Muncie Power — wet kits for tipping trailers](https://munciepower.com/company/blog_detail/wet_line_kits_for_dump_trailers_two_line_vs_three_line)</span>

## What Carlito simulates

Carlito's two [farm tractors](tractor.md) can carry four mounted implements
or pull a tipping trailer. The tools have different effects on the tractor:

| Machine | Mechanical connection | Other connections in Carlito | Effect of operating it |
| --- | --- | --- | --- |
| Plough | Three-point hitch | ISOBUS | Draft when lowered into soil |
| Power harrow | Three-point hitch | PTO, ISOBUS | Draft and additional engine load from the driven tines |
| Rotary mower | Three-point hitch | PTO, ISOBUS | Engine load from driving the blades |
| Fertiliser spreader | Three-point hitch | PTO, hydraulic remote, ISOBUS | Engine load from the spinning disc; hydraulic gate movement |
| Farm tipper | Drawbar | Hydraulic remote | Trailer load and tipping body movement |

The mounted implements add their carried mass to the tractor. The plough
and harrow produce draft at the hitch, rather than simply reducing engine
power by a fixed amount. The force affects acceleration, tyre slip and
engine load through the vehicle physics. The power required by PTO-driven
implements is modelled separately as a load on the engine.

The plough's draft model uses a quadratic speed term up to 10 km/h; the
harrow uses an estimated linear speed relationship up to 9 km/h. The speed
contributions are held constant beyond those ranges. The plough's maximum
working depth is 25 cm and the harrow's is 10 cm. Raising the hitch reduces
the modelled working depth and, consequently, the draft.

The hand throttle's PTO preset requests about 2,043 engine rpm for either
PTO gear. The shaft speed follows engine speed and the selected ratio.
The hydraulic remote operates the spreader gate or farm trailer's tipping
body; its flow is disabled when the engine is not running.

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
  - [PTO mode speed](simulation.md#pto-mode-speed) (`pto_mode_rpm`)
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
| `pto_rpm` | out | rev/min | The shaft's speed, following the engine's (Tractor). |
| `scv_flow` | in | % | How far the hydraulic remote is open (Tractor). |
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
