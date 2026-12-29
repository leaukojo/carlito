# Differentials and four-wheel drive

<p class="lead">This page explains how a differential lets two driven wheels turn at different
speeds.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="An open or limited-slip diff on every driven axle; a centre diff on the four-wheel-drive cars">Car</span>
<span class="badge yes" title="An open diff on the driven rear axle">Truck</span>
<span class="badge yes" title="A lockable rear diff and engageable front-wheel drive">Tractor</span>
</div>

The [gearbox](gearbox.md) sends power through its output shaft to the **driven wheels**, the wheels that propel the vehicle.
In some vehicles, all four wheels are driven. On most passenger vehicles, only the front wheels or rear wheels are driven.
A **drive axle** is an axle that receives engine torque to drive the wheels.

The main components involved, in order, are:

- **Drive shaft (propeller shaft):** carries power from the gearbox to the drive axle when they are separated.
- **[Final drive](#the-final-drive):** provides a fixed gear reduction between the gearbox and the wheels.
- **Differential:** distributes torque between two wheels while allowing different rotational speeds.
- **Axle shafts (half-shafts):** transmit torque from the differential to the wheels.

In many front-wheel-drive cars, the gearbox, final drive and differential are combined into a single assembly called a **transaxle**.

![The drive shaft runs from the gearbox to the pinion at right angles to the rear axle. The pinion drives the ring gear on the differential, which turns the wheels through two half-shafts.](img/differential-overview.svg "Rear-wheel drive, viewed from above. The pinion and ring gear form the final drive.")

<details id="which-wheels-are-driven"><summary>Which wheels are typically driven</summary>

| Vehicle | Typical driven wheels |
| --- | --- |
| Small and family cars | Front wheels |
| Traditional sports cars | Rear wheels |
| Commercial delivery trucks | Rear wheels |
| Heavy trucks | One or more rear axles |
| Agricultural tractors | Rear wheels, often assisted by the front wheels |
| Off-road vehicles | All four wheels |

Front-wheel-drive (FWD) vehicles have a differential at the front; rear-wheel-drive (RWD) vehicles have one at the rear. Conventional vehicles driving both axles generally have a differential at each axle.

For how the driven wheels affect handling, see [Weight transfer](weight-transfer.md) and [Sharing grip](slip.md#sharing-grip-between-braking-and-turning).

</details>

## The final drive

The final drive provides an additional, fixed gear reduction after the gearbox. This reduction is deliberately chosen by the vehicle manufacturer to match the drivetrain's rotational speed and torque to the vehicle's intended use.

In a typical rear-wheel-drive vehicle, the drive shaft turns a small gear called the **pinion**.
Its teeth mesh with those of a larger **ring gear** bolted to the rotating case of the differential (the **carrier**).
This pair of gears turns the drive through 90°. The differential then drives the two half-shafts.

The final drive and differential usually share a housing, but we show them separately here to highlight the different roles.

<div class="widget" data-widget="final-drive"></div>

## The differential

### Why wheels need to turn at different speeds

<div class="widget" data-widget="diff-turn"></div>

When a vehicle turns, the outside wheel travels a longer distance than the inside wheel. It must therefore rotate faster.
[Ackermann steering](steering.md#two-wheels-two-circles-ackermann-steering) lets the front wheels steer at different angles. The differential lets the wheels turn at different speeds, even on an axle that does not steer.

If two driven wheels are rigidly connected, one or both tyres must scrub against the ground in a turn. This increases tyre wear, makes steering harder and stresses the drivetrain. A [differential](glossary.md#differential) solves this problem.

Undriven wheels can rotate independently, so they do not require a differential (an undriven wheel turns freely on its own bearings).

Some early agricultural tractors, such as the Fageol 9-12, operated without a differential. Instead, each rear wheel had its own clutch. To turn, the driver disengaged the inside wheel's clutch, allowing it to rotate more slowly.
<span class="sources">[Fageol 9-12](https://www.farmcollector.com/looking-back/hamilton-walking-tractor-zb0z2003zhur/)</span>


### The open differential

The [open differential](glossary.md#open-differential) is the simplest and most common type, particularly in ordinary passenger cars.

#### Inside the carrier

Each half-shaft ends in a **side gear**. The two side gears face each other, with a gap between them. Each turns with its own wheel.

A **spider gear** is a small gear that sits in that gap. Its teeth mesh with both side gears. It can spin freely on a pin that runs across the carrier at right angles to the half-shafts. Two spider gears often share the same pin, one at each end.

<details><summary>Why use two spider gears if one is enough?</summary>

One spider gear is enough to let the wheels turn at different speeds. Two gears on opposite ends of the pin share the load and push on opposite sides of each side gear. This reduces stress on the teeth and helps keep the assembly balanced. Heavy-duty differentials often use four spider gears for the same reasons.

</details>


<div class="widget" data-widget="diff-racks"></div>

<div class="widget" data-widget="diff-open"></div>

#### Driving straight

The ring gear turns the carrier. The carrier takes the pin and the spider gears around with it. When both wheels turn at the same speed, each spider gear pushes both side gears along without spinning on its pin.

#### Turning a corner

In a left turn, the left wheel takes the shorter path. As its side gear slows down, the teeth of each spider gear roll along it. This makes the spider gear spin on its pin. On the opposite side of the spider gear, its teeth push the right side gear ahead.

The right wheel gains exactly as much speed as the left wheel loses. If the carrier turns at 120 rpm and the left wheel turns at 90 rpm, the right wheel turns at 150 rpm. The carrier speed is the average of the two wheel speeds.


<figure>
<a class="image-link shift-photo axle-photo" href="img/differential-cutaway.jpg" target="_blank" rel="noopener">
<img src="img/differential-cutaway.jpg" alt="A car differential housing cut open, showing the bevel gears inside and the shafts running out to each side">
<svg viewBox="0 0 780 585" aria-hidden="true">
  <g stroke-linecap="round" stroke-linejoin="round" fill="none">
    <path d="M543 82H485L402 208M267 494H324L400 304" stroke="var(--fine-ink)" stroke-width="9"/>
    <path d="M543 82H485L402 208M267 494H324L400 304" stroke="var(--fine-paper)" stroke-width="4"/>
  </g>
  <g fill="var(--fine-paper)" stroke="var(--fine-ink)" stroke-width="3">
    <circle cx="402" cy="208" r="8"/><circle cx="400" cy="304" r="8"/>
    <rect x="530" y="48" width="218" height="66" rx="12"/>
    <rect x="96" y="461" width="176" height="66" rx="12"/>
  </g>
  <g fill="var(--fine-ink)" text-anchor="middle" font-size="39" font-weight="650">
    <text x="639" y="94">Ring gear</text><text x="184" y="507">Pinion</text>
  </g>
</svg>
</a>
<figcaption>A differential cut open. Photo: DrJunge, CC BY-SA 3.0, <a href="https://commons.wikimedia.org/wiki/File:Differentialgetriebe2.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

#### Torque at the wheels

The pin pushes through the centre of the spider gear, so its push cannot spin the gear. The side gears push back at opposite edges. One push tends to spin the spider gear clockwise, the other anticlockwise.

The spider gear is free to spin on its pin. Ignoring friction, the pin cannot resist that spin. So when the spider gear is stationary on the pin or spinning at a steady rate, the two side gears must balance each other’s turning effects.

Imagine straightening each side gear into a toothed bar called a **rack**. Both racks push at the same distance from the pin, so their forces must be equal to balance. A 100 N push from the pin gives a 50 N reaction along each rack.
The spider gear pushes back just as hard on each side gear. Equal forces acting at equal radii give **equal torque**.

An open differential delivers approximately equal torque to both wheels. If one wheel is on ice or in mud and can support very little torque, the other also receives very little torque, even if it has excellent grip. One wheel may spin while the vehicle remains stationary.

It is often said that an open differential sends all the power to the spinning wheel. In reality, both wheels receive approximately equal torque. Because power is torque multiplied by rotational speed, the faster-spinning wheel receives more power, even though it contributes little to moving the vehicle.

<span class="sources">[Eaton's open differential overview](https://www.eaton.com/br/en-us/products/differentials-traction-control/open-differential.html)</span>

### Limited-slip and Torsen-type differentials

With an open differential, the wheel with the least grip limits how hard the other wheel can pull. Even if you ease off the accelerator until the wheel on ice stops spinning, the tyre on dry road still has grip to spare.

[Traction control](driver-aids.md#traction-control) can brake the wheel on ice. The extra resistance lets the open differential deliver more torque to both wheels. But the split stays equal, so the wheel on dry road still gets only half the available axle torque.

A [limited-slip differential](glossary.md#limited-slip-differential) (LSD) can send more torque to the wheel on dry road than to the one on ice without applying the brakes.

A **clutch-type LSD** uses friction plates to resist differences in wheel speed. A **[Torsen](glossary.md#torsen)** uses friction in its gears under load and can split torque unevenly before either wheel spins.
<span class="sources">[Bosch traction control](https://www.bosch-mobility.com/en/company/milestones/) ·
[WABCO truck traction control (ASR)](https://www.zf.com/products/media/automotive/cv/literature_downloads_wna/truck_solutions/abs_maintenance_manuals_/MM0112_web.pdf#page=16) ·
[Eaton clutch LSD](https://www.eaton.com/content/dam/eaton/products/differentials-traction-control/Eaton-Performance-Brochure-Web.pdf#page=14) ·
[Torsen's explanation](https://torsen.com/how-it-works/)</span>

<details id="clutch-lsd"><summary>How can a clutch-type LSD give one wheel more torque?</summary>

The spider gears still push equally on both side gears. A clutch adds a second way for the carrier to push on each side gear.

<div class="widget" data-widget="diff-clutch"></div>

On each side, a grey plate turns with the carrier and a blue plate turns with the side gear. A spring presses their flat faces together.

The plates stay in contact, but they can slide past each other so the wheels can turn at different speeds.
When you drive straight ahead and both wheels turn at the same speed, the plates turn together, so they lose no energy to sliding friction.

If one wheel starts spinning faster than the other under acceleration, friction between the plates helps the wheel with grip pull harder. The trade-off is that the same friction resists the speed difference the wheels need in a turn. As the plates slide, they generate heat and gradually wear out.
<span class="sources">[Eaton Posi clutch packs](https://www.eaton.com/content/dam/eaton/products/differentials-traction-control/Eaton-Performance-Brochure-Web.pdf#page=14)</span>

</details>

<details id="torsen"><summary>How does a Torsen get friction without clutch plates?</summary>

Like the open differential above, the **Torsen T-2** has a rotating carrier and a side gear on each half-shaft. What changes is how the two side gears are connected.

In the open differential, each spider gear meshes with both side gears. In the T-2, small gears called **pinions** do that job in pairs. They spin on axes parallel to the half-shafts.

<div class="widget" data-widget="diff-open" data-torsen></div>

Press **Play**. The green pinion meshes with the left side gear, the gold one with the right. Where they overlap in the middle, they mesh with each other and turn in opposite directions. Select **All pairs** to see how several pairs share the load.

These gears have angled teeth, called **helical teeth**. The close-up below shows one side gear. Start with straight teeth for comparison, then select **Angled teeth** to see how its neighbour pushes on it.

<div class="widget" data-widget="diff-torsen"></div>

The gear presses against the carrier much as the clutch plates above press against each other. Friction at that contact can hold one side back and help drive the other.

With little drive torque, the gears press only lightly against the carrier, so the wheels can easily turn at different speeds. Accelerate out of a bend and the extra pressure lets the differential send more torque to the wheel with grip, even before the other wheel starts to spin.
<span class="sources">[Torsen T-2 cutaway](https://terminator-cobra.com/Torsen%20T-2%20Technical%20Sheet.pdf#page=1) · [How Torsen gears generate friction](https://torsen.com/how-it-works/)</span>

</details>

#### Torque bias ratio

Suppose the tyre on ice can support 100 N·m and the axle has 350 N·m available. Without brake assistance, an open differential can deliver only 100 N·m to each wheel before the tyre on ice slips. If the brake supplies another 75 N·m of resistance, each half-shaft can carry 175 N·m.

An LSD with a [torque bias ratio](glossary.md#bias-ratio) of 2.5:1 can deliver up to 2.5 times as much torque to one wheel as to the other. With the same 350 N·m available, that gives 100 N·m on ice and 2.5 × 100 = 250 N·m on dry road.

If one wheel lifts off the ground, an LSD that relies on torque bias alone has no resistance to multiply (2.5 × 0 = 0 N·m). Traction control can supply that resistance by braking the airborne wheel. Some clutch-type LSDs use springs to press the plates together even without drive torque. This **preload** lets them keep transmitting torque when one wheel lifts.
<span class="sources">[Clutch-type LSDs and torque bias](https://iris.unibs.it/retrieve/54fe2cb8-3209-4060-8525-26c4857fb937/LSD_EL_29_3_02.pdf#page=10) ·
[Torsen's bias ratio definition](https://torsen.com/faqs/what-is-tbr/) ·
[Torsen on brake load](https://torsen.com/ask-torsen-torque-bias-ratio-functional-questions/)</span>

### Active torque-vectoring differentials

A conventional limited-slip differential responds mechanically to the forces and
speed differences inside it. An **active torque-vectoring differential** lets a
computer deliberately control how much driving torque reaches each wheel.

For example, Audi's sport differential adds a set of gears and a computer-controlled
multi-plate clutch on each side of an ordinary differential. The extra gears provide
a drive path that tends to turn the selected half-shaft faster. By progressively
engaging its clutch, the computer can increase the torque at that wheel while
reducing the torque at the opposite wheel.

In a left bend, sending more driving torque to the right wheel can help turn the
vehicle to the left. Sending more to the left wheel can oppose excessive rotation.
Unlike brake-based traction control, this can create a turning moment without using
the wheel brakes. See [Stability control](driver-aids.md#corrective-braking).

An electronically controlled LSD does not necessarily have this ability: some designs
only vary how strongly the two half-shafts are coupled. Active torque vectoring can
also be achieved with independently controlled electric motors instead of a
mechanical differential.

<span class="sources">[Audi technology lexicon: sport differential](https://www.audi.com/en/audi-technology-lexicon-7180/suspension-16936) · [Audi quattro technology](https://www.audi.com/en/quattro-247)</span>

### Locking differentials

A locking differential solves the lifted-wheel problem by forcing the two half-shafts to turn together. With the **[diff lock](glossary.md#diff-lock)** engaged, the wheel on the ground can take the full axle torque even when the airborne wheel offers no resistance.

<details id="locking-mechanism"><summary>How does the diff lock work?</summary>

Start with an open differential. In this design, a sliding ring carries two pins through the grey carrier. Select **Lock** to slide the pins into the blue side gear on the right.

<div class="widget" data-widget="diff-clutch" data-lock></div>

Why does locking one side lock both? The right side gear now turns with the carrier, so the green spider gears can no longer spin on their pin. That leaves the left side gear no way to turn faster or slower either.
<span class="sources">[Tractor differential lock, figure 79](https://manuals.plus/m/04dd007bfdf0afe1fab8c00a25fe2c61a6931dce158f6b74ea92e60b161f61f0.pdf#page=83)</span>

</details>

The trade-off comes when you turn. The outside wheel needs to travel farther, but the lock forces both wheels to turn at the same speed. On firm ground, at least one tyre has to scrub across the surface.

![Three pairs of bars show tyre force on ice and dry road. Open gives both tyres 250 N. A 2.5:1 bias allows 625 N on dry road. A lock allows the full 2,500 N on dry road.](img/differential.svg "One wheel on ice and one on dry road with enough drive torque to reach each limit.")

## From half-shaft to wheel

Each half-shaft drives a **wheel hub**, to which the wheel is attached. Wheel bearings allow the hub to rotate freely.
<span class="sources">[SKF wheel hub drawings](https://cdn.skfmediahub.skf.com/api/public/0941c5affd030090/pdf_preview_medium/SKF_Bearings_and_CR_Seals_Specification_Handbook_-_2018_pdf_preview_medium.pdf#page=225)</span>

Where the wheels move independently with the suspension or turn with the steering, **constant-velocity joints (CV joints)** allow torque to be transmitted through shafts operating at changing angles.
<span class="sources">[GKN's guide to half-shafts and CV joints](https://www.gknautomotive.com/globalassets/downloads/aftermarket-download-archive-files/driveshafts-technology/driveshafts_technology_spidan_gb.pdf#page=4)</span>

## The tractor's diff lock and front-wheel drive

Agricultural tractors often work on soft, muddy or uneven ground. They commonly have two additional controls:

- **Rear [diff lock](glossary.md#diff-lock):** locks both rear axle shafts to the same speed, allowing the wheel with grip to keep pulling. The tractor becomes harder to turn and tends to follow a wider path, so the lock is generally disengaged before turning.
- **Selectable front-wheel drive ([MFWD](glossary.md#mfwd)):** typically connects the front and rear axles through a clutch at a fixed speed ratio, without a centre differential. All four wheels can then contribute to pulling the tractor. On firm ground this can cause drivetrain wind-up.

<span class="sources">[John Deere operator's manual](https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/legacy/cceomview/omm144042_d0/Output/OMM144042_D05.html)</span>

Some tractors have brakes only on the rear axle and automatically engage front-wheel drive during braking, allowing the rear brakes to slow the front wheels through the drivetrain.

The rear differential lock connects the left and right wheels; front-wheel drive connects the two axles. They serve different purposes and can often be used together.

## All-wheel drive (AWD) and four-wheel drive (4WD)

Both terms describe systems capable of driving all four wheels. AWD is more commonly associated with passenger cars and 4WD with off-road vehicles, but the terminology is not universal.

### The centre differential

During a turn, the front wheels generally travel farther than the rear wheels. A [centre differential](glossary.md#centre-differential) accommodates the resulting difference in axle speeds, just as an axle differential accommodates the difference between left and right wheels. It can be open, limited-slip (including Torsen-type), or lockable.

<div class="widget" data-widget="diff-centre"></div>

<div class="widget-limits" hidden>

The drawing uses one path per axle and equal tyre sizes and final-drive ratios. It shows the
shaft speeds needed to roll without slip. Locking the centre ties the shafts to one speed. The
amount of tyre scrub and driveline wind-up depends on grip and how much the driveline can twist.

</div>

There are three common approaches:

- **Permanent drive:** both axles receive torque during normal driving, not necessarily equally. A centre differential or another suitable mechanism accommodates speed differences.
- **Automatically engaged drive:** a controlled coupling sends torque to the other axle when additional traction is needed or anticipated.
- **Rigidly connected drive:** the front and rear axles are connected at a fixed speed ratio, as in traditional selectable 4WD and many tractors.

Rigidly connected drive should generally not be used on dry, high-grip roads. The axles need different speeds in a turn, but the connection prevents this. On loose ground the tyres can slip to compensate; on firm ground torsional stress builds up in the drivetrain. This is called **drivetrain wind-up**.

Some permanent 4WD systems have a lockable centre differential. A centre lock connects the front and rear axles; an axle lock connects the left and right wheels.
<span class="sources">[Toyota full-time 4WD manual](https://www.toyota.com/content/dam/toyotaowners/digital-owners-manual-v2/en/om35c28u/chapter/ch04se050426.html)</span>

With three equal-split open differentials, a vehicle can become stuck if just one wheel loses all grip: the affected axle limits the torque that the centre differential can deliver to the other axle.
With the centre differential locked, the rear axle can still drive the vehicle forward. An AWD system with a controlled coupling can engage the rear axle automatically. Even with all three differentials open, [traction control](driver-aids.md#traction-control) can brake the airborne wheel so the other three wheels can pull.

In permanent AWD with three equal-split open differentials and identical final drives, each axle gets half the torque and each wheel gets a quarter. If one wheel lifts, all four receive almost no steady torque until the brake supplies resistance. With enough braking and grip, the three grounded wheels can use **up to three quarters of the available drive torque** between them.

Four-wheel drive improves driving traction, but does not inherently improve braking grip, since ordinary two-wheel-drive cars already brake all four wheels.

## What Carlito simulates

The standard saloon has an open diff and traction control. The hot hatchback has a limited-slip
front diff and traction control, and the futuristic racer has limited slip at the rear and centre
with no traction control. See [The cars](car.md) for the variants.

The parameters the simulator uses for this, and where each is set, are listed in
[How the simulation works](simulation.md#differentials-and-four-wheel-drive):

- **Per vehicle**:
  - [Driven axles](simulation.md#driven-axles) (`driven_front`, `driven_rear`,
    `front_axle_engageable`)
  - [Differential bias](simulation.md#differential-bias) (`diff_bias_front`, `diff_bias_rear`)
  - [Centre differential](simulation.md#centre-differential) (`centre_diff_bias`,
    `centre_diff_rigid`)
  - [Diff lock](simulation.md#diff-lock) (`rear_diff_lockable`)

<details><summary>Simplification list</summary>

- **No four-wheel-drive switch on the cars.** The four-wheel-drive cars always drive all four.
- **No low range** on the four-wheel-drive cars.
- **No viscous or electronically controlled differentials.** Each differential has one fixed bias
  ratio (2.5 for the limited-slip ones, 3 for the centre ones, 1 for the others).
  <!-- race, race-future diff_bias_rear 2.5; hatchback-sports diff_bias_front 2.5; suv, suv-luxury, race-future centre_diff_bias 3.0; default 1.0 -->
- **No gears inside.** A differential is simulated by what it does (equal torque, then a limited
  transfer to the slower side), not by its gears.
  <!-- differential.gd: "a friction coupling between its two outputs" -->

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `diff_lock` | in | flag | Asks for the rear diff lock (Tractor). |
| `diff_lock_state` | out | flag | The rear diff is actually locked, read from the driveline (Tractor). |
| `fwd_drive` | in | flag | Asks for front-wheel drive (Tractor). |
| `fwd_drive_state` | out | flag | The front axle is actually driven. Also true while the foot brake is down (Tractor). |
| `wheel_slip` | out | % | How far the rear wheels run ahead of the ground. A locked rear and front drive bring it down in mud (Tractor). |
| `slip` | out | ratio, two values | Each axle's mean slip. One wheel spinning on an open diff raises its axle's figure (Car, truck, tractor). |
<!-- contract/carlito_contract.json: diff_lock, diff_lock_state, fwd_drive, fwd_drive_state, wheel_slip, slip -->

## Scenarios

- [Power in a tight turn](forces.md#example-inner-wheel): the inner driven wheel reaches its limit first.
- [Steep climb in a tractor](forces.md#example-tractor-wheels-spin): the driven wheels run out of grip.

## Related

- [The engine](engine.md) and [Gearbox and shifting](gearbox.md): what drives the diff.
- [Slip and the grip curve](slip.md): why a spinning wheel grips less.
- [Steering and Ackermann](steering.md): why each front wheel is steered to its own circle.
- [Glossary](glossary.md): every term on this page.

## Gallery

Select a photo to open it in a new tab.

<figure>
<a class="image-link" href="img/anatomy/truck-diff-rear.jpg" target="_blank" rel="noopener" aria-label="Open the truck rear axles photo in a new tab"><img src="img/anatomy/truck-diff-rear.jpg" width="500" height="375" loading="lazy" alt="Two parallel frame rails run between two rows of paired tyres. A rounded housing sits between the nearest wheels."></a>
<figcaption>Seen from above, this truck has two driven rear axles. The bulge between the nearest wheels houses a <a href="#the-differential">differential</a>. Photo by Panoha, resized, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Rear_axles_tandem.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="image-link" href="img/anatomy/differential.jpg" target="_blank" rel="noopener" aria-label="Open the exposed truck differential photo in a new tab"><img src="img/anatomy/differential.jpg" width="500" height="333" loading="lazy" alt="A large ring of angled teeth surrounds a cylindrical carrier with a row of bolts."></a>
<figcaption>With this truck differential out of the axle, you can see the <a href="#the-final-drive">ring gear</a>. Follow the row of bolts just inside its teeth to see where it joins the carrier. Photo by Tennen-Gas, resized, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Differential_gear_001.JPG">Wikimedia Commons</a>.</figcaption>
</figure>
