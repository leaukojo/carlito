# Clutch and torque converter

<p class="lead">This page explains how clutches and torque converters pass torque from a running
engine to the gearbox as a vehicle pulls away.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="A torque converter on most cars and vans; a clutch on the two racing cars">Car</span>
<span class="badge yes" title="A converter on the garbage truck and fire truck; an automated clutch on the semis">Truck</span>
<span class="badge yes" title="A wet clutch in the powershift tractor; the CVT tractor needs none">Tractor</span>
</div>

At a red light the wheels stand still, but the engine has to keep turning. When the light turns
green, the wheels must start from nothing while the engine is already spinning at hundreds of
turns a minute. The **launch device** (a clutch or a torque converter) is the coupling between
the engine and gearbox that lets the vehicle pull away smoothly.

![A clutch or torque converter sits between the engine and gearbox. The engine shaft keeps turning while the engine runs. The gearbox input shaft can stop or turn.](img/coupling-overview.svg)

## Why a coupling is needed

What would happen if an engine were bolted straight to the wheels? When the wheels stopped, the
engine would stop too and [stall](glossary.md#stall), because it cannot hold still: it has to
keep turning to make its own push (see [Idle](engine.md#idle-and-the-key)). And to start again,
an engine turning at a thousand revolutions a minute would be joined at once to wheels that are
not moving, which would be a violent jerk. So the engine is
connected to the wheels through a coupling that can slip or open. While it slips, the engine can run
faster than the wheels. When the coupling locks, the engine and wheels turn together through the
gears.

A manual transmission uses a [friction clutch](#the-friction-clutch), which passes torque through
surfaces that rub as the vehicle pulls away. A conventional automatic transmission uses a
[torque converter](#torque-converter), which passes torque through moving oil. Its simplest
relative is the [fluid coupling](#fluid-coupling). Some automatic transmissions pull away on
[other kinds of clutch](other-couplings.md).

## The friction clutch

In a friction [clutch](glossary.md#clutch), the **friction disc** turns with the **gearbox input
shaft**. Teeth called splines let the disc’s hub slide a little along the shaft while keeping
the two turning together. The flywheel and pressure plate turn with the engine.

![Side section of a clutch. The engine shaft keeps turning. The gearbox input shaft spins up as the orange pressure plate clamps the blue disc against the flywheel, then coasts as the disc moves clear.](img/friction-clutch.svg "The lines on both shafts move together when the clutch grips. As it opens, the gearbox input shaft coasts to a stop. The gaps are exaggerated for clarity.")

As you let the pedal up, a spring pushes the pressure plate against the disc, squeezing it
against the flywheel. Friction at both faces of the disc turns the gearbox input shaft.
The harder the spring clamps the disc, the more torque the clutch can carry before it slips.

<details><summary>Why does the pressure plate turn with the engine?</summary>

The pressure plate could squeeze the disc without turning. But once the disc starts
spinning, a stationary plate would rub against it like a **brake pad**. The flywheel
would be driving one side of the disc while the plate slowed the other side down.
That rubbing would keep generating heat even at cruising speed.

Why not let the pressure plate turn with the **gearbox shaft**? That would avoid the
drag, but only the flywheel side of the disc would carry torque from the engine.

Driving the pressure plate from the **engine** makes both faces of the disc useful.
With matching rings of friction lining on both sides, the clutch can carry roughly
twice as much torque for the same spring force. Flexible straps connect the plate
to a cover bolted to the flywheel, so the plate can move in and out as it spins.
<span class="sources">[LuK clutch components](https://images.carid.com/luk/info/pdf/diagnistic-information.pdf#page=3)</span>

</details>

<details><summary>See the parts in a clutch kit</summary>

<figure>
<a class="image-link clutch-photo" href="img/clutch-kit-pressure-plate-disc.jpg" target="_blank" rel="noopener">
<img src="img/clutch-kit-pressure-plate-disc.jpg" width="1200" height="900" alt="Clutch kit with the pressure plate assembly on the left, the friction disc on the right, and the release bearing between them. The numbered key identifies the parts.">
<svg viewBox="0 0 1200 900" aria-hidden="true" focusable="false">
  <path id="clutch-photo-leaders" d="M147 305 219 422 M107 663 241 606 M468 164 473 263 M1030 145 971 246 M970 666 962 428 M711 470 894 477 M681 673 572 598" fill="none" stroke-linecap="round"/>
  <use href="#clutch-photo-leaders" stroke="var(--fine-ink, #193337)" stroke-width="14"/>
  <use href="#clutch-photo-leaders" stroke="var(--fine-paper, #fcfcf9)" stroke-width="6"/>
  <g fill="var(--fine-ink, #193337)" stroke="var(--fine-paper, #fcfcf9)" stroke-width="6">
    <circle cx="147" cy="305" r="44"/><circle cx="107" cy="663" r="44"/>
    <circle cx="468" cy="164" r="44"/><circle cx="1030" cy="145" r="44"/>
    <circle cx="970" cy="666" r="44"/><circle cx="711" cy="470" r="44"/>
    <circle cx="681" cy="673" r="44"/>
  </g>
  <g fill="var(--fine-paper, #fcfcf9)" font-family="system-ui, sans-serif" font-size="58" font-weight="700" text-anchor="middle" dominant-baseline="central">
    <text x="147" y="305">1</text><text x="107" y="663">2</text>
    <text x="468" y="164">3</text><text x="1030" y="145">4</text>
    <text x="970" y="666">5</text><text x="711" y="470">6</text>
    <text x="681" y="673">7</text>
  </g>
</svg>
</a>
<figcaption>
<ol>
<li><strong>Pressure plate assembly.</strong> The silver clutch cover holds the pressure plate on its underside.</li>
<li><strong>Diaphragm spring.</strong> The fingers pointing inward belong to the spring that applies the clamping force.</li>
<li><strong>Release bearing.</strong> This separate ring pushes on the spring fingers when you press the pedal.</li>
<li><strong>Friction disc.</strong> The rough outer ring is the friction lining that grips the flywheel and pressure plate.</li>
<li><strong>Splined hub.</strong> The teeth in the disc’s centre fit the gearbox input shaft.</li>
<li><strong>Damper springs.</strong> The small coils around the hub soften sudden twists before they reach the gearbox.</li>
<li><strong>Alignment tool.</strong> The black tool centres the disc during assembly.</li>
</ol>
Photo by dave_7 from Lethbridge, Canada, CC BY-SA 2.0, <a href="https://commons.wikimedia.org/wiki/File:Clutch_Kit_(553673775).jpg">Wikimedia Commons</a>.
</figcaption>
</figure>
</details>

In a common push-type clutch, pressing the pedal moves the release bearing towards the flywheel.
The bearing pushes the inner fingers of the diaphragm spring, and the spring tips around a pivot ring. Its outer
rim moves the other way, easing the load so small straps can lift the pressure plate off the disc.
As you let the pedal back up, the spring squeezes the disc again. Light pressure lets the disc slip
as the car starts moving. Firm pressure lets it grip and turn with the flywheel.
<span class="sources">[LuK clutch component diagram](https://images.carid.com/luk/info/pdf/diagnistic-information.pdf#page=3)</span>

Press the pedal with the slider, then slowly release it. Watch the orange pressure plate
close the gap. Once it touches the blue disc, it pushes the disc along the shaft until it
grips the grey flywheel. When the plate lifts away, the disc can float in the gap.
The side view exaggerates this clearance.

<div id="diaphragm-spring" class="widget" data-widget="diaphragm-spring"></div>

<details><summary>Why don’t the spinning spring fingers hit the release bearing with a jolt?</summary>

The fingers sweep **across** the face of the bearing. The pedal brings the two surfaces
together along the shaft, so the speed of that approach depends on your foot.

The circle labelled **Ball** in the side view above is one of several steel balls
arranged in a ring around the shaft. They roll between two grooved rings inside the
release bearing. This lets the orange contact ring spin while the grey carrier slides
along the guide sleeve without turning.

At first contact the fingers slip briefly against the orange ring. They only have to
spin up that small ring. The gearbox input shaft can stay still.

Some clutches keep the ring in light contact so it’s already spinning. If the bearing
seizes, the fingers keep rubbing against it and can wear rapidly.
<span class="sources">[Valeo on spring finger wear](https://www.valeoservice.com/en-com/techassist/technical-library/technical-documents/technical-service-bulletin-tsb-cl003-08?country=FR)</span>

</details>

In a manual vehicle, the driver works the clutch with a pedal. An
**[automated manual gearbox](gearbox-kinds.md#the-automated-manual)** (AMT), common on semi trucks,
uses the same kind of friction clutch, with a controller to operate it and shift gears.

When pulling away, the clutch slips while the vehicle comes up to the engine's speed. A car
pulls away at higher rpm when the driver wants a quick start, because the engine gives more
push there. A heavy truck pulls away just above idle, because its diesel already twists hard
at low rpm ([see the engine](engine.md#the-torque-curve)), and a slow, gentle slip saves the
clutch from the heat of a heavy load.
Once the clutch carries the torque without slipping, it stays locked until the next
gear change. It is built to carry more than the engine's best torque (for example, one and a
half times on a car and twice on a truck), so that it still holds when its lining has worn and
when the spinning engine jolts it.
  <!-- VehicleSpec.clutch_reserve: 1.5 on the cars and vans, 2.0 elsewhere ("OE practice") -->


When learning to drive a manual, getting the car moving smoothly takes practice. Letting the pedal
up too quickly clamps the disc suddenly and sends a jolt through the drivetrain. The load of
getting the car moving can pull the engine speed so low that it [stalls](glossary.md#stall).


## Fluid coupling

A [fluid coupling](glossary.md#fluid-coupling) passes torque from one wheel to another through
moving oil. Some early automatic gearboxes used one. We can build up to it from a desk fan
and a paper pinwheel, one change at a time.

### A fan and a pinwheel

Hold a paper pinwheel in front of a desk fan. Switch the fan on and the pinwheel starts
turning. The air carries the push from one to the other.

Hold the pinwheel still with your fingers. The fan keeps blowing, and you can feel the air
trying to turn the pinwheel. Let go and it spins again. The same idea lets an engine keep
turning at a red light while the gearbox side of the torque converter stands still.

The fan uses power to keep speeding up fresh air. Spin the fan faster and it moves more air
each second and sends it out faster. In the example below, doubling the speed from 600 to 1,200 rpm
raises the power draw from 5 to 40 watts.
<span class="sources">[Greenheck's fan laws](https://content.greenheck.com/public/DAMProd/Original/10002/FanFundamentals.pdf#page=5)</span>

<div class="widget" data-widget="coupling-fans"></div>

<details><summary>Why are the blades angled?</summary>

The fan's angled blades push air forward as they sweep round. When the air hits the pinwheel's
folded blades, part of its push is sideways. That sideways push turns the pinwheel.

</details>

<details><summary>What happens if you hold the pinwheel still?</summary>

Your fingers resist the push of the air on the blades. Since the pinwheel isn't turning,
the air delivers no mechanical power to it.

Some air passes through the gaps between the blades and some goes around the edges. It carries
energy with it as it spreads into the room. The moving air slows as it mixes with the room air,
and its energy gradually turns into a tiny amount of heat.

</details>

### Replace air with oil

Now replace the fan and pinwheel with two bladed wheels in a bath of oil. The motor drives
the [impeller](glossary.md#impeller), which moves oil just as the fan moved air. The
[turbine](glossary.md#turbine) takes the pinwheel's place. The moving oil pushes on its
blades and turns its shaft.

A cup of oil has much more mass than a cup of air. At the same flow speed, oil can push
harder on the turbine blades, giving the shaft more [torque](mechanical-basics.md#torque).
The motor also has to work harder to get that heavier fluid moving at the same speed.

<div class="widget" data-widget="coupling-fans" data-coupling-stage="oil"></div>

<details><summary>What is transmission fluid?</summary>

Automatic transmission fluid is oil made for the jobs inside an automatic gearbox. It carries the
push between the converter's wheels, lubricates moving parts and carries heat away.
<span class="sources">[Toyota technical training](https://gt4.mwp.id.au/Toyota%20Manuals/Mechanics%20Training/Toyota%20-%20Automatic%20Transmissions%20-%2002%20Torque%20Converter.pdf#page=13)</span>

</details>

<details><summary>Why use oil instead of water?</summary>

Moving water can turn the second wheel too, and some industrial couplings use it. In a car gearbox,
the fluid also has to coat gears and bearings so they wear slowly, and protect metal parts from
rust. Transmission oil is made for those jobs.
<span class="sources">[Voith's water-filled couplings](https://www.voith.com/corp-en/products-services/connection-components-couplings/hydrodynamic-couplings.html) ·
[Mobil's transmission fluid properties](https://www.mobil.com/en/lubricants/for-personal-vehicles/our-products/products/mobil-atf-dm)</span>

</details>

### Add a housing

In the bath, some oil spreads around the edge of the turbine. Even the oil that pushes on the
blades spreads into the bath afterwards. Put a close-fitting housing around the wheels and shape
a passage for the return flow. The housing guides oil through the turbine, and the passage leads
it back to the impeller. The same oil goes round again.

Guiding the flow lets a spinning turbine deliver a larger share of the impeller's power.
With the housing fitted, holding the turbine back also changes how the oil returns to the impeller.
<span class="sources">[Transfluid's explanation of a fluid coupling](https://www.transfluid.eu/en/product/k-series/)</span>

**Try it at 800 rpm.** In this example, fitting the housing at **0% resistance** cuts the
impeller's power demand from 8.3 to 5.7 kW. The oil already spins with the wheels. At **100%
resistance**, fitting the housing raises demand from 8.3 to 11.2 kW. The stationary turbine
slows the returning oil, so the impeller has to push harder to speed it up again.

<div class="widget" data-widget="coupling-fans" data-coupling-stage="housing"></div>

### Shape the two wheels

![The orange impeller and blue turbine viewed from their open sides, with blades and a guide ring inside each shell.](img/fluid-coupling-wheels.svg)

In the last drawing, the oil takes a detour around the outside of the wheels. Give each wheel a
curved, bowl-shaped back and fit blades inside it. Put the two open faces close together in a
housing. Each bowl has a round trough with blades all the way around it. Inside the trough, a
smaller ring helps guide the oil.

The engine turns the impeller, whose blades send oil from near the shaft out toward the rim.
There the oil crosses the gap and pushes on the turbine's blades. The turbine guides it back
inward and turns the gearbox input shaft.

The 3D view below shows the wheels apart. The **longitudinal section**
shows the assembled wheels sliced along the shaft axis.
As the wheels turn, each trough keeps the same curved profile in this section. The blades
divide the trough into passages. When the wheels turn at different speeds, each impeller
passage faces one turbine passage after another across the gap. Select **Show blades** to
hold the green cutting planes still and see the blades pass through the section.

<div class="widget" data-widget="coupling-fans" data-coupling-stage="shaped-wheels"></div>

This is the kind of fluid coupling used in the 1940 Oldsmobile Hydra-Matic. Oldsmobile even used
a two-fan comparison in its advertisement to explain how the oil carries the push.
<span class="sources">[Oldsmobile's 1940 Hydra-Matic advertisement](https://www.cadl.org/lhonline/Oracle_1940_web.pdf#page=149) ·
[GM fluid coupling patent](https://patents.google.com/patent/US2357295A/en) ·
[Photo of the two Hydra-Matic wheels, fig. 4.8](https://sage.cnpereading.com/storage/sage/journal/article/PCP/1969/PCP_1969_184_9/unzip/10.1243_PIME_CONF_1969_184_281_02.pdf#page=12)</span>

The difference in speed between the two wheels is called **slip**. A fluid coupling needs some
slip to keep the oil circulating and pass torque through it. The farther the turbine falls
behind, the larger the share of the input power that warms the oil.

<span id="the-torque-converter"></span>
<span id="the-torque-converter-old"></span>

## Torque converter

Many modern automatic transmissions use a **torque converter**. It improves on the simple
fluid coupling by adding a stator, which lets the converter multiply torque as the car pulls
away. Modern converters usually also have a lock-up clutch that can eliminate slip at cruise.

### Add a stator

When a car starts moving, the impeller turns much faster than the turbine. In a torque
converter, the turbine's curved blades can send the oil back swirling against the impeller's
rotation. The impeller has to turn that oil around before sending it out again.

Put a small ring of curved blades in the return path, near the centre. This is the
[stator](glossary.md#stator). For now, imagine bolting it to the transmission case so it
can't turn in either direction.
Its blades redirect the returning oil. That helps in two ways. The impeller no longer has
to fight the backward swirl, and the oil now pushes on the backs of the impeller blades,
helping the impeller turn.

![A green stator with curved blades around a central hub. One section shows the stator between the impeller and turbine. The other shows oil turning between adjacent blades.](img/stator.svg)

As the stator redirects the oil, the oil tries to twist the stator backwards. The transmission
holds the stator still, so it pushes back on the oil. With that extra push, the oil can apply more
[torque](mechanical-basics.md#torque) to the turbine than the engine applies to the
impeller. That helps the car pull away.
<span class="sources">[Toyota technical training on the stator](https://gt4.mwp.id.au/Toyota%20Manuals/Mechanics%20Training/Toyota%20-%20Automatic%20Transmissions%20-%2002%20Torque%20Converter.pdf#page=5)</span>

<div class="widget" data-widget="coupling-fans" data-coupling-stage="stator"></div>

<details><summary>How can the turbine get more torque?</summary>

The oil pushes on all three parts. In the example the engine applies 100 N·m to the impeller.
The transmission holds the stator against a 60 N·m twist from the oil. The stator pushes back
on the oil by that same amount, allowing the oil to deliver 160 N·m to the turbine.

</details>

### Let the stator turn one way

The fixed stator helps while the turbine turns much more slowly than the impeller.
As the turbine catches up, the returning oil strikes the backs of the stator blades instead.
A fixed stator would now get in the way and slow the oil on its way back to the impeller.

Now let the stator [**freewheel**](mechanical-basics.md#freewheeling-and-one-way-clutches) with a [one-way clutch](glossary.md#one-way-clutch).
The stator now offers little resistance to the flow.
At this **coupling point**, the converter
behaves much like the simple fluid coupling we started with.
<span class="sources">[Toyota technical training on freewheeling](https://gt4.mwp.id.au/Toyota%20Manuals/Mechanics%20Training/Toyota%20-%20Automatic%20Transmissions%20-%2002%20Torque%20Converter.pdf#page=8)</span>

![Oil flows from right to left. With the turbine at rest, the held stator redirects the oil towards the rising impeller blades. When the turbine nearly matches the impeller speed, a stuck stator obstructs the oil while a freewheeling stator lets it pass.](img/stator-freewheel.svg)

The **torque multiplication ratio** is the turbine torque divided by the impeller torque.
It is not constant: it is highest when the turbine stands still and falls towards 1
as the turbine catches up with the impeller. The exact relationship depends on the
converter's design. A ratio of 2 means that 100 N·m at the impeller produces 200 N·m
at the turbine. The torque does not double again each time the oil goes round:
the oil continuously transfers torque, and the stator supplies the extra reaction torque.
If the speeds and input torque stay the same, the output torque stays the same too.
With the turbine stationary, the ratio is called the **stall torque ratio**. For example,
the 2000 Toyota Camry's A541E automatic gearbox has a ratio of 1.8, while the
Allison 2500 truck gearbox offers converters with ratios from 1.58 to 2.05.
<span class="sources">[Toyota Camry service manual](https://www.carmanualsonline.info/toyota-camry-2000-service-repair-manual/180/) · [Allison 2500 specifications](https://copelandintl.com/shop/on-highway/1k-2k/allison-2500-series/)</span>
<span class="sources">[Torque converter characteristics, EU Regulation 2017/2400, Annex VI](https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=oj%3AJOL_2017_349_R)</span>

### Add the lock-up clutch

At a steady cruise, the stator freewheels and the turbine nearly catches up with the impeller.
There is still a little slip, so some of the engine's power warms the oil. By now the car can
use a direct connection, the way a manual car does when the friction clutch is fully engaged.

The engine turns the converter's **cover**, which wraps around the turbine and carries the
impeller with it. A friction plate inside the cover is connected to the turbine and the gearbox
input shaft. Oil pressure can press that plate against the cover. When it grips, the engine
and gearbox input shaft turn together, and torque passes through the plate. This is the
[lock-up clutch](glossary.md#lock-up-clutch).
<span class="sources">[Toyota technical training on lock-up](https://gt4.mwp.id.au/Toyota%20Manuals/Mechanics%20Training/Toyota%20-%20Automatic%20Transmissions%20-%2002%20Torque%20Converter.pdf#page=13) ·
[Rotary and vortex flow](https://gt4.mwp.id.au/Toyota%20Manuals/Mechanics%20Training/Toyota%20-%20Automatic%20Transmissions%20-%2002%20Torque%20Converter.pdf#page=8)</span>

<div class="widget" data-widget="coupling-fans" data-coupling-stage="lockup"></div>

<details><summary>Why open the lock-up clutch again?</summary>

When the car stops in gear, the turbine has to stop with it. An open lock-up clutch lets the
engine keep idling. It also lets the converter multiply torque as the car pulls away. The
transmission controller chooses when to close the clutch to suit the driving conditions.

When you coast in gear, the wheels can turn the engine. An open lock-up clutch lets the two
shafts slip in this direction too, so engine braking can be weaker than with the clutch locked.
<span class="sources">[Allison's operator manual on lock-up and engine braking](https://manuals.chudov.com/M939-Series-Trucks/Allison-Mechanics-Tips-OM1334EN-OPERATORS-MANUAL.pdf#page=9)</span>

</details>

<details><summary>Why allow a little slip on purpose?</summary>

Each firing cylinder gives the crankshaft a pulse. At low engine speeds those pulses can make
the car vibrate when the clutch grips fully. Some transmissions adjust the oil pressure so the
clutch carries much of the torque while still allowing a small speed difference. This smooths
the pulses while keeping most of the efficiency benefit of lock-up.
<span class="sources">[Toyota technical review on controlled slip](https://global.toyota/pages/global_toyota/mobility/technology/toyota-technical-review/TTR_Vol47-2_E.pdf#page=26)</span>

</details>

<details><summary>How does the converter fit between the engine and gearbox?</summary>

The converter sits inside the **bellhousing**, where the gearbox bolts to the engine. A thin
metal disc called a **flexplate** bolts the engine's crankshaft to the converter cover. The
gearbox input shaft slides into the centre of the turbine along the same axis. Matching ridges
called **splines** make the shaft and turbine turn together.
<span class="sources">[Toyota technical training on converter installation](https://gt4.mwp.id.au/Toyota%20Manuals/Mechanics%20Training/Toyota%20-%20Automatic%20Transmissions%20-%2002%20Torque%20Converter.pdf#page=2)</span>

</details>

### Creep

With the car stopped in Drive and the brake held, the idling engine still circulates oil. The oil
puts a small turning force on the turbine. When you release the brake, that push can move the car
forward at about walking pace on level ground, even with your foot off the accelerator. That
slow movement is called [creep](glossary.md#creep).

### Stall speed

As the impeller spins faster against a stationary turbine, the oil pushes back harder on the
impeller. At full throttle, the impeller settles at the speed where the oil's push back
balances the engine's torque. This is the converter's [stall speed](glossary.md#stall-speed).
The engine is still running. The turbine is the part that stands still, so it delivers zero
power and the oil heats up quickly.
<span class="sources">[Toyota technical training on stall speed](https://gt4.mwp.id.au/Toyota%20Manuals/Mechanics%20Training/Toyota%20-%20Automatic%20Transmissions%20-%2002%20Torque%20Converter.pdf#page=11)</span>

Some cars have a **brake-throttle override** that reduces engine power when the brake and
accelerator inputs conflict. The engine can then settle at a lower speed.
<span class="sources">[NHTSA's description of brake-throttle override](https://www.nhtsa.gov/sites/nhtsa.gov/files/fmvss_124_bto_nprm_final.pdf#page=15)</span>

<details id="torque-converter-with-manual-gearbox"><summary>Why not use a torque converter with a manual gearbox?</summary>

A torque converter would let a manual car pull away smoothly and stop in gear without
stalling. But a friction clutch does another job: it disconnects the engine during a gear
change. Even with its lock-up clutch open, a torque converter can still pass torque
through the oil. This can make the old gear difficult to disengage and force the
[synchronisers](gearbox-kinds.md#synchronising-speeds) to work against that torque
while matching speeds.

One solution is to fit both devices: a torque converter for pulling away and a separate
friction clutch for changing gears. The converter adds weight, cost and an oil circuit
that must carry away the heat generated during slip. For most manual cars, a friction
clutch alone does both jobs with less hardware.

Nevertheless, the combination has been used in practice. The Porsche 911 Sportomatic
had a manual gear lever but no clutch pedal: touching the lever operated a separate
clutch automatically. Some heavy-haulage trucks use the same combination, with either
manual or automated gear selection. The converter multiplies torque when pulling a
very heavy load away from rest and avoids wearing out the friction clutch by slipping
it during the start.
<span class="sources">[Porsche Sportomatic road test](https://www.caranddriver.com/reviews/a15143072/1968-porsche-911-sportomatic-archived-road-test-review/) · [ZF Transmatic manual gearbox](https://archive.commercialmotor.com/article/2nd-january-1976/19/automated-heavy-driving-) · [ZF TraXon Torque](https://www.zf.com/products/en/special_vehicles/products_64416.html)</span>

</details>

## Dual clutch

A [dual-clutch gearbox](gearbox-kinds.md#the-dual-clutch-gearbox) gives the engine two paths
to the wheels. Clutch 1 drives the odd gears and clutch 2 drives the even gears. Both clutches
can be dry or both can be [wet multi-plate clutches](other-couplings.md#wet-multi-plate-starting-clutch).
<span class="sources">[Volkswagen's dry and wet DSG examples](https://www.volkswagen-newsroom.com/en/international-driving-presentation-of-the-new-jetta-2292/the-new-jetta-powertrain-and-running-gear-technology-2321)</span>

![The engine connects through clutch 1 to the odd gears and through clutch 2 to the even gears.](img/dual-clutch-paths.svg)

Does a truck with two clutches have two clutch pedals? In a truck such as a Volvo with
I-Shift Dual Clutch, the driver has **no clutch pedal**. A computer operates both clutches.
As the truck pulls away in first, it can already have second gear selected on the other
shaft. To shift, the computer eases off clutch 1 as it closes clutch 2. Even when the driver
requests the shift, the computer times that handover.

Quick shifts help a sports car keep accelerating. They also help a loaded truck keep
its speed on a climb, because the wheels keep pulling through the handover. The extra
clutch and second input shaft make the gearbox more complex than a single-clutch
gearbox. The computer also has to time the release of one clutch to match the grip
of the other.
<span class="sources">[Volvo's I-Shift Dual Clutch](https://www.volvotrucks.com/en-en/news-stories/stories/2016/oct/one-minute-ishift-dual-clutch.html)</span>

Some dual-clutch gearboxes also use a [torque converter](#torque-converter). In Honda's
eight-speed design, the converter helps the car pull away smoothly. The two clutches
still pass the drive from one set of gears to the other.
<span class="sources">[Honda's eight-speed dual-clutch transmission](https://global.honda/en/technical-review/PDF/026-2/Vol.26-2e.pdf#page=130)</span>

## Electric pull-away

Some hybrids, such as the Toyota Prius, can pull away using the electric motor while the petrol
engine stays off. The motor can produce torque from standstill, so the engine can join in once the
car is moving.
<span class="sources">[Toyota's hybrid overview](https://pressroom.toyota.com/hybrids-101/)</span>


## What Carlito simulates

The parameters the simulator uses for this, and where each is set, are listed in
[How the simulation works](simulation.md#clutch-and-torque-converter):

- **Simulation-wide**:
  - [Launch](simulation.md#launch)
- **Per vehicle**:
  - [Coupling](simulation.md#coupling) (`coupling`)
  - [Clutch reserve](simulation.md#clutch-reserve) (`clutch_reserve`)
  - [Launch speed](simulation.md#launch-speed) (`launch_rpm_over_idle`)
  - [Converter stall](simulation.md#converter-stall) (`converter_stall_ratio`)
  - [Lock-up gear](simulation.md#lock-up-gear) (`lockup_gear`)
  - [Launch engagement](simulation.md#launch-engagement) (`launch_engage_s`)

<details><summary>Simplification list</summary>

- **No clutch pedal and no clutch wear.** Even when shifting by hand, the simulation works the
  clutch.
- **No stalling, and no clutch slipping from overheating.** The controller opens the clutch
  before the wheels can drag the engine below idle.
  <!-- docs/drivetrain.md Crank and coupling: the transmission controller (Drivetrain.coupling_step) -->
- **No double clutching or rev matching by the driver.** The gearbox matches the engine's speed
  on a downshift itself.
- **One stall speed rule.** Every converter stalls a quarter of the way from idle to the redline.
  <!-- Drivetrain.STALL_RPM_FRAC 0.25 -->
- **A straight-line converter.** The torque multiplication falls in a straight line to the
  coupling point, as shown below, and coasting passes half the torque driving does, an estimate.
  <!-- TorqueConverter.torque_ratio, COUPLING_POINT 0.9; OVERRUN_CAPACITY 0.5 "a labelled estimate" -->
- **No twin-clutch gearbox.** The `hatchback-sports` stands in for one with a converter that does
  not multiply torque, a plain fluid coupling, so it still creeps as the real car does on its
  clutch.
  <!-- hatchback-sports converter_stall_ratio 1.0 (docs/drivetrain.md Converter, COMPROMISE) -->

![Carlito's example converter delivers twice the input torque when the turbine stands still. The ratio falls in a straight line to one as the turbine reaches 90% of impeller speed.](img/converter.svg "Torque multiplication in Carlito's example converter.")
<!-- TorqueConverter.torque_ratio; converter_stall_ratio 2.0 on cars and vans; COUPLING_POINT 0.9 -->

</details>

## What you see in sloppyCAN

No signal reports the clutch or converter directly. Their effect shows in these:

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `rpm` | out | rev/min | While the coupling slips, the engine runs faster than the wheels' gear would turn it. On a converter car held on the brakes at full pedal, it sits near the stall speed. |
| `engine_load` | out | % | At idle in gear, a converter's creep load shows as a few percent of load (Truck and tractor). |
| `speed` | out | m/s | With no pedal it rises slowly from 0 to a walking pace: creep. |
<!-- contract/carlito_contract.json rpm, engine_load, speed; docs/drivetrain.md Creep: "`engine_load` 7-11 %" -->

## Related

- [The engine](engine.md): the crank on one side of the coupling.
- [Other couplings](other-couplings.md) covers wet multi-plate, centrifugal and magnetic powder clutches.
- [Gearbox and shifting](gearbox.md): the gears on the other side.
- [Glossary](glossary.md): every term on this page.

## Gallery

Select a photo to open it in a new tab.

<figure>
<a class="image-link" href="img/anatomy/clutch.jpg" target="_blank" rel="noopener" aria-label="Open the clutch and flywheel cutaway photo in a new tab"><img src="img/anatomy/clutch.jpg" width="500" height="437" loading="lazy" alt="A wedge cut from a circular assembly reveals a thin dark layer sandwiched between metal faces."></a>
<figcaption>An Opel <a href="#the-friction-clutch">friction clutch</a> and flywheel cut open together. Look along the cut on the left for the flat layers that press together. Photo by Cschirp, resized, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Zweimassenschwungrad_und_kupplung_aufgeschnitten.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="image-link" href="img/anatomy/torque-converter.jpg" target="_blank" rel="noopener" aria-label="Open the torque converter cutaway photo in a new tab"><img src="img/anatomy/torque-converter.jpg" width="500" height="667" loading="lazy" alt="A cut through a round metal casing shows curved blades above and below a hollow central shaft."></a>
<figcaption>Inside this ZF <a href="#torque-converter">torque converter</a>, look above and below the shaft. The curved blades guide oil around the housing. Photo by Aconcagua, resized, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Bauma_2007_ZF_Drehmomentwandler.jpg">Wikimedia Commons</a>.</figcaption>
</figure>
