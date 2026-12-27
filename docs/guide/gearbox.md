# Gearbox and shifting

<p class="lead">This page explains the basics of a gearbox.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="Six-speed automatics; the racing cars a six-speed sequential">Car</span>
<span class="badge yes" title="Six-speed automatics on the rigid trucks; twelve-speed automated gearboxes on the semis">Truck</span>
<span class="badge yes" title="A sixteen-speed powershift, or a stepless CVT">Tractor</span>
</div>

An engine only works well over a limited engine speed range. A gearbox lets it use that range across
many road speeds, from pulling away in difficulting conditions to cruising efficiently at high speed.

![At the same input speed and torque, low gear gives lower output speed and more torque, illustrated by a car towing a trailer uphill. High gear gives higher output speed and less torque, illustrated by the same car cruising on a highway.](img/gearbox-overview.svg)

## What a gearbox looks like

A gearbox contains many gears that connect the input shaft to the output shaft.

<figure>
<a class="image-link gearbox-views" href="img/tractor-cutaway.jpg" target="_blank" rel="noopener" title="Open the full tractor photo">
<span class="gearbox-photo"><img src="img/tractor-cutaway.jpg" alt="Meshing gears on parallel shafts inside the cutaway tractor gearbox."><span class="shaft-axes" aria-hidden="true"></span></span>
<span class="gearbox-context"><img src="img/tractor-cutaway.jpg" width="2136" height="2848" alt="The full cutaway shows the gearbox beneath the driver's seat."></span>
</a>
<figcaption>The gearbox beneath the driver's seat of a John Deere 3350. Detail and <a href="img/tractor-cutaway.jpg" target="_blank" rel="noopener">full photo</a> by Kozuch, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:John_Deere_3350_tractor_cut_cabin.JPG">Wikimedia Commons</a>.</figcaption>
</figure>

<span id="two-gears-trading-speed-for-strength"></span>

## What a gear does

