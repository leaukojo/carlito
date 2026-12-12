[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Kinds of gearbox

<p class="lead">This page explains how stepped gearboxes, belt CVTs and hydrostatic drives
change the speed and torque that reach the wheels.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="An automatic with a torque converter; the two racing cars a sequential gearbox">Car</span>
<span class="badge yes" title="An automatic on the garbage truck and fire truck; an automated manual on the semis">Truck</span>
<span class="badge yes" title="A powershift on one tractor; a power-split CVT on the other">Tractor</span>
</div>

A stepped gearbox uses a large [gear ratio](gearbox.md) to pull away in first and a smaller one
to cruise in top gear. In between, the old gear has to let go while the new one takes over. Some
gearboxes briefly interrupt the drive. Others can keep the wheels pulling through the change.

## Inside a gearbox: shafts, gears and collars

<figure>
<img src="img/tractor-cutaway.jpg" alt="Side view of a cutaway John Deere tractor, with the cab above the exposed gears beneath the driver's seat.">
<figcaption>A cutaway John Deere 3350 tractor: the gears are visible beneath the driver's seat. Photo: Kozuch, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:John_Deere_3350_tractor_cut_cabin.JPG">Wikimedia Commons</a>.</figcaption>
</figure>

A simple gearbox has two [shafts](mechanical-basics.md#rotational-speed), one turned by the engine and one
that turns the wheels. Each gear pair has one gear on each shaft, and every pair stays meshed all
the time.

The gears on the engine's shaft are fixed to it. On the wheel shaft, each gear sits on a bearing
and can spin freely around the shaft. Between two gears sits a collar that turns with the shaft
and can slide along it. Its stubby teeth, called dogs, make a
[dog clutch](glossary.md#dog-clutch). Slide the collar towards a gear and the dogs fit into
matching pockets, locking the gear to the shaft. Drive now goes through that pair while the
other pairs keep spinning freely.

- **Neutral.** Neither gear is locked to the wheel shaft. With the clutch engaged, the engine
  keeps turning both gear pairs while the wheel shaft can turn independently.
- **Reverse** uses a third small gear, the idler, between a pair. Two meshed gears turn opposite
  ways, so with three gears in a row the last turns the same way as the first. That reverses the
  wheels' shaft compared with a forward gear.

![Two cutaways of the same dog clutch. The separated collar leaves the gear free on its bearing. Sliding the collar right fits the blue dogs into the gear and opens an orange drive path through the hub to the shaft.](img/dog-clutch.svg "A sliding dog clutch locks a loose gear to the shaft.")

Slide the blue collar between first, neutral and second. The dashed wheel-side gears spin on
their bearings. The orange line traces the drive when the collar locks a gear to the shaft.

<div class="widget" data-widget="manual-gearbox"></div>

<div class="widget-limits" hidden>

The engine turns at a steady speed, and the wheel shaft is shown stopped in neutral. A car
already rolling in neutral still turns the wheel shaft. The diagram skips the clutch pedal
and the time it takes the synchroniser to match speeds.

</div>

## The manual gearbox

<figure>
<img src="img/gearbox-cutaway-manual.jpg" alt="A manual car gearbox cut open, showing pairs of gears of different sizes stacked along parallel shafts">
<figcaption>A cutaway Porsche manual gearbox. Photo by BerndB, brightened on <a href="https://commons.wikimedia.org/wiki/File:Porsche-gearbox-cutaway.jpg">Wikimedia Commons</a> by Geek3, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>.</figcaption>
</figure>

In a [manual gearbox](glossary.md#manual-gearbox), the driver slides the collars by hand, with a
gear lever. Changing gear takes three movements.

1. Press the clutch pedal to open the [clutch](glossary.md#clutch) and disconnect the engine
   from the gearbox.
2. Move the lever to disengage the old gear and slide a collar towards the new gear.
3. Let the clutch pedal up smoothly so the engine takes up the drive.

As the collar approaches the new gear, the two are usually turning at different speeds. A
[synchroniser](glossary.md#synchroniser) uses friction to match them. The sliding sleeve pushes
a blocker ring against a cone on the gear. The ring stops the sleeve while the cone is slipping.
Once the speeds match, the ring's teeth line up and the sleeve can slide past them into the
gear's dog teeth.
<span class="sources">[Manual Drive Trains and Axles](https://www.g-wonlinetextbooks.com/manual-drive-trains-and-axles-2021/175)</span>

![Three cutaways show the blue synchroniser sleeve approaching the green blocker ring, the ring pressing on the cone while it blocks the sleeve, and the sleeve sliding past the ring into the gear dog teeth once the speeds match.](img/gearbox-synchroniser.svg "The synchroniser matches speeds before the dogs engage.")

<details><summary>Double clutching, for gearboxes without synchronisers</summary>

Some truck gearboxes leave speed matching to the driver. Double clutching works on upshifts and
downshifts. In both cases, the first press of the clutch pedal lets the driver select neutral.
Letting the pedal up in neutral reconnects the engine to the gearbox input. The driver lets both
slow down for an upshift or briefly presses the accelerator to speed them up for a downshift.
The second press of the clutch pedal lets the driver select the new gear once the speeds match.
<span class="sources">[Eaton Fuller driver instructions](https://www.eaton.com/content/dam/eaton/products/transmissions/vehicle-transmissions/driver-instructions/eaton-fuller-transmission-trdr-0300-driver-instructions-en-us.pdf#page=14)</span>

![Five states in a downshift from third to second. The engine drives in third. The first clutch pedal press opens the clutch for neutral. The driver releases the pedal and taps the accelerator in neutral to speed up the gearbox input. The second pedal press opens the clutch while the driver selects second. The driver releases the pedal and drive resumes.](img/double-clutch-downshift.svg "A double-clutch downshift from third to second.")

</details>

Opening the clutch interrupts drive to the wheels. Even a brief interruption lets a vehicle lose
speed on a steep hill or a tractor slow down when pulling a plough.

## The automated manual

An [automated manual](glossary.md#amt), or AMT, has the same insides as a manual gearbox: shafts,
gear pairs, collars and one clutch. Motors or air cylinders do the work of the driver's hand and
foot, and a computer decides when to change.

AMTs are common on semi trucks, often with twelve gears. During a shift, the computer reduces
engine torque, takes the gearbox out of the old gear and matches speeds for the new one. The
truck briefly stops pulling while the gearbox changes over. The computer also works the clutch
when the truck pulls away from rest.
<span class="sources">[Volvo Trucks on I-Shift](https://stpi.it.volvo.com/STPIFiles/Volvo/FactSheet/AT2412_Eng_02_324355777.pdf#page=2)</span>

<figure>
<img src="img/anatomy/truck-gearbox-amt.jpg" alt="A Volvo I-Shift gear-change unit removed from the gearbox, with three curved shift forks protruding from its housing.">
<figcaption>The Volvo I-Shift unit that moves the shift forks. Photo by Panoha, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:I_shift_gear_change_unit.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

## The sequential gearbox

A [sequential gearbox](glossary.md#sequential-gearbox) uses a shift drum to select gears. Each
click of the lever turns the drum one step. A pin on each shift fork follows a groove cut into the
drum. As the drum turns, the bends in the groove push the fork sideways, sliding its collar into
or out of gear. Each drum position sets the forks for one gear, so a driver going from second to
fifth clicks through third and fourth in order.
<span class="sources">[Honda's shift drum and forks](https://www.hondaxl250k3.com/library/Honda_Common_Service_Manual.pdf#page=203)</span>

Racing cars and motorbikes use sequential gearboxes. On some race cars, the engine controller
briefly cuts spark or fuel on an upshift. The drop in torque lets the collar release the old gear.
The engine resumes pulling once the next gear engages, even if the driver's foot stays on the
accelerator.
<span class="sources">[Pfitzner Performance Gearboxes on sequential shifts](https://www.ppgearbox.com/sequential-systems)</span>

![Two views of a shift drum above an output shaft. In third, the fork pin sits at the left of the drum groove and the fork holds the collar against third gear. After one click, a later section of the groove moves under the pin and pushes the fork and collar to the right, against fourth gear.](img/sequential-shift-drum.svg "One click of the lever turns the drum and slides the collar from third to fourth. The drawing shows one fork and its groove.")

<figure>
<img src="img/gearbox-sequential-aprilia.jpg" alt="The Aprilia RS 250 gearbox removed from its case, with two parallel rows of meshing gears on a workbench.">
<figcaption>The removable sequential gearbox from an Aprilia RS 250 motorcycle. Photo by Helfer1982, <a href="https://creativecommons.org/licenses/by-sa/4.0/">CC BY-SA 4.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Kassettengetriebe_Aprilia_RS_250.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

## The dual-clutch gearbox

A [dual-clutch gearbox](glossary.md#dual-clutch-gearbox) is two gearboxes in one case, each with
its own clutch. One half holds the odd gears (first, third, fifth), the other the even gears
(second, fourth, sixth). While the car drives in second through one clutch, the other half
can get third ready with its clutch open. To shift, the computer eases off the clutch for second
as the clutch for third takes the load. With the next gear already selected, the car can keep
pulling through the handover.
<span class="sources">[Volkswagen on the dual-clutch gearbox](https://www.volkswagen.com.au/en/brand-experience/technology/engines/dsg-transmission.html)</span>

To drive a road car with a dual-clutch gearbox, hold the brake and select D (Drive), then release
the brake and use the accelerator to pull away. There is no clutch pedal. The computer operates
both clutches and chooses the gears in D. If the car has `+` and `−` paddles, the driver can use
them to request an upshift or downshift while the computer still works the clutches.
<span class="sources">[Hyundai's dual-clutch driving controls](https://ownersmanual.hyundai.com/full_webhelp/CN7/2025/en_US/id347dc80de81.html)</span>

![Driver controls show a gear selector in Drive and two pedals, brake and accelerator. The first gearbox view highlights the engine driving the wheels through the closed even-gear clutch and second gear, while third waits behind the open odd-gear clutch. After the handover the odd-gear clutch is closed and third drives the wheels, while fourth can wait behind the open even-gear clutch.](img/dual-clutch.svg "The two clutches trade jobs during the shift from second to third.")

## The automatic gearbox

![The engine turns a torque converter, which passes drive through a clutch and two planetary gear sets to the output shaft. Blue dashed lines from the oil valves lead to the clutch and a brake on the second gear set.](img/automatic-layout.svg "Drive passes through the converter and gear sets. Oil pressure applies the clutches and brakes.")

A conventional [automatic gearbox](glossary.md#automatic-gearbox) receives drive from the engine
through a [torque converter](coupling.md#torque-converter). Oil pressure applies clutches
that connect rotating parts and brakes that hold parts against the gearbox case. The
combination of clutches and brakes in use determines how power passes through the
[planetary gear sets](glossary.md#planetary-gear-set).
<span class="sources">[Toyota technical training on the torque converter, gear sets and oil valves](https://gt4.mwp.id.au/Toyota%20Manuals/Mechanics%20Training/Toyota%20-%20Automatic%20Transmissions%20-%2001%20Fundamentals%20of%20Automatic%20Transmissions.pdf#page=3)</span>

A planetary set has a sun gear in the middle, planet gears around it, and a ring gear with teeth
facing inwards. The carrier is a frame that holds the planets' pins. Each planet can spin on its
pin and travel around the sun when the carrier turns. The teeth stay meshed during a shift.

- **Low gear.** A brake holds the ring. The sun drives the planets, which roll around inside the
  ring and turn the carrier more slowly than the sun.
- **Direct drive.** A clutch joins the sun to the ring. The whole set turns together at the
  input speed.
- **Reverse.** A brake holds the carrier, so the planets spin on fixed pins. The sun drives the
  ring in the opposite direction.

<span class="sources">[Toyota technical training on simple planetary gear operation](https://gt4.mwp.id.au/Toyota%20Manuals/Mechanics%20Training/Toyota%20-%20Automatic%20Transmissions%20-%2021%20Automatic%20Transmission%20Basics.pdf#page=8)</span>

<details><summary>Work out the low and reverse gear ratios</summary>

With the ring held, the ratio gives the sun's turns per turn of the carrier.

<div class="formula"><math display="block">
  <mtext>Low gear ratio</mtext><mo>=</mo><mn>1</mn><mo>+</mo>
  <mfrac><mtext>ring teeth</mtext><mtext>sun teeth</mtext></mfrac>
</math></div>

The illustration uses a 90-tooth ring and a 30-tooth sun.

<div class="formula"><math display="block">
  <mn>1</mn><mo>+</mo><mfrac><mn>90</mn><mn>30</mn></mfrac><mo>=</mo><mn>4</mn>
</math></div>

With the carrier held, the ring turns in the opposite direction, once for every three turns of
the sun.

<div class="formula"><math display="block">
  <mtext>Reverse ratio</mtext><mo>=</mo><mo>−</mo>
  <mfrac><mtext>ring teeth</mtext><mtext>sun teeth</mtext></mfrac><mo>=</mo><mo>−</mo>
  <mfrac><mn>90</mn><mn>30</mn></mfrac><mo>=</mo><mo>−</mo><mn>3</mn>
</math></div>

<span class="sources">[Gear ratio derivations](https://www.tec-science.com/mechanical-power-transmission/planetary-gear/transmission-ratios-of-planetary-gears-willis-equation/)</span>

</details>

A production automatic can combine several sets to get more ratios. On a clutch-to-clutch
shift, oil pressure eases off one clutch while another takes up the load.

<div class="widget" data-widget="planetary-gears"></div>

<div class="widget-limits" hidden>

The drawing shows one ideal gear set. A production automatic can link several sets and use
different input and output connections in each gear. The animation shows steady rotation in
the chosen gear at a slow speed.

</div>

## The powershift

A [powershift](glossary.md#powershift) can keep a tractor pulling a plough through the soil while
it changes gear. A [wet clutch pack](other-couplings.md#wet-multi-plate-starting-clutch) uses an oil-driven piston to
squeeze alternating plates together so two shafts can drive as one. During a shift, oil fills
the piston chamber for the next clutch. As that clutch starts to grip, the old clutch releases.
The plates can slip during the brief overlap. That lets both gear paths carry some torque while
their speeds differ.
<span class="sources">[Case powershift clutch control](https://patents.google.com/patent/US6205875B1/en)</span>

<div class="widget" data-widget="powershift"></div>

<div class="widget-limits" hidden>

This example shows two gear paths and one clutch per path. A real powershift can apply several
clutches in each gear. The bars and drive paths show the order of the handover. Their sizes are
illustrative.

</div>

## The CVT: no steps at all

A [CVT](glossary.md#cvt), a continuously variable transmission, can change its ratio smoothly
instead of stepping from one gear to the next. Some designs combine that stepless adjustment with
gears for launch or for different speed ranges.

### The belt CVT

One common design uses a belt and two pulleys. Each pulley is two cones facing each other,
with the belt running in the groove between them. Push the two cones together and the belt is
squeezed outwards, so it runs round a bigger circle. Pull them apart and it sinks to a smaller
circle. As one pulley grows, the other shrinks, so the belt stays tight.

A small circle on the engine pulley and a big one on the output pulley give a reduction like
first gear. As the belt rides higher on the engine pulley and lower on the output, the output
turns faster for the same engine speed. This lets the engine hold a steady speed while the
vehicle accelerates. Move the slider to see both pulleys change together.

<figure>
<img src="img/cvt-scooter.jpg" width="649" height="487" alt="The open transmission of a scooter with a dark rubber belt around the engine pulley at left and driven pulley by the rear wheel at right.">
<figcaption>A scooter CVT with the cover off. Photo by Hpridal, public domain. <a href="https://commons.wikimedia.org/wiki/File:Skutr_variator.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<img src="img/cvt-toyota-cutaway.jpg" width="875" height="1805" alt="A cutaway Toyota CVT showing a metal belt between two shiny pulley halves near the top of the unit.">
<figcaption>A Toyota Super CVT-i cutaway. The label points to the metal belt. Photo by Hatsukari715, cropped by Lord van Tasm, public domain. <a href="https://commons.wikimedia.org/wiki/File:Toyota_Super_CVT-i_01_(cropped).JPG">Wikimedia Commons</a>.</figcaption>
</figure>

<div class="widget" data-widget="belt-cvt"></div>

<div class="widget-limits" hidden>

The cutaway hides the front of each upper cone so you can see the belt. Both halves of a pulley
move symmetrically in this drawing. The displayed ratio is for the two pulleys alone.

</div>

<details><summary>See the pulley cones edge-on</summary>

![In the low setting, the engine pulley halves are apart and the belt sits near the hub. The output pulley halves are close and the belt sits farther out. The high setting reverses the pulley positions.](img/cvt-belt.svg "The two extremes of a belt CVT, seen face-on and edge-on.")

</details>

### Hydrostatic transmission (HST)

In a [hydrostatic transmission](glossary.md#hydrostatic-drive), the engine turns an oil pump.
Oil flows to a hydraulic motor, spins its output shaft, then returns to the pump. A tilting plate
inside the pump sets how much oil moves on each turn. Tilt it farther and the motor turns faster.
At the centre there is no drive flow. Tilt it the other way and oil flows around the loop in the
opposite direction, so the motor turns backwards. The engine keeps turning the same way.
<span class="sources">[Danfoss on hydrostatic drive](https://assets.danfoss.com/documents/latest/50061/AX152886481277en-000101.pdf#page=8)</span>

Some compact tractors and ride-on mowers have separate forward and reverse pedals. Pressing either
pedal farther increases travel speed. You can creep up to a pile with the engine running fast
enough to power the loader.
<span class="sources">[John Deere on the 2025R compact tractor](https://www.deere.com/en-us/products-and-solutions/tractors/compact-tractors/2025r-compact-tractor-mtuxmuxw)</span>

![The engine drives a variable oil pump. Two oil lines connect the pump to a hydraulic motor, which turns the wheels. The arrows show oil leaving the pump on the top line and returning on the bottom line.](img/hydrostatic-drive.svg "A hydrostatic drive. Reversing oil flow reverses the motor.")

### The tractor's power-split CVT

A power-split tractor CVT sends some of the engine's power through ordinary gears and some through
a hydrostatic drive. A planetary gear set brings the paths together. Changing the speed of the
hydraulic motor changes the output speed smoothly.

The oil path can cancel the gear path exactly, so the output can stand still while the engine
runs. That is how the tractor holds itself on a slope without its brakes: an
[active standstill](glossary.md#active-standstill). To cover every speed from a crawl to the
road, the gearbox also has a few mechanical ranges, and it changes between them as it drives,
with no gap in the pull (see [The stepless gearbox](gearbox.md#the-stepless-gearbox)).

![A diagram. The engine's power splits into two paths. The upper path goes through gears with a fixed ratio. The lower path goes through an oil pump and an oil motor, whose speed can be anything. A planetary gear set adds the two paths and drives the wheels.](img/power-split.svg "The tractor's power-split CVT.")

### The hybrid e-CVT

In a power-split hybrid such as the Toyota Prius, a planetary gear set links the engine, a
motor-generator and the drive to the wheels. Controlling the motor-generator's speed lets the
computer vary the engine's speed while road speed stays the same. A second electric motor can
drive the wheels as well.
<span class="sources">[Toyota technical training on the Prius power split](https://gt4.mwp.id.au/Toyota%20Manuals/Mechanics%20Training/Toyota%20-%20Hybrid%20Diagnosis%20-%2011%20Principles%20of%20Operation.pdf#page=3)</span>

## Comparison

| Gearbox | Often found on | During a change |
| --- | --- | --- |
| Manual | Cars, vans, older trucks and tractors | The driver opens the clutch: the drive stops for a moment |
| Automated manual | Semi trucks | The computer briefly interrupts the drive while it selects a gear |
| Sequential | Racing cars, motorbikes | A very short break in the drive |
| Dual-clutch | Cars, especially sporty ones | One clutch takes over from the other: the drive hardly stops |
| Automatic | Cars, vans, refuse and fire trucks | On a clutch-to-clutch shift, one clutch takes up the load as the other releases |
| Powershift | Tractors | Clutch to clutch, sometimes with a small jolt |
| Belt CVT | Cars and scooters | Pulleys vary the ratio smoothly |
| Hydrostatic (HST) | Compact tractors and ride-on mowers | Oil flow varies the speed and direction |
| Power-split CVT | Tractors | The hydraulic path varies speed within each mechanical range |
| Power-split e-CVT | Hybrids such as the Prius | Motor-generator speed varies the effective ratio |

## What Carlito simulates

The parameters the simulator uses for this, and where each is set, are listed in
[How the simulation works](simulation.md#kinds-of-gearbox):

- **Per vehicle**:
  - [Which coupling](simulation.md#which-coupling) (`coupling`)
  - [The CVT](simulation.md#the-cvt) (`cvt_range_tops`, `cvt_accel_ms2`, `cvt_max_axle_torque`)

<details><summary>Simplification list</summary>

- **The gears themselves.** No tooth, shaft, collar, planet or belt is simulated. Each gearbox is
  a list of ratios, and each kind differs in how it hands the drive from one ratio to the next.
- **The CVT's two paths.** The simulation models the CVT's overall ratio, not the gears and the
  oil separately.
- **No clutch pedal, no grinding.** Even with a manual gearbox, the simulation works the clutch,
  and every change succeeds.
- **Five kinds only.** The cars, vans and rigid trucks have six-speed automatics (the two racing
  cars a six-speed sequential), the semis a twelve-speed AMT, and the tractors a sixteen-speed
  powershift or a power-split CVT with four ranges.
  <!-- gear_ratios lengths and coupling per *_spec.tres; truck.md table; tractor-cvt cvt_range_tops -->
- **No dual-clutch gearbox, belt CVT, standalone HST or hybrid e-CVT** on any vehicle. The `hatchback-sports` is modelled on
  a car with a dual-clutch gearbox; in the simulation it has an automatic whose torque converter
  does not multiply torque, so it still creeps at walking pace as the real car does on its clutch.
  <!-- hatchback-sports_spec.tres: coupling CONVERTER, converter_stall_ratio 1.0 (docs/drivetrain.md Converter, COMPROMISE) -->

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `gear` | out | enum | The gear engaged. On the CVT, the mechanical range in use, D1 to D4. |
| `gear_ratio` | out | ratio | The engaged gear's ratio, without the final drive. It steps on the AMT and the powershift, and moves smoothly on the CVT. 0 in N or P (Truck and tractor). |
| `rpm` | out | rev/min | Engine speed. On a stepped gearbox it drops at each upshift. |
<!-- contract/carlito_contract.json: gear (out), gear_ratio, rpm -->

## Related

- [Gearbox and shifting](gearbox.md): how a gear is chosen, and what happens during a change.
- [Clutch and torque converter](coupling.md): what slips while the vehicle pulls away.
- [Electric and hybrid vehicles](electric-and-hybrid.md): when an electric motor can drive the wheels.
- [The engine](engine.md): the torque the gears multiply.
- [Glossary](glossary.md): every term on this page.
