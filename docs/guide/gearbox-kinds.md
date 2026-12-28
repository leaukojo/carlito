# Kinds of gearbox

<p class="lead">This page continues <a href="gearbox.md">Gearbox and shifting</a> and explains how gearboxes work.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="An automatic with a torque converter; the two racing cars a sequential gearbox">Car</span>
<span class="badge yes" title="An automatic on the garbage truck and fire truck; an automated manual on the semis">Truck</span>
<span class="badge yes" title="A powershift on one tractor; a power-split CVT on the other">Tractor</span>
</div>

## Manual gearbox

A gearbox typically has two [shafts](mechanical-basics.md#rotational-speed) and many pairs of gears that stay meshed **all the time**.

<figure class="gearbox-pairs">
<img src="img/gearbox-pairs.svg" alt="Two pairs of helical gears mesh across parallel shafts. On the left, a small gear drives a much larger one. On the right, the gears are closer in size.">
</figure>

<details><summary>Why are the gear teeth slanted?</summary>

Look at the teeth on the gears. On a **spur gear**, they run parallel
to the shaft. On a **helical gear**, like the ones in the illustration above, they wrap around
at an angle.

That angle lets each pair of teeth touch at one end first. As the gears turn, contact
spreads across the tooth, so the pair takes up the load gradually. This makes the gearbox
run more smoothly and quietly.

For simplicity, we will often use spur gears in our illustrations.

</details>

Whenever the input shaft turns, **all gears spin**, even in neutral. The gears fixed
to the input shaft turn together. The gears on the output shaft spin at different speeds
because each pair has a different [ratio](mechanical-basics.md#gears-and-gear-ratios). Each sits on a bearing so it can spin freely around
the shaft.

Between the two gears on the output shaft sits a collar that turns with the shaft
and can slide along it. Its stubby teeth, called dogs, make a
[dog clutch](glossary.md#dog-clutch). Slide the collar towards a gear and the dogs fit into
matching pockets, locking the gear to the shaft. The output shaft now turns at the speed of
the selected gear. The other gear keeps spinning at its own speed.

<div class="figure-row dog-views">
<figure>
<a class="image-link" href="img/dog-clutch-free.svg" target="_blank" rel="noopener">
<img src="img/dog-clutch-free.svg" alt="The blue collar sits to the left on a splined hub. Its dogs face the pockets in the side of the helical gear across a gap.">
</a>
<figcaption><strong>Disengaged.</strong> The gear spins freely on its bearing.</figcaption>
</figure>
<figure>
<a class="image-link" href="img/dog-clutch-locked.svg" target="_blank" rel="noopener">
<img src="img/dog-clutch-locked.svg" alt="The blue collar has slid right along the splined hub. Its dogs now fit into the gear's pockets, locking the gear to the output shaft.">
</a>
<figcaption><strong>Engaged.</strong> The gear and shaft spin together.</figcaption>
</figure>
</div>

## Selecting a gear

<div class="widget" data-widget="manual-gearbox"></div>

## More than two gear pairs

This illustration shows how the same principle applies to a gearbox with 6 positions.

<div class="widget" data-widget="manual-gearbox" data-gears="6"></div>

## Reverse gear

In a forward gear, the input and output gears mesh directly and turn in opposite directions.
In reverse, an **idler gear** between them makes the output turn the same way as the input.

<div class="widget" data-widget="manual-gearbox" data-mode="reverse"></div>

<span id="the-manual-gearbox"></span>

## From the gear lever to the collar

In a [manual gearbox](glossary.md#manual-gearbox), moving the gear lever sideways
in neutral selects a **selector rail**. Moving the lever forwards or backwards
slides that rail along its axis.

Each rail carries a **shift fork** that fits into a groove around a collar.
As the rail slides, the fork moves the collar along the shaft. In some five-speed
gearboxes, the same fork moves the collar one way to engage fifth and the other
way to engage reverse. In the middle position, the collar engages neither gear.

<div class="widget" data-widget="shift-linkage"></div>

Changing gear takes three movements.

1. Press the clutch pedal to open the [clutch](glossary.md#clutch) and disconnect the engine
   from the gearbox.
2. Move the lever to disengage the old gear and slide a collar towards the new gear.
3. Let the clutch pedal up smoothly so the engine takes up the drive. If you accidentally
   select too low a gear, the wheels can spin the engine past its
   [redline](engine.md#limits-the-rev-limiter-and-the-speed-governor) as the clutch engages.
   Drivers call this a **money shift** because the damage can be expensive to repair.
   <span class="sources">[Road & Track on a money shift](https://www.roadandtrack.com/news/a71792993/ferrari-12-cilindri-manual/) · [How a downshift can damage an engine](https://www.roadandtrack.com/car-culture/a35784551/let-this-gr-yariss-blown-engine-be-a-warning-about-the-danger-of-the-overrev/)</span>

<details><summary>What prevents an accidental gear change?</summary>

- A **[detent](glossary.md#detent)** holds a selector rail in position. A spring pushes
  a ball into a notch in the rail, producing the click you feel through the lever.
- A **rail interlock** prevents two gears from engaging at once. When one rail moves
  out of neutral, the interlock holds the others in neutral.

<span class="sources">[T-5 detent assembly](https://charm.li/GMC/1989/S15%2FT15%202WD%20P%2FU%20V6-262%204.3L/Repair%20and%20Diagnosis/Transmission%20and%20Drivetrain/Manual%20Transmission%2FTransaxle/Service%20and%20Repair/Overhaul/Assemble/Warner%20T-5%20%2877MM%29%205%20Speed/) · [Selector rail interlock](https://www.govinfo.gov/content/pkg/GOVPUB-W-6dfc6e0375832e323235f7e009fd2f76/pdf/GOVPUB-W-6dfc6e0375832e323235f7e009fd2f76.pdf#page=41)</span>

**Can reverse engage while the car is moving forwards?**

Yes. The protections vary by gearbox. A mechanical lockout at the lever
requires a deliberate movement to select reverse. It works the same way at any speed.

- **Lift-up ring.** A tab blocks the lever from entering the reverse slot. Lifting
  the ring under the knob raises the tab above the stop.
- **Push-down lever.** On some cars, pressing the whole lever down clears the stop.
- **Lockout cam.** On some five-speeds with R below fifth, a cam blocks a straight
  pull from fifth into reverse. Moving the lever sideways in neutral and back into
  the 5–R slot pushes the cam aside.

<span class="sources">[Ford, lift-up ring](https://www.fordservicecontent.com/Ford_Content/vdirsnet/OwnerManual/Home/Content?ProcUid=G2143626&Uid=G2143616&variantid=9196&languageCode=en&countryCode=USA) · [Mazda, push-down lever](https://owners-manual.mazda.com/gen/en/cx-3/cx-3_8ga8ee17f.pdf#page=168) · [Mazda, cam mechanism](https://foxed.ca/rx7manual/2003mazdarx8/esicont/en/srvc/html/BHE051117570T02.html)</span>

![With the ring down, a tab on the lever meets a fixed stop. Lifting the ring raises the tab so it can pass over the stop towards reverse.](img/reverse-lockout.svg "A lift-up reverse lockout, seen from the side.")

A **speed-sensitive lockout** can block reverse even after the lever clears a
mechanical stop. On the 2007 Honda Civic Si, an electric actuator blocks reverse
at 20 km/h or more and releases the block at 15 km/h or less. That leaves a range
of speeds where the car is still moving and the driver can select reverse.
<span class="sources">[Civic Si, reverse lockout operation](https://charm.li/Honda/2007/Civic%20Si%20L4-2.0L/Repair%20and%20Diagnosis/Transmission%20and%20Drivetrain/Manual%20Transmission%2FTransaxle/Gear%20Lockout/Description%20and%20Operation/)</span>

</details>

## Synchronising speeds

When changing gears, the selected gear and the shaft to which it must be locked are generally rotating at different speeds. Attempting to connect them directly would cause their engagement teeth to collide, producing a grinding noise and potentially damaging the components. At this point, the clutch has already been disengaged, disconnecting the input shaft from the engine. This reduces the [rotational inertia](glossary.md#inertia) that the [synchroniser](glossary.md#synchroniser) (also called a synchromesh unit) must overcome, making it easier to adjust the rotational speeds.

As the driver selects a gear, the synchroniser sleeve slides towards the selected gear. The sleeve rotates together with the shaft but is free to slide along it. As it moves, small components called struts push the synchroniser ring against a cone-shaped friction surface on the gear.

The [friction](mechanical-basics.md#friction) between the synchroniser ring and the gear's cone-shaped surface gradually eliminates the difference in [rotational speed](mechanical-basics.md#rotational-speed) between the gear and the shaft. Depending on the gear change, this involves accelerating or slowing down rotating components inside the gearbox. During this process, the synchroniser ring temporarily prevents the sleeve from moving further, avoiding premature engagement.

Once the gear and the shaft are rotating at the same speed, the synchroniser ring no longer blocks the sleeve. The sleeve can then slide further and engage with the small engagement teeth on the gear, mechanically locking it to the shaft. The gear change is now complete, and the clutch can be re-engaged to resume the transmission of [power](glossary.md#power) from the engine.

The widget below lets you visualise this process.

<span id="blocker-ring"></span>

<div class="widget" data-widget="synchroniser"></div>

Synchronisers are found in almost all modern manual passenger car gearboxes, typically on every forward gear. [Reverse gear](#reverse-gear), however, is not always synchronised, which is one reason why the vehicle should be completely stationary before selecting it. Some older vehicles, heavy-duty trucks and specialised racing gearboxes use non-synchronised transmissions.
In these gearboxes, the driver may need to match rotational speeds manually by adjusting the engine speed and using a technique called [double-clutching](#double-clutching).
In a racing car, the [dogs](glossary.md#dog-clutch) can engage faster because the
driver does not need to wait for a synchroniser to match speeds. In a heavy truck, leaving out
the rings and cones saves space. On Volvo’s [I-Shift](#the-automated-manual), the computer matches
speeds for the driver.
<span class="sources">[Pfitzner on racing gearboxes](https://www.ppgearbox.com/h-pattern-gearsets) · [Volvo Trucks on I-Shift](https://www.volvotrucks.in/content/volvo-trucks/india/en-in/trucks/features/i-shift)</span>

<details><summary>Still views of the parts and tooth contact</summary>

These simplified views omit the struts. The white mark follows a sleeve tooth
and the black mark follows a ring tooth in the end views.

![Sleeve, splined hub, brass blocker ring and gear with its cone and dogs, from left to right.](img/synchroniser-exploded.svg)

![Cutaway of the sleeve over the hub and the ring on the cone.](img/synchroniser-section.svg)

<div class="syn-stills">
<svg viewBox="0 0 640 502" role="img" aria-label="Blocked. A brass tooth obstructs the marked blue tooth.">
  <defs>
    <g id="sy-blue">
      <circle r="165" fill="#80c3e2"/><circle r="142" fill="var(--fine-paper,#fcfcf9)"/>
      <path id="sy-blue-tooth" d="M-10 -143L-8 -116H8L10 -143" fill="#80c3e2"/>
      <use href="#sy-blue-tooth" transform="rotate(20)"/>
      <use href="#sy-blue-tooth" transform="rotate(40)"/>
      <use href="#sy-blue-tooth" transform="rotate(60)"/>
      <use href="#sy-blue-tooth" transform="rotate(80)"/>
      <use href="#sy-blue-tooth" transform="rotate(100)"/>
      <use href="#sy-blue-tooth" transform="rotate(120)"/>
      <use href="#sy-blue-tooth" transform="rotate(140)"/>
      <use href="#sy-blue-tooth" transform="rotate(160)"/>
      <use href="#sy-blue-tooth" transform="rotate(180)"/>
      <use href="#sy-blue-tooth" transform="rotate(200)"/>
      <use href="#sy-blue-tooth" transform="rotate(220)"/>
      <use href="#sy-blue-tooth" transform="rotate(240)"/>
      <use href="#sy-blue-tooth" transform="rotate(260)"/>
      <use href="#sy-blue-tooth" transform="rotate(280)"/>
      <use href="#sy-blue-tooth" transform="rotate(300)"/>
      <use href="#sy-blue-tooth" transform="rotate(320)"/>
      <use href="#sy-blue-tooth" transform="rotate(340)"/>
      <path d="M0 -161V-129" stroke="white" stroke-width="7"/>
    </g>
    <g id="sy-gold">
      <circle r="109" fill="#f4c66c"/><circle r="87" fill="var(--fine-paper,#fcfcf9)"/>
      <path id="sy-gold-tooth" d="M-8 -110L-9 -137H9L8 -110" fill="#f4c66c"/>
      <use href="#sy-gold-tooth" transform="rotate(20)"/>
      <use href="#sy-gold-tooth" transform="rotate(40)"/>
      <use href="#sy-gold-tooth" transform="rotate(60)"/>
      <use href="#sy-gold-tooth" transform="rotate(80)"/>
      <use href="#sy-gold-tooth" transform="rotate(100)"/>
      <use href="#sy-gold-tooth" transform="rotate(120)"/>
      <use href="#sy-gold-tooth" transform="rotate(140)"/>
      <use href="#sy-gold-tooth" transform="rotate(160)"/>
      <use href="#sy-gold-tooth" transform="rotate(180)"/>
      <use href="#sy-gold-tooth" transform="rotate(200)"/>
      <use href="#sy-gold-tooth" transform="rotate(220)"/>
      <use href="#sy-gold-tooth" transform="rotate(240)"/>
      <use href="#sy-gold-tooth" transform="rotate(260)"/>
      <use href="#sy-gold-tooth" transform="rotate(280)"/>
      <use href="#sy-gold-tooth" transform="rotate(300)"/>
      <use href="#sy-gold-tooth" transform="rotate(320)"/>
      <use href="#sy-gold-tooth" transform="rotate(340)"/>
      <path d="M0 -99V-130" stroke="black" stroke-width="7"/>
    </g>
  </defs>
  <g transform="translate(320 251)">
    <use href="#sy-blue"/>
    <use href="#sy-gold" transform="rotate(-4)"/>
  </g>
  <path d="M100 58V80H312L318 94M119 214L227 173L311 141"/>
  <text x="100" y="42">Sleeve</text><text x="69" y="226">Ring</text>
  <text x="320" y="471">Blocked</text>
</svg>
<svg viewBox="0 0 640 502" role="img" aria-label="Aligned. A gap now faces the marked blue tooth.">
  <g transform="translate(320 251)">
    <use href="#sy-blue"/>
    <use href="#sy-gold" transform="rotate(-10)"/>
  </g>
  <path d="M100 58V80H312L318 94M119 214L227 173L300 141"/>
  <text x="100" y="42">Sleeve</text><text x="69" y="226">Ring</text>
  <text x="320" y="471">Aligned</text>
</svg>
</div>

![From above, the blue sleeve tooth meets a brass tooth, passes through the gap and engages the steel dogs. Here the dogs are already lined up.](img/synchroniser-teeth.svg)

</details>

<details><summary>What happens if you move the lever without pressing the clutch pedal?</summary>

In a conventional manual car, moving the gear lever without pressing the clutch pedal can have
several consequences:

- **Disengaging the current gear:** The engagement teeth may be under load due to the torque
  transmitted by the engine, making it difficult to move the lever into neutral.
- **Engaging another gear:** The synchroniser must overcome the rotational inertia of both the
  gearbox components and the engine. It may also have to work against the torque produced by the
  engine.
- **Forcing the gear lever:** The resulting friction can generate excessive heat on the
  synchroniser's relatively small friction surface, causing accelerated wear or permanent
  damage. Forced engagement may also damage the engagement teeth.
- **Matching rotational speeds correctly:** If the driver accurately adjusts the engine speed,
  it is possible to change gears smoothly without disengaging the clutch. This technique is
  called clutchless shifting.

The clutch therefore serves two important purposes during a gear change: removing the
transmitted torque to facilitate disengagement and disconnecting the engine's rotational inertia
to facilitate synchronisation.

<span class="sources">[Honda, shifting a manual](https://techinfo.honda.com/rjanisis/pubs/OM/AH/AAC0606OM/enu/AC0606OM.PDF#page=171) · [Saturn, clutch release and gear clash](https://charm.li/Saturn/2006/ION%20L4-2.2L%20VIN%20F/Repair%20and%20Diagnosis/Transmission%20and%20Drivetrain/Manual%20Transmission%2FTransaxle/Testing%20and%20Inspection/Symptom%20Related%20Diagnostic%20Procedures/Diagnosis%20By%20Symptom/Transmission%20Gear%20Clash%20When%20Shifting%20Gears/MU3%20-%20Manual%20Transaxle/)</span>

</details>

<details id="double-clutching"><summary>Double-clutching, for gearboxes without synchronisers</summary>

Some truck gearboxes leave speed matching to the driver. Double-clutching works on upshifts and
downshifts. In both cases, the first press of the clutch pedal lets the driver select neutral.
Letting the pedal up in neutral reconnects the engine to the gearbox input shaft.
For an upshift, the driver lets both slow down. For a downshift, the driver waits until
the clutch reconnects so a tap on the accelerator speeds up the input shaft too.
The second press of the clutch pedal lets the driver select the new gear once the speeds match.
<span class="sources">[Eaton Fuller driver instructions](https://www.eaton.com/content/dam/eaton/products/transmissions/vehicle-transmissions/driver-instructions/eaton-fuller-transmission-trdr-0300-driver-instructions-en-us.pdf#page=14)</span>

<figure class="double-clutch">
<div class="double-clutch-steps">
<img src="img/double-clutch-downshift.svg" alt="Third to second. Press the clutch to select neutral. Release the pedal, then tap the accelerator to raise engine and gearbox input speed from 1,500 to 2,000 RPM. Press the clutch again, select second and release it.">
<img src="img/double-clutch-upshift.svg" alt="Second to third. Press the clutch to select neutral. Release it and wait for engine and gearbox input speed to fall from 2,000 to 1,500 RPM. Press the clutch again, select third and release it.">
</div>
<figcaption>Read each shift from left to right. Gearbox RPM is the speed of the input shaft. These examples assume steady road speed and ignore small RPM changes while the clutch pedal is down.</figcaption>
</figure>

</details>

## Ranges and splitters

Trucks and tractors often need more gears than cars, both to cover a wider range of
speeds and to make smaller changes in speed or torque. See
[why trucks and tractors often have more gears](gearbox.md#why-trucks-and-tractors-often-have-more-gears).

Rather than adding a separate gear pair for every speed, a gearbox can use two
sets of selectable gear ratios in series. Power passes through both sets, so
their ratios multiply.

Selecting a different **range** changes the overall ratio for every gear in the main
gearbox. Imagine a tractor with four numbered gears and two ranges, low and high.
In low range, those four gears cover slow speeds for field work. In high range, the
same four gear settings give higher speeds for travelling. That gives eight forward
gears using just four main gear settings and two range settings.

A **splitter** works on the same principle but makes a much smaller change in
ratio. It gives the driver two closely spaced ratios for each gear setting,
allowing the engine speed to drop by less between shifts.

The [powershift section](#the-powershift) shows how four speed steps and four ranges
produce sixteen forward gears in a tractor. Heavy truck gearboxes often combine
both a range section and a splitter.
<span class="sources">[Volvo on I-Shift architecture](https://www.volvogroup.com/en/news-and-media/news/2010/nov/news-91020.html) · [ZF on TraXon prevalence](https://press.zf.com/press/en/releases/release_39297.html) · [ZF on TraXon architecture](https://press.zf.com/press/en/media/media_2109.html)</span>

<details><summary>How truck and tractor drivers change gears</summary>

**Manual truck.** On an Eaton Fuller 18-speed gearbox, the driver has an H-pattern
gear lever with two extra controls on its knob.

<figure>
<svg class="truck-selector figure-svg" viewBox="0 0 640 416" role="img" aria-label="A schematic truck gear knob with a splitter button on its side and a range selector below the front of the knob.">
  <rect width="640" height="416" rx="12" fill="var(--fine-paper)"/>
  <g fill="var(--fine-face)" stroke="var(--fine-ink)" stroke-width="var(--fine-outline)" stroke-linejoin="round" stroke-linecap="round">
    <path d="M105 232H181V392H105Z" fill="var(--fine-edge)"/>
    <path d="M119 314V390M168 314V390" stroke-width="var(--fine-seam)"/>
    <path d="M30 123Q30 40 113 33H173Q256 40 256 123V206Q256 242 199 273H87Q30 242 30 206Z"/>
    <rect x="65" y="57" width="156" height="111" rx="36" fill="var(--fine-edge)"/>
    <path d="M94 84V141M143 84V141M192 84V141M94 112H192" stroke-width="6" fill="none"/>
    <path d="M34 211Q138 238 252 211" stroke-width="var(--fine-seam)" fill="none"/>
    <rect x="241" y="118" width="45" height="83" rx="12" fill="#f4c66c"/>
    <path d="M251 142H275M251 156H275M251 170H275" stroke-width="var(--fine-seam)"/>
    <path d="M80 246H206L189 313H97Z" fill="#80c3e2"/>
    <path d="M91 263H195M94 275H192M97 287H189" stroke-width="var(--fine-seam)"/>
    <path d="M286 156H308L341 91H366M198 280H269L310 263H341" fill="none"/>
    <circle cx="286" cy="156" r="5"/><circle cx="198" cy="280" r="5"/>
  </g>
  <g>
    <text x="352" y="72">Splitter button</text>
    <text x="352" y="134">Same lever</text>
    <text x="352" y="171">position</text>
    <text x="321" y="245">Range selector</text>
    <text x="321" y="309">Range changes</text>
    <text x="321" y="346">in neutral</text>
  </g>
</svg>
<figcaption>Schematic of a truck gear knob. The position and shape of the controls vary between models.</figcaption>
</figure>

- To make a small upshift within the same gear, the driver moves the splitter
  button to high and briefly takes the load off the gearbox. The gear lever stays
  in the same position.
- To move from the top of low range to the next gear, the driver selects high
  range before moving the gear lever. The range changes as the lever passes
  through neutral, so the same lever positions can be used again.

The 18-speed gearbox permits splitting in both ranges. The related 13-speed
gearbox permits splitting only in high range.
<span class="sources">[Freightliner driver manual, range and splitter controls](https://www.dtnatechlit.com/portal-public/0000113194-108sd-and-114sd-drivers-manual/0000113194.xml/$/0000111771)</span>

**Manual tractor.** A separate range lever is common. The operator selects a
range suited to the work, then uses the main gear lever to change speed within
that range. On some tractors the range gearbox is not synchronised, so the
operator must stop before changing ranges.
<span class="sources">[John Deere operator manual, gear and range levers](https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/legacy/cceomview/omlvu12593_f1/Output/OMLVU12593_F15.html)</span>

**Automated truck.** A standard 12-speed Volvo I-Shift has three main forward
gear ratios, two splitter settings and two ranges: 3 × 2 × 2 = 12. The computer
selects all three settings automatically, rather than the driver operating
separate switches.
<span class="sources">[Volvo I-Shift architecture](https://www.volvogroup.com/en/news-and-media/news/2010/nov/news-91020.html)</span>

</details>

## The automated manual

An [automated manual transmission](glossary.md#amt) (AMT) is essentially a conventional
[manual gearbox](glossary.md#manual-gearbox) in which clutch operation and gear selection
are performed automatically. Its internal mechanical components are largely the same as
those of a manual transmission, but electric, hydraulic or pneumatic actuators replace
the driver's operation of the clutch pedal and gear lever. As a result, the driver
generally has only **two pedals**: the accelerator and the brake.

An electronic control unit determines when to change gears based on factors such as
vehicle speed, engine speed, accelerator position and engine load.

During a typical gear change, the system reduces [engine torque](glossary.md#torque),
disengages the clutch, selects the next gear, re-engages the clutch and restores engine
torque. It can also adjust engine speed to facilitate gear engagement.

AMTs are particularly common in modern heavy-duty trucks, where automating gear changes
reduces driver workload and helps optimise fuel consumption.

- Compared with a **conventional manual transmission**, an AMT is easier to operate
  and can provide more consistent gear changes.
- Compared with a [torque converter](coupling.md#torque-converter) automatic transmission
  or a [dual-clutch transmission](#the-dual-clutch-gearbox) (DCT), a **single-clutch AMT**
  generally offers simpler mechanical construction, lower manufacturing costs and good
  mechanical efficiency.
- Its main disadvantage is that **power transmission is interrupted during gear changes**,
  which can make acceleration feel less continuous and gear changes less comfortable.
- **Low-speed manoeuvring** can also be less smooth, as the system must carefully
  control [clutch slip](coupling.md#the-friction-clutch).

<span class="sources">[Volvo on I-Shift controls](https://www.volvotrucks.in/content/volvo-trucks/india/en-in/trucks/features/i-shift) · [Volvo’s comparison of torque during a shift](https://www.volvotrucks.com/en-en/news-stories/stories/2016/oct/one-minute-ishift-dual-clutch.html)</span>

<figure>
<a class="image-link shift-photo" href="img/anatomy/truck-gearbox-amt.jpg" target="_blank" rel="noopener">
<img src="img/anatomy/truck-gearbox-amt.jpg" alt="A Volvo I-Shift gear-change unit removed from the gearbox, with three curved shift forks protruding from its housing.">
<svg viewBox="0 0 500 375" aria-hidden="true">
  <g stroke-linecap="round" stroke-linejoin="round" fill="none" >
    <path d="M209 348L184 302L193 270M269 348L259 310L236 281M323 348L367 315L380 276" stroke="var(--fine-ink)" stroke-width="6"/>
    <path d="M209 348L184 302L193 270M269 348L259 310L236 281M323 348L367 315L380 276" stroke="var(--fine-paper)" stroke-width="2.5"/>
  </g>
  <g fill="var(--fine-accent)" stroke="var(--fine-ink)" stroke-width="2"><circle cx="193" cy="270" r="6"/><circle cx="236" cy="281" r="6"/><circle cx="380" cy="276" r="6"/></g>
</svg>
<span>Shift forks</span>
</a>
<figcaption>The Volvo I-Shift unit that moves the shift forks. Photo by Panoha, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>, <a href="https://commons.wikimedia.org/wiki/File:I_shift_gear_change_unit.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

## The dual-clutch gearbox

We explained the dual-clutch mechanism in [Clutch and torque converter](coupling.md#dual-clutch).

A [dual-clutch transmission](glossary.md#dual-clutch-gearbox) (DCT) is mechanically similar
to two manual gearboxes combined into a single unit. It typically features **two concentric
input shafts**, with one passing through the hollow centre of the other.

Each input shaft is connected to its own clutch and serves a different set of gears,
generally odd-numbered gears on one shaft and even-numbered gears on the other.
Both sets of gears transmit power to a common [final drive](glossary.md#final-drive).

Like a conventional manual gearbox, most DCTs use [synchronisers](#synchronising-speeds)
and sliding sleeves to engage gears. However, these are operated automatically by actuators.

Because the two input shafts can rotate independently, two different gears can be
mechanically engaged simultaneously without locking the gearbox, provided their clutches
are not both fully engaged. This arrangement allows the **next gear to be selected in
advance** while the current gear is still transmitting power.

![The blue inner shaft runs through the hollow orange shaft. Clutch 1 is closed and drives third gear. Fourth is already connected to the output shaft, but clutch 2 is open.](img/dual-clutch-shafts.svg "Third gear drives the wheels. The output shaft turns the fourth-gear pair and the hollow shaft while clutch 2 stays open.")

## The sequential gearbox

A [sequential transmission](glossary.md#sequential-gearbox) is a gearbox in which gears
must be selected in a **predetermined order**. Unlike a conventional
[manual gearbox](#manual-gearbox) with an H-pattern gear lever, the driver cannot
directly select any desired gear.

Instead, moving the gear lever in one direction selects the next higher gear, while
moving it in the opposite direction selects the next lower gear. For example, shifting
from second to fourth requires passing through third gear.

In a typical mechanical sequential gearbox, gear selection is controlled by a rotating
component called a **selector drum**. Grooves machined into the drum guide the
[shift forks](#from-the-gear-lever-to-the-collar), which move the
[engagement sleeves](#selecting-a-gear) into the appropriate positions. Each movement
of the gear lever rotates the drum by a fixed amount, mechanically controlling the
disengagement of the current gear and the engagement of the next one.

Sequential gearboxes are particularly common in motorcycles and purpose-built racing cars.

- Their **main advantages** are fast and consistent gear selection, simple lever movements
  and a reduced risk of accidentally selecting the wrong gear.
- Their **main disadvantage** is the inability to skip gears directly, which makes them
  less flexible than conventional H-pattern manual gearboxes in everyday driving.

![Four gear pairs mesh between the input and output shafts. The left fork stays centred between first and second. As the drum turns, its curved groove moves the right fork and collar from third to fourth.](img/sequential-four-speed.svg "The right-hand collar releases third gear and locks fourth to the output shaft. The left fork stays put because its pin follows a straight section of the groove. Gold marks the pair carrying the drive.")

<figure>
<a class="image-link shift-photo" href="img/gearbox-sequential-aprilia.jpg" target="_blank" rel="noopener">
<img src="img/gearbox-sequential-aprilia.jpg" alt="The Aprilia RS 250 gearbox removed from its case, with two parallel rows of meshing gears on a workbench.">
<svg viewBox="0 0 500 481.6" aria-hidden="true">
  <g stroke-linecap="round" stroke-linejoin="round" fill="none" stroke-dasharray="12 8">
    <path d="M92 249L256 85M151 373L335 189" stroke="var(--fine-ink)" stroke-width="6"/>
    <path d="M92 249L256 85M151 373L335 189" stroke="var(--fine-paper)" stroke-width="2.5"/>
  </g>
  <g fill="var(--fine-accent)" stroke="var(--fine-ink)" stroke-width="2"></g>
</svg>
<span>Parallel shafts</span>
</a>
<figcaption>The removable sequential gearbox from an Aprilia RS 250 motorcycle. Photo by Helfer1982, <a href="https://creativecommons.org/licenses/by-sa/4.0/">CC BY-SA 4.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Kassettengetriebe_Aprilia_RS_250.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

## The automatic gearbox

At the heart of a conventional [automatic gearbox](glossary.md#automatic-gearbox) are
one or more [planetary gear sets](mechanical-basics.md#planetary-gears). Although they
may look complicated, their principle is simple: they can combine power from two
shafts into one, or split power from one shaft between two others.

By choosing which shaft to drive, which to take power from and which to hold still,
the same set of gears can produce several different gear ratios, including reverse.

An automatic gearbox uses clutches and brakes operated by oil pressure to switch
between these combinations. The clutches connect rotating parts, while the brakes
hold parts against the gearbox case. By connecting several planetary gear sets
together, engineers can obtain even more gear ratios without needing a separate
pair of gears for each one.

The engine normally drives the gearbox through a
[torque converter](coupling.md#fluid-coupling).
<span class="sources">[Toyota technical training on the torque converter, gear sets and oil valves](https://gt4.mwp.id.au/Toyota%20Manuals/Mechanics%20Training/Toyota%20-%20Automatic%20Transmissions%20-%2001%20Fundamentals%20of%20Automatic%20Transmissions.pdf#page=3)</span>

The illustration below shows how the combinations introduced in
[Basics](mechanical-basics.md#obtaining-fixed-gear-ratios) can be selected using
clutches and brakes:

- **Low gear.** The sun clutch closes and the ring brake holds the ring still.
- **Reduction.** The ring clutch closes and the sun brake holds the sun still.
- **Direct drive.** Both input clutches close, joining the sun and ring to the engine.
- **Reverse.** The sun clutch closes and the carrier brake holds the carrier still.

In the first three configurations, a clutch connects the carrier to the output shaft.
In reverse, the carrier is held still, so a different clutch connects the ring to
the output shaft. The connection diagram shows how the input and output connections
can be changed to obtain all the ratios from a single planetary set.

<div class="widget" data-widget="planetary-drive"></div>

<details><summary>How the output shaft connects to different gears</summary>

The gearbox has only one output shaft, even though the sun, ring and carrier
can each drive it. Hollow sleeves allow all three shafts to turn independently.
Each has its own output clutch, so the gearbox can connect any one of them
to the output drum. The illustration shows only the output clutches and the
brakes, not the clutches that select the input.

![Three upper-half cross-sections of an illustrative planetary gearbox. The carrier drives the output drum in low gear, the ring in reverse and the sun in overdrive. Each uses its own output clutch.](img/planetary-output-clutches.svg "Three possible output connections. The orange sun shaft runs inside the blue carrier sleeve, which in turn runs inside the grey ring sleeve.")

</details>

Unlike a single-clutch manual gearbox, a conventional automatic can change gear
while continuing to drive the wheels. Rather than disconnecting the engine and
selecting another pair of gears, it gradually transfers the load from one clutch
or brake to another. This is one reason automatic gear changes can feel so smooth.

<details><summary>What happens during a gear change</summary>

Select **Shift from Low to Direct** in the illustration above. In low gear, the
sun clutch is closed and the ring brake holds the ring still. To change into
direct drive, the sun clutch stays closed while oil pressure is gradually reduced
at the ring brake and increased at the ring clutch.

As the clutch begins to grip, its plates slip and take over the load from the brake.
Once the brake releases the ring, the clutch brings it up to the speed of the sun.
The engine slows down while the carrier continues turning at the same speed.
When the sun and ring reach the same speed, the clutch locks them together and the
gear ratio is 1:1.
<span class="sources">[Clutch pressure and torque transfer during an upshift](https://www.nature.com/articles/s41598-022-17413-7)</span>

</details>

Many modern automatic gearboxes have eight, nine or ten forward gears, compared
with five or six in a typical manual gearbox. More ratios allow smaller changes
in engine speed between gears, a wider range of ratios, or both.

<details><summary>How several planetary gear sets provide more ratios</summary>

The single planetary set in the illustration has a 30-tooth sun and a 90-tooth
ring. It can provide five forward ratios, from a 4:1 reduction to a 1:4 overdrive.
See [Basics](mechanical-basics.md#obtaining-fixed-gear-ratios) for how these ratios
are obtained. The buttons show input turns to output turns; a minus sign indicates
reverse rotation.

Connecting two sets in series allows their gear ratios to be multiplied. For
example, suppose the first set is in its 4:1 reduction and its carrier drives the
carrier of a second set. Hold the second sun still and take the output from the
second ring. The second set now provides a 3:4 overdrive.

The first set converts 12 input turns into 3 turns, and the second converts those
3 turns into 4. The combined ratio is therefore 3:1, an additional ratio between
4:1 and 4:3.

![One set turns 12 input turns into 3 output turns. A second set in overdrive turns those 3 turns into 4.](img/planetary-series.svg "With the same 12 input turns, the second set increases the output from 3 turns to 4.")

</details>

<details><summary>Why most automatics have only one reverse gear</summary>

The illustration shows two possible reverse ratios: a 3:1 reduction and a 1:3
overdrive. A reduction is much more useful for reversing a car, since it provides
more torque at low speed. Most passenger cars need only one reverse gear.
Manufacturers do not necessarily use every ratio that their gear sets could provide.

There are exceptions. The Mercedes-Benz 7G-Tronic uses a different reverse ratio
in Sport and Comfort modes, with less torque multiplication in Comfort mode.
Some Allison 4000 Series gearboxes for heavy vehicles have two reverse ratios,
allowing either very slow manoeuvring under load or faster reversing, depending
on the model.
<span class="sources">[Mercedes 722.9 technical information](https://midauto.com/automatic-transmissions/mercedes-benz/722-9-7g-tronic/722-9-technical-information) · [Allison 4000 Series specifications](https://www.allisontransmission.com/applications--products/products/4000-series)</span>

</details>

### The parking pawl

A [parking pawl](glossary.md#park-pawl) is a mechanical locking device found in most
automatic transmissions. When the driver selects the
[Park (P)](driving-basics.md#automatic-gear-selector) position, a small metal lever
called the parking pawl engages with a toothed wheel connected to the transmission's
output shaft. This prevents the output shaft from rotating and therefore prevents
the [driven wheels](holding.md#the-park-pawl) from turning normally, keeping the
vehicle stationary.

If the pawl is not immediately aligned with a gap between the teeth, a spring-loaded
mechanism maintains pressure on it until the output shaft rotates slightly and
engagement becomes possible. This explains why a vehicle may move a few centimetres
after the driver selects Park and releases the brake pedal.

Although the parking pawl is designed to hold the vehicle stationary, it is not
intended to stop a moving vehicle. Selecting Park while moving can cause severe
mechanical damage if engagement occurs. Furthermore, when parking on a slope, the
vehicle's weight can place considerable load on the pawl, making it difficult to
disengage. It is therefore preferable to apply the
[parking brake](holding.md#the-handbrake-and-spring-brakes) before releasing the
brake pedal, so that the vehicle is held by the brakes rather than relying solely on
the parking pawl.

![Two views of a parking pawl and the toothed parking gear on the output shaft. The pawl clears the teeth out of Park and rotates into a gap when Park is selected.](img/parking-pawl.svg "In Park, the pawl catches between two teeth and stops the output shaft from turning.")

### How the automatic chooses a gear

The rules that an automatic follows are called its [shift policy](glossary.md#shift-policy).

- **Light pedal, early shifts.** When driving gently, it changes up at low RPM to keep the engine
  slow, quiet and thrifty. With the pedal fully down, it can hold a gear longer to make more
  power available for acceleration.
- **Avoiding [gear hunting](glossary.md#gear-hunting).** The upshift and downshift
  thresholds are spaced apart.
  If an upshift drops the engine below the downshift threshold, the gearbox can change
  straight back down and repeat the cycle.
- **Kickdown.** Pressing the accelerator most of the way down makes the automatic drop one or more
  gears at once. A lower gear multiplies torque more and raises the engine RPM toward
  the range where it can make more power, so the car accelerates harder.
- **Hills.** On a climb, it avoids changing up into a gear that could not hold the speed: the
  higher gear would push too weakly, the car would slow, and the gearbox would have to change
  straight back down. When braking down a long hill, it can change down so that the engine helps
  to brake ([engine braking](engine.md#engine-braking)).
- **Starting gear.** Heavy trucks and tractors do not always start in first. First gear can push
  far harder than a light or flat start needs, and every gear skipped saves time, wear and fuel.
  They use the highest gear that can still pull away cleanly, which depends on the load and the
  slope.
- **Skipping gears.** A gearbox with many closely spaced gears can skip a gear if the engine
  can still pull after the larger drop in RPM. A lightly loaded truck might go straight from
  sixth to eighth.

Many automatic gearboxes coordinate the engine and clutches to smooth the change.

<details><summary>Why conventional automatic transmissions are more common than AMTs</summary>

An [automated manual transmission](#the-automated-manual) (AMT) is mechanically
simpler and generally costs less to manufacture. Conventional automatic transmissions
(ATs) are more common in passenger cars because they usually give a smoother,
more comfortable ride.

**During a gear change**, a single-clutch AMT briefly interrupts the flow of power
to the wheels. The brief dip in acceleration is especially noticeable when you
press the accelerator hard. A conventional AT can keep transmitting power as it
gradually releases one clutch or brake and applies another.

**At low speeds**, the [torque converter](coupling.md#torque-converter) lets the
car [creep](coupling.md#creep) without having to slip a friction clutch. That
makes it easier to move off smoothly on a slope, ease into a parking space or
inch forward in heavy traffic.

In passenger cars, these advantages often justify the extra mechanical complexity
and manufacturing cost. AMTs remain popular in heavy-duty trucks, where fuel
efficiency, operating costs and mechanical simplicity carry more weight.

</details>

## The powershift

The [manual gearboxes](#manual-gearbox) and [single-clutch AMTs](#the-automated-manual)
described earlier share a drawback. Both **briefly interrupt the flow of power**
to the wheels during a gear change. Most passenger cars can coast through that
short pause. Tractors and heavy construction equipment often work against
considerable resistance. When a tractor pulls a plough through heavy soil, even
a brief loss of pulling force can slow it considerably or bring it to a stop.

A [powershift transmission](glossary.md#powershift) can **change gear under load**
while the engine continues to drive the wheels. Where a manual gearbox uses a
single clutch and [sliding sleeves](#from-the-gear-lever-to-the-collar), a
powershift uses several hydraulically operated clutches to select different
paths for power through the gearbox.

These are typically [wet multi-plate clutches](other-couplings.md#wet-multi-plate-starting-clutch).
The plates run in oil, which carries away the heat they generate as they slip.
Hydraulic actuation makes it easy for a computer to control how firmly each
clutch grips. For a smooth shift, the computer gradually reduces the pressure
on one clutch as it builds up pressure on the next.
<span class="sources">[Case powershift clutch control](https://patents.google.com/patent/US6205875B1/en)</span>

<span id="can-the-tractor-keep-pulling-across-a-range-change"></span>

### Partial and full powershift

A powershift gearbox may have several [ranges](#ranges-and-splitters), each with
several speed steps. The difference between a partial and a full powershift is
whether the tractor can keep pulling when it changes ranges. Suppose the ranges
are labelled A, B, C and D, with four speed steps numbered 1 to 4 in each range.

- A **partial powershift** (also called a semi-powershift) lets the tractor
  shift under load within a range, but changing ranges interrupts the drive.
  The tractor can keep pulling from A3 to A4, but briefly loses drive when
  changing from A4 to B1.
- A **full powershift** lets the tractor shift under load through all its
  forward gears, including the change from A4 to B1.

<span class="sources">[Farmers Weekly on full and semi-powershifts](https://www.fwi.co.uk/machinery/tractors/understanding-cvt-and-powershift-transmissions-when-buying-a-tractor)</span>

<details id="how-eight-clutches-give-sixteen-gears"><summary>How eight clutches give sixteen gears</summary>

In this example, the engine drives two sets of gears in series. One of four
clutches selects a speed step (1 to 4). One of four more selects a **range**
(A to D). The two [ratios](glossary.md#gear-ratio) multiply. Each range gives the tractor another
set of four speeds, so four steps and four ranges give **16 forward gears**.
<span class="sources">[Tractor powershift with four steps and four ranges, table 3](https://patents.google.com/patent/US5117702A/en)</span>

<div class="widget" data-widget="powershift-ranges"></div>

</details>

## The CVT: no steps at all

A **continuously variable transmission** ([CVT](glossary.md#cvt)) is a transmission that can continuously adjust
its gear ratio within a defined range, rather than switching between a fixed number of gear
ratios. This allows the transmission to adjust the relationship between engine speed and
wheel speed without performing conventional gear changes.

### The belt CVT

The most common type of CVT in passenger cars uses two variable-diameter pulleys connected
by a metal belt or chain. Each pulley consists of two cone-shaped halves that can move
closer together or further apart. When the two halves move closer together, the belt is
forced outwards, increasing the **effective diameter** of the pulley. Conversely, when the
halves move apart, the belt moves towards the centre, reducing its effective diameter.

By simultaneously increasing the effective diameter of one pulley and decreasing that of
the other, the transmission continuously varies its ratio. When the input pulley has a
small effective diameter and the output pulley has a large effective diameter, the
transmission provides a large speed reduction and torque multiplication, equivalent to a
low gear. Reversing this arrangement produces a higher transmission ratio in the sense of a
higher gear. An electronic control unit typically regulates hydraulic pressure to adjust
the pulleys and maintain sufficient clamping force to prevent the belt or chain from
slipping.

Compared with conventional transmissions, a CVT provides smooth acceleration without
interruptions caused by gear changes. It also allows the engine to operate at a rotational
speed that is particularly favourable for fuel efficiency or power output, independently of
vehicle speed within the available ratio range. However, the friction between the belt and
pulleys and the hydraulic pressure required to maintain clamping force introduce energy
losses. Belt-driven CVTs also have practical torque limitations, and their ability to
maintain a constant engine speed during acceleration can feel unusual to drivers accustomed
to conventional gear changes.
<span class="sources">[SAE on clamping force and energy losses in a pushbelt CVT](https://saemobilus.sae.org/articles/innovative-self-optimising-clamping-force-strategy-pushbelt-cvt-2009-01-1537)</span>

<div class="widget" data-widget="belt-cvt"></div>

<details><summary>What sets the ratio?</summary>

In a car like the Nissan Juke, the transmission computer chooses a ratio based on road
speed and how far you press the accelerator. On many scooters, it happens mechanically.
As the engine spins faster, small weights roll outwards along ramps and push the engine
pulley halves together. A spring on the other pulley pushes back. The belt settles
where those forces balance.
<span class="sources">[Nissan Juke service manual, shift control, TM-95](https://www.nicoclub.com/service-manual?fsm_download=Juke%2F2012%2FTM.pdf#page=95) · [Polini on scooter variators](https://www.polini.com/en/technical-area/transmission/)</span>

</details>

<div class="figure-row">
<figure>
<a class="image-link shift-photo transmission-photo" href="img/cvt-pulley.jpg" target="_blank" rel="noopener">
<img src="img/cvt-pulley.jpg" width="303" height="417" alt="A notched belt between two smooth metal pulley faces. The shaft runs left to right through the gap below the belt.">
<svg viewBox="0 0 360 495.45" aria-hidden="true">
  <g fill="none" stroke-linecap="round" stroke-linejoin="round">
    <path d="M154 22V94M142 82L154 96L166 82M156 471V401M144 413L156 399L168 413" stroke="var(--fine-ink)" stroke-width="6"/>
    <path d="M154 22V94M142 82L154 96L166 82M156 471V401M144 413L156 399L168 413" stroke="var(--fine-paper)" stroke-width="2.5"/>
  </g>
</svg>
Belt between the cones
</a>
<figcaption>Here the shaft runs sideways. The two discs on either side of the belt are the upper and lower cones in the drawing. <a href="https://commons.wikimedia.org/wiki/File:CVT-Fliehkraft.JPG">Thomas Ihle</a>, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>.</figcaption>
</figure>
<figure>
<a class="image-link shift-photo transmission-photo" href="img/cvt-van-doorne.jpg" target="_blank" rel="noopener">
<img src="img/cvt-van-doorne.jpg" width="2048" height="1365" alt="Two wide black belts running between pairs of silver pulley halves at the rear of a racing car.">
<svg viewBox="0 0 360 239.94" aria-hidden="true">
  <g fill="none" stroke-linecap="round" stroke-linejoin="round">
    <path d="M346 120L300 139L269 165M273 152L269 165L282 163" stroke="var(--fine-ink)" stroke-width="6"/>
    <path d="M346 120L300 139L269 165M273 152L269 165L282 163" stroke="var(--fine-paper)" stroke-width="2.5"/>
  </g>
</svg>
Belt deep in the groove
</a>
<figcaption>Look at the lower right pulley. The belt sits deep in the groove, leaving much of the sloping face exposed. <a href="https://commons.wikimedia.org/wiki/File:Van_Doorne_transmission.jpg">Mark van Seeters</a>, <a href="https://creativecommons.org/licenses/by/2.0/">CC BY 2.0</a>.</figcaption>
</figure>
</div>

Scooters often use rubber belts. Some cars use a steel **pushbelt** instead. Hundreds
of small steel pieces ride on flexible steel bands. Each piece pushes the next one
along as the belt travels between the pulleys.
<span class="sources">[Bosch on steel pushbelts](https://www.bosch-mobility.com/en/solutions/transmission-technology/pushbelt/)</span>

<div class="figure-row">
<figure>
<a class="image-link shift-photo transmission-photo" href="img/cvt-scooter.jpg" target="_blank" rel="noopener">
<img src="img/cvt-scooter.jpg" width="649" height="487" alt="The open transmission of a scooter with a dark rubber belt around the engine pulley at left and driven pulley by the rear wheel at right.">
<svg viewBox="0 0 360 270.14" aria-hidden="true">
  <g fill="none" stroke-linecap="round" stroke-linejoin="round">
    <path d="M146 46V98M138 90L146 98L154 90M146 229V187M138 195L146 187L154 195" stroke="var(--fine-ink)" stroke-width="6"/>
    <path d="M146 46V98M138 90L146 98L154 90M146 229V187M138 195L146 187L154 195" stroke="var(--fine-paper)" stroke-width="2.5"/>
  </g>
</svg>
Two runs of one belt
</a>
<figcaption>A scooter CVT with the cover off. Photo by Hpridal, public domain. <a href="https://commons.wikimedia.org/wiki/File:Skutr_variator.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

<figure>
<a class="image-link shift-photo transmission-photo" href="img/cvt-toyota-cutaway.jpg" target="_blank" rel="noopener">
<img src="img/cvt-toyota-cutaway.jpg" width="875" height="1805" alt="A cutaway Toyota CVT showing a metal belt between two shiny pulley halves near the top of the unit.">
<svg viewBox="0 0 360 742.63" aria-hidden="true">
  <g fill="none" stroke-linecap="round" stroke-linejoin="round">
    <path d="M38 300H123M111 288L123 300L111 312M279 300H185M197 288L185 300L197 312" stroke="var(--fine-ink)" stroke-width="6"/>
    <path d="M38 300H123M111 288L123 300L111 312M279 300H185M197 288L185 300L197 312" stroke="var(--fine-paper)" stroke-width="2.5"/>
  </g>
</svg>
Steel belt
</a>
<figcaption>A Toyota Super CVT-i cutaway. The label points to the metal belt. Photo by Hatsukari715, cropped by Lord van Tasm, public domain. <a href="https://commons.wikimedia.org/wiki/File:Toyota_Super_CVT-i_01_(cropped).JPG">Wikimedia Commons</a>.</figcaption>
</figure>
</div>

<details><summary>How does a belt CVT go into reverse?</summary>

A conventional belt-driven CVT can continuously vary its transmission ratio but cannot reverse its direction of rotation by adjusting the pulleys alone. A separate reversing mechanism is therefore required, typically consisting of a planetary gearset combined with hydraulically operated friction clutches and brakes. This mechanism allows the transmission to select forward, neutral or reverse independently of the pulley ratio.

Although conventional gears with an idler gear could achieve the same result, a planetary gearset offers a particularly compact arrangement, with its input and output sharing the same axis. Selecting forward or reverse simply requires operating friction clutches or brakes, allowing smooth engagement and easy automation using the hydraulic and electronic control systems already present in the CVT.

<span class="sources">[Diagram of a forward/reverse selector, TM-77](https://www.nicoclub.com/service-manual?fsm_download=Juke%2F2012%2FTM.pdf#page=77)</span>

</details>

<details><summary>What other kinds of CVT are there?</summary>

Some CVTs also use a separate gear to pull away or several gears to cover different
speed ranges.
<span class="sources">[Toyota on the launch gear in its Direct Shift-CVT](https://global.toyota/en/mobility/tnga/powertrain2018/cvt/)</span>

- A **chain CVT** uses a steel chain between two variable-width pulleys. The chain
  rides higher or lower just like the belt in the drawing.
- A **toroidal CVT** has rollers between two curved discs. Tilting the rollers moves
  their contact points to different radii on the discs, changing the ratio.
- **Hydrostatic** drives vary oil flow. **Power-split** designs combine gears with
  a hydraulic drive or an electric motor-generator, as the examples below show.

<span class="sources">[Subaru on its chain CVT](https://www.subaru.com/vehicles/compare-ascent-vs-forester.html) · [Nissan on the toroidal EXTROID CVT](https://www.nissan-global.com/PDF/tcvt_e.pdf#page=4)</span>

</details>

### Hydrostatic transmission (HST)

A [hydrostatic transmission](glossary.md#hydrostatic-drive) (HST) transmits power through
pressurized hydraulic fluid rather than directly through mechanical gears or belts. The engine
drives a hydraulic pump, which circulates fluid through a hydraulic motor. The motor converts
this hydraulic energy back into rotational mechanical energy to drive the wheels.

Unlike the driver of a conventional car, the operator typically has two independent controls.

- The **engine throttle** is a pedal or hand lever that controls engine speed.
- The **transmission control** is a pedal or hand lever that controls the transmission ratio
  and the direction of travel.

On a tractor, for example, the operator can set a constant engine speed with the hand throttle
and then control the tractor's travel speed with the HST pedal. Pressing the pedal farther
increases travel speed without requiring a change in engine speed. Depending on the design,
the operator selects forward or reverse using two separate pedals, opposite ends of a single
rocking pedal, or a hand lever.

The transmission control adjusts the **displacement** of the hydraulic pump (the volume of
fluid it delivers per revolution). At a given engine speed, increasing the displacement
increases the flow of fluid and therefore the rotational speed of the hydraulic motor.
Reversing the flow reverses the motor's direction of rotation. When the transmission control
returns to neutral, the pump displacement drops to zero, allowing the engine to continue
running without driving the wheels.
<span class="sources">[Danfoss on hydrostatic drive](https://assets.danfoss.com/documents/latest/50061/AX152886481277en-000101.pdf#page=8)</span>

Many hydrostatic tractors also have a range selector (for example, low, medium, or high)
that selects a mechanical reduction ratio. Within each range, the operator can adjust
travel speed continuously without changing gears.
<span class="sources">[Mahindra 1626 operator's manual, speed ratio control pedal and range shift lever](https://www.mahindrausa.com/wp-content/uploads/2024/03/1626-Operator-Manual_compressed-compressed.pdf)</span>

Hydrostatic transmissions are particularly common in compact tractors, wheel loaders, and
other machinery that requires precise speed control and frequent shifts between forward and
reverse. They provide smooth acceleration, excellent low-speed maneuverability, and the
ability to vary travel speed independently of engine speed. However, friction and internal
fluid leakage cause energy losses and generate heat, making hydrostatic transmissions
generally less suitable for vehicles traveling at high speeds over long distances.

<div class="widget" data-widget="hydrostatic"></div>

<details><summary>How does the hydraulic pump vary its displacement?</summary>

A common design uses an **axial-piston pump**. Several pistons sit in a circle inside a
rotating cylinder block. As the block rotates, the pistons slide back and forth against
an inclined plate called a **swashplate**, alternately drawing in and expelling hydraulic
fluid.

Changing the angle of the swashplate changes the distance each piston travels and therefore
the volume of fluid the pump delivers per revolution.

- Increasing the angle increases the pump displacement.
- Setting the angle to zero reduces the pump displacement to zero.
- Tilting the swashplate in the opposite direction reverses the fluid flow.

The transmission pedal or lever controls this angle, either mechanically or through a
hydraulic or electronic control system.

Some hydrostatic transmissions also use a variable-displacement hydraulic motor to provide
a wider range of transmission ratios.

</details>

<details><summary>How does the oil circulate between the pump and motor?</summary>

In a typical closed-loop hydrostatic transmission, two hydraulic lines connect the pump
and motor. Fluid travels from the pump to the motor through one line and returns to the
pump through the other.

Each cylinder in an axial-piston pump or motor has a single opening at its base. The
rotating cylinder block rests against a stationary **valve plate** containing two
crescent-shaped openings, each connected to one of the hydraulic lines.

As the cylinder block rotates, each cylinder opening alternately lines up with the two
openings in the valve plate. Fluid can therefore enter and leave through the same cylinder
opening at different stages of the rotation, much like water entering and leaving a
syringe through its tip.

When the flow reverses, the high-pressure and return lines exchange roles.

In practice, a supplementary hydraulic circuit usually replenishes fluid lost through
internal leakage and helps maintain cooling and lubrication.

</details>

<details><summary>How does hydraulic pressure make the motor rotate?</summary>

An axial-piston hydraulic motor operates on essentially the opposite principle to an
axial-piston pump.

Pressurized fluid enters the cylinders and pushes their pistons against an inclined
swashplate. Because the plate is inclined, its reaction force has a sideways component
that produces [torque](glossary.md#torque) on the cylinder block.

Think of pushing down on a bicycle pedal. When the pedal is ahead of the crank's center,
a straight downward push turns the crank.

The cylinder block turns the output shaft attached to it. As the pistons continue around
the swashplate, the plate pushes them back into their cylinders, expelling fluid through
the return line.

Several pistons operate at different stages of this cycle, producing continuous rotation.
<span class="sources">[VŠB Technical University of Ostrava on axial piston motors, figure 5.28](https://www.fs.vsb.cz/export/sites/fs/338/.content/galerie-souboru/Fluid-Mechanism_Hydraulic-Mechanism.pdf#page=97)</span>

For a given motor displacement, two factors determine the motor's speed and torque.

- **Fluid flow** determines how fast the motor rotates.
- The **pressure difference** between the two hydraulic lines determines how much torque
  the motor produces.

</details>

<details><summary>How does a hydrostatic transmission multiply torque?</summary>

Like a conventional gearbox, a hydrostatic transmission can trade rotational speed for
torque.

Reducing the pump displacement reduces the motor's rotational speed relative to the
engine speed. It also reduces the engine torque required to produce a given output torque.

Consider an ideal hydrostatic transmission with a fixed-displacement motor and a maximum
pump displacement equal to the motor displacement.

| Pump speed | Pump displacement | Motor speed | Input torque | Output torque |
| ---------: | ----------------: | ----------: | -----------: | ------------: |
|  2,000 rpm |              100% |   2,000 rpm |       80 N·m |        80 N·m |
|  2,000 rpm |               50% |   1,000 rpm |       40 N·m |        80 N·m |
|  2,000 rpm |               25% |     500 rpm |       20 N·m |        80 N·m |

At 25% displacement, the motor turns at a quarter of the pump's speed, and the
transmission multiplies the input torque by four. This is comparable to selecting a
lower gear in a conventional gearbox.

In practice, energy losses reduce the actual torque multiplication, and the maximum
hydraulic pressure the system can sustain limits the output torque.

</details>

<details><summary>What happens if the vehicle cannot move?</summary>

If an obstacle blocks the vehicle and the wheels can't turn, pressing the HST pedal
makes the pump try to circulate oil through a motor that can't rotate. Because the oil
is nearly incompressible, pressure rises rapidly on the pump's outlet side. The growing
pressure difference increases both the torque the motor produces and the load on the
engine.

A **pressure relief valve** can protect the transmission by letting oil bypass the
motor at a preset pressure. Forcing oil through the valve converts much of the power
driving the pump into heat. Some transmissions automatically reduce pump displacement
to limit pressure and heat buildup. Others also adjust displacement to keep the engine
from stalling.
<span class="sources">[Danfoss on pressure controls](https://assets.danfoss.com/documents/latest/284995/BC152886483346en-000202.pdf#page=12) · [Danfoss on pump power control](https://assets.danfoss.com/documents/latest/436737/BC392357424228en-000301.pdf#page=40)</span>

**Easing off the pedal can help if the engine is struggling.** Reducing pump
displacement increases torque multiplication, so the engine needs less torque to
produce the same torque at the motor. If the motor is already delivering the maximum
torque allowed by the pressure limit, easing off won't increase it further.

With a separate engine throttle, pressing the HST pedal farther is more like selecting
a higher gear than asking the engine for more power.

</details>

<details><summary>How is an HST different from a torque converter?</summary>

Although both devices transmit power through fluid, they operate on fundamentally
different principles.

A [torque converter](glossary.md#torque-converter) transfers power through fluid
circulating between an impeller and a turbine. Its speed ratio depends on operating
conditions, particularly the load on its output. It cannot independently select a
transmission ratio or reverse the direction of rotation, which is why it's usually
paired with a gearbox.

A hydrostatic transmission uses a positive-displacement pump and motor. By controlling
the pump displacement, the operator can deliberately vary the transmission ratio,
reverse the direction of rotation, and stop driving the wheels while the engine
continues running.

An HST can therefore perform the functions of a [clutch](glossary.md#clutch), a
continuously variable gearbox, and a reversing mechanism without requiring separate
devices for these functions. Some vehicles nevertheless retain a mechanical clutch
to disconnect the engine from the transmission.
<span class="sources">[Mahindra 1626 operator's manual, hydrostatic drive clutch](https://www.mahindrausa.com/wp-content/uploads/2024/03/1626-Operator-Manual_compressed-compressed.pdf#page=43)</span>

</details>

### The tractor's power-split CVT

When a tractor reaches thicker grass, the driver may want to slow down while the mower
keeps spinning at the same speed. A **power-split CVT** (also called a **hydromechanical
CVT**) lets the tractor change ground speed while the engine and [PTO](glossary.md#pto)
hold steady.

The engine's power splits into two paths that meet at a [planetary gear set](mechanical-basics.md#planetary-gears).
In one arrangement, the mechanical gears drive the **ring**, while a
[hydrostatic transmission](#hydrostatic-transmission-hst) drives the **sun**.
The **planet carrier** drives the wheels through the final drive.
<span class="sources">[Two power paths in a tractor CVT, second range](https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0308493)</span>

Within each range, the ring turns at a fixed speed as long as engine speed stays
constant. Shifting to a higher range makes the ring turn faster. The carrier's speed is a
weighted average of the ring and sun speeds, with the weights set by their tooth counts.
Speeding up the sun in the same direction as the ring makes the carrier turn faster
without a gear change.

<div class="widget" data-widget="planetary-drive" data-layout="split"></div>

The more power goes through the gears directly, the less passes through the hydraulic
system, where conversion losses are higher. Many tractor CVTs switch mechanical ranges
to keep those losses low from field speeds to road speeds. The extra gears, clutches,
and controls add to the cost of building and repairing the transmission.

### The hybrid e-CVT

Like a tractor's power-split CVT, a hybrid power-split e-CVT uses a [planetary gear set](mechanical-basics.md#planetary-gears) to connect a mechanical power path with a continuously variable one. Instead of a hydrostatic system, it uses an electrical system. In a common arrangement, the engine drives the carrier, the ring is connected to the wheels through reduction gears, and a motor-generator controls the sun speed. Varying the sun speed changes the relationship between engine and road speed without physically changing gears.

The system combines a petrol engine with two electric motor-generators, both capable of producing mechanical power or generating electricity. The first (MG1) is connected to the sun gear of the planetary gearset and primarily controls the effective transmission ratio. By resisting the rotation of the sun gear while it is turning, it can also generate electricity from the engine's power. The second (MG2) is mechanically connected to the transmission output and primarily drives the wheels or recovers energy during braking. (Unlike petrol engines, electric motors can produce torque from a standstill, rotate in either direction and stop producing torque while continuing to rotate, allowing them to remain permanently connected without requiring a clutch.)

As with a tractor's power-split CVT, some of the engine's power can reach the wheels directly through a mechanical path, while another portion follows an alternative path (in this case, being converted into electrical power by MG1 and back into mechanical power by MG2). Unlike conventional CVTs, this system requires neither variable-diameter pulleys nor a hydrostatic transmission. The details of how the petrol engine, motor-generators and battery work together will be explained in the hybrid vehicles section of this guide.

## Comparison

| Transmission | Typical applications | How the ratio changes |
| --- | --- | --- |
| [Manual (MT)](#manual-gearbox) | Cars, vans, older trucks and tractors | The driver disengages the clutch and selects another gear, briefly interrupting power transmission. |
| [Automated manual (AMT)](#the-automated-manual) | Heavy-duty trucks, some cars | The computer performs the gear change, briefly interrupting power transmission. |
| [Dual-clutch (DCT)](#the-dual-clutch-gearbox) | Passenger and sports cars | One clutch takes over from the other, with little or no interruption in power transmission. |
| [Sequential](#the-sequential-gearbox) | Racing cars, motorcycles | Gears are selected in order, typically with a very brief interruption in power transmission. |
| [Conventional automatic (AT)](#the-automatic-gearbox) | Cars, vans, buses and vocational trucks | Internal clutches and brakes change the gear ratio while maintaining power transmission during most shifts. |
| [Powershift](#the-powershift) | Tractors, construction machinery | Internal friction clutches change the gear ratio under load. |
| [Belt CVT](#the-belt-cvt) | Cars, scooters | Variable-diameter pulleys continuously adjust the transmission ratio. |
| [Hydrostatic (HST)](#hydrostatic-transmission-hst) | Compact tractors, ride-on mowers | Hydraulic pump displacement controls speed and direction. |
| [Hydromechanical power-split CVT](#the-tractors-power-split-cvt) | Agricultural tractors | A variable hydraulic path combined with a mechanical path continuously adjusts the transmission ratio. |
| [Power-split e-CVT](#the-hybrid-e-cvt) | Hybrid cars such as the Prius | Motor-generator speed control continuously adjusts the effective transmission ratio. |

These categories are not necessarily mutually exclusive. **Sequential** describes a gear
selection method, **powershift** describes the ability to change gears under load, and
**CVT** describes the ability to vary the transmission ratio continuously. They do not all
describe the same aspect of transmission design.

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

## Gallery

<figure>
<a class="image-link shift-photo transmission-photo" href="img/gearbox-cutaway-manual.jpg" target="_blank" rel="noopener">
<img src="img/gearbox-cutaway-manual.jpg" alt="A manual car gearbox cut open, showing pairs of gears of different sizes stacked along parallel shafts">
<svg viewBox="0 0 360 239.4" aria-hidden="true">
  <g fill="none" stroke-linecap="round" stroke-linejoin="round" stroke-dasharray="10 7">
    <path d="M114 79L303 99M121 153L296 172" stroke="var(--fine-ink)" stroke-width="6"/>
    <path d="M114 79L303 99M121 153L296 172" stroke="var(--fine-paper)" stroke-width="2.5"/>
  </g>
</svg>
Parallel shafts
</a>
<figcaption>A cutaway Porsche manual gearbox. Photo by BerndB, brightened on <a href="https://commons.wikimedia.org/wiki/File:Porsche-gearbox-cutaway.jpg">Wikimedia Commons</a> by Geek3, <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a>.</figcaption>
</figure>

## Related

- [Gearbox and shifting](gearbox.md): how a gear is chosen, and what happens during a change.
- [Clutch and torque converter](coupling.md): what slips while the vehicle pulls away.
- [Electric and hybrid vehicles](electric-and-hybrid.md): when an electric motor can drive the wheels.
- [The engine](engine.md): the torque the gears multiply.
- [Glossary](glossary.md): every term on this page.
