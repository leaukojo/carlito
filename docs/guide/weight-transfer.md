# Weight transfer and rollover

<p class="lead">This page explains how braking, accelerating and cornering move a vehicle's
weight between its wheels, and when it tips.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="Every car and van">Car</span>
<span class="badge yes" title="Every truck, semi and trailer">Truck</span>
<span class="badge yes" title="Both tractors, with or without an implement">Tractor</span>
</div>

A car standing still puts a steady share of its weight on each wheel, but in a car that is
braking, speeding up or turning, those shares change. Why do the loads change, and what happens
when they change a lot? Each tyre's load decides how much it can grip, and if too much weight
moves to one side, the vehicle tips over.

## Why weight moves

During braking, the road pushes backwards at the tyres, below the vehicle's
[centre of mass](glossary.md#centre-of-mass). That push slows the vehicle and tips its nose down.
The front tyres carry more of the load, and the rear tyres carry less. This change in the
share of the load is called [weight transfer](glossary.md#weight-transfer).

It happens in every direction:

- **Braking** moves weight onto the front wheels
  ([see the forces](forces.md#example-emergency-stop)).
- **Accelerating** moves it onto the rear wheels
  ([see the forces](forces.md#example-pulling-away)).
- **Cornering** moves it onto the wheels on the outside of the turn
  ([see the forces](forces.md#example-turning)).

How much moves depends on three things: how hard the vehicle brakes, accelerates or turns, how
high the centre of mass is, and how far apart the wheels are. A higher centre of mass moves more
weight. A longer [wheelbase](glossary.md#wheelbase) moves less from front to back, and a wider
[track](glossary.md#track) moves less from side to side. This is why sports cars are low and wide
(a tall van moves much more weight).

Put together, the load that moves is:

<div class="formula"><math display="block"><mi>ΔF</mi><mo>=</mo><mfrac><mrow><mi>m</mi><mo>×</mo><mi>a</mi><mo>×</mo><mi>h</mi></mrow><mi>L</mi></mfrac></math></div>

Here *m* is the vehicle's mass (in kilograms), *a* its
[acceleration](mechanical-basics.md#speed-and-acceleration) (in m/s²), *h* the height of its centre of mass and
*L* the distance between the wheels (the wheelbase for braking and accelerating, the track for
cornering, both in metres). *ΔF* is the load, in [newtons](glossary.md#newton), added to the
wheels at one end and taken off the other.

Example — a 1,000 kg car braking at 8 m/s². Its centre of mass is 0.5 m high and its wheelbase
is 2.5 m.

<div class="formula"><math display="block">
  <mi>ΔF</mi><mo>=</mo>
  <mfrac><mrow><mrow><mn>1,000</mn><mtext> kg</mtext></mrow><mo>×</mo><mrow><mn>8</mn><mtext> m/s²</mtext></mrow><mo>×</mo><mrow><mn>0.5</mn><mtext> m</mtext></mrow></mrow><mrow><mn>2.5</mn><mtext> m</mtext></mrow></mfrac>
  <mo>=</mo><mrow><mn>1,600</mn><mtext> N</mtext></mrow>
</math></div>

That is about the weight of 160 kg moved from the rear tyres to the front. With the centre
of mass twice as high, the same braking moves twice the load.

<div class="widget" data-widget="weight-transfer"></div>

<div class="widget-limits" hidden>

The drawing puts the centre of mass midway between the wheels, so both ends carry the same load at
rest (most cars carry more on the front), and the vehicle stays rigid: it does not lean on its
springs. The force and load arrows share one scale; the body's height and the wheels' size are
only a drawing.

</div>

The mass changes how many newtons move, but not what share of the weight moves: a vehicle twice as
heavy moves twice the load, and it also weighs twice as much.

### Where the formula comes from

Apply [Newton's second law](mechanical-basics.md#newtons-laws-of-motion) to the braking
example above to find the road's force on the car, treating braking as the only horizontal force.

<div class="formula"><math display="block">
  <mrow><mn>1,000</mn><mtext> kg</mtext></mrow><mo>×</mo><mrow><mn>8</mn><mtext> m/s²</mtext></mrow>
  <mo>=</mo><mrow><mn>8,000</mn><mtext> N</mtext></mrow>
</math></div>

The road's push acts 0.5 m below the centre of mass. That gives a nose-down
[torque](mechanical-basics.md#torque).

<div class="formula"><math display="block">
  <mrow><mn>8,000</mn><mtext> N</mtext></mrow><mo>×</mo><mrow><mn>0.5</mn><mtext> m</mtext></mrow>
  <mo>=</mo><mrow><mn>4,000</mn><mtext> N·m</mtext></mrow>
</math></div>

The road pushes up harder on the front tyres and less on the rear ones. A change of *ΔF* at each
end, a wheelbase apart, makes a nose-up torque of *ΔF* × *L*. Once the car settles, the two
torques balance.

<div class="formula"><math display="block"><mi>ΔF</mi><mo>×</mo><mi>L</mi><mo>=</mo><mi>m</mi><mo>×</mo><mi>a</mi><mo>×</mo><mi>h</mi></math></div>

<div class="formula"><math display="block">
  <mrow><mn>1,600</mn><mtext> N</mtext></mrow><mo>×</mo><mrow><mn>2.5</mn><mtext> m</mtext></mrow>
  <mo>=</mo><mrow><mn>4,000</mn><mtext> N·m</mtext></mrow>
</math></div>

The car's resistance to pitching determines how quickly the nose dips when the brakes come on.
The equation gives the load transfer once the car settles.

## The suspension's part

The weight reaches the wheels through the [suspension](suspension.md). When the body pitches
forward under braking, the front springs squeeze more and push harder, and the rear springs push
less.

The suspension cannot change how much weight moves in total, but it decides how it is shared. In
a corner, the axle with the stiffer [anti-roll bar](glossary.md#anti-roll-bar) takes more of the
side-to-side transfer: more load crosses from its inside tyre to its outside one. Because a tyre's
grip does not keep pace with its load ([load sensitivity](glossary.md#load-sensitivity)), that
axle ends up with less grip in total. So the share helps decide which end of a car slides first
when it corners too fast (see
[Understeer and oversteer](understeer.md#what-decides-the-balance)).

## Wheel lift and rollover

If a vehicle corners hard enough, the inside wheels carry no weight and lift off the road. It can
settle back onto them as the turn eases. If it keeps tipping until its centre of mass passes beyond
the supporting wheels, gravity pulls it over.

Whether a vehicle slides or tips first depends on how its grip compares with its shape. A low,
wide car runs out of grip and slides long before it could tip, but a tall, narrow vehicle can
reach its tipping point while its tyres still grip. That tipping point is called the
[rollover threshold](glossary.md#rollover-threshold).

The inside wheels lift when the load moved sideways equals half the total weight. Here *L*
is the track, *h* is the height of the centre of mass, and *g* is 9.8 m/s².

<div class="formula"><math display="block">
  <msub><mi>a</mi><mtext>lift</mtext></msub><mo>=</mo>
  <mfrac><mrow><mi>g</mi><mo>×</mo><mi>L</mi></mrow><mrow><mn>2</mn><mo>×</mo><mi>h</mi></mrow></mfrac>
</math></div>

Example — a car and a loaded truck.

<div class="formula"><math display="block">
  <mtext>Car</mtext><mo>=</mo>
  <mfrac><mrow><mrow><mn>9.8</mn><mtext> m/s²</mtext></mrow><mo>×</mo><mrow><mn>1.6</mn><mtext> m</mtext></mrow></mrow><mrow><mn>2</mn><mo>×</mo><mrow><mn>0.5</mn><mtext> m</mtext></mrow></mrow></mfrac>
  <mo>≈</mo><mrow><mn>16</mn><mtext> m/s²</mtext></mrow>
</math></div>

<div class="formula"><math display="block">
  <mtext>Truck</mtext><mo>=</mo>
  <mfrac><mrow><mrow><mn>9.8</mn><mtext> m/s²</mtext></mrow><mo>×</mo><mrow><mn>2</mn><mtext> m</mtext></mrow></mrow><mrow><mn>2</mn><mo>×</mo><mrow><mn>2</mn><mtext> m</mtext></mrow></mrow></mfrac>
  <mo>=</mo><mrow><mn>4.9</mn><mtext> m/s²</mtext></mrow>
</math></div>

On dry asphalt the car runs out of grip before it reaches its lifting threshold. The truck can
reach its threshold while its tyres still grip. Body roll moves the centre of mass outward and
lowers the threshold a little.

The same threshold can be seen another way. The weight pulls the centre of mass down, and the body
carrying on pushes it outwards. Added together, they make one push that leans outwards, more the
harder the vehicle corners. While the line of that push reaches the road between the wheels, the
vehicle stands. Once it lands outside the outside wheels, nothing holds the vehicle up and it tips.

<div class="widget" data-widget="rollover"></div>

<div class="widget-limits" hidden>

The vehicle is rigid: it does not lean on its springs, so its inside wheels lift and it tips at the
same moment, and the tipped pose is only a drawing. The tyres' grip is one μ for the whole
vehicle. The two examples are the worked ones above; the body's height and the wheels' size are
only a drawing.

</div>

Heavy does not mean stable: what matters is how high the load sits and how narrow the vehicle
is, which is why a truck loaded high with light goods can roll more easily than one carrying a
heavy load low down. A vehicle that is sliding sideways can also be tipped over by the
ground: if its tyres hit a kerb or dig into soft ground, the sudden grip pushes the wheels
while the mass carries on, and the vehicle rolls.

A semi with a high, loaded trailer is especially likely to roll. This is why trucks carry
[roll stability control](glossary.md#roll-stability-control): it brakes the truck when it senses
it getting close to its tipping point, to slow it before it tips.

A liquid load makes it worse. In a corner the liquid in a tank sloshes towards the outside of the
turn, which moves the load's weight outwards, so a tanker rolls more easily than a truck with a
solid load of the same weight.

<figure class="coach-test" id="coach-tilt-table">
<img src="img/coach-tilt-table.jpg" alt="A coach standing on a steel platform that has been tilted steeply to one side, its body leaning over on its wheels">
<div class="coach-pivot">
<strong>Tyre contacts from above</strong>
<svg viewBox="0 0 640 446" role="img" aria-label="Plan of the coach with its front at the bottom. The pivot line joins the two downhill tyre contacts on the right." fill="var(--fine-face, #f4f7f4)" stroke="var(--fine-ink, #193337)" stroke-width="var(--fine-outline, 2.4)" stroke-linecap="round" stroke-linejoin="round">
  <rect x="124" y="22" width="180" height="360" rx="18"/>
  <g fill="var(--fine-edge, #c5d5d1)" stroke-width="var(--fine-seam, 1.3)">
    <path d="M140 340 Q214 324 288 340 V362 Q214 374 140 362 Z"/>
    <path d="M144 112 H284 M144 282 H284"/>
  </g>
  <g fill="var(--fine-edge, #c5d5d1)">
    <rect x="129" y="80" width="30" height="64" rx="7"/>
    <rect x="129" y="250" width="30" height="64" rx="7"/>
    <rect x="269" y="80" width="30" height="64" rx="7"/>
    <rect x="269" y="250" width="30" height="64" rx="7"/>
  </g>
  <path d="M284 8 V396" stroke="var(--fine-accent, #e34a23)" stroke-width="7" stroke-dasharray="15 12"/>
  <g fill="var(--fine-accent, #e34a23)">
    <circle cx="284" cy="112" r="10"/>
    <circle cx="284" cy="282" r="10"/>
  </g>
  <path d="M284 196 H374" fill="none"/>
  <g font-size="34" font-family="system-ui, sans-serif" fill="var(--fine-ink, #193337)" stroke="none">
    <text x="214" y="426" text-anchor="middle">Front</text>
    <text x="390" y="208">Pivot line</text>
  </g>
</svg>
<span>If the uphill wheels lift, the coach can tip about the dashed line through the downhill tyres.</span>
</div>
<figcaption>A coach on a tilt table, a rollover test. Photo: Rich Webb, CC BY 2.0, <a href="https://commons.wikimedia.org/wiki/File:Wahl_Coaches_coach_(MAN_SR_280)_on_the_MoD_Hurn_tilt_table%2C_31_March_1982.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

## What Carlito simulates

The parameters the simulator uses for this, and where each is set, are listed in
[How the simulation works](simulation.md#weight-transfer-and-rollover):

- **Per vehicle**:
  - [Mass and centre of mass](simulation.md#mass-and-centre-of-mass) (`mass`, `center_of_mass`)
  - [Turning inertia](simulation.md#turning-inertia) (`yaw_dynamic_index`)
  - [Track and wheelbase](simulation.md#wheel-positions) (`wheel_positions`)
  - [Springs](simulation.md#springs) (`spring_rate`, `spring_rate_rear`)
  - [Anti-roll bars](simulation.md#anti-roll-bars) (`anti_roll_rate`, `anti_roll_rate_rear`)

<details><summary>Simplification list</summary>

- **No roll camber.** In a real car the tyres tilt as the body leans, which changes their grip.
  The simulated tyres stay upright to the body. This is one reason the simulated cars understeer
  much less than real ones in a gentle turn.
  <!-- docs/handling.md Balance, "Stated shortfall: linear K": roll camber not modelled -->
- **No damage.** A rollover dents nothing and breaks nothing.
- **Turning inertia from measurements.** A body's resistance to being turned is its
  [inertia](glossary.md#inertia). For turning left and right ([yaw](glossary.md#yaw)), each road
  vehicle uses a figure measured on real cars, SUVs, vans and pickups, because the simple
  box-shaped bodies of the simulation would turn too sluggishly; for leaning and pitching it comes
  from the body's shape.
  <!-- docs/handling.md Inertia: yaw declared through yaw_dynamic_index (cars 1.03, vans 0.91, pickups 0.94), roll and pitch from the shapes -->

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `accLong` | out | m/s² | Acceleration along the vehicle: what moves weight between the axles. |
| `accLat` | out | m/s² | Sideways acceleration: what moves weight from the inside wheels to the outside. |
| `yaw` | out | rad/s | How fast the vehicle turns. A rate that runs ahead of the steering is oversteer. |
| `axle_load` | out | kg | The weight on the rear axle. It rises under acceleration and falls under braking (Truck and tractor). |
| `status` | out | bitfield | Bit 1, "on the ground", clears the moment any wheel leaves the road, so it shows a wheel lift. Bit 11 lights while roll stability control is braking. |
<!-- contract/carlito_contract.json: accLong, accLat, yaw, axle_load, status (bit 1 "all wheels in contact for a wheeled chassis", bit 11 roll stability braking) -->

## Scenarios

- [Full truck turning too fast](forces.md#example-truck-lifts-wheel): the inner wheels lift.
- [Emergency stop](forces.md#example-emergency-stop): weight moves to the front.
- [Pulling away](forces.md#example-pulling-away): weight moves to the rear.
- [Turning](forces.md#example-turning): weight moves to the outside.

## Related

- [Understeer and oversteer](understeer.md): which end of a cornering car lets go first.
- [Suspension](suspension.md): the springs and bars that carry the moving weight.
- [Slip and the grip curve](slip.md): load sensitivity, and why uneven load costs grip.
- [Glossary](glossary.md): every term on this page.
