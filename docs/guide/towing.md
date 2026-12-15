[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Towing

<p class="lead">This page explains how trailers are coupled, how they follow a vehicle
through a turn and how their brakes work together.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge no" title="The cars tow nothing">Car</span>
<span class="badge some" title="The two semi tractor units, on a fifth wheel; the rigid trucks tow nothing">Truck</span>
<span class="badge yes" title="A farm tipper trailer on a drawbar">Tractor</span>
</div>

## Trailer couplings

<span id="two-bodies-and-a-joint"></span>

A towing vehicle and its trailer are joined mechanically, but each has its own wheels
and suspension. The joint allows them to turn relative to one another, follow changes
in slope and, depending on its design, lean independently.

![Three views of the joint showing a turn from above, a change of slope from the side and sideways lean from behind.](img/hitch-motion.svg "The dashed outlines show where the trailer started.")

### Fifth wheel

<figure>
<img src="img/fifth-wheel-plate.jpg" alt="A steel plate over the truck’s rear axles with a V-shaped slot opening towards the back of the truck.">
<figcaption>A fifth wheel on a tractor unit. Photo by Acroterion, CC BY-SA 4.0, <a href="https://commons.wikimedia.org/wiki/File:Fifth_wheel_IHC_truck_MD1.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

The [kingpin](glossary.md#kingpin) is a vertical steel pin fixed under the front
of the semi-trailer. As the tractor unit reverses underneath, the slot in the
[fifth wheel](glossary.md#fifth-wheel) guides the kingpin into locking jaws. The
jaws grip the narrower neck of the kingpin. In the design shown below, a locking
bar prevents the moving jaw from reopening. The broad greased plate carries the
trailer's weight.

This arrangement allows the trailer to turn around the kingpin (yaw) and to pitch
relative to the tractor as the road rises or falls. The pitching motion occurs
at the fifth wheel's transverse pivot bearings. On an ordinary road-going fifth
wheel, little independent roll is possible, so the truck and trailer tend to
lean together.

<div class="widget" data-widget="fifth-wheel"></div>

<div class="widget-limits" hidden>

The locking animation shows a simplified single-jaw fifth wheel. The release handle,
springs and interlocks are omitted. Other designs use two moving jaws.

</div>

<span class="sources">[JOST — fifth wheel components](https://jostinternational.com/blog/5-parts-fifth-wheel)</span>

Because the coupling is near the truck's driven axles, part of the trailer's weight
rests on those wheels and increases their [available grip](slip.md#a-tyre-pressed-harder-grips-more-but-not-in-proportion).
Without a trailer, the tractor unit (known as a [bobtail](glossary.md#bobtail)) has less
grip at the rear, making its driven wheels more prone to spinning during acceleration
or locking during braking.
<!-- Oregon Commercial Driver Manual, section 6: https://www.oregon.gov/odot/dmv/pages/online_cdl_manual_2/section_6.aspx -->

<span class="sources">[JOST fifth wheel bearing designs](https://truck-and-trailer.jost-world-catalogues.com/general-information-fifth-wheel-couplings/bearing.html)</span>

<span id="coupling-and-uncoupling"></span>

<details><summary>Coupling and uncoupling a semi-trailer</summary>

When detached, a semi-trailer rests on its wheels and two retractable front supports
called **landing legs**. Once the trailer is secured on the fifth wheel and its air
hoses and electrical cables are connected, the legs can be raised.
To detach the trailer, the legs take over the weight from the fifth wheel again.

![First the trailer stands on its legs. Next the fifth wheel locks around the pin with the legs still down. Finally the lines are connected and the legs raised.](img/semi-coupling.svg "Read down to couple and up to uncouple.")

<span class="sources">[HSE coupling and uncoupling guide](https://www.hse.gov.uk/WORKPLACETRANSPORT/information/coupling.htm)</span>

</details>

### Drawbar

A farm trailer commonly uses a [drawbar](glossary.md#drawbar) rather than a fifth wheel.
In the example below, a pin joins the eye at the end of the drawbar to a fork on the
tractor. A suitable drawbar coupling lets the trailer lean more independently of the
tractor, which is useful on uneven ground.

Unlike a road-going semi-trailer, a farm trailer can be designed to carry almost all
its weight on its own wheels. Other designs deliberately transfer part of their
weight through the drawbar to increase the tractor's rear-wheel grip, which is
particularly useful when pulling a heavy load across muddy fields.

![A pin through the upper arm of the tractor’s fork, the trailer’s drawbar eye and the lower arm holds them together.](img/drawbar.svg "The drawbar pivots around the pin.")

## Cornering and off-tracking

<span id="the-trailer-cuts-inside-a-turn"></span>

As a vehicle turns slowly, its rear wheels follow a smaller circle than its front
wheels (see [Steering and Ackermann](steering.md#one-angle-the-bicycle-model)).
With a trailer, the same geometry applies a second time: the trailer's wheels
follow a tighter circle than the coupling. This is called
[off-tracking](glossary.md#off-tracking).

![The truck and trailer point in different directions at the kingpin. The trailer axle follows a smaller circle than the truck’s front axle.](img/rig-corner-paths.svg "The rig bends at the kingpin and the trailer wheels cut inside.")

The farther the trailer axle is behind the joint, the more it cuts inside a steady
turn. The driver of a long articulated truck must therefore leave considerably more
room on the inside of a corner than the front of the truck appears to need.

<details><summary>Worked example — how far inside does the trailer run?</summary>

Suppose the centre of the truck's front axle follows a circle with a radius of 12 m.
The fifth wheel is directly above the rear axle, 4 m behind the front axle.
The centre of the trailer's axle group is another 8 m behind the joint.

![Two right triangles share the radius from the turn centre to the joint, about 11.3 m. With 4 m between truck axles and 8 m from kingpin to trailer axle, the path radius falls from 12 m to 8 m.](img/rig-turn-dimensions.svg "Measure each radius from the same centre of the turn.")

In this idealised slow turn, the fixed axles point towards the same centre of rotation.
Using Pythagoras on the two right triangles shown above:

- Truck rear axle: √(12² − 4²) ≈ 11.3 m.
- Trailer axle group: √(12² − 4² − 8²) = 8 m.

The trailer's axle centre passes **4 m** inside the path of the truck's front axle.
The inside tyres and the bodywork occupy additional space.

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

## Trailer brakes

A loaded semi-trailer can weigh several times as much as the tractor unit pulling it.
To decelerate together without large forces at the coupling, both need braking
forces appropriate to their loads. If the trailer brakes too weakly, it pushes
the truck; if it brakes too strongly, it pulls back on the truck.

### How the pedal reaches the trailer

The [air brakes](brakes.md#air-and-spring-brakes) of a truck are particularly well
suited to detachable trailers. A conventional air-braked semi-trailer is connected
to the truck by two hoses:

- The **supply line** charges the trailer's air reservoir.
- The **service line** carries the braking request as air pressure.

![A truck and semi-trailer seen from the side. Brakes sit inside the wheels on both vehicles. Two hoses lead to the trailer’s air tank and relay valve, which feeds the wheel brakes.](img/trailer-brakes.svg "Each vehicle has brakes at its own wheels.")

A relay valve on the trailer responds to the service line by admitting air from
the nearby reservoir into the wheel brake chambers. The air that operates the
trailer brakes therefore does not have to travel all the way from the truck each
time the driver presses the pedal.

The supply line has another function: if the trailer separates from the truck and
loses its air supply, its emergency braking system applies the trailer brakes.
Modern trailers commonly use [spring brakes](brakes.md#why-the-parking-brake-works-the-other-way-around)
for parking and emergency braking.

<span class="sources">[Commercial driver guide — combination vehicle air brakes](https://dol.wa.gov/driver-licenses-and-permits/commercial-driver-licenses-cdl/cdl-training-and-testing/commercial-driver-guides/commercial-driver-guide-text-only)</span>

<span id="how-different-makes-work-together"></span>

<details><summary>Matching the brakes to the load</summary>

An empty trailer needs much less braking force than a loaded one. A load-sensing
brake system can estimate the load on the axles from the pressure in the air
suspension and adjust brake pressure accordingly.

Truck and trailer manufacturers also need a common understanding of how strongly
each vehicle should brake for a given request. For example, UN Regulation 13,
Annex 10, defines permitted ranges for braking response relative to axle load.
The match is not exact, but it helps trailers and tractor units from different
manufacturers brake together.

<span class="sources">[UN Regulation 13, Annex 10](https://eur-lex.europa.eu/eli/reg/2026/746/oj/eng) · [WABCO Trailer EBS system description](https://www.wabco-customercentre.com/catalog/docs/8150100203.pdf#page=28)</span>

</details>

### Jackknife

If the rear wheels of the tractor unit lose their sideways grip during braking,
the rear of the truck can slide out. The trailer's momentum then pushes through
the fifth wheel at an angle, turning the truck farther across the trailer's path.
The combination folds into a V: a [jackknife](glossary.md#jackknife).

![Seen from above, the truck’s rear wheels slide sideways. As the trailer pushes forward the truck turns across its path, forming a V.](img/jackknife.svg "How a skid at the truck’s rear wheels can fold the rig.")

A [retarder](brakes.md#the-retarder) acting alone brakes the driven wheels of
the truck, not the trailer. The trailer can therefore still push the truck,
which is especially problematic on slippery roads.

[ABS](driver-aids.md#abs) helps preserve sideways grip by preventing sustained
wheel lock, while the trailer's brakes reduce the push on the truck. If the
trailer wheels lose sideways grip instead, the rear of the trailer can swing out.
The trailer may also have its own [roll stability controller](driver-aids.md#roll-stability-on-trucks),
which addresses a different problem: tipping over rather than sliding sideways.

## The trailer link

The electrical connection between the truck and trailer supplies power and can
also carry information. Two common approaches illustrate the difference between
a pneumatic brake request and an electronic one.

**North America.** Conventional air-braked combinations use the service hose to
request braking. A trailer can also send a message to illuminate its ABS fault
warning lamp in the cab, using the same wire that supplies electrical power.
This is called **power line communication** (PLC4TRUCKS).

**Europe.** With compatible electronic braking systems (EBS), the truck can send
a brake request digitally over a pair of wires in the ISO 7638 connector. The
trailer responds electronically and can return information such as axle load
and ABS activity. Compressed air still provides the force at the wheel brakes;
the pneumatic control line can serve as a fallback.

<span class="sources">[SAE J2497](https://saemobilus.sae.org/standards/j2497_202603-power-line-carrier-communication-commercial-vehicles) · [ISO 11992 in UN Regulation 13](https://eur-lex.europa.eu/eli/reg/2026/746/oj/eng)</span>

## What Carlito simulates

Carlito offers four [semi-trailers](truck.md#the-trailers) for the tractor units and
a drawbar trailer for the [farm tractors](tractor.md#what-connects-at-the-back).
The coupling limits, brake response times and other parameters are documented in
[How the simulation works](simulation.md#towing).

<details><summary>Simplifications</summary>

- Trailers have fixed loads, no steered axles and no reversing aids. The tanker models
  liquid surge as a moving centre of mass.
- Coupling is automatic when the stopped vehicle has room behind it. Landing legs,
  hoses and cables are not operated manually.
- Cars and rigid trucks cannot tow trailers. Only the tractor units and farm tractors can.
- The fifth wheel stops at 75° instead of modelling contact with the cab; the farm
  trailer's drawbar stops at 57° before contact with the rear tyre.
  <!-- Articulation.JACKKNIFE_MAX_DEG 75; drawbar.gd SWING_MAX_DEG 57 -->
- A raised tipper body limits speed to 5 km/h. The body can only be raised while
  stopped with the parking brake applied.
  <!-- TowHost.BODY_UP_CAP_KMH 5; TowedBody.body_raise_allowed -->
- Both semi tractor units request trailer braking through the foot brake and roll
  control, but not through the retarder alone. Trailer spring brakes follow the
  parking brake and apply if air pressure is too low.
- Only the modern semi reports ISO 11992 data. The conventional semi represents
  J2497 through the ABS warning lamp input, not actual PLC messages.
  <!-- semi.gd _tick_extras, VehicleSpec.trailer_bus_equipped, bridge_source.gd trailer_abs_lamp -->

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

- [The trucks](truck.md#the-trailers) and [The tractors](tractor.md#what-connects-at-the-back).
- [Steering and Ackermann](steering.md#one-angle-the-bicycle-model).
- [Brakes](brakes.md#air-and-spring-brakes).
- [ABS, traction and stability control](driver-aids.md#roll-stability-on-trucks).
- [Weight transfer and rollover](weight-transfer.md#wheel-lift-and-rollover).
