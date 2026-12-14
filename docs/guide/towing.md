[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Towing

<p class="lead">This page shows how a trailer turns behind a truck or farm tractor, how the two
brake together and why they can slide into a V on ice.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge no" title="The cars tow nothing">Car</span>
<span class="badge some" title="The two semi tractor units, on a fifth wheel; the rigid trucks tow nothing">Truck</span>
<span class="badge yes" title="A farm tipper trailer on a drawbar">Tractor</span>
</div>

The truck clears the corner, but the trailer wheels climb the kerb. How can that happen when
the two are fastened together?

## Two bodies and a joint

The truck and trailer together are called a **rig**. Each has its own weight, tyres and
[suspension](suspension.md). The joint between them lets them point in different directions.
They can swing round a corner, tip over a crest or lean as one side goes over a bump.
How far each can move relative to the other depends on the joint.

![Three views of the joint showing a turn from above, a change of slope from the side and sideways lean from behind.](img/hitch-motion.svg "The dashed outlines show where the trailer started.")

### Fifth wheel

<figure>
<img src="img/fifth-wheel-plate.jpg" alt="A steel plate over the truck’s rear axles with a V-shaped slot opening towards the back of the truck.">
<figcaption>A fifth wheel on a tractor unit. Photo by Acroterion, CC BY-SA 4.0, <a href="https://commons.wikimedia.org/wiki/File:Fifth_wheel_IHC_truck_MD1.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

On a [tractor unit](truck.md), the [fifth wheel](glossary.md#fifth-wheel) is a greased plate
that supports the front of a semi-trailer. A steel pin under the trailer, the
[kingpin](glossary.md#kingpin), locks into the plate. The trailer can swing a long way round
that pin. The broad, flat surfaces keep the two leaning together, so if the truck leans to the
left, the trailer tends to lean left too.

The weight on the plate presses down on the truck's driven wheels. That gives them
[more grip](slip.md#a-tyre-pressed-harder-grips-more-but-not-in-proportion). Without a trailer,
those wheels carry less weight and can spin more easily on a slippery road.

![The open slot guides the kingpin into the fifth wheel. A cutaway shows the lock holding the pin while the trailer rests on the plate.](img/fifth-wheel.svg "The plate takes the weight and the lock holds the kingpin.")

### Drawbar

On a farm trailer, the [drawbar](glossary.md#drawbar) ends in a ring called an **eye**.
In the hitch shown below, a pin passes through the tractor's fork and the eye.
The trailer carries most of its weight on its own wheels. This joint lets the trailer
lean more independently of the [farm tractor](tractor.md), useful on uneven ground.

![A pin through the upper arm of the tractor’s fork, the trailer’s drawbar eye and the lower arm holds them together.](img/drawbar.svg "The drawbar pivots around the pin.")

## The trailer cuts inside a turn

On a slow, steady turn, the truck points round the corner before the trailer does. Seen from
above, the angle between them is the [articulation angle](glossary.md#articulation).
It is zero when they are in a straight line.

The truck's rear wheels already take a shorter path than its front wheels, just as
[a car's do](steering.md#one-angle-the-bicycle-model). Now the joint pulls the trailer
round the bend. Its wheels follow an even tighter circle. This is called
[off-tracking](glossary.md#off-tracking). The further the wheels are behind the joint,
the more room the driver needs to leave by the inside kerb.

![The truck and trailer point in different directions at the kingpin. The trailer axle follows a smaller circle than the truck’s front axle.](img/rig-corner-paths.svg "The rig bends at the kingpin and the trailer wheels cut inside.")

<details><summary>Worked example — how far inside does the trailer run?</summary>

Imagine the middle of the truck's front axle following a circle of radius 12 m. The joint
sits over the rear axle, 4 m behind the front one. Count the trailer's axles as one axle
at their middle, 8 m behind the joint.

![Two right triangles share the radius from the turn centre to the joint, about 11.3 m. With 4 m between truck axles and 8 m from kingpin to trailer axle, the path radius falls from 12 m to 8 m.](img/rig-turn-dimensions.svg "Measure each radius from the same centre of the turn.")

At low speed, assume the wheels roll without sliding sideways. Each fixed axle points
towards the centre of the circle, at right angles to the body. That gives us two right
triangles. For each one, Pythagoras gives the shorter radius.

<div class="formula"><math display="block">
  <mtext>Axle radius</mtext><mo>=</mo>
  <msqrt><msup><mtext>radius ahead</mtext><mn>2</mn></msup><mo>−</mo><msup><mtext>distance back</mtext><mn>2</mn></msup></msqrt>
</math></div>

For the truck's rear axle, work out the square of the radius first.

<div class="formula"><math display="block">
  <msup><mrow><mo>(</mo><mrow><mn>12</mn><mtext> m</mtext></mrow><mo>)</mo></mrow><mn>2</mn></msup>
  <mo>−</mo>
  <msup><mrow><mo>(</mo><mrow><mn>4</mn><mtext> m</mtext></mrow><mo>)</mo></mrow><mn>2</mn></msup>
  <mo>=</mo><mrow><mn>128</mn><mtext> m²</mtext></mrow>
</math></div>

The truck's rear radius is therefore about 11.3 m. Use its squared radius in the trailer calculation.

<div class="formula"><math display="block">
  <mtext>Trailer</mtext><mo>=</mo>
  <msqrt><mrow><mn>128</mn><mtext> m²</mtext></mrow><mo>−</mo><msup><mrow><mo>(</mo><mrow><mn>8</mn><mtext> m</mtext></mrow><mo>)</mo></mrow><mn>2</mn></msup></msqrt>
  <mo>=</mo><mrow><mn>8</mn><mtext> m</mtext></mrow>
</math></div>

The two paths are 12 m − 8 m = **4 m** apart, measured at the axle centres.

</details>

<div class="widget" data-widget="off-tracking"></div>

<div class="widget-limits" hidden>

The rigs are the simulator's `semi` with its box trailer and `tractor-kenney` with its farm
tipper, measured off their models; the trailer length is from the joint to the middle of the
trailer's axles. The turn is steady and slow, so the tyres roll where they point; at speed they
slip sideways a little and the trailer runs a little further out. A group of two or three trailer
axles counts as one axle at its middle. The smallest radius is the front wheels' at full lock. The
paths are those of the axles' middles; the inside wheels run a little under a metre further in. The outlines
are drawn to about the bodies' size.
<!-- widgets/off-tracking.js: semi_spec.tres wheel_positions, max_steer_deg 24; fifth_wheel.gd KINGPIN_LOCAL; box_spec.tres bogie; tractor-kenney_spec.tres wheel_positions, max_steer_deg 38; drawbar.gd PIN_LOCAL, SWING_MAX_DEG; farm_tipper_spec.tres bogie; Articulation.JACKKNIFE_MAX_DEG -->

</div>

## Coupling and uncoupling

A parked semi-trailer stands on its rear wheels and two front supports called **landing legs**.
Coupling means joining the truck to the trailer. The key question in both directions is
what holds up the front of the trailer.

![First the trailer stands on its legs. Next the fifth wheel locks around the pin with the legs still down. Finally the lines are connected and the legs raised.](img/semi-coupling.svg "Read down to couple and up to uncouple.")

**Coupling.** With the trailer's parking brake on, the truck backs under the front of the
trailer. The slot guides the kingpin into the lock. The driver checks that the lock holds,
connects the air hoses and electrical cables, then raises the legs. The fifth wheel now
supports the front.

**Uncoupling.** On firm, level ground, the driver sets both parking brakes and lowers the
legs. The driver disconnects and stows the hoses and cables, releases the fifth wheel lock
and slowly pulls the truck clear. The legs take the weight as the plate slides out.

This shows how the parts work. For the checks and precautions on a standard semi-trailer,
see the [HSE coupling and uncoupling guide](https://www.hse.gov.uk/WORKPLACETRANSPORT/information/coupling.htm).

## Trailer brakes

Imagine stopping an 8-tonne truck with a 24-tonne [box trailer](truck.md#the-trailers).
The trailer has three times as much mass. To slow down at the same rate on level ground,
it needs about three times as much braking force. If its brakes do too little, it pushes
the truck through the fifth wheel. If they do too much, it pulls back on the truck.
<!-- semi_spec.tres mass 8000, box_spec.tres mass 24000. Illustrative force split ignores other forces. -->

![A truck and semi-trailer seen from the side. Brakes sit inside the wheels on both vehicles. Two hoses lead to the trailer’s air tank and relay valve, which feeds the wheel brakes.](img/trailer-brakes.svg "Each vehicle has brakes at its own wheels.")

### How the pedal reaches the trailer

On a typical air-braked semi, two hoses cross the gap behind the cab.

- The **supply line** fills a tank on the trailer with compressed air.
- The **service line** tells the trailer how hard to brake. Pressing the pedal harder raises
  the pressure in this hose. A **relay valve** on the trailer responds by letting air from
  the nearby tank into the brake chambers at the wheels.

This saves time because the air that works the brakes is already close to them.
There is still a short delay while pressure builds. The trailer can also have its own
[ABS and roll control](driver-aids.md#roll-stability-on-trucks).
<!-- California Commercial Driver Handbook §6.2 https://www.dmv.ca.gov/portal/uploads/2020/06/comlhdbk.pdf#page=119 -->

### How different makes work together

Manufacturers can use different brakes and still agree on how much slowing a given signal
should produce. For example, [UN Regulation 13, Annex 10](https://eur-lex.europa.eu/eli/reg/2026/746/oj/eng/pdf#page=106)
sets a range of acceptable braking force
relative to the weight on the axles for a given control pressure. Truck and trailer makers
can test their vehicles separately against those ranges.

A trailer with **load sensing** can use the air pressure in its suspension to estimate how
much weight its axles carry. For the same pedal push it sends less pressure to the wheel
brakes when empty than when loaded. The match is approximate. Even a well-matched pair
can tug at the joint as the brakes come on.
<!-- UN R13 Annex 10 diagrams 3 and 4A https://eur-lex.europa.eu/eli/reg/2026/746/oj/eng/pdf#page=111
WABCO Trailer EBS C/D, load sensing https://www.wabco-customercentre.com/catalog/docs/8150100203.pdf#page=28 -->

The [retarder](brakes.md#the-retarder) acts on the truck's driveline. When used alone it
slows the truck while the trailer keeps pushing. That can matter on ice.

### Jackknife

A [jackknife](glossary.md#jackknife) happens when the truck and trailer swing towards
each other out of control. From above, the straight rig bends into a V like a closing
pocket knife. The front corner of the trailer can hit the back of the cab long before
the two sides lie alongside each other. Even if they never touch, it is still a jackknife.

![Seen from above, the truck’s rear wheels slide sideways. As the trailer pushes forward the truck turns across its path, forming a V.](img/jackknife.svg "How a skid at the truck’s rear wheels can fold the rig.")

One way this starts is when the truck's rear wheels lock on ice and
[lose sideways grip](slip.md#sharing-grip-between-braking-and-turning).
The back of the truck slides out. The trailer keeps pushing straight ahead, now at an
angle to the truck. That push turns the truck further across the trailer's path, making
the angle grow even faster.

ABS helps the truck's wheels keep rolling and the trailer's own brakes reduce the push.
If the trailer wheels lock instead, the rear of the trailer can swing out to the side.
<!-- California Commercial Driver Handbook §§2.18–2.19 and 6.1 https://www.dmv.ca.gov/portal/uploads/2020/06/comlhdbk.pdf -->

## The trailer link

The air hoses and the electrical cable do different jobs. What goes through the cable
depends on the equipment at both ends.

**North America.** On a conventional air-braked rig the service hose carries the brake
request. The electrical connector (SAE J560) supplies power for lights and equipment.
Computers can also send messages **both ways over the same wire that supplies power**.
This use of power line communication is known as **PLC4TRUCKS**
([SAE J2497](https://saemobilus.sae.org/standards/j2497_202603-power-line-carrier-communication-commercial-vehicles)).

For example, the trailer can ask the truck to light a warning on the dashboard if its
anti-lock brakes have a fault. A workshop can also use a compatible adapter to run
diagnostic tests through the power connection. The warning lamp is one use of the link.
<span class="sources">[WABCO trailer ABS diagnostic example, section 3.6.1](https://www.zf.com/products/media/automotive/cv/literature_downloads_wna/trailer_solutions/abs___rss_technical_publications_/TP18007_Trailer_iABS_-2S1M_Standard_and_Premium_InstallationInstructions_102025.pdf#page=22)</span>

**Europe.** On rigs with compatible electronic braking systems (EBS), a separate pair of
wires in the ISO 7638 plug carries [ISO 11992](glossary.md#iso-11992) messages. The truck
can send the brake request electronically as well as through the service hose. The trailer
can report axle load and ABS activity. Compressed air still works the wheel brakes.
<!-- UN R13 §5.1.3.6 and Annex 16 https://eur-lex.europa.eu/eli/reg/2026/746/oj/eng/pdf -->

## What Carlito simulates

Carlito offers four semi-trailers for the [trucks](truck.md#the-trailers) and a drawbar
trailer for the [farm tractors](tractor.md). Each carries a fixed load.

| Trailer | Coupling | What is special |
| --- | --- | --- |
| Box | Fifth wheel | A full load in a tall box: the most side area for a crosswind. |
| Tipper | Fifth wheel | A body that tips up to empty, worked by the truck's PTO. |
| Tanker | Fifth wheel | Its liquid surges forward and back as the rig brakes and accelerates. |
| Flatbed | Fifth wheel | The lightest: an open deck. |
| Farm tipper | Drawbar | A tipping farm trailer on a drawbar, worked by the tractor's hydraulics. |
<!-- Keep "What is special" identical to TrailerCatalog.DESC and ImplementCatalog.DESC. -->

The parameters the simulator uses for this, and where each is set, are listed in
[How the simulation works](simulation.md#towing):

- **Simulation-wide**:
  - [Fifth wheel](simulation.md#fifth-wheel) (`JACKKNIFE_MAX_DEG`)
  - [Drawbar](simulation.md#drawbar) (`SWING_MAX_DEG`, `PITCH_LIMIT_DEG`, `ROLL_LIMIT_DEG`)
  - [Trailer brakes](simulation.md#trailer-brakes) (`BRAKE_APPLY_S`, `BRAKE_RELEASE_S`)
  - [Raised body](simulation.md#raised-body) (`BODY_UP_CAP_KMH`)
- **Per vehicle**:
  - [Trailer link](simulation.md#trailer-link) (`trailer_bus_equipped`)
  - [Each trailer's own settings](simulation.md#each-trailers-own-settings)

<details><summary>Simplification list</summary>

- **No reversing aids**, no steered trailer axles.
- **No coupling by hand**: no landing legs, no air lines or cables to connect. A trailer is
  coupled the moment it is chosen, if the vehicle is stopped and has room behind it.
- **No trailers for the cars**, and no drawbar trailers on the trucks.
- **No real liquid** in the tanker: its surge is a moving centre of mass.
- **A speed limit for a raised body.** The truck is held to 5 km/h while a tipper's body is up, and
  the body only rises with the rig stopped and its parking brake on.
  <!-- TowHost.BODY_UP_CAP_KMH 5; TowedBody.body_raise_allowed -->
- **No cab to hit.** The trailer never touches the cab; instead, the fifth wheel stops it at 75°,
  standing for its front corner meeting the back of the cab. The drawbar stops at 57°, a little
  before the tipper's front corner would meet the tractor's rear tyre.
  <!-- Articulation.JACKKNIFE_MAX_DEG 75 ("a labelled model of trailer-against-cab contact"); drawbar.gd SWING_MAX_DEG 57 (contact at about 61) -->
- **Both semis brake the trailer.** The foot pedal and roll control request trailer braking.
  The retarder alone sends no request. The trailer's spring brakes follow the parking brake
  and also apply when air runs low.
- **Different dashboard data.** Only `semi` reports the ISO 11992 outputs below. On
  `semi-conventional` they stay at zero even as the trailer brakes. Carlito represents
  J2497 with just the warning lamp input. It does not exchange real PLC messages.
  <!-- semi.gd _tick_extras, VehicleSpec.trailer_bus_equipped, bridge_source.gd trailer_abs_lamp -->
- **Fixed loads.** See [the trailers](truck.md#the-trailers) for their weights and
  [moving loads](truck.md#moving-loads) for what happens when a tanker brakes or a tipper lifts.

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `trailer_connected` | out | flag | A trailer is coupled on the ISO 11992 link. Always false on `semi-conventional`, even with a trailer attached (Truck). |
| `trailer_axle_load` | out | kg | The weight on the trailer's axles, from its own springs (Truck). |
| `trailer_brake_demand` | out | % | The brake demand sent to the trailer. Not the retarder (Truck). |
| `trailer_brake_applied` | out | % | How hard the trailer's brakes have actually applied. It trails the demand (Truck). |
| `trailer_abs` | out | flag | The trailer's ABS is holding a wheel (Truck). |
| `trailer_vdc` | out | flag | The trailer's roll control is braking it (Truck). |
| `trailer_ebs_fault` | in | flag | A trailer brake fault set by sloppyCAN, for the dashboard (Truck). |
| `trailer_abs_lamp` | in | flag | Trailer ABS fault warning set by sloppyCAN. Separate from ABS acting during a stop (Truck). |
| `air_primary`, `air_secondary` | out | bar | The brake tanks, which a coupled trailer draws on too (Truck). |
<!-- contract/carlito_contract.json: trailer_connected, trailer_axle_load, trailer_brake_demand, trailer_brake_applied, trailer_abs, trailer_vdc, trailer_ebs_fault, trailer_abs_lamp, air_primary, air_secondary -->

The farm tipper on the tractor has no trailer link of its own.

## Related

- [The trucks](truck.md#the-trailers) and [The tractors](tractor.md) introduce the vehicles and their loads.
- [Glossary](glossary.md): every term on this page.
- [Steering and Ackermann](steering.md): why a vehicle's rear wheels cut inside its front wheels.
- [Brakes](brakes.md): the air and spring brakes the trailer shares.
- [ABS, traction and stability control](driver-aids.md): the semis' and trailers' roll control.
- [Weight transfer and rollover](weight-transfer.md): why a high load tips a rig over.
