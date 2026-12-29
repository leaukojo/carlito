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

A towing vehicle and its trailer can rotate relative to each other around three axes:
yaw (turning), pitch (tipping forwards or backwards) and roll (leaning sideways).
Which movements are possible depends on the design of the coupling.

![Yaw from above, pitch from the side and roll from behind.](img/hitch-motion.svg)

### Fifth wheel

<figure>
<img src="img/fifth-wheel-plate.jpg" alt="A steel plate over the truck’s rear axles with a V-shaped slot opening towards the back of the truck.">
<figcaption>A fifth wheel on a tractor unit. Photo by Acroterion, CC BY-SA 4.0, <a href="https://commons.wikimedia.org/wiki/File:Fifth_wheel_IHC_truck_MD1.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

The [kingpin](glossary.md#kingpin) is a vertical steel pin fixed under the front
of the semi-trailer. As the tractor unit reverses underneath, the slot in the
[fifth wheel](glossary.md#fifth-wheel) guides the kingpin into locking jaws. The
jaws grip the narrower neck of the kingpin. In the design shown below, a locking
bar prevents the moving jaw from reopening. The front of the trailer rests on the greased
plate, not on the kingpin.

This arrangement allows the trailer to turn around the kingpin (yaw) and to pitch
relative to the tractor as the road rises or falls. The pitching motion occurs
at the fifth wheel's transverse pivot bearings. On an ordinary road-going fifth
wheel, little independent roll is possible, so the truck and trailer tend to
lean together.

<div class="widget" data-widget="fifth-wheel"></div>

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

The [drawbar coupling](implements.md#the-drawbar) is introduced in the Implements
chapter. Unlike a conventional fifth wheel, a suitable drawbar coupling allows the
trailer to roll more independently of the tractor, which is particularly useful on
uneven ground.

A farm trailer can also be designed to carry almost all its weight on its own wheels.
Other designs deliberately transfer part of their weight through the drawbar to
increase the tractor's rear-wheel grip, which is particularly useful when pulling
a heavy load across muddy fields.

## Cornering and off-tracking

<span id="the-trailer-cuts-inside-a-turn"></span>

As a vehicle turns slowly, its rear wheels follow a smaller circle than its front
wheels (see [Steering and Ackermann](steering.md#one-angle-the-bicycle-model)).
With a trailer, the same geometry applies a second time: the trailer's wheels
follow a tighter circle than the coupling. This is called
[off-tracking](glossary.md#off-tracking).

![The truck and trailer point in different directions at the kingpin. The trailer axle follows a smaller circle than the truck’s front axle.](img/rig-corner-paths.svg)

The farther the trailer axle is behind the joint, the more it cuts inside a steady
turn. The driver of a long articulated truck must therefore leave considerably more
room on the inside of a corner than the front of the truck appears to need.

<div class="widget" data-widget="off-tracking"></div>

## Trailer brakes

A loaded semi-trailer can weigh several times as much as the tractor unit pulling it.
To decelerate together without large forces at the coupling, both need braking
forces appropriate to their loads.

If the trailer brakes too weakly, it pushes the truck, increasing the risk of
[jackknifing](towing.md#jackknife). If it brakes too strongly, it pulls back on
the truck. In either case, one vehicle performs a disproportionate share of the
braking, increasing brake wear and heating.

<details><summary>How braking balance affects weight transfer</summary>

As explained in [Weight transfer and rollover](weight-transfer.md#why-weight-moves),
braking increases the load on the front wheels of a car. On a semi-trailer,
the front is supported by the fifth wheel instead.

For the same overall deceleration, increasing the trailer's share of the braking
transfers more load from its axles onto the fifth wheel.

This has a counterintuitive consequence: the harder the trailer brakes relative
to the truck, the less weight its own axles carry. Its tyres are therefore being
asked to provide more braking force while having less grip available.

A well-balanced braking system makes better use of the grip available at all axles.

</details>

### Jackknife

If the truck's rear wheels lose their sideways grip during braking, even a slight
steering movement or uneven grip across the road can cause the rear of the truck
to slide sideways.

If the trailer is still pushing the truck, it now pushes at an angle, making
the truck rotate further. As the angle between the two vehicles grows, more of
the trailer's push acts sideways on the truck.

This can amplify the initial movement until the truck and trailer fold into a V,
a situation known as a [jackknife](glossary.md#jackknife).

![Seen from above, the truck’s rear wheels slide sideways. As the trailer pushes forward the truck turns across its path, forming a V.](img/jackknife.svg "How a skid at the truck’s rear wheels can fold the rig.")

A [retarder](brakes.md#the-retarder) acting alone brakes the driven wheels of
the truck, not the trailer. The trailer can therefore still push the truck,
which is especially problematic on slippery roads.

[ABS](driver-aids.md#abs) helps preserve sideways grip by preventing sustained
wheel lock, while the trailer's brakes reduce the push on the truck. If the
trailer wheels lose sideways grip instead, the rear of the trailer can swing out.
The trailer may also have its own [roll stability controller](driver-aids.md#roll-stability-on-trucks),
which addresses a different problem: tipping over rather than sliding sideways.

### How the pedal reaches the trailer

Like the truck, a semi-trailer with [air brakes](brakes.md#air-and-spring-brakes)
uses compressed air to operate its brakes. Two air hoses connect the truck to
the trailer:

- The **supply line** keeps an air tank on the trailer filled with compressed air.
- The **service line** tells the trailer how hard to brake. The harder the driver
  presses the brake pedal, the higher the pressure in this hose.

A valve on the trailer, called a **relay valve**, uses the pressure in the
service line to control the air pressure delivered from the trailer's own tank
to its brakes.

![A truck and semi-trailer seen from the side. Brakes sit inside the wheels on both vehicles. Two hoses lead to the trailer’s air tank and relay valve, which feeds the wheel brakes.](img/trailer-brakes.svg "Each vehicle has brakes at its own wheels.")

Keeping a tank close to the brakes allows them to respond more quickly than
if all the air needed to operate them had to travel from the truck.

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

## Connections between truck and trailer

<span id="the-trailer-link"></span>

Besides the mechanical coupling, a truck and semi-trailer are connected by air
hoses and electrical cables. Some trailers also require hydraulic hoses.
Some connections supply energy to the trailer,
while others allow the two vehicles to exchange information.

| Direction | Connection | Purpose |
| --- | --- | --- |
| Truck → Trailer | Compressed air (supply line) | Keeps the trailer's air tank filled. |
| Truck → Trailer | Air pressure (service line) | Tells the trailer how hard to brake. |
| Truck → Trailer | Hydraulic power (where fitted) | Operates equipment such as a tipping body, using a [wet kit](implements.md#ptos-on-trucks). Oil returns to the truck's reservoir. |
| Truck → Trailer | Electrical power | Powers electronic equipment, including [ABS](driver-aids.md#abs). |
| Truck → Trailer | Electrical power switched on and off | Operates brake lights, indicators, tail lights and other lights. |
| Truck → Trailer | Digital messages | Tells the trailer's electronic braking system how hard to brake. |
| Truck → Trailer | Electrical signals or digital messages | Controls additional equipment, such as an axle that can be raised when it is not needed (a lift axle). |
| Trailer → Truck | Electrical signals or digital messages | Reports faults, such as an ABS malfunction or insufficient air pressure. |
| Trailer → Truck | Digital messages | Reports information such as axle loads and whether ABS or stability control is active. |

The exact functions depend on the equipment fitted. The electrical connections
also differ between regions and generations of vehicles.

**North America.** A conventional truck uses a seven-pin electrical connector
(SAE J560) to operate the trailer's lights and supply electrical power. The
trailer can send messages back to the truck along a wire that also supplies
power, for example to illuminate an [ABS fault warning](auxiliary.md#warning-lamps) on the dashboard. This
technique is called **power line communication** (PLC4TRUCKS, SAE J2497).

**Europe.** Trucks commonly have separate electrical connectors for lighting
and other equipment (ISO 12098) and for braking equipment (ISO 7638). With
compatible electronic braking systems (EBS), the truck and trailer exchange
digital messages using a communication standard called ISO 11992, which defines
how those messages are transmitted and interpreted.

Compressed air still operates the wheel brakes. What changes is how the command
reaches them: sending a digital message allows the trailer to respond more
quickly. In a system with both types of control, the service hose can serve as
a backup if the electronic connection fails.

<span class="sources">[SAE J560 connector](https://www.erich-jaeger.com/en-US/products/standards/sae-j560/sae-j560-scope-and-application) · [SAE J2497](https://saemobilus.sae.org/standards/j2497_202603-power-line-carrier-communication-commercial-vehicles) · [ISO 12098 connector](https://www.erich-jaeger.com/en/products/standards/iso-12098/iso-12098-scope-and-application) · [ISO 7638 connector](https://www.erich-jaeger.com/en-US/products/standards/iso-7638-1/iso-7638-1-and-2-scope-and-application) · [ISO 11992 in UN Regulation 13, Annex 16](https://eur-lex.europa.eu/eli/reg/2026/746/oj/eng)</span>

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

## Gallery

Select a photo to open it in a new tab.

<figure>
<a class="image-link" href="img/anatomy/truck-fifth-wheel.jpg" target="_blank" rel="noopener" aria-label="Open the fifth wheel photo in a new tab"><img src="img/anatomy/truck-fifth-wheel.jpg" width="500" height="371" loading="lazy" alt="Overhead view of a fifth wheel with a wide V-shaped opening and a round socket at its narrow end."></a>
<figcaption>Trace the path of the kingpin from the wide end of the slot to the centre of the <a href="#fifth-wheel">fifth wheel</a>. The trailer rests on the flat surface on either side. Photo by Photohelp13, resized, <a href="https://creativecommons.org/licenses/by-sa/4.0/">CC BY-SA 4.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Saf_Holland_turntable,_fifth_wheel_01.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="image-link" href="img/anatomy/truck-trailer-link.jpg" target="_blank" rel="noopener" aria-label="Open the trailer air coupling photo in a new tab"><img src="img/anatomy/truck-trailer-link.jpg" width="500" height="752" loading="lazy" alt="A purple coupling on a yellow trailer with two curved metal lips around a black rubber seal."></a>
<figcaption>A <a href="#how-the-pedal-reaches-the-trailer">trailer air line</a> connects here. The curved lips of this gladhand coupling hold the matching connector against the round seal. Photo by <a href="https://www.flickr.com/photos/11677381@N00/209558272">phot0geek</a>, resized, <a href="https://creativecommons.org/licenses/by-sa/2.0/">CC BY-SA 2.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Glad_Hand.jpg">Wikimedia Commons</a>.</figcaption>
</figure>