When a small gear drives a gear with three times as many teeth, the output turns at one
third of the input speed and delivers three times the torque before losses. See
[Gears and gear ratios](mechanical-basics.md#gears-and-gear-ratios).

For the same input speed and torque, a **low gear** turns the wheels more slowly but gives
them more torque. A **high gear** turns them faster but gives them less torque. Lower gears
have higher gear ratios because the gearbox input turns more times for each turn of the output.

<div class="widget" data-widget="gear-pair"></div>

That extra torque is why a car uses a low gear to pull away, because it gives the wheels a stronger
push. As the car gains speed, the engine would soon reach its RPM limit
in that gear. Shifting up lets the wheels turn faster at the same engine RPM, which suits
cruising when the car has momentum and needs less wheel torque.

<details><summary>Which gear should you use to pull away?</summary>

Most cars pull away in **first gear**. It gives the wheels plenty of torque and
lets the clutch engage fully while the car is still moving slowly.

**What about trucks?** A heavy load or an uphill start calls for more wheel torque.
On level ground, [Carlito's semi](simulation.md#start-gear) starts in sixth out of
twelve gears without a trailer and in third with the 24-tonne box trailer.
On an 8% uphill slope with that trailer, it starts in first.
<!-- docs/drivetrain.md, The start gear -->

You may have heard that it helps to **pull away in second gear on snow**.
For the same engine torque, second gear sends less torque to the wheels than first,
so the tyres are less likely to spin. (On snow, you reach the
[limit of the tyres' grip](tyres.md#the-coefficient-of-friction) much sooner.)
You can still start in first gear, but you need a lighter touch on the accelerator
to avoid wheelspin.

**Could a skilled driver start a manual car in sixth?** In some cars, yes. The
difficulty is getting the clutch fully engaged. With the saloon's gearing and the
engine idling at 900 RPM, a fully engaged clutch gives about **7 km/h in first**
but **34 km/h in sixth**. To keep the engine at 900 RPM in sixth, the driver would
have to keep the clutch pedal partly pressed until the car reached about 34 km/h.
Letting the clutch [slip](coupling.md#the-friction-clutch) for that long can
generate enough heat to damage it.
<!-- km/h = 900 × 2π × 0.36 × 60 / (1000 × 3.9 × gear ratio). First 4.5, sixth 0.925. -->

<span class="sources">[RAC on driving in snow](https://www.rac.co.uk/drive/advice/winter-driving/driving-in-snow/) · [Ford on traction control](https://www.ford.com/help/glossary/) · [Eaton on starting gears and clutch protection](https://www.eaton.com/content/dam/eaton/products/transmissions/vehicle-transmissions/driver-instructions/eaton-fuller-transmission-trdr-0082-driver-instructions-en-us.pdf#page=9)</span>

</details>

<details id="bicycle-gears"><summary>Bicycle gears</summary>

On a bicycle with one front sprocket, a larger rear sprocket gives the wheel more torque
and fewer turns for each pedal revolution. A smaller one lets you go faster at the same
pedalling speed. While you pedal, the selected rear sprocket turns with the rear wheel.
Bicycle gearing is usually given in wheel turns per pedal turn.

<div class="widget" data-widget="bicycle-gears"></div>

</details>

## Overall ratio

The gearbox is only one place where the gear ratio changes between the engine and the wheels.

- **[Final drive](glossary.md#final-drive).** In a typical car, a fixed set of gears
  at the [differential](differentials.md) slows the rotation further.
- **Wheel hubs.** Some trucks split the final drive into two stages. The first is at
  the differential. The second is in the hub at the centre of each driven wheel.
- **Transfer case.** Its main job is to send power from the gearbox to the front and
  rear wheels. Some transfer cases also have a selectable gear ratio.

<span class="sources">[Jeep on low range](https://www.jeep.com/wrangler/faq.html) · [Volvo Trucks on wheel hub gears](https://www.volvotrucks.com/en-en/news-stories/insights/articles/2019/nov/how-to-determine-the-right-axle-configuration-for-your-truck.html)</span>

Multiply all those gear ratios to get the **overall ratio**.

With the coupling locked and the vehicle going straight, the overall ratio tells you how
many times the engine turns for one turn of the driven wheels. One Carlito car has an
overall ratio of about 18 in first gear and 3.6 in sixth gear. A higher gear uses a
smaller ratio, so at the same road speed the engine turns more slowly.
<!-- sedan_spec.tres gear_ratios 4.5 ... 0.925; final_drive 3.9: 17.6 and 3.6 -->

<details id="transfer-case"><summary>Transfer case</summary>

In a four-wheel drive, power from the gearbox needs to reach both the front and rear
wheels. The **transfer case** splits that power between the front and rear axles.
It can do this with a single fixed gear ratio.

Some transfer cases also offer a second gear ratio called **low range**.
Two-wheel-drive vehicles can get the same extra torque from a separate reduction
gearbox, even though they only drive one axle.

Imagine climbing a steep, rocky trail. Even in first gear, you might need to go more
slowly and push harder against the ground. That's when low range helps.

If your transfer case has two ranges, you can choose between them with a separate
lever or button. **4H** means four-wheel drive in high range.
**4L** means four-wheel drive in low range. The steps for switching depend on the vehicle.

![Four turns from the gearbox give four turns out of the transfer case in high range and one turn in low range.](img/transfer-case.svg)

<span class="sources">[Jeep Grand Cherokee handbook](https://www.jeep.com/content/dam/cross-regional/stellantis/jeep/emea/egypt/en_eg/Owners/Jeep.Grand.Cherokee.OM-1.pdf#page=143) · [Jeep Wrangler controls and ratios](https://www.jeep.com/wrangler/faq.html)</span>

</details>

<details class="gear-ratio-examples"><summary>First and top gear ratios on real vehicles</summary>

These are overall ratios at the driven wheels, including the final drive.

| Vehicle | First | Top |
| --- | ---: | ---: |
| Small car · 2019 Honda Fit LX, 6-speed manual <span class="sources">[Honda specifications](https://hondanews.com/en-US/honda-automobiles/releases/release-6998143a5e4e4959a22b0455b466cef8-2019-honda-fit-specifications-features)</span> | 15.99:1 | 3.36:1 (6th) |
| Race car · CUPRA Leon VZ TCR, SADEV ST90-17 <span class="sources">[CUPRA workshop manual](https://vwgroupmotorsport-onlineplatform.com/storage/downloads/240416_LEON_VZ_TCR_Workshop_Manual_v1%5B444%5D.pdf#page=19)</span> | 9.02:1 | 3.25:1 (6th) |
| Truck · Volvo FH 500 I-Save, I-Shift AT2812F and 2.31 axle <span class="sources">[TRUCKER road test](https://www.volvotrucks.com/content/dam/volvo-trucks/markets/master/home/news/press-releases/2022/may/volvo-fh-with-i-save-fuel-economy-winner-in-several-tests/TRUCKER-Volvo-I-Save-test-EN.pdf#page=6)</span> | 34.51:1 | 2.31:1 (12th) |
| Tractor · John Deere 1010 Utility, serial 31001 and up <span class="sources">[John Deere service manual](https://www.jensales.com/content/ppp/john-deere-tractor-service-manual-jd-s-sm2033.pdf#page=4)</span> | 150:1 | 23:1 (5th) |

</details>

<details id="why-trucks-and-tractors-often-have-more-gears"><summary>Why trucks and tractors often have more gears</summary>

A large truck and trailer can weigh 14.55 tonnes empty and carry up to 29.45 tonnes
of cargo, about twice their own weight. On the same hill, the fully loaded truck needs
about three times as much force just to pull against gravity as the empty truck does.
It may need a very low gear to start uphill that it can skip when empty.
<span class="sources">[Transport Research Laboratory, Table 32](https://www.trl.co.uk/uploads/trl/documents/PPR573.pdf#page=82)</span>

On many farm tractors, the [throttle sets a target engine RPM](engine.md#what-the-accelerator-asks-for).
When mowing, you choose that RPM to keep the blades spinning at the right speed.
If the grass gets thicker, you may want to drive a little more slowly without slowing
the blades. Closely spaced gears let you make that small change in ground speed while
keeping the same engine RPM. The John Deere 7R e23, for example, has ten gears just
for the range from 5 to 16 km/h.
<span class="sources">[John Deere 7R brochure](https://www.deere.com/assets/pdfs/region-1/products/tractors/7R_Brochure.pdf#page=13)</span>

</details>

## Speed and torque by gear

Choose a gear and engine RPM in this simplified calculator to estimate road speed,
wheel torque and acceleration at full throttle.

<div class="widget" data-widget="gear-speed"></div>

## Gearbox types

The two most familiar types of gearbox are the manual gearbox and the automatic gearbox.

- **[Manual gearbox](gearbox-kinds.md#the-manual-gearbox).** The driver uses a clutch
  pedal and a gear lever to select a numbered gear (typically first to fifth or sixth).
- **[Conventional automatic gearbox](gearbox-kinds.md#the-automatic-gearbox).** It also
  has numbered gears and automatically changes between them for the driver.

<span id="the-stepless-gearbox"></span>

Some automatic cars use a **[continuously variable transmission (CVT)](gearbox-kinds.md#the-cvt-no-steps-at-all)**.
A CVT can vary its ratio smoothly. For example, if first gear is 4.5:1 and second gear
is 2.9:1 in a conventional automatic, there's no gear in between. A CVT covering the
same range can also give you 4:1, 3.5:1 or any ratio in between.

There are other types of gearboxes, which are introduced on the next page ([Kinds of gearbox](gearbox-kinds.md)).

<span id="choosing-a-gear-p-r-n-and-d"></span>

## Choosing a gear

At the same road speed, you might use different gears depending on how much push
you need at the wheels. The aim is to get enough wheel torque while keeping the
engine within its useful RPM range.

Imagine cruising along a flat road in fifth gear. The engine can turn fairly slowly
and still keep the car moving at a steady speed. Now the road starts to climb.
You need more wheel torque just to maintain that speed.

Changing from fifth gear to fourth gear is a **downshift**. Fourth gear multiplies
the engine's torque more than fifth gear does. That's also why a downshift can help
when you want to accelerate quickly.

Once the road levels out, you can go back to fifth gear. 
This **upshift** lets the engine turn more slowly again, which usually improves fuel efficiency.

On the way downhill, a lower gear can help slow the car. When you lift your foot
off the accelerator, the wheels have to turn the engine. In a lower gear they turn
it faster, which usually gives you stronger [engine braking](engine.md#engine-braking).

<span id="what-happens-during-a-change"></span>

## What happens during a gear change

A gear change takes so little time that the car's road speed may barely change.
The wheels are still turning at much the same speed, but the new gear changes how
many turns the engine makes for each turn of the wheels.

In a manual car, pressing the [clutch pedal](coupling.md#the-friction-clutch) lets the
engine and the gearbox input shaft turn at different speeds. For a smoother shift, the
driver can match the engine RPM to the new gear before releasing the pedal. This is
called **[rev matching](glossary.md#rev-matching)**. On an upshift, that usually
means letting the RPM fall. On a downshift, a brief tap on the
accelerator brings the RPM up. As the clutch engages, friction brings the two speeds
together if they still differ.

In a conventional automatic gearbox, the computer coordinates the engine and the
gearbox's internal clutches to smooth the gear change. The [torque converter](coupling.md#torque-converter)
can also help by allowing the engine and gearbox input to turn at different speeds.
A [continuously variable transmission (CVT)](gearbox-kinds.md#the-cvt-no-steps-at-all) can change its gear ratio continuously, so the engine RPM does not have to drop suddenly as the vehicle accelerates.

<div class="widget" data-widget="rev-match"></div>

<details><summary>Why can it be harder to shift smoothly in lower gears?</summary>

In Carlito's saloon car, the lower gears are spaced further apart. At 5,900 RPM,
shifting from first to second drops the engine speed by about **2,090 RPM**.
Shifting from fifth to sixth at the same engine speed drops it by only **980 RPM**.

With a wider gap, you may need to wait longer for the revs to fall on an upshift
or give the accelerator a bigger tap on a downshift. If the revs are still too high
or too low when the clutch takes hold, you can feel a jerk. Lower gears multiply
the torque from the clutch more, so the same mismatch can feel more abrupt.

</details>

<details id="working-out-the-rpm-after-a-shift"><summary>Worked example of a shift from first to second at 5,900 RPM</summary>

Carlito's saloon car uses a ratio of 4.50:1 in first gear and about 2.90:1 in second
gear. At the same road speed, the gearbox output turns at the same speed in both
gears. For each turn of that output, the engine now turns 2.90 times instead of 4.50.

This assumes the [coupling](coupling.md#why-a-coupling-is-needed) between the engine
and gearbox is fully engaged before and after the change, so the engine and gearbox
input turn together without slipping.

<div class="formula"><math display="block">
  <mtext>New RPM</mtext><mo>=</mo><mtext>old RPM</mtext><mo>×</mo>
  <mfrac><mtext>new gear ratio</mtext><mtext>old gear ratio</mtext></mfrac>
</math></div>

Start with the engine turning at 5,900 RPM in first gear.

<div class="formula"><math display="block">
  <mrow><mn>5,900</mn><mtext> rpm</mtext></mrow><mo>×</mo><mfrac><mn>2.90</mn><mn>4.50</mn></mfrac>
  <mo>≈</mo><mrow><mn>3,800</mn><mtext> rpm</mtext></mrow>
</math></div>
<!-- sedan_spec.tres first two ratios 4.5 and 2.903, shift_up_rpm 5900, wheel_radius 0.36 m, VehicleSpec.final_drive 3.9 -->

Imagine making that same shift in a manual car with the same gear ratios. At 5,900 RPM
in first gear, the driver eases off the accelerator, presses the clutch pedal fully
down and selects second gear. The engine slows down during the change. A skilled
driver times the release of the clutch pedal so the clutch takes hold smoothly as
the engine reaches about 3,800 RPM, then eases back onto the accelerator.

</details>

## What Carlito simulates

The parameters the simulator uses for this, and where each is set, are listed in
[How the simulation works](simulation.md#gearbox-and-shifting):

- **Per vehicle**:
  - [Ratios and efficiency](simulation.md#ratios) (`gear_ratios`, `reverse_ratio`, `final_drive`,
    `efficiency`)
  - [Shift points](simulation.md#shift-points) (`shift_up_rpm`, `shift_down_rpm`,
    `shift_up_light_rpm`, `shift_down_light_rpm`)
  - [Kickdown](simulation.md#kickdown) (`kickdown_pedal`)
  - [Start gear](simulation.md#start-gear) (`start_gear_max`)
  - [Shift timing](simulation.md#shift-timing) (`shift_cut_s`, `shift_torque_ramp_s`,
    `shift_handover_s`)
  - [Least time in gear](simulation.md#least-time-in-gear) (`shift_dwell_s`)
  - [Skip shifts](simulation.md#skip-shifts) (`skip_shifts`)

<details><summary>Simplification list</summary>

- **No gear lever or paddles.** Shifting by hand moves one gear per press, and there is no P on
  the manual ladder (the parking brake holds instead).
- **No clutch pedal**, so no stalling or slipping the clutch by hand.
- **No crunching gears or missed shifts.**
- **No range or splitter buttons** on the semis' twelve gears. The automated gearbox chooses.
- **One shift map.** The automatics' rules follow measurements of one real car (a 2013 family car
  with a six-speed). The tractor and the racing cars have no kickdown.
  <!-- docs/drivetrain.md The shift policy: the Malibu map [34]; VehicleSpec.kickdown_pedal -->
- **A fixed loss.** Every gearbox loses a tenth of the power, in every gear.
  <!-- VehicleSpec.efficiency 0.9 on every shipped body -->

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `gear` | in | enum | The [gear byte](glossary.md#gear-byte): N, D1 to D24, R, or P. With an automatic it works as a lever; with a manual it is the exact gear. |
| `gear` | out | enum | The gear actually engaged. P only where a park pawl is fitted; on the CVT, the range in use. |
| `gear_ratio` | out | ratio | The engaged gear's ratio, without the final drive. On the CVT it moves smoothly. 0 in N or P (Truck and tractor). |
| `gear_top` | out | count | The highest drive gear this vehicle has: 6 on a car, 16 on the tractor, 4 ranges on the CVT. A higher `gear` byte selects this one, so sloppyCAN's Control panel stops here. |
| `rpm` | out | rev/min | Engine speed: watch it drop at each upshift. |
| `status` | out | bitfield | Bit 3 is reverse, bit 4 neutral. |
<!-- contract/carlito_contract.json: gear (in and out), gear_ratio, gear_top, rpm, status bits 3 and 4; gear_top = Drivetrain.top_gear: sedan_spec.tres 6 gear_ratios, tractor-kenney_spec.tres 16, tractor-cvt_spec.tres 4 cvt_range_tops -->

## Scenarios

- [Pulling away at full throttle](forces.md#example-pulling-away): first gear, and a strong push.
- [Full throttle at 150 km/h](forces.md#example-high-gear): a higher gear, and a weaker push.

## Related

- [Kinds of gearbox](gearbox-kinds.md): what is inside a manual, an automatic, a CVT and the
  others.
- [The engine](engine.md): the torque the gears multiply.
- [Clutch and torque converter](coupling.md): what slips while the gears change and the vehicle
  pulls away.
- [Glossary](glossary.md): every term on this page.
