[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Illustration gallery

Each pair shows the same settings, screen size and theme. Open either image at full size to inspect the labels and controls. These screenshots show layout changes. See the [illustration review](illustration-review.md#weight-transfer-and-rollover) for the Weight transfer checks and [pending illustrations](#pending-illustrations) for the rest of the guide.

## Weight transfer and rollover

<!-- Compared: weight-transfer.md Widget `weight-transfer` -->

**Weight transfer · Ready for human review** · [Try the live example](weight-transfer.md#why-weight-moves)

The new labels name the axle or side that gains load. On a phone, the sliders now span the panel and the equation fits on three lines. The taller panel takes more scrolling.

Captured in Chromium 156.0.8078.79 from [before (b33f007)](https://github.com/leaukojo/carlito/commit/b33f007a460686b6338e760e040155684dba9638) and [after (9a0ded5)](https://github.com/leaukojo/carlito/commit/9a0ded58834ff7366989c4b5f35135067add11d6). Each crop ends at the widget border.

### Braking

1440 × 900 · Light · 8 m/s²

<div class="review-pair">
  <a href="img/review/weight-b33f007-brake.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="891" src="img/review/weight-b33f007-brake.webp" alt="Braking shifts 1,600 N to the front. Open full size."></a>
  <a href="img/review/weight-9a0ded5-brake.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="837" src="img/review/weight-9a0ded5-brake.webp" alt="Braking shifts 1,600 N to the front. Open full size."></a>
</div>

### Acceleration

390 × 844 · Light · 8 m/s²

<div class="review-pair">
  <a href="img/review/weight-b33f007-drive.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="358" height="666" src="img/review/weight-b33f007-drive.webp" alt="Acceleration shifts 1,600 N to the rear. Open full size."></a>
  <a href="img/review/weight-9a0ded5-drive.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="358" height="991" src="img/review/weight-9a0ded5-drive.webp" alt="Acceleration shifts 1,600 N to the rear. Open full size."></a>
</div>

### Cornering

390 × 844 · Dark · 12 m/s²

<div class="review-pair">
  <a href="img/review/weight-b33f007-corner.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="358" height="666" src="img/review/weight-b33f007-corner.webp" alt="Turning left shifts 3,750 N to the outside. Open full size."></a>
  <a href="img/review/weight-9a0ded5-corner.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="358" height="991" src="img/review/weight-9a0ded5-corner.webp" alt="Turning left shifts 3,750 N to the outside. Open full size."></a>
</div>

### Wheel lift and rollover

<!-- Compared: weight-transfer.md Widget `rollover` -->

**Rollover · Ready for human review** · [Try the rollover widget](weight-transfer.md#wheel-lift-and-rollover)

Watch the dot where the dashed line meets the road. In the sliding car it stays between the wheels. In the tipping truck it moves beyond the outside wheel. The scale below the loads shows how much of the requested acceleration the tyres can deliver.

Captured in Chromium 156.0.8078.79 from [before (19505bf)](https://github.com/leaukojo/carlito/commit/19505bfa99c8a4ce819191d78afe928155c81ddc) and [after (3caa347)](https://github.com/leaukojo/carlito/commit/3caa3477c437c26ae6434f28e78e969897ac3f54). The wider phone sliders and separate labels make the panel taller.

**Car holds** · 1440 × 900 · Light · 8 m/s²

<div class="review-pair">
  <a href="img/review/rollover-19505bf-car.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="884" src="img/review/rollover-19505bf-car.webp" alt="The inside wheels carry 25% of the weight. Open full size."></a>
  <a href="img/review/rollover-3caa347-car.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="923" src="img/review/rollover-3caa347-car.webp" alt="The inside wheels carry 25% of the weight. Open full size."></a>
</div>

**Car slides** · 390 × 844 · Light · 12 m/s² requested

<div class="review-pair">
  <a href="img/review/rollover-19505bf-slide.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="358" height="683" src="img/review/rollover-19505bf-slide.webp" alt="Grip limits the car to 9.8 m/s². Open full size."></a>
  <a href="img/review/rollover-3caa347-slide.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="358" height="1012" src="img/review/rollover-3caa347-slide.webp" alt="Grip limits the car to 9.8 m/s². Open full size."></a>
</div>

**Loaded truck tips** · 390 × 844 · Dark · 8 m/s²

<div class="review-pair">
  <a href="img/review/rollover-19505bf-truck.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="358" height="683" src="img/review/rollover-19505bf-truck.webp" alt="The inside wheels lift and the outside wheels carry the full load. Open full size."></a>
  <a href="img/review/rollover-3caa347-truck.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="358" height="1012" src="img/review/rollover-3caa347-truck.webp" alt="The inside wheels lift and the outside wheels carry the full load. Open full size."></a>
</div>

### Coach tilt table

<!-- Compared: weight-transfer.md `img/coach-tilt-table.jpg` -->

**Coach photo · Ready for human review** · [Open the coach figure](weight-transfer.md#coach-tilt-table)

The photo hides the tyre contact points. The separate plan shows the pivot line through the downhill tyres, with the front of the coach at the bottom.

Photo by Rich Webb, CC BY 2.0, <a href="https://commons.wikimedia.org/wiki/File:Wahl_Coaches_coach_(MAN_SR_280)_on_the_MoD_Hurn_tilt_table%2C_31_March_1982.jpg">Wikimedia Commons</a>.

Chromium 156.0.8078.79 · 1440 × 900 · Light · [Before (5857e0f)](https://github.com/leaukojo/carlito/commit/5857e0f0d4dc4b7001edbb787b39294f2ea7de33) · [After (f03e958)](https://github.com/leaukojo/carlito/commit/f03e958a16891a72636a6659e9dd4f7a747cdf41)

<div class="review-pair">
  <a href="img/review/coach-5857e0f.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="320" src="img/review/coach-5857e0f.webp" alt="Coach leaning on the tilt table with the credit underneath. Open full size."></a>
  <a href="img/review/coach-f03e958.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="356" src="img/review/coach-f03e958.webp" alt="The same coach beside a diagram of the downhill pivot line. Open full size."></a>
</div>

## Forces on a vehicle

<!-- Compared: forces.md Widget `forces` -->

**Forces · Ready for human review** · [Try the live widget](forces.md) · [See the checks](illustration-review.md#forces-on-a-vehicle)

The car travels at 60 km/h with 30% throttle on dry asphalt. Each view sets its own scale from the longest visible arrow. With the wheels straight, the top bar represents 500 N and the side bar 5 kN. Look again after steering. The top bar now represents 5 kN too.

On phones the top view opens first. Choose **Both** to compare. The sliders stay in place while the car turns and brakes. Larger controls and the force list make the panel taller.

Chromium 156.0.8078.79 · Reduced motion · [Before (7b1cddb)](https://github.com/leaukojo/carlito/commit/7b1cddb01bdd250d0f5f57607753fa5d7e9243d9) · [After (c82bdf1)](https://github.com/leaukojo/carlito/commit/c82bdf1591379b7df47d71ced58c8da4b77bfbbc)

### Straight ahead

1440 × 900 · Light · Straight steering and no brake

<div class="review-pair">
  <a href="img/review/forces-7b1cddb-straight.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="866" src="img/review/forces-7b1cddb-straight.webp" alt="Both views and the original controls. Straight steering and no brake. Open full size."></a>
  <a href="img/review/forces-c82bdf1-straight.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="1423" src="img/review/forces-c82bdf1-straight.webp" alt="Two labelled scales above the car. Straight steering and no brake. Open full size."></a>
</div>

### Steering right

390 × 844 · Light · 20% right and no brake

<div class="review-pair">
  <a href="img/review/forces-7b1cddb-turn.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="358" height="1700" src="img/review/forces-7b1cddb-turn.webp" alt="Both views and the original controls. 20% right and no brake. Open full size."></a>
  <a href="img/review/forces-c82bdf1-turn.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="358" height="2155" src="img/review/forces-c82bdf1-turn.webp" alt="Top view and full-width sliders. 20% right and no brake. Open full size."></a>
</div>

### Braking in the bend

320 × 844 · Dark · 20% right and 50% brake

<div class="review-pair">
  <a href="img/review/forces-7b1cddb-brake.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="1825" src="img/review/forces-7b1cddb-brake.webp" alt="Both views and the original controls. 20% right and 50% brake. Open full size."></a>
  <a href="img/review/forces-c82bdf1-brake.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="2119" src="img/review/forces-c82bdf1-brake.webp" alt="Top view and full-width sliders. 20% right and 50% brake. Open full size."></a>
</div>

## The timing drive

<!-- Compared: engine.md Widget `timing-drive` -->

**Timing drive · Ready for human review** · [Try the live widget](engine.md#the-timing-drive) · [See the checks](illustration-review.md#the-engine)

Follow the marks on the two pulleys. When the crankshaft mark returns to the top after one turn, the camshaft mark points down. After two turns both marks point up again. The dot travels with the belt.

The four buttons jump to the start of each stroke. The wider phone slider sits below the drawing and the panel takes more vertical space.

Chromium 156.0.8078.79 · Reduced motion · [Before (65967c5)](https://github.com/leaukojo/carlito/commit/65967c507cc847eea1d8259e9ee3f52b3aa73a29) · [After (1d229ab)](https://github.com/leaukojo/carlito/commit/1d229abb3c35915aa652a098350ac3fc100e9bcb)

### Intake

1440 × 900 · Light · Crankshaft 90° · Camshaft 45°

<div class="review-pair">
  <a href="img/review/timing-65967c5-90.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="586" src="img/review/timing-65967c5-90.webp" alt="Slider above the drawing. The cam pushes the inlet valve open. Open full size."></a>
  <a href="img/review/timing-1d229ab-90.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="613" src="img/review/timing-1d229ab-90.webp" alt="Stroke buttons and slider below the drawing. The cam pushes the inlet valve open. Open full size."></a>
</div>

### One crankshaft turn

390 × 844 · Light · Crankshaft 360° · Camshaft 180°

<div class="review-pair">
  <a href="img/review/timing-65967c5-360.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="358" height="388" src="img/review/timing-65967c5-360.webp" alt="Slider above the drawing. The piston is at the top and the camshaft mark points down. Open full size."></a>
  <a href="img/review/timing-1d229ab-360.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="358" height="556" src="img/review/timing-1d229ab-360.webp" alt="Stroke buttons and slider below the drawing. The piston is at the top and the camshaft mark points down. Open full size."></a>
</div>

### Two crankshaft turns

320 × 844 · Dark · Crankshaft 720° · Camshaft 360°

<div class="review-pair">
  <a href="img/review/timing-65967c5-720.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="364" src="img/review/timing-65967c5-720.webp" alt="Slider above the drawing. Both pulley marks point up at the end of exhaust. Open full size."></a>
  <a href="img/review/timing-1d229ab-720.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="501" src="img/review/timing-1d229ab-720.webp" alt="Stroke buttons and slider below the drawing. Both pulley marks point up at the end of exhaust. Open full size."></a>
</div>

## Variable valve timing

<!-- Compared: engine.md Widget `variable-valve-timing` (expand) -->

**Variable valve timing · Ready for human review** · [Open the live disclosure](engine.md#variable-valve-timing) · [See the checks](illustration-review.md#the-engine)

The outer mark stays put. Turn the inner rotor 20° clockwise and both ends of the curve move 40° earlier. The inlet valve opens before the intake stroke begins at 0°. The peak stays the same height and the dots stay 230 crankshaft degrees apart.

At both phone widths the original slider measured just 4 px wide. The new track takes a full row below the chart, making the panel taller.

Chromium 156.0.8078.79 · Reduced motion · [Before (af1bdc8)](https://github.com/leaukojo/carlito/commit/af1bdc813fb02df2107bbdb10d78878ad3d3325f) · [After (5d3fab5)](https://github.com/leaukojo/carlito/commit/5d3fab591665843c822948b899ef9e00c4bcc734)

### Reference timing

1440 × 900 · Light · The two curves coincide.

<div class="review-pair">
  <a href="img/review/vvt-af1bdc8-reference.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="520" src="img/review/vvt-af1bdc8-reference.webp" alt="Slider beside the label. The two curves coincide. Open full size."></a>
  <a href="img/review/vvt-5d3fab5-reference.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="525" src="img/review/vvt-5d3fab5-reference.webp" alt="Phaser above the chart and slider. The two curves coincide. Open full size."></a>
</div>

### Retarded by 40°

390 × 844 · Light · The inlet opens at 30° and closes at 260°.

<div class="review-pair">
  <a href="img/review/vvt-af1bdc8-retard.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="328" height="371" src="img/review/vvt-af1bdc8-retard.webp" alt="Slider beside the label. The inlet opens at 30° and closes at 260°. Open full size."></a>
  <a href="img/review/vvt-5d3fab5-retard.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="328" height="533" src="img/review/vvt-5d3fab5-retard.webp" alt="Phaser above the chart and slider. The inlet opens at 30° and closes at 260°. Open full size."></a>
</div>

### Advanced by 40°

320 × 844 · Dark · The inlet opens at −50° and closes at 180°.

<div class="review-pair">
  <a href="img/review/vvt-af1bdc8-advance.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="400" src="img/review/vvt-af1bdc8-advance.webp" alt="Slider beside the label. The inlet opens at −50° and closes at 180°. Open full size."></a>
  <a href="img/review/vvt-5d3fab5-advance.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="522" src="img/review/vvt-5d3fab5-advance.webp" alt="Phaser above the chart and slider. The inlet opens at −50° and closes at 180°. Open full size."></a>
</div>

## Accessory belt

<!-- Compared: engine.md `img/engine-accessory-drive.svg` -->

**Accessory belt · Ready for human review** · [See the engine figure](engine.md#accessory-belt) · [See the checks](illustration-review.md#the-engine)

Trace the belt from the crankshaft pulley up to the alternator. Between the alternator and the air-conditioning compressor, the tensioner presses down on the back of the belt. The new outline follows the same path. All five labels are larger.

Chromium 156.0.8078.79 · Reduced motion · [Before (3bd831f)](https://github.com/leaukojo/carlito/commit/3bd831fad0360805bbd386c8688b8702265c1a35) · [After (495d940)](https://github.com/leaukojo/carlito/commit/495d94056c7f67f60545cb2189739fa89d3df8df)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/belt-3bd831f-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="420" src="img/review/belt-3bd831f-1440.webp" alt="The belt dips under the tensioner between the two accessories. Open full size."></a>
  <a href="img/review/belt-495d940-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="448" src="img/review/belt-495d940-1440.webp" alt="The outlined belt bends under the tensioner. Larger labels identify each pulley. Open full size."></a>
</div>

**390 × 844 · Light**

<div class="review-pair">
  <a href="img/review/belt-3bd831f-390.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="358" height="287" src="img/review/belt-3bd831f-390.webp" alt="The belt dips under the tensioner between the two accessories. Open full size."></a>
  <a href="img/review/belt-495d940-390.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="358" height="305" src="img/review/belt-495d940-390.webp" alt="The outlined belt bends under the tensioner. Larger labels identify each pulley. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/belt-3bd831f-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="237" src="img/review/belt-3bd831f-320.webp" alt="The belt dips under the tensioner between the two accessories. Open full size."></a>
  <a href="img/review/belt-495d940-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="251" src="img/review/belt-495d940-320.webp" alt="The outlined belt bends under the tensioner. Larger labels identify each pulley. Open full size."></a>
</div>

## Diesel engine cutaway

<!-- Compared: engine.md `img/engine-cutaway-systems.svg` -->

**Diesel engine cutaway · Ready for human review** · [See the engine figure](engine.md#other-parts-in-and-around-the-engine) · [See the checks](illustration-review.md#the-engine)

Start at the pickup under the oil level in the sump. Follow the arrows up to the round pump, then to the rectangular filter. The line turns left and drops to the main bearing. Its new label points to the ring around the shaft, just below the pin where the connecting rod attaches.

The drawing keeps the same footprint. Longer labels split across two lines on the left, leaving room for larger type.

Chromium 156.0.8078.79 · Reduced motion · [Before (7c40b9d)](https://github.com/leaukojo/carlito/commit/7c40b9df81a74d4a04d946a95eec7348f8908495) · [After (e63c316)](https://github.com/leaukojo/carlito/commit/e63c3169eb77faf44870761ae2fb730ed8bf6666)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/diesel-7c40b9d-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="511" src="img/review/diesel-7c40b9d-1440.webp" alt="The oil line ends at an unlabelled bearing beneath the piston. Open full size."></a>
  <a href="img/review/diesel-e63c316-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="511" src="img/review/diesel-e63c316-1440.webp" alt="Filled arrows trace the oil route to the labelled main bearing. Open full size."></a>
</div>

**390 × 844 · Light**

<div class="review-pair">
  <a href="img/review/diesel-7c40b9d-390.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="358" height="379" src="img/review/diesel-7c40b9d-390.webp" alt="The oil line ends at an unlabelled bearing beneath the piston. Open full size."></a>
  <a href="img/review/diesel-e63c316-390.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="358" height="379" src="img/review/diesel-e63c316-390.webp" alt="Filled arrows trace the oil route to the labelled main bearing. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/diesel-7c40b9d-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="344" src="img/review/diesel-7c40b9d-320.webp" alt="The oil line ends at an unlabelled bearing beneath the piston. Open full size."></a>
  <a href="img/review/diesel-e63c316-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="344" src="img/review/diesel-e63c316-320.webp" alt="Filled arrows trace the oil route to the labelled main bearing. Open full size."></a>
</div>

## Air and exhaust paths

<!-- Compared: engine.md `img/engine-air-path.svg` -->

**Air and exhaust paths · Ready for human review** · [See the engine figure](engine.md#other-parts-in-and-around-the-engine) · [See the checks](illustration-review.md#the-engine)

<p class="review-correction">Turbo linkage · The original uses dashed lines for both the shaft and EGR. The revision distinguishes the solid mechanical connection from the exhaust return (44b4e0b to 0be452d). Preserve that distinction in any replacement.</p>

Follow the air from the filter through the compressor and intercooler to both cylinders. The solid shaft links the turbine below to the compressor above. On the right, the dashed line carries some exhaust through the EGR valve back to the intake.

The rest of the exhaust flows left through the turbine, then turns right along the bottom. Look for one oxygen sensor on each side of the catalytic converter. The taller drawing makes room for larger labels.

Chromium 156.0.8078.79 · Reduced motion · [Before (44b4e0b)](https://github.com/leaukojo/carlito/commit/44b4e0bad86199b75dbd34c7374c9d7b85168c13) · [After (0be452d)](https://github.com/leaukojo/carlito/commit/0be452d1f8b5f0221a0641fa159c0902acb8b143)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/air-44b4e0b-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="560" src="img/review/air-44b4e0b-1440.webp" alt="Dashed lines show both the turbo shaft and the EGR return. Open full size."></a>
  <a href="img/review/air-0be452d-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="616" src="img/review/air-0be452d-1440.webp" alt="A solid shaft joins the turbo wheels. Arrows trace the dashed EGR return. Open full size."></a>
</div>

**390 × 844 · Light**

<div class="review-pair">
  <a href="img/review/air-44b4e0b-390.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="358" height="436" src="img/review/air-44b4e0b-390.webp" alt="Dashed lines show both the turbo shaft and the EGR return. Open full size."></a>
  <a href="img/review/air-0be452d-390.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="358" height="472" src="img/review/air-0be452d-390.webp" alt="A solid shaft joins the turbo wheels. Arrows trace the dashed EGR return. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/air-44b4e0b-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="370" src="img/review/air-44b4e0b-320.webp" alt="Dashed lines show both the turbo shaft and the EGR return. Open full size."></a>
  <a href="img/review/air-0be452d-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="400" src="img/review/air-0be452d-320.webp" alt="A solid shaft joins the turbo wheels. Arrows trace the dashed EGR return. Open full size."></a>
</div>

## BMW N52 engine block

<!-- Compared: engine.md `img/engine-gallery/bmw-inline-six-block.jpg` -->

**BMW N52 engine block · Ready for human review** · [Open the engine gallery](engine.md#gallery) · [See the checks](illustration-review.md#the-engine)

Count the six bores from the far end of the block to the near end. Select “piston” in the revised caption to reach the cylinder and four-stroke illustration. The photograph still opens full size.

Photo by [160SX](https://commons.wikimedia.org/wiki/File:BMW_6-cylinder_block_Al-Mg.jpg), [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

Chromium 156.0.8078.79 · Reduced motion · [Before (d288ace)](https://github.com/leaukojo/carlito/commit/d288ace5e6caebbca50c35ba219f142298c22b28) · [After (a3ab6c8)](https://github.com/leaukojo/carlito/commit/a3ab6c84f4a21a9ba0704219931ca6ede3ea4441)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/bmw-d288ace-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="246" height="335" src="img/review/bmw-d288ace-1440.webp" alt="BMW N52 engine block with “piston” as plain text. Open full size."></a>
  <a href="img/review/bmw-a3ab6c8-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="246" height="335" src="img/review/bmw-a3ab6c8-1440.webp" alt="BMW N52 engine block with “piston” as a link. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/bmw-d288ace-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="307" src="img/review/bmw-d288ace-320.webp" alt="BMW N52 engine block with “piston” as plain text. Open full size."></a>
  <a href="img/review/bmw-a3ab6c8-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="307" src="img/review/bmw-a3ab6c8-320.webp" alt="BMW N52 engine block with “piston” as a link. Open full size."></a>
</div>

## Porsche triple carburettor

<!-- Compared: engine.md `img/engine-gallery/porsche-carburettor.jpg` -->

**Porsche triple carburettor · Ready for human review** · [Open the engine gallery](engine.md#gallery) · [See the checks](illustration-review.md#the-engine)

Find the brass float between the blue passages, then look for the throttle flap at the foot of the left passage. Select “triple carburettor” in the revised caption to reach the “How did older engines control fuel?” disclosure. The photograph still opens full size.

Photo by [BerndB](https://commons.wikimedia.org/wiki/File:Porsche-carburetor-cutaway.jpg), [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

Chromium 156.0.8078.79 · Reduced motion · [Before (d288ace)](https://github.com/leaukojo/carlito/commit/d288ace5e6caebbca50c35ba219f142298c22b28) · [After (a3ab6c8)](https://github.com/leaukojo/carlito/commit/a3ab6c84f4a21a9ba0704219931ca6ede3ea4441)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/porsche-d288ace-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="247" height="335" src="img/review/porsche-d288ace-1440.webp" alt="Porsche triple carburettor with “triple carburettor” as plain text. Open full size."></a>
  <a href="img/review/porsche-a3ab6c8-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="247" height="335" src="img/review/porsche-a3ab6c8-1440.webp" alt="Porsche triple carburettor with “triple carburettor” as a link. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/porsche-d288ace-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="318" src="img/review/porsche-d288ace-320.webp" alt="Porsche triple carburettor with “triple carburettor” as plain text. Open full size."></a>
  <a href="img/review/porsche-a3ab6c8-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="318" src="img/review/porsche-a3ab6c8-320.webp" alt="Porsche triple carburettor with “triple carburettor” as a link. Open full size."></a>
</div>

## Garrett turbocharger

<!-- Compared: engine.md `img/engine-gallery/garrett-turbocharger.jpg` -->

**Garrett turbocharger · Ready for human review** · [Open the engine gallery](engine.md#gallery) · [See the checks](illustration-review.md#the-engine)

Trace the shaft from the turbine on the left to the compressor on the right. The [turbocharger section](illustration-gallery.md#turbocharger) now matches this view. In the air and exhaust diagram the same shaft runs vertically, with the compressor above the turbine. Select “turbocharger” in the revised caption to reach the “What is a turbocharger?” disclosure. The photograph still opens full size.

Photo by [Tommi Nummelin](https://commons.wikimedia.org/wiki/File:Sectioned_Garrett_AiResearch_turbocharger.JPG), [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

Chromium 156.0.8078.79 · Reduced motion · [Before (cb5dc2a)](https://github.com/leaukojo/carlito/commit/cb5dc2a4a42bfd62deb86df5edbf698c631401ed) · [After (a894cf2)](https://github.com/leaukojo/carlito/commit/a894cf280de754e34345eda7ce204df410dff1c1)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/garrett-cb5dc2a-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="246" height="335" src="img/review/garrett-cb5dc2a-1440.webp" alt="Garrett turbocharger with “turbocharger” as plain text. Open full size."></a>
  <a href="img/review/garrett-a894cf2-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="246" height="335" src="img/review/garrett-a894cf2-1440.webp" alt="Garrett turbocharger with “turbocharger” as a link. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/garrett-cb5dc2a-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="343" src="img/review/garrett-cb5dc2a-320.webp" alt="Garrett turbocharger with “turbocharger” as plain text. Open full size."></a>
  <a href="img/review/garrett-a894cf2-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="343" src="img/review/garrett-a894cf2-320.webp" alt="Garrett turbocharger with “turbocharger” as a link. Open full size."></a>
</div>

## GAZ-21 petrol engine

<!-- Compared: engine.md `img/engine-gallery/gaz-21-engine.jpg` -->

**GAZ-21 petrol engine · Ready for human review** · [Open the engine gallery](engine.md#gallery) · [See the checks](illustration-review.md#the-engine)

Follow the ignition leads to the distributor. The black starter motor sits below it, to the right of the fuel pump with the glass bowl. Select “starter motor” in the revised caption to reach the Starting section. The photograph still opens full size.

Photo by [DL24](https://commons.wikimedia.org/wiki/File:GAZ-21_engine_restored_left.jpg), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).

Chromium 156.0.8078.79 · Reduced motion · [Before (cb5dc2a)](https://github.com/leaukojo/carlito/commit/cb5dc2a4a42bfd62deb86df5edbf698c631401ed) · [After (a894cf2)](https://github.com/leaukojo/carlito/commit/a894cf280de754e34345eda7ce204df410dff1c1)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/gaz-cb5dc2a-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="246" height="335" src="img/review/gaz-cb5dc2a-1440.webp" alt="GAZ-21 petrol engine with “starter motor” as plain text. Open full size."></a>
  <a href="img/review/gaz-a894cf2-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="246" height="335" src="img/review/gaz-a894cf2-1440.webp" alt="GAZ-21 petrol engine with “starter motor” as a link. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/gaz-cb5dc2a-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="337" src="img/review/gaz-cb5dc2a-320.webp" alt="GAZ-21 petrol engine with “starter motor” as plain text. Open full size."></a>
  <a href="img/review/gaz-a894cf2-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="337" src="img/review/gaz-a894cf2-320.webp" alt="GAZ-21 petrol engine with “starter motor” as a link. Open full size."></a>
</div>

## Subaru flat-four

<!-- Compared: engine.md `img/engine-gallery/subaru-flat-four.jpg` -->

**Subaru flat-four · Ready for human review** · [Open the engine gallery](engine.md#gallery) · [See the checks](illustration-review.md#the-engine)

Find the low engine on the left and follow the casing to the cutaway transmission on the right. This side view hides the opposite bank of cylinders. Select “transmission” in the revised caption to reach the explanation of continuously variable transmissions. The photograph still opens full size.

Photo by [TTTNIS](https://commons.wikimedia.org/wiki/File:Subaru_FA20F_cutaway_02.jpg), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).

Chromium 156.0.8078.79 · Reduced motion · [Before (f4c8908)](https://github.com/leaukojo/carlito/commit/f4c8908846f53f711a2a94c470f4f3018ae299dc) · [After (43f9b65)](https://github.com/leaukojo/carlito/commit/43f9b65ccc0d416f280f6cf35ca6acfefd8f9ac6)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/subaru-f4c8908-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="247" height="335" src="img/review/subaru-f4c8908-1440.webp" alt="Subaru flat-four with “transmission” as plain text. Open full size."></a>
  <a href="img/review/subaru-43f9b65-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="247" height="335" src="img/review/subaru-43f9b65-1440.webp" alt="Subaru flat-four with “transmission” as a link. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/subaru-f4c8908-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="319" src="img/review/subaru-f4c8908-320.webp" alt="Subaru flat-four with “transmission” as plain text. Open full size."></a>
  <a href="img/review/subaru-43f9b65-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="319" src="img/review/subaru-43f9b65-320.webp" alt="Subaru flat-four with “transmission” as a link. Open full size."></a>
</div>

## AGCO Sisu tractor diesel

<!-- Compared: engine.md `img/anatomy/tractor-engine.jpg` -->

**AGCO Sisu tractor diesel · Ready for human review** · [Open the engine gallery](engine.md#gallery) · [See the checks](illustration-review.md#the-engine)

Look inside the yellow cut edge on the right. The silver piston sits above the connecting rod. Select “piston” in the revised caption to reach the four-stroke illustration. The photograph still opens full size.

Photo by [Tommi Nummelin](https://commons.wikimedia.org/wiki/File:AGCO_Sisu_Power_49_AWI_diesel_engine_cutaway.JPG), [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

Chromium 156.0.8078.79 · Reduced motion · [Before (f4c8908)](https://github.com/leaukojo/carlito/commit/f4c8908846f53f711a2a94c470f4f3018ae299dc) · [After (43f9b65)](https://github.com/leaukojo/carlito/commit/43f9b65ccc0d416f280f6cf35ca6acfefd8f9ac6)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/sisu-f4c8908-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="246" height="335" src="img/review/sisu-f4c8908-1440.webp" alt="AGCO Sisu tractor diesel with “piston” as plain text. Open full size."></a>
  <a href="img/review/sisu-43f9b65-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="246" height="335" src="img/review/sisu-43f9b65-1440.webp" alt="AGCO Sisu tractor diesel with “piston” as a link. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/sisu-f4c8908-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="343" src="img/review/sisu-f4c8908-320.webp" alt="AGCO Sisu tractor diesel with “piston” as plain text. Open full size."></a>
  <a href="img/review/sisu-43f9b65-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="343" src="img/review/sisu-43f9b65-320.webp" alt="AGCO Sisu tractor diesel with “piston” as a link. Open full size."></a>
</div>

## MAN V8 diesel

<!-- Compared: engine.md `img/engine-gallery/man-v8-diesel.jpg` -->

**MAN V8 diesel · Ready for human review** · [Open the engine gallery](engine.md#gallery) · [See the checks](illustration-review.md#the-engine)

Find the middle piston, higher than its neighbours. Follow the injector tip above it, then look for the matching tip above each outer piston. Select “fuel injector” in the revised caption to reach the explanation of fuel injection under Changing speed. The photograph still opens full size.

Photo by [Olivier Cleynen](https://commons.wikimedia.org/wiki/File:Cutaway_of_a_MAN_V8_Diesel_engine.jpg), resized, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

Chromium 156.0.8078.79 · Reduced motion · [Before (f4c8908)](https://github.com/leaukojo/carlito/commit/f4c8908846f53f711a2a94c470f4f3018ae299dc) · [After (43f9b65)](https://github.com/leaukojo/carlito/commit/43f9b65ccc0d416f280f6cf35ca6acfefd8f9ac6)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/man-f4c8908-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="279" src="img/review/man-f4c8908-1440.webp" alt="MAN V8 diesel with “fuel injector” as plain text. Open full size."></a>
  <a href="img/review/man-43f9b65-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="279" src="img/review/man-43f9b65-1440.webp" alt="MAN V8 diesel with “fuel injector” as a link. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/man-f4c8908-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="315" src="img/review/man-f4c8908-320.webp" alt="MAN V8 diesel with “fuel injector” as plain text. Open full size."></a>
  <a href="img/review/man-43f9b65-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="315" src="img/review/man-43f9b65-320.webp" alt="MAN V8 diesel with “fuel injector” as a link. Open full size."></a>
</div>

## Engine overview

<!-- Compared: engine.md `img/engine-overview.svg` -->

**Engine overview · Ready for human review** · [Open What's an engine](engine.md#whats-an-engine) · [See the checks](illustration-review.md#the-engine)

<p class="review-correction">Shaft direction · The original arrow runs anticlockwise. The revised arrow runs clockwise to match the four-stroke view (16c3ce6 to c47a8b6). Check consistency across the two views before any rollback.</p>

Follow the two straight arrows into the engine. The curved arrow now turns clockwise around the shaft end, matching the crankshaft in the [four-stroke cutaway](engine.md#the-four-stroke-cycle). The three wavy lines above the block show heat leaving.

Chromium 156.0.8078.79 · Reduced motion · [Before (16c3ce6)](https://github.com/leaukojo/carlito/commit/16c3ce6342e6ca76f265c5e9d2f17a2cfe6790f8) · [After (c47a8b6)](https://github.com/leaukojo/carlito/commit/c47a8b6e1ca4722c0b1654b261c65baefd622506)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/overview-16c3ce6-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="255" src="img/review/overview-16c3ce6-1440.webp" alt="Engine overview with open input arrows and a counterclockwise shaft arrow. Open full size."></a>
  <a href="img/review/overview-c47a8b6-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="295" src="img/review/overview-c47a8b6-1440.webp" alt="Engine overview with larger labels, solid arrowheads and a clockwise shaft arrow. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/overview-16c3ce6-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="197" src="img/review/overview-16c3ce6-320.webp" alt="Engine overview with open input arrows and a counterclockwise shaft arrow. Open full size."></a>
  <a href="img/review/overview-c47a8b6-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="219" src="img/review/overview-c47a8b6-320.webp" alt="Engine overview with larger labels, solid arrowheads and a clockwise shaft arrow. Open full size."></a>
</div>

## Four-stroke cycle

<!-- Compared: engine.md Widget `engine-cycle` -->

**Four-stroke cycle · Ready for human review** · [Try the live widget](engine.md#the-four-stroke-cycle) · [See the checks](illustration-review.md#the-engine)

Follow the orange pin around the dashed circle. The rim mark starts at the top, just like the mark on the [timing drive](engine.md#the-timing-drive). At 360° the piston is back at the top and the power stroke begins. Watch the downward arrow move from cylinder 1 to 3, then 4 and 2 as each takes its turn.

Chromium 156.0.8078.79 · Reduced motion · [Before (91d97b7)](https://github.com/leaukojo/carlito/commit/91d97b750ae34e76848074c709196a0e7968df6e) · [After (233ffda)](https://github.com/leaukojo/carlito/commit/233ffda9384faf2f5b1d3603bd1fd1beaf5a2227)

**1440 × 900 · Light · Petrol intake · 900 RPM · 0°**

<div class="review-pair">
  <a href="img/review/cycle-91d97b7-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="976" src="img/review/cycle-91d97b7-1440.webp" alt="Petrol intake at 0° with phase names inside the drawing. Open full size."></a>
  <a href="img/review/cycle-233ffda-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="1036" src="img/review/cycle-233ffda-1440.webp" alt="Petrol intake at 0° with numbered phase labels and direct stroke controls. Open full size."></a>
</div>

**390 × 844 · Light · Petrol exhaust · 600 RPM · 625°**

<div class="review-pair">
  <a href="img/review/cycle-91d97b7-390.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="358" height="845" src="img/review/cycle-91d97b7-390.webp" alt="Petrol exhaust at 625° with phase names inside the drawing. Open full size."></a>
  <a href="img/review/cycle-233ffda-390.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="358" height="987" src="img/review/cycle-233ffda-390.webp" alt="Petrol exhaust at 625° with numbered phase labels and direct stroke controls. Open full size."></a>
</div>

**320 × 844 · Dark · Diesel power · 6,000 RPM · 380°**

<div class="review-pair">
  <a href="img/review/cycle-91d97b7-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="812" src="img/review/cycle-91d97b7-320.webp" alt="Diesel power at 380° with phase names inside the drawing. Open full size."></a>
  <a href="img/review/cycle-233ffda-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="970" src="img/review/cycle-233ffda-320.webp" alt="Diesel power at 380° with numbered phase labels and direct stroke controls. Open full size."></a>
</div>

## Idle screw

<!-- Compared: engine.md `img/idle-screw.svg` (expand) -->

**Idle screw · Ready for human review** · [Open How did older cars idle?](engine.md#how-did-older-cars-idle) · [See the checks](illustration-review.md#the-engine)

Find the orange dot where the screw stops the arm. Follow the dashed line between the two views of the same shaft. The arm holds the flap just far enough open for air to pass above its tip.

Chromium 156.0.8078.79 · Reduced motion · [Before (507fd83)](https://github.com/leaukojo/carlito/commit/507fd8356de7be259512603b4a67e468173c6661) · [After (b9cb649)](https://github.com/leaukojo/carlito/commit/b9cb649af642431a5b45783a625f956730a34438)

**1440 × 900 · Light · Petrol section expanded**

<div class="review-pair">
  <a href="img/review/idle-928734c-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="285" src="img/review/idle-928734c-1440.webp" alt="The arm extends into a long passage. Open full size."></a>
  <a href="img/review/idle-b9cb649-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="361" src="img/review/idle-b9cb649-1440.webp" alt="Separate views of the stop and the air gap share a shaft. Open full size."></a>
</div>

**320 × 844 · Dark · Petrol section expanded**

<div class="review-pair">
  <a href="img/review/idle-928734c-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="175" src="img/review/idle-928734c-320.webp" alt="The arm extends into a long passage. Open full size."></a>
  <a href="img/review/idle-b9cb649-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="211" src="img/review/idle-b9cb649-320.webp" alt="Separate views of the stop and the air gap share a shaft. Open full size."></a>
</div>

Earlier study · [Desktop](img/review/idle-9817f49-1440.webp) · [Phone](img/review/idle-9817f49-320.webp)

## Mechanical governor

<!-- Compared: engine.md `img/mechanical-governor.svg` (expand) -->

**Mechanical governor · Ready for human review** · [Open How did older cars idle?](engine.md#how-did-older-cars-idle) · [See the checks](illustration-review.md#the-engine)

Start at the two pins near the foot of each shaft. As the weights swing out, the short ends of the arms lift the sleeve and compress the spring. The pump then supplies less fuel.

Chromium 156.0.8078.79 · Reduced motion · [Before (507fd83)](https://github.com/leaukojo/carlito/commit/507fd8356de7be259512603b4a67e468173c6661) · [After (b9cb649)](https://github.com/leaukojo/carlito/commit/b9cb649af642431a5b45783a625f956730a34438)

**1440 × 900 · Light · Diesel section expanded**

<div class="review-pair">
  <a href="img/review/gov-377018e-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="308" src="img/review/gov-377018e-1440.webp" alt="Small governor arms below the spring. Open full size."></a>
  <a href="img/review/governor-b9cb649-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="407" src="img/review/governor-b9cb649-1440.webp" alt="Aligned pins show how the spread of the weights lifts the sleeve. Open full size."></a>
</div>

**320 × 844 · Dark · Diesel section expanded**

<div class="review-pair">
  <a href="img/review/gov-377018e-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="186" src="img/review/gov-377018e-320.webp" alt="Small governor arms below the spring. Open full size."></a>
  <a href="img/review/governor-b9cb649-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="234" src="img/review/governor-b9cb649-320.webp" alt="Aligned pins show how the spread of the weights lifts the sleeve. Open full size."></a>
</div>

Earlier study · [Desktop](img/review/gov-7a2e5df-1440.webp) · [Phone](img/review/gov-7a2e5df-320.webp)

## Carburettor

<!-- Compared: engine.md `img/carburettor.svg` (expand) -->

**Carburettor · Ready for human review** · [Open How did older engines control fuel?](engine.md#how-did-older-engines-control-fuel) · [See the checks](illustration-review.md#the-engine)

Follow the petrol up through the jet to the narrowest part of the air passage. Look for drops on both sides of the throttle flap. Compare its angle with the [idle opening](illustration-gallery.md#idle-screw).

Chromium 156.0.8078.79 · Reduced motion · [Before (507fd83)](https://github.com/leaukojo/carlito/commit/507fd8356de7be259512603b4a67e468173c6661) · [After (b9cb649)](https://github.com/leaukojo/carlito/commit/b9cb649af642431a5b45783a625f956730a34438)

**1440 × 900 · Light · Older engines section expanded**

<div class="review-pair">
  <a href="img/review/carb-507fd83-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="299" src="img/review/carb-507fd83-1440.webp" alt="One horizontal arrow leads from the jet towards the flap. Open full size."></a>
  <a href="img/review/carb-b9cb649-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="399" src="img/review/carb-b9cb649-1440.webp" alt="Drops follow two streams around the open flap. Open full size."></a>
</div>

**320 × 844 · Dark · Older engines section expanded**

<div class="review-pair">
  <a href="img/review/carb-507fd83-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="182" src="img/review/carb-507fd83-320.webp" alt="One horizontal arrow leads from the jet towards the flap. Open full size."></a>
  <a href="img/review/carb-b9cb649-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="229" src="img/review/carb-b9cb649-320.webp" alt="Drops follow two streams around the open flap. Open full size."></a>
</div>

## Torque curve

<!-- Compared: engine.md Widget `torque-curve` -->

**Torque curve · Ready for human review** · [Open the engine section](engine.md#the-torque-curve) · [See the checks](illustration-review.md#the-engine)

Follow the two dots at the same engine speed. On the saloon, torque stays at 185 N·m from 4,800 to 6,000 rpm while power keeps climbing. Each plot has its own scale. The slider covers the range from idle to redline.

Chromium 156.0.8078.79 · Reduced motion · [Before (9bf223c)](https://github.com/leaukojo/carlito/commit/9bf223c77f6aa7c3a498924994a68d73b840244d) · [After (f18c96d)](https://github.com/leaukojo/carlito/commit/f18c96dab0295cb72c98c9a26fbb53684dcbd78e)

**1440 × 900 · Light · Saloon at 3,850 rpm**

<div class="review-pair">
  <a href="img/review/tq-9bf223c-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="644" src="img/review/tq-9bf223c-1440.webp" alt="Torque and power share one plot and two scales. Open full size."></a>
  <a href="img/review/tq-f18c96d-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="689" src="img/review/tq-f18c96d-1440.webp" alt="Two aligned plots show the values at the selected speed. Open full size."></a>
</div>

**320 × 844 · Dark · Semi at 1,340 rpm**

<div class="review-pair">
  <a href="img/review/tq-9bf223c-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="508" src="img/review/tq-9bf223c-320.webp" alt="Torque and power share one plot and two scales. Open full size."></a>
  <a href="img/review/tq-f18c96d-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="587" src="img/review/tq-f18c96d-320.webp" alt="Two aligned plots show the values at the selected speed. Open full size."></a>
</div>

## Turbocharger

<!-- Compared: engine.md `img/turbocharger.svg` (expand) -->

**Turbocharger · Ready for human review** · [Open the engine section](engine.md#what-is-a-turbocharger) · [See the checks](illustration-review.md#the-engine)

Follow the exhaust down the left side, then follow the shaft across to the compressor. Only the shaft joins the wheels. Select “turbine” below the diagram to compare the [Garrett cutaway](engine.md#garrett-turbocharger) in the same orientation.

Chromium 156.0.8078.79 · Reduced motion · [Before (9bf223c)](https://github.com/leaukojo/carlito/commit/9bf223c77f6aa7c3a498924994a68d73b840244d) · [After (f18c96d)](https://github.com/leaukojo/carlito/commit/f18c96dab0295cb72c98c9a26fbb53684dcbd78e)

**1440 × 900 · Light · Turbocharger expanded**

<div class="review-pair">
  <a href="img/review/turbo-9bf223c-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="269" src="img/review/turbo-9bf223c-1440.webp" alt="The turbine sits below the compressor. Open full size."></a>
  <a href="img/review/turbo-f18c96d-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="423" src="img/review/turbo-f18c96d-1440.webp" alt="The turbine on the left drives the compressor on the right. Open full size."></a>
</div>

**320 × 844 · Dark · Turbocharger expanded**

<div class="review-pair">
  <a href="img/review/turbo-9bf223c-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="168" src="img/review/turbo-9bf223c-320.webp" alt="The turbine sits below the compressor. Open full size."></a>
  <a href="img/review/turbo-f18c96d-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="241" src="img/review/turbo-f18c96d-320.webp" alt="The turbine on the left drives the compressor on the right. Open full size."></a>
</div>

## Pedal map

<!-- Compared: engine.md `img/pedal-map.svg` -->

**Pedal map · Ready for human review** · [Open the engine section](engine.md#what-the-accelerator-asks-for) · [See the checks](illustration-review.md#the-engine)

Start at 50% pedal. Follow the vertical line up to the circle and then the diamond. One map asks for three times as much torque as the other. Both reach full torque at full pedal.

Chromium 156.0.8078.79 · Reduced motion · [Before (9bf223c)](https://github.com/leaukojo/carlito/commit/9bf223c77f6aa7c3a498924994a68d73b840244d) · [After (f18c96d)](https://github.com/leaukojo/carlito/commit/f18c96dab0295cb72c98c9a26fbb53684dcbd78e)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/pedal-9bf223c-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="365" src="img/review/pedal-9bf223c-1440.webp" alt="Two curves with a separate key above the axes. Open full size."></a>
  <a href="img/review/pedal-f18c96d-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="421" src="img/review/pedal-f18c96d-1440.webp" alt="The circle marks 25% and the diamond marks 75% at half pedal. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/pedal-9bf223c-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="232" src="img/review/pedal-9bf223c-320.webp" alt="Two curves with a separate key above the axes. Open full size."></a>
  <a href="img/review/pedal-f18c96d-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="262" src="img/review/pedal-f18c96d-320.webp" alt="The circle marks 25% and the diamond marks 75% at half pedal. Open full size."></a>
</div>

## Governor droop

<!-- Compared: engine.md `img/governor-droop.svg` -->

**Governor droop · Ready for human review** · [Open the engine section](engine.md#the-tractors-governor) · [See the checks](illustration-review.md#the-engine)

The top line steps up and stays there. Both engine speeds dip. Compare the two settled speeds at the bracket on the right to see how much speed the governor gives up under load.

Chromium 156.0.8078.79 · Reduced motion · [Before (9bf223c)](https://github.com/leaukojo/carlito/commit/9bf223c77f6aa7c3a498924994a68d73b840244d) · [After (f18c96d)](https://github.com/leaukojo/carlito/commit/f18c96dab0295cb72c98c9a26fbb53684dcbd78e)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/droop-9bf223c-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="320" src="img/review/droop-9bf223c-1440.webp" alt="A vertical line marks the load increase. Open full size."></a>
  <a href="img/review/droop-f18c96d-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="373" src="img/review/droop-f18c96d-1440.webp" alt="A sustained load step and a bracket distinguish the dip from the final speed difference. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/droop-9bf223c-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="208" src="img/review/droop-9bf223c-320.webp" alt="A vertical line marks the load increase. Open full size."></a>
  <a href="img/review/droop-f18c96d-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="236" src="img/review/droop-f18c96d-320.webp" alt="A sustained load step and a bracket distinguish the dip from the final speed difference. Open full size."></a>
</div>

## Camshaft

<!-- Compared: engine.md Widget `camshaft` -->

**Camshaft · Ready for human review** · [Open the engine section](engine.md#the-camshaft) · [See the checks](illustration-review.md#the-engine)

Compare Closed and Full lift. The orange mark turns with the lobe. At 180° the tappet is lowest, the spring is shortest and the valve head has moved away from the seat. Opening and Closing show the same lift on opposite sides of the turn.

Chromium 156.0.8078.79 · Reduced motion · [Before (60841b0)](https://github.com/leaukojo/carlito/commit/60841b07b9c990a8d554e2005d9ab10a01002d6c) · [After (31d6764)](https://github.com/leaukojo/carlito/commit/31d6764bf17066d96b25f2646fea8081f2bb79f1)

**1440 × 900 · Light · 0° · Closed**

<div class="review-pair">
  <a href="img/review/cam-60841b0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="486" src="img/review/cam-60841b0-1440.webp" alt="Slider above a cam with unnumbered labels. Open full size."></a>
  <a href="img/review/cam-31d6764-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="613" src="img/review/cam-31d6764-1440.webp" alt="Numbered parts above four positions and the angle slider. Open full size."></a>
</div>

**320 × 844 · Dark · 180° · Full lift**

<div class="review-pair">
  <a href="img/review/cam-60841b0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="349" src="img/review/cam-60841b0-320.webp" alt="Slider above a cam with unnumbered labels. Open full size."></a>
  <a href="img/review/cam-31d6764-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="512" src="img/review/cam-31d6764-320.webp" alt="Numbered parts above four positions and the angle slider. Open full size."></a>
</div>

## Cylinder head cutaway

<!-- Compared: engine.md `img/engine-gallery/cylinder-head-valves.jpg` (expand) -->

**Cylinder head cutaway · Ready for human review** · [Open the engine section](engine.md#cylinder-head-cutaway) · [See the checks](illustration-review.md#the-engine)

Follow the left cam (5) down through the tappet (4) to the spring (3). The [camshaft drawing](engine.md#the-camshaft) uses the same numbers with the valve upright. Select “cam (5)” in the photo caption to return to it.

Photo by Stahlkocher, annotated by AntoniusJ, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/), [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Cabe%C3%A7a_de_motor_vista_em_corte_V%C3%A1lvulas.JPG).

Chromium 156.0.8078.79 · Reduced motion · [Before (60841b0)](https://github.com/leaukojo/carlito/commit/60841b07b9c990a8d554e2005d9ab10a01002d6c) · [After (31d6764)](https://github.com/leaukojo/carlito/commit/31d6764bf17066d96b25f2646fea8081f2bb79f1)

**1440 × 900 · Light · Cylinder head cutaway expanded**

<div class="review-pair">
  <a href="img/review/head-60841b0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="367" src="img/review/head-60841b0-1440.webp" alt="Cylinder head photo above a continuous caption. Open full size."></a>
  <a href="img/review/head-31d6764-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="325" src="img/review/head-31d6764-1440.webp" alt="The numbered key stays with the cutaway and links back to the camshaft. Open full size."></a>
</div>

**320 × 844 · Dark · Cylinder head cutaway expanded**

<div class="review-pair">
  <a href="img/review/head-60841b0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="367" src="img/review/head-60841b0-320.webp" alt="Cylinder head photo above a continuous caption. Open full size."></a>
  <a href="img/review/head-31d6764-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="393" src="img/review/head-31d6764-320.webp" alt="The numbered key stays with the cutaway and links back to the camshaft. Open full size."></a>
</div>

## Camshaft arrangements

<!-- Compared: engine.md `img/engine-camshaft-arrangements.svg` (expand) -->

**Camshaft arrangements · Ready for human review** · [Open the engine section](engine.md#camshaft-arrangements) · [See the checks](illustration-review.md#the-engine)

Find the orange mark on each cam. In OHV the cam sits beside the cylinder and lifts a pushrod. In SOHC one shaft works through two rocker arms. In DOHC each of the two shafts presses on a tappet, as in the [cylinder head photo](engine.md#cylinder-head-cutaway).

Chromium 156.0.8078.79 · Reduced motion · [Before (60841b0)](https://github.com/leaukojo/carlito/commit/60841b07b9c990a8d554e2005d9ab10a01002d6c) · [After (31d6764)](https://github.com/leaukojo/carlito/commit/31d6764bf17066d96b25f2646fea8081f2bb79f1)

**1440 × 900 · Light · Camshaft arrangements expanded**

<div class="review-pair">
  <a href="img/review/arr-60841b0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="415" src="img/review/arr-60841b0-1440.webp" alt="Three narrow sections side by side. Open full size."></a>
  <a href="img/review/arr-31d6764-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="834" src="img/review/arr-31d6764-1440.webp" alt="Stacked sections align the bores and show the change in cam position. Open full size."></a>
</div>

**320 × 844 · Dark · Camshaft arrangements expanded**

<div class="review-pair">
  <a href="img/review/arr-60841b0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="219" src="img/review/arr-60841b0-320.webp" alt="Three narrow sections side by side. Open full size."></a>
  <a href="img/review/arr-31d6764-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="459" src="img/review/arr-31d6764-320.webp" alt="Stacked sections align the bores and show the change in cam position. Open full size."></a>
</div>

## Coupling overview

<!-- Compared: coupling.md `img/coupling-overview.svg` -->

**Coupling overview · Ready for human review** · [Open the chapter](coupling.md) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Compare the right shaft in the two rows. The engine keeps running in both, while the gearbox input can stop or turn.

Chromium 156.0.8078.79 · Reduced motion · [Before (a264722)](https://github.com/leaukojo/carlito/commit/a26472225eb40e9d68fc1450ab8c6b8fe7061531) · [After (ca581d7)](https://github.com/leaukojo/carlito/commit/ca581d7ef054364edf05a8e5c06c0e94e9b33173)

**1440 × 900 · Light · Start of cycle**

<div class="review-pair">
  <a href="img/review/cl-overview-a264722-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="545" height="165" src="img/review/cl-overview-a264722-1440.webp" alt="One row shows both shafts. Open full size."></a>
  <a href="img/review/cl-overview-ca581d7-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="577" height="361" src="img/review/cl-overview-ca581d7-1440.webp" alt="Compare the right shaft in the two rows. Open full size."></a>
</div>

**320 × 844 · Dark · Start of cycle**

<div class="review-pair">
  <a href="img/review/cl-overview-a264722-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="87" src="img/review/cl-overview-a264722-320.webp" alt="One row shows both shafts. Open full size."></a>
  <a href="img/review/cl-overview-ca581d7-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="181" src="img/review/cl-overview-ca581d7-320.webp" alt="Compare the right shaft in the two rows. Open full size."></a>
</div>

## Friction clutch

<!-- Compared: coupling.md `img/friction-clutch.svg` -->

**Friction clutch · Ready for human review** · [Open the chapter](coupling.md#the-friction-clutch) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Follow disc 4 along the splines of hub 5. The two dark strips show where the disc touches the flywheel and pressure plate when the gaps close.

Chromium 156.0.8078.79 · Reduced motion · [Before (a264722)](https://github.com/leaukojo/carlito/commit/a26472225eb40e9d68fc1450ab8c6b8fe7061531) · [After (ca581d7)](https://github.com/leaukojo/carlito/commit/ca581d7ef054364edf05a8e5c06c0e94e9b33173)

**1440 × 900 · Light · Clutch open**

<div class="review-pair">
  <a href="img/review/cl-friction-a264722-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="545" height="293" src="img/review/cl-friction-a264722-1440.webp" alt="The three faces have solid fills. Open full size."></a>
  <a href="img/review/cl-friction-ca581d7-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="577" height="379" src="img/review/cl-friction-ca581d7-1440.webp" alt="Follow disc 4 along the splines of hub 5. Open full size."></a>
</div>

**320 × 844 · Dark · Clutch open**

<div class="review-pair">
  <a href="img/review/cl-friction-a264722-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="155" src="img/review/cl-friction-a264722-320.webp" alt="The three faces have solid fills. Open full size."></a>
  <a href="img/review/cl-friction-ca581d7-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="190" src="img/review/cl-friction-ca581d7-320.webp" alt="Follow disc 4 along the splines of hub 5. Open full size."></a>
</div>

## Clutch kit

<!-- Compared: coupling.md `img/clutch-kit-pressure-plate-disc.jpg` with inline numbered overlay (expand) -->

**Clutch kit · Ready for human review** · [Open the chapter](coupling.md#the-friction-clutch) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Find disc 4 and its toothed centre, 5. The larger numbers leave the spring fingers and hub visible. The cover of assembly 1 hides the pressure plate.

Photo by dave_7 from Lethbridge, Canada, [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0/), [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Clutch_Kit_(553673775).jpg). Numbered overlays added.

Chromium 156.0.8078.79 · Reduced motion · [Before (a264722)](https://github.com/leaukojo/carlito/commit/a26472225eb40e9d68fc1450ab8c6b8fe7061531) · [After (ca581d7)](https://github.com/leaukojo/carlito/commit/ca581d7ef054364edf05a8e5c06c0e94e9b33173)

**1440 × 900 · Light · Kit expanded**

<div class="review-pair">
  <a href="img/review/cl-kit-a264722-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="641" height="481" src="img/review/cl-kit-a264722-1440.webp" alt="Small numbers mark seven parts. Open full size."></a>
  <a href="img/review/cl-kit-ca581d7-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="641" height="481" src="img/review/cl-kit-ca581d7-1440.webp" alt="Find disc 4 and its toothed centre, 5. Open full size."></a>
</div>

**320 × 844 · Dark · Kit expanded**

<div class="review-pair">
  <a href="img/review/cl-kit-a264722-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="194" src="img/review/cl-kit-a264722-320.webp" alt="Small numbers mark seven parts. Open full size."></a>
  <a href="img/review/cl-kit-ca581d7-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="194" src="img/review/cl-kit-ca581d7-320.webp" alt="Find disc 4 and its toothed centre, 5. Open full size."></a>
</div>

## Diaphragm spring

<!-- Compared: coupling.md Widget `diaphragm-spring` -->

**Diaphragm spring · Ready for human review** · [Open the chapter](coupling.md#the-friction-clutch) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Look for the orange plate in assembly 1 in both views. As bearing 3 pushes left, spring 2 pivots and the plate moves right, freeing disc 4.

Chromium 156.0.8078.79 · Reduced motion · [Before (a264722)](https://github.com/leaukojo/carlito/commit/a26472225eb40e9d68fc1450ab8c6b8fe7061531) · [After (ca581d7)](https://github.com/leaukojo/carlito/commit/ca581d7ef054364edf05a8e5c06c0e94e9b33173)

**1440 × 900 · Light · Pedal fully pressed**

<div class="review-pair">
  <a href="img/review/cl-spring-a264722-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="1003" src="img/review/cl-spring-a264722-1440.webp" alt="The plate in the upper view is grey. Open full size."></a>
  <a href="img/review/cl-spring-ca581d7-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="1004" src="img/review/cl-spring-ca581d7-1440.webp" alt="Look for the orange plate in assembly 1 in both views. Open full size."></a>
</div>

**320 × 844 · Dark · Pedal fully pressed**

<div class="review-pair">
  <a href="img/review/cl-spring-a264722-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="471" src="img/review/cl-spring-a264722-320.webp" alt="The plate in the upper view is grey. Open full size."></a>
  <a href="img/review/cl-spring-ca581d7-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="486" src="img/review/cl-spring-ca581d7-320.webp" alt="Look for the orange plate in assembly 1 in both views. Open full size."></a>
</div>

## Fan and pinwheel

<!-- Compared: coupling.md Widget `coupling-fans` (air) -->

**Fan and pinwheel · Ready for human review** · [Open the chapter](coupling.md#a-fan-and-a-pinwheel) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Trace the three jets to the folded blades. Hold the pinwheel still with the resistance control. The air keeps moving even as the share turning the pinwheel falls to zero.

Chromium 156.0.8078.79 · Reduced motion · [Before (a264722)](https://github.com/leaukojo/carlito/commit/a26472225eb40e9d68fc1450ab8c6b8fe7061531) · [After (ca581d7)](https://github.com/leaukojo/carlito/commit/ca581d7ef054364edf05a8e5c06c0e94e9b33173)

**1440 × 900 · Light · 800 rpm · No resistance**

<div class="review-pair">
  <a href="img/review/cl-air-a264722-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="592" src="img/review/cl-air-a264722-1440.webp" alt="The air passes between two small rotors. Open full size."></a>
  <a href="img/review/cl-air-ca581d7-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="695" src="img/review/cl-air-ca581d7-1440.webp" alt="Trace the three jets to the folded blades. Open full size."></a>
</div>

**320 × 844 · Dark · 800 rpm · No resistance**

<div class="review-pair">
  <a href="img/review/cl-air-a264722-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="476" src="img/review/cl-air-a264722-320.webp" alt="The air passes between two small rotors. Open full size."></a>
  <a href="img/review/cl-air-ca581d7-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="527" src="img/review/cl-air-ca581d7-320.webp" alt="Trace the three jets to the folded blades. Open full size."></a>
</div>

## Open oil bath

<!-- Compared: coupling.md Widget `coupling-fans` (oil) -->

**Open oil bath · Ready for human review** · [Open the chapter](coupling.md#replace-air-with-oil) · [See the checks](illustration-review.md#clutch-and-torque-converter)

The oil surface and tank walls frame the same two wheels. Follow the arrows past the turbine into the open bath.

Chromium 156.0.8078.79 · Reduced motion · [Before (a264722)](https://github.com/leaukojo/carlito/commit/a26472225eb40e9d68fc1450ab8c6b8fe7061531) · [After (ca581d7)](https://github.com/leaukojo/carlito/commit/ca581d7ef054364edf05a8e5c06c0e94e9b33173)

**1440 × 900 · Light · 800 rpm · No resistance**

<div class="review-pair">
  <a href="img/review/cl-oil-a264722-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="593" src="img/review/cl-oil-a264722-1440.webp" alt="A tinted background represents oil. Open full size."></a>
  <a href="img/review/cl-oil-ca581d7-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="694" src="img/review/cl-oil-ca581d7-1440.webp" alt="The oil surface and tank walls frame the same two wheels. Open full size."></a>
</div>

**320 × 844 · Dark · 800 rpm · No resistance**

<div class="review-pair">
  <a href="img/review/cl-oil-a264722-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="452" src="img/review/cl-oil-a264722-320.webp" alt="A tinted background represents oil. Open full size."></a>
  <a href="img/review/cl-oil-ca581d7-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="527" src="img/review/cl-oil-ca581d7-320.webp" alt="The oil surface and tank walls frame the same two wheels. Open full size."></a>
</div>

## Oil return passage

<!-- Compared: coupling.md Widget `coupling-fans` (housing) -->

**Oil return passage · Ready for human review** · [Open the chapter](coupling.md#add-a-housing) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Follow the upper arrow from the impeller to the turbine. The oil turns down at the right, returns below the divider and rises on the left. Remove the housing to see the oil disperse.

Chromium 156.0.8078.79 · Reduced motion · [Before (a264722)](https://github.com/leaukojo/carlito/commit/a26472225eb40e9d68fc1450ab8c6b8fe7061531) · [After (ca581d7)](https://github.com/leaukojo/carlito/commit/ca581d7ef054364edf05a8e5c06c0e94e9b33173)

**1440 × 900 · Light · Housing fitted · 800 rpm · No resistance**

<div class="review-pair">
  <a href="img/review/cl-housing-a264722-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="666" src="img/review/cl-housing-a264722-1440.webp" alt="Two paths meet at the ends of the passage. Open full size."></a>
  <a href="img/review/cl-housing-ca581d7-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="739" src="img/review/cl-housing-ca581d7-1440.webp" alt="Follow the upper arrow from the impeller to the turbine. Open full size."></a>
</div>

**320 × 844 · Dark · Housing fitted · 800 rpm · No resistance**

<div class="review-pair">
  <a href="img/review/cl-housing-a264722-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="493" src="img/review/cl-housing-a264722-320.webp" alt="Two paths meet at the ends of the passage. Open full size."></a>
  <a href="img/review/cl-housing-ca581d7-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="571" src="img/review/cl-housing-ca581d7-320.webp" alt="Follow the upper arrow from the impeller to the turbine. Open full size."></a>
</div>

## Shaped wheels

<!-- Compared: coupling.md `img/fluid-coupling-wheels.svg` -->

**Shaped wheels · Ready for human review** · [Open the chapter](coupling.md#shape-the-two-wheels) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Find the smaller guide ring crossing the sixteen blades inside each bowl. The orange impeller faces the blue turbine when assembled.

Chromium 156.0.8078.79 · Reduced motion · [Before (76d13e2)](https://github.com/leaukojo/carlito/commit/76d13e25d49f3b6de3a7edff70f4b686b6193558) · [After (9194474)](https://github.com/leaukojo/carlito/commit/9194474eac2a72d0b9ed89ee593f6ea54280e7dd)

**1440 × 900 · Light · Open faces**

<div class="review-pair">
  <a href="img/review/cl-wheels-76d13e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="361" src="img/review/cl-wheels-76d13e2-1440.webp" alt="The calls point to the shell and blades. Open full size."></a>
  <a href="img/review/cl-wheels-9194474-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="464" src="img/review/cl-wheels-9194474-1440.webp" alt="Find the smaller guide ring crossing the sixteen blades inside each bowl. Open full size."></a>
</div>

**320 × 844 · Dark · Open faces**

<div class="review-pair">
  <a href="img/review/cl-wheels-76d13e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="136" src="img/review/cl-wheels-76d13e2-320.webp" alt="The calls point to the shell and blades. Open full size."></a>
  <a href="img/review/cl-wheels-9194474-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="175" src="img/review/cl-wheels-9194474-320.webp" alt="Find the smaller guide ring crossing the sixteen blades inside each bowl. Open full size."></a>
</div>

## Fluid coupling section

<!-- Compared: coupling.md Widget `coupling-fans` (shaped wheels) -->

**Fluid coupling section · Ready for human review** · [Open the chapter](coupling.md#shape-the-two-wheels) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Pause as the blades cross the green planes. Follow the oil out through the impeller, across at the rim, in through the turbine and back near the shaft. The lower loop mirrors the upper one.

Chromium 156.0.8078.79 · Reduced motion · [Before (76d13e2)](https://github.com/leaukojo/carlito/commit/76d13e25d49f3b6de3a7edff70f4b686b6193558) · [After (9194474)](https://github.com/leaukojo/carlito/commit/9194474eac2a72d0b9ed89ee593f6ea54280e7dd)

**1440 × 900 · Light · Show blades · 800 rpm · No resistance**

<div class="review-pair">
  <a href="img/review/cl-section-76d13e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="580" src="img/review/cl-section-76d13e2-1440.webp" alt="Two arrows mark each circuit. Open full size."></a>
  <a href="img/review/cl-section-9194474-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="716" src="img/review/cl-section-9194474-1440.webp" alt="Pause as the blades cross the green planes. Open full size."></a>
</div>

**320 × 844 · Dark · Show blades · 800 rpm · No resistance**

<div class="review-pair">
  <a href="img/review/cl-section-76d13e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="860" src="img/review/cl-section-76d13e2-320.webp" alt="Two arrows mark each circuit. Open full size."></a>
  <a href="img/review/cl-section-9194474-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="1005" src="img/review/cl-section-9194474-320.webp" alt="Pause as the blades cross the green planes. Open full size."></a>
</div>

## Tangential force

<!-- Compared: coupling.md Shaped wheels help -->

**Tangential force · Ready for human review** · [Open the chapter](coupling.md#shape-the-two-wheels) · [See the checks](illustration-review.md#clutch-and-torque-converter)

The green arrow points right along the tangent to the far blade. Follow the clockwise rotation around the hub. The blue arrows in the section show a different direction of motion.

Chromium 156.0.8078.79 · Reduced motion · [Before (76d13e2)](https://github.com/leaukojo/carlito/commit/76d13e25d49f3b6de3a7edff70f4b686b6193558) · [After (9194474)](https://github.com/leaukojo/carlito/commit/9194474eac2a72d0b9ed89ee593f6ea54280e7dd)

**1440 × 900 · Light · What turns the turbine?**

<div class="review-pair">
  <a href="img/review/cl-force-76d13e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="465" height="395" src="img/review/cl-force-76d13e2-1440.webp" alt="A thin line picks out the far blade. Open full size."></a>
  <a href="img/review/cl-force-9194474-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="465" height="434" src="img/review/cl-force-9194474-1440.webp" alt="The green arrow points right along the tangent to the far blade. Open full size."></a>
</div>

**320 × 844 · Dark · What turns the turbine?**

<div class="review-pair">
  <a href="img/review/cl-force-76d13e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="254" height="451" src="img/review/cl-force-76d13e2-320.webp" alt="A thin line picks out the far blade. Open full size."></a>
  <a href="img/review/cl-force-9194474-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="266" height="413" src="img/review/cl-force-9194474-320.webp" alt="The green arrow points right along the tangent to the far blade. Open full size."></a>
</div>

## Stator blades

<!-- Compared: coupling.md `img/stator.svg` -->

**Stator blades · Ready for human review** · [Open the chapter](coupling.md#add-a-stator) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Locate the green stator beside the shaft. In the enlarged passage below, follow the oil from the turbine on the right between two curved blades.

Chromium 156.0.8078.79 · Reduced motion · [Before (76d13e2)](https://github.com/leaukojo/carlito/commit/76d13e25d49f3b6de3a7edff70f4b686b6193558) · [After (9194474)](https://github.com/leaukojo/carlito/commit/9194474eac2a72d0b9ed89ee593f6ea54280e7dd)

**1440 × 900 · Light · Stator and two sections**

<div class="review-pair">
  <a href="img/review/cl-stator-76d13e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="638" src="img/review/cl-stator-76d13e2-1440.webp" alt="Two small sections share a row. Open full size."></a>
  <a href="img/review/cl-stator-9194474-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="513" height="628" src="img/review/cl-stator-9194474-1440.webp" alt="Locate the green stator beside the shaft. Open full size."></a>
</div>

**320 × 844 · Dark · Stator and two sections**

<div class="review-pair">
  <a href="img/review/cl-stator-76d13e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="239" src="img/review/cl-stator-76d13e2-320.webp" alt="Two small sections share a row. Open full size."></a>
  <a href="img/review/cl-stator-9194474-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="354" src="img/review/cl-stator-9194474-320.webp" alt="Locate the green stator beside the shaft. Open full size."></a>
</div>

## Stator reaction

<!-- Compared: coupling.md Widget `coupling-fans` (stator) -->

**Stator reaction · Ready for human review** · [Open the chapter](coupling.md#add-a-stator) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Watch the two blade rows rise at different speeds. Adding the stator turns the return flow upward and reverses the force arrow. With 100 N·m at the impeller, the example turbine torque rises from 100 to 160 N·m.

Chromium 156.0.8078.79 · Reduced motion · [Before (76d13e2)](https://github.com/leaukojo/carlito/commit/76d13e25d49f3b6de3a7edff70f4b686b6193558) · [After (9194474)](https://github.com/leaukojo/carlito/commit/9194474eac2a72d0b9ed89ee593f6ea54280e7dd)

**1440 × 900 · Light · With stator · 1000 rpm input**

<div class="review-pair">
  <a href="img/review/cl-return-76d13e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="1026" src="img/review/cl-return-76d13e2-1440.webp" alt="Only the impeller blades move in the close-up. Open full size."></a>
  <a href="img/review/cl-return-9194474-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="919" src="img/review/cl-return-9194474-1440.webp" alt="Watch the two blade rows rise at different speeds. Open full size."></a>
</div>

**320 × 844 · Dark · With stator · 1000 rpm input**

<div class="review-pair">
  <a href="img/review/cl-return-76d13e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="588" src="img/review/cl-return-76d13e2-320.webp" alt="Only the impeller blades move in the close-up. Open full size."></a>
  <a href="img/review/cl-return-9194474-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="634" src="img/review/cl-return-9194474-320.webp" alt="Watch the two blade rows rise at different speeds. Open full size."></a>
</div>

## Stator cutting plane

<!-- Compared: coupling.md Stator help -->

**Stator cutting plane · Ready for human review** · [Open the chapter](coupling.md#add-a-stator) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Each green plane crosses a hub and two sides of its trough. Match the impeller on the left and turbine on the right to the section.

Chromium 156.0.8078.79 · Reduced motion · [Before (76d13e2)](https://github.com/leaukojo/carlito/commit/76d13e25d49f3b6de3a7edff70f4b686b6193558) · [After (9194474)](https://github.com/leaukojo/carlito/commit/9194474eac2a72d0b9ed89ee593f6ea54280e7dd)

**1440 × 900 · Light · Where is the cut?**

<div class="review-pair">
  <a href="img/review/cl-cut-76d13e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="545" height="331" src="img/review/cl-cut-76d13e2-1440.webp" alt="Two unlabelled wheels sit behind shaded planes. Open full size."></a>
  <a href="img/review/cl-cut-9194474-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="545" height="427" src="img/review/cl-cut-9194474-1440.webp" alt="Each green plane crosses a hub and two sides of its trough. Open full size."></a>
</div>

**320 × 844 · Dark · Where is the cut?**

<div class="review-pair">
  <a href="img/review/cl-cut-76d13e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="254" height="362" src="img/review/cl-cut-76d13e2-320.webp" alt="Two unlabelled wheels sit behind shaded planes. Open full size."></a>
  <a href="img/review/cl-cut-9194474-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="266" height="339" src="img/review/cl-cut-9194474-320.webp" alt="Each green plane crosses a hub and two sides of its trough. Open full size."></a>
</div>

## Stator freewheel

<!-- Compared: coupling.md `img/stator-freewheel.svg` -->

**Stator freewheel · Ready for human review** · [Open the chapter](coupling.md#let-the-stator-turn-one-way) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Read from right to left. Compare the last two rows at the same turbine speed. The oil strikes the stuck blade but passes between the moving blades when the stator freewheels.

Chromium 156.0.8078.79 · Reduced motion · [Before (76d13e2)](https://github.com/leaukojo/carlito/commit/76d13e25d49f3b6de3a7edff70f4b686b6193558) · [After (9194474)](https://github.com/leaukojo/carlito/commit/9194474eac2a72d0b9ed89ee593f6ea54280e7dd)

**1440 × 900 · Light · Three return paths · First frame**

<div class="review-pair">
  <a href="img/review/cl-free-76d13e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="716" src="img/review/cl-free-76d13e2-1440.webp" alt="Small headings carry the comparison. Open full size."></a>
  <a href="img/review/cl-free-9194474-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="513" height="671" src="img/review/cl-free-9194474-1440.webp" alt="Read from right to left. Open full size."></a>
</div>

**320 × 844 · Dark · Three return paths · First frame**

<div class="review-pair">
  <a href="img/review/cl-free-76d13e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="269" src="img/review/cl-free-76d13e2-320.webp" alt="Small headings carry the comparison. Open full size."></a>
  <a href="img/review/cl-free-9194474-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="379" src="img/review/cl-free-9194474-320.webp" alt="Read from right to left. Open full size."></a>
</div>

## Lock-up clutch

<!-- Compared: coupling.md Widget `coupling-fans` (lock-up) -->

**Lock-up clutch · Ready for human review** · [Open the chapter](coupling.md#add-the-lock-up-clutch) · [See the checks](illustration-review.md#clutch-and-torque-converter)

The engine still drives from the left. Trace the cover around the turbine to the impeller on the right. Closing the clutch brings the plate against the cover and reduces slip from 100 rpm to zero.

Chromium 156.0.8078.79 · Reduced motion · [Before (76d13e2)](https://github.com/leaukojo/carlito/commit/76d13e25d49f3b6de3a7edff70f4b686b6193558) · [After (9194474)](https://github.com/leaukojo/carlito/commit/9194474eac2a72d0b9ed89ee593f6ea54280e7dd)

**1440 × 900 · Light · Clutch open · 2000 rpm input**

<div class="review-pair">
  <a href="img/review/cl-lock-76d13e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="724" src="img/review/cl-lock-76d13e2-1440.webp" alt="The wheel order changes without a heading. Open full size."></a>
  <a href="img/review/cl-lock-9194474-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="692" src="img/review/cl-lock-9194474-1440.webp" alt="The engine still drives from the left. Open full size."></a>
</div>

**320 × 844 · Dark · Clutch open · 2000 rpm input**

<div class="review-pair">
  <a href="img/review/cl-lock-76d13e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="475" src="img/review/cl-lock-76d13e2-320.webp" alt="The wheel order changes without a heading. Open full size."></a>
  <a href="img/review/cl-lock-9194474-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="649" src="img/review/cl-lock-9194474-320.webp" alt="The engine still drives from the left. Open full size."></a>
</div>

## Lock-up cutting plane

<!-- Compared: coupling.md Lock-up help -->

**Lock-up cutting plane · Ready for human review** · [Open the chapter](coupling.md#add-the-lock-up-clutch) · [See the checks](illustration-review.md#clutch-and-torque-converter)

The labels put the turbine on the left and the impeller on the right, matching the lock-up view. The cutting planes still pass through both hubs.

Chromium 156.0.8078.79 · Reduced motion · [Before (76d13e2)](https://github.com/leaukojo/carlito/commit/76d13e25d49f3b6de3a7edff70f4b686b6193558) · [After (9194474)](https://github.com/leaukojo/carlito/commit/9194474eac2a72d0b9ed89ee593f6ea54280e7dd)

**1440 × 900 · Light · Where is the cut?**

<div class="review-pair">
  <a href="img/review/cl-reverse-76d13e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="545" height="331" src="img/review/cl-reverse-76d13e2-1440.webp" alt="The order is conveyed by colour alone. Open full size."></a>
  <a href="img/review/cl-reverse-9194474-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="545" height="428" src="img/review/cl-reverse-9194474-1440.webp" alt="The labels put the turbine on the left and the impeller on the right, matching the lock-up view. Open full size."></a>
</div>

**320 × 844 · Dark · Where is the cut?**

<div class="review-pair">
  <a href="img/review/cl-reverse-76d13e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="254" height="363" src="img/review/cl-reverse-76d13e2-320.webp" alt="The order is conveyed by colour alone. Open full size."></a>
  <a href="img/review/cl-reverse-9194474-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="266" height="339" src="img/review/cl-reverse-9194474-320.webp" alt="The labels put the turbine on the left and the impeller on the right, matching the lock-up view. Open full size."></a>
</div>

## Dual clutch paths

<!-- Compared: coupling.md `img/dual-clutch-paths.svg` -->

**Dual clutch paths · Ready for human review** · [Open the chapter](coupling.md#dual-clutch) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Follow the two routes from the engine. First and third share clutch 1. Second and fourth share clutch 2. The diagram shows gear choices, not simultaneous engagement.

Chromium 156.0.8078.79 · Reduced motion · [Before (76d13e2)](https://github.com/leaukojo/carlito/commit/76d13e25d49f3b6de3a7edff70f4b686b6193558) · [After (9194474)](https://github.com/leaukojo/carlito/commit/9194474eac2a72d0b9ed89ee593f6ea54280e7dd)

**1440 × 900 · Light · Two paths**

<div class="review-pair">
  <a href="img/review/cl-dual-76d13e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="545" height="179" src="img/review/cl-dual-76d13e2-1440.webp" alt="Boxes group the gears by parity. Open full size."></a>
  <a href="img/review/cl-dual-9194474-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="561" height="294" src="img/review/cl-dual-9194474-1440.webp" alt="Follow the two routes from the engine. Open full size."></a>
</div>

**320 × 844 · Dark · Two paths**

<div class="review-pair">
  <a href="img/review/cl-dual-76d13e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="95" src="img/review/cl-dual-76d13e2-320.webp" alt="Boxes group the gears by parity. Open full size."></a>
  <a href="img/review/cl-dual-9194474-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="152" src="img/review/cl-dual-9194474-320.webp" alt="Follow the two routes from the engine. Open full size."></a>
</div>

## Converter torque ratio

<!-- Compared: coupling.md `img/converter.svg` (expand) -->

**Converter torque ratio · Ready for human review** · [Open the chapter](coupling.md#what-carlito-simulates) · [See the checks](illustration-review.md#clutch-and-torque-converter)

Read the speed ratio along the bottom. The multiplier drops from 2 at stall to 1 at 0.9 and stays there. The shaded band marks only the speed condition for lock-up.

Chromium 156.0.8078.79 · Reduced motion · [Before (76d13e2)](https://github.com/leaukojo/carlito/commit/76d13e25d49f3b6de3a7edff70f4b686b6193558) · [After (9194474)](https://github.com/leaukojo/carlito/commit/9194474eac2a72d0b9ed89ee593f6ea54280e7dd)

**1440 × 900 · Light · Simulation details expanded**

<div class="review-pair">
  <a href="img/review/cl-ratio-76d13e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="493" src="img/review/cl-ratio-76d13e2-1440.webp" alt="A note about stall sits inside the plot. Open full size."></a>
  <a href="img/review/cl-ratio-9194474-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="561" height="432" src="img/review/cl-ratio-9194474-1440.webp" alt="Read the speed ratio along the bottom. Open full size."></a>
</div>

**320 × 844 · Dark · Simulation details expanded**

<div class="review-pair">
  <a href="img/review/cl-ratio-76d13e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="173" src="img/review/cl-ratio-76d13e2-320.webp" alt="A note about stall sits inside the plot. Open full size."></a>
  <a href="img/review/cl-ratio-9194474-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="199" src="img/review/cl-ratio-9194474-320.webp" alt="Read the speed ratio along the bottom. Open full size."></a>
</div>

## Wet multi-plate starting clutch

<!-- Compared: other-couplings.md `img/wet-multiplate-clutch.svg` -->

**Wet multi-plate starting clutch · Ready for human review** · [Open the chapter](other-couplings.md#wet-multi-plate-starting-clutch) · [See the checks](illustration-review.md#other-couplings)

Find the five gaps in the top section. In the lower section the piston has moved left by their combined width. Follow the outer tabs to the engine drum and the inner teeth to the gearbox hub.

Chromium 156.0.8078.79 · Reduced motion · [Before (5a13566)](https://github.com/leaukojo/carlito/commit/5a1356672cc13a3dcae6cb69a83fbe0e4d7bac66) · [After (876f47a)](https://github.com/leaukojo/carlito/commit/876f47ad0b11ac5554b8c2354684f83b94af7db3)

**1440 × 900 · Light · Gripping at 5 s**

<div class="review-pair">
  <a href="img/review/oc-wet-5a13566-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="577" height="1100" src="img/review/oc-wet-5a13566-1440.webp" alt="The cutaway, side section and end views share a ten-second cycle. Open full size."></a>
  <a href="img/review/oc-wet-876f47a-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="561" height="884" src="img/review/oc-wet-876f47a-1440.webp" alt="Find the five gaps in the top section. Open full size."></a>
</div>

**320 × 844 · Dark · Open at 0 s**

<div class="review-pair">
  <a href="img/review/oc-wet-5a13566-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="551" src="img/review/oc-wet-5a13566-320.webp" alt="The cutaway, side section and end views share a ten-second cycle. Open full size."></a>
  <a href="img/review/oc-wet-876f47a-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="456" src="img/review/oc-wet-876f47a-320.webp" alt="Find the five gaps in the top section. Open full size."></a>
</div>

## Centrifugal clutch

<!-- Compared: other-couplings.md `img/centrifugal-clutch.svg` -->

**Centrifugal clutch · Ready for human review** · [Open the chapter](other-couplings.md#centrifugal-clutch) · [See the checks](illustration-review.md#other-couplings)

The same two shoes slide outward on their guides. At idle there is a gap around both linings. At higher speed the springs stretch and the linings meet the drum.

Chromium 156.0.8078.79 · Reduced motion · [Before (5a13566)](https://github.com/leaukojo/carlito/commit/5a1356672cc13a3dcae6cb69a83fbe0e4d7bac66) · [After (876f47a)](https://github.com/leaukojo/carlito/commit/876f47ad0b11ac5554b8c2354684f83b94af7db3)

**1440 × 900 · Light · Idle and higher speed**

<div class="review-pair">
  <a href="img/review/oc-centrifugal-5a13566-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="545" height="263" src="img/review/oc-centrifugal-5a13566-1440.webp" alt="The shoe outlines grow as the speed increases. Open full size."></a>
  <a href="img/review/oc-centrifugal-876f47a-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="561" height="455" src="img/review/oc-centrifugal-876f47a-1440.webp" alt="The same two shoes slide outward on their guides. Open full size."></a>
</div>

**320 × 844 · Dark · Idle and higher speed**

<div class="review-pair">
  <a href="img/review/oc-centrifugal-5a13566-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="140" src="img/review/oc-centrifugal-5a13566-320.webp" alt="The shoe outlines grow as the speed increases. Open full size."></a>
  <a href="img/review/oc-centrifugal-876f47a-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="234" src="img/review/oc-centrifugal-876f47a-320.webp" alt="The same two shoes slide outward on their guides. Open full size."></a>
</div>

## Magnetic powder clutch

<!-- Compared: other-couplings.md `img/magnetic-powder-clutch.svg` -->

**Magnetic powder clutch · Ready for human review** · [Open the chapter](other-couplings.md#magnetic-powder-clutch) · [See the checks](illustration-review.md#other-couplings)

Look across the same gap with the current off and on. The same 42 grains form seven chains in the lower view. With motion enabled, the stripes on both surfaces move with the chains.

Chromium 156.0.8078.79 · Reduced motion · [Before (5a13566)](https://github.com/leaukojo/carlito/commit/5a1356672cc13a3dcae6cb69a83fbe0e4d7bac66) · [After (876f47a)](https://github.com/leaukojo/carlito/commit/876f47ad0b11ac5554b8c2354684f83b94af7db3)

**1440 × 900 · Light · Current on at 4 s**

<div class="review-pair">
  <a href="img/review/oc-powder-5a13566-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="545" height="276" src="img/review/oc-powder-5a13566-1440.webp" alt="One window alternates between loose powder and chains. Open full size."></a>
  <a href="img/review/oc-powder-876f47a-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="561" height="542" src="img/review/oc-powder-876f47a-1440.webp" alt="Look across the same gap with the current off and on. Open full size."></a>
</div>

**320 × 844 · Dark · Current off at 0 s**

<div class="review-pair">
  <a href="img/review/oc-powder-5a13566-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="146" src="img/review/oc-powder-5a13566-320.webp" alt="One window alternates between loose powder and chains. Open full size."></a>
  <a href="img/review/oc-powder-876f47a-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="279" src="img/review/oc-powder-876f47a-320.webp" alt="Look across the same gap with the current off and on. Open full size."></a>
</div>

## Gearbox overview

<!-- Compared: gearbox.md `img/gearbox-overview.svg` -->

**Gearbox overview · Ready for human review** · [Open the chapter](gearbox.md) · [See the checks](illustration-review.md#gearbox-and-shifting)

Read down the output column. Reducing speed to a third triples the torque before losses. Both rows start with 30 rpm and 10 N·m.

Chromium 156.0.8078.79 · Reduced motion · [Before (204e23e)](https://github.com/leaukojo/carlito/commit/204e23e22ed2cd77a8308bb0cd8b4c74437d98db) · [After (89f4b9f)](https://github.com/leaukojo/carlito/commit/89f4b9f28a516756963a0e9a6e59e06a90306c1a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/gb-overview-204e23e-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="545" height="179" src="img/review/gb-overview-204e23e-1440.webp" alt="The driving scenes share a small output box. Open full size."></a>
  <a href="img/review/gb-overview-89f4b9f-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="577" height="469" src="img/review/gb-overview-89f4b9f-1440.webp" alt="The trailer climbs in low gear. The same car cruises in high gear. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/gb-overview-204e23e-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="95" src="img/review/gb-overview-204e23e-320.webp" alt="The driving scenes share a small output box. Open full size."></a>
  <a href="img/review/gb-overview-89f4b9f-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="235" src="img/review/gb-overview-89f4b9f-320.webp" alt="The trailer climbs in low gear. The same car cruises in high gear. Open full size."></a>
</div>

## Tractor cutaway

<!-- Compared: gearbox.md `img/tractor-cutaway.jpg` (crop) -->
<!-- Compared: gearbox.md `img/tractor-cutaway.jpg` (full) -->

**Tractor cutaway · Ready for human review** · [Open the chapter](gearbox.md#what-a-gearbox-looks-like) · [See the checks](illustration-review.md#gearbox-and-shifting)

Find the frame beneath the seat, then follow the dashed shaft axes in the enlarged view. The photograph alone does not establish which shaft drives which.

[Full photo](img/tractor-cutaway.jpg) by Kozuch, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/), [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:John_Deere_3350_tractor_cut_cabin.JPG). The guide adds a crop and markers.

Chromium 156.0.8078.79 · Reduced motion · [Before (204e23e)](https://github.com/leaukojo/carlito/commit/204e23e22ed2cd77a8308bb0cd8b4c74437d98db) · [After (89f4b9f)](https://github.com/leaukojo/carlito/commit/89f4b9f28a516756963a0e9a6e59e06a90306c1a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/gb-tractor-204e23e-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="308" src="img/review/gb-tractor-204e23e-1440.webp" alt="A gearbox detail beside the full tractor cutaway. Open full size."></a>
  <a href="img/review/gb-tractor-89f4b9f-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="309" src="img/review/gb-tractor-89f4b9f-1440.webp" alt="The frame locates the detail and two dashed lines follow the shafts. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/gb-tractor-204e23e-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="116" src="img/review/gb-tractor-204e23e-320.webp" alt="A gearbox detail beside the full tractor cutaway. Open full size."></a>
  <a href="img/review/gb-tractor-89f4b9f-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="116" src="img/review/gb-tractor-89f4b9f-320.webp" alt="The frame locates the detail and two dashed lines follow the shafts. Open full size."></a>
</div>

## Gear pair

<!-- Compared: gearbox.md Widget `gear-pair` -->

**Gear pair · Ready for human review** · [Open the chapter](gearbox.md#what-a-gear-does) · [See the checks](illustration-review.md#gearbox-and-shifting)

The low gear moves from second to first in reading order. Its 30 N·m output can overcome the illustrated 20 N·m load. The 10 N·m output stalls. With reduced motion, press Play before adding the obstacle to see the approach.

Chromium 156.0.8078.79 · Reduced motion · [Before (204e23e)](https://github.com/leaukojo/carlito/commit/204e23e22ed2cd77a8308bb0cd8b4c74437d98db) · [After (89f4b9f)](https://github.com/leaukojo/carlito/commit/89f4b9f28a516756963a0e9a6e59e06a90306c1a)

**1440 × 900 · Light · 1 s after adding the obstacle**

<div class="review-pair">
  <a href="img/review/gb-pair-204e23e-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="265" src="img/review/gb-pair-204e23e-1440.webp" alt="Two detached arms approach identical obstacles. Open full size."></a>
  <a href="img/review/gb-pair-89f4b9f-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="397" src="img/review/gb-pair-89f4b9f-1440.webp" alt="Each arm turns on its output shaft. High gear has stopped. Open full size."></a>
</div>

**320 × 844 · Dark · 1 s after adding the obstacle**

<div class="review-pair">
  <a href="img/review/gb-pair-204e23e-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="367" src="img/review/gb-pair-204e23e-320.webp" alt="Two detached arms approach identical obstacles. Open full size."></a>
  <a href="img/review/gb-pair-89f4b9f-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="593" src="img/review/gb-pair-89f4b9f-320.webp" alt="Each arm turns on its output shaft. High gear has stopped. Open full size."></a>
</div>

## Bicycle gears

<!-- Compared: gearbox.md Widget `bicycle-gears` (expand) -->

**Bicycle gears · Ready for human review** · [Open the chapter](gearbox.md#bicycle-gears) · [See the checks](illustration-review.md#gearbox-and-shifting)

Open Bicycle gears. Start at the pedal on the right and follow the chain to the rear wheel. One pedal turn gives two wheel turns with 16 rear teeth. With 36 teeth the wheel falls just short of one turn. The drawing omits the chain tensioner.

Chromium 156.0.8078.79 · Reduced motion · [Before (7c6c2b6)](https://github.com/leaukojo/carlito/commit/7c6c2b65c4cd591960bb26eefe4fd873e40ab932) · [After (d49762f)](https://github.com/leaukojo/carlito/commit/d49762fce41e2cc0f547b007f3071e92a522ca48)

**1440 × 900 · Light · 16 rear teeth**

<div class="review-pair">
  <a href="img/review/gb-bike-7c6c2b6-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="369" src="img/review/gb-bike-7c6c2b6-1440.webp" alt="The wheel is on the right and the result appears below the chain. Open full size."></a>
  <a href="img/review/gb-bike-d49762f-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="534" src="img/review/gb-bike-d49762f-1440.webp" alt="The circles under the rear wheel show how far it turns for one pedal turn. Open full size."></a>
</div>

**320 × 844 · Dark · 36 rear teeth**

<div class="review-pair">
  <a href="img/review/gb-climb-7c6c2b6-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="307" src="img/review/gb-climb-7c6c2b6-320.webp" alt="The wheel is on the right and the result appears below the chain. Open full size."></a>
  <a href="img/review/gb-climb-d49762f-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="381" src="img/review/gb-climb-d49762f-320.webp" alt="The circles under the rear wheel show how far it turns for one pedal turn. Open full size."></a>
</div>

## Transfer case

<!-- Compared: gearbox.md `img/transfer-case.svg` (expand) -->

**Transfer case · Ready for human review** · [Open the chapter](gearbox.md#transfer-case) · [See the checks](illustration-review.md#gearbox-and-shifting)

Open Transfer case. Follow the arrows to the front and rear axles. Each output makes four turns in high range and one in low range for the same four turns from the gearbox. The 4:1 reduction counts input turns per output turn.

Chromium 156.0.8078.79 · Reduced motion · [Before (7c6c2b6)](https://github.com/leaukojo/carlito/commit/7c6c2b65c4cd591960bb26eefe4fd873e40ab932) · [After (d49762f)](https://github.com/leaukojo/carlito/commit/d49762fce41e2cc0f547b007f3071e92a522ca48)

**1440 × 900 · Light · Both ranges**

<div class="review-pair">
  <a href="img/review/gb-case-7c6c2b6-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="545" height="214" src="img/review/gb-case-7c6c2b6-1440.webp" alt="One arrow leads from each range to a shared axle column. Open full size."></a>
  <a href="img/review/gb-case-d49762f-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="545" height="527" src="img/review/gb-case-d49762f-1440.webp" alt="Two shafts leave the case. The rows count turns per output. Open full size."></a>
</div>

**320 × 844 · Dark · Both ranges**

<div class="review-pair">
  <a href="img/review/gb-case-7c6c2b6-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="101" src="img/review/gb-case-7c6c2b6-320.webp" alt="One arrow leads from each range to a shared axle column. Open full size."></a>
  <a href="img/review/gb-case-d49762f-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="250" src="img/review/gb-case-d49762f-320.webp" alt="Two shafts leave the case. The rows count turns per output. Open full size."></a>
</div>

## Speed and torque by gear

<!-- Compared: gearbox.md Widget `gear-speed` -->

**Speed and torque by gear · Ready for human review** · [Open the chapter](gearbox.md#speed-and-torque-by-gear) · [See the checks](illustration-review.md#gearbox-and-shifting)

Read the chosen column. At 5,900 rpm in first gear the saloon travels at 45.6 km/h. Use the button below the table to carry that speed to the shift graph. On the phone, find D12 among the 16 tractor gears and check all three acceleration values.

Chromium 156.0.8078.79 · Reduced motion · [Before (6388102)](https://github.com/leaukojo/carlito/commit/6388102330a820912c2cd72e0af0697ce4220df1) · [After (932ca06)](https://github.com/leaukojo/carlito/commit/932ca06f724a5707c4bc64ea30737d142956962e)

**1440 × 900 · Light · Saloon · D1 · 5,900 rpm**

<div class="review-pair">
  <a href="img/review/gb-gear-speed-6388102-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="756" src="img/review/gb-gear-speed-6388102-1440.webp" alt="The results run across four columns. Open full size."></a>
  <a href="img/review/gb-gear-speed-932ca06-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="692" src="img/review/gb-gear-speed-932ca06-1440.webp" alt="Each measurement has a row for idle, chosen speed and redline. Open full size."></a>
</div>

**320 × 844 · Dark · Tractor · D12 · 1,600 rpm**

<div class="review-pair">
  <a href="img/review/gb-gear-speed-6388102-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="717" src="img/review/gb-gear-speed-6388102-320.webp" alt="The results run across four columns. Open full size."></a>
  <a href="img/review/gb-gear-speed-932ca06-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="873" src="img/review/gb-gear-speed-932ca06-320.webp" alt="Each measurement has a row for idle, chosen speed and redline. Open full size."></a>
</div>

## Rev matching

<!-- Compared: gearbox.md Widget `rev-match` -->

**Rev matching · Ready for human review** · [Open the chapter](gearbox.md#what-happens-during-a-gear-change) · [See the checks](illustration-review.md#gearbox-and-shifting)

The dot marks the starting rpm. Follow the arrow down from 5,900 to about 3,810 rpm in the desktop example. On the phone the arrow points up. The saloon needs about 980 more rpm to go from sixth to fifth at 185.1 km/h.

Chromium 156.0.8078.79 · Reduced motion · [Before (6388102)](https://github.com/leaukojo/carlito/commit/6388102330a820912c2cd72e0af0697ce4220df1) · [After (932ca06)](https://github.com/leaukojo/carlito/commit/932ca06f724a5707c4bc64ea30737d142956962e)

**1440 × 900 · Light · D1 → D2 · 5,900 rpm in D1**

<div class="review-pair">
  <a href="img/review/gb-rev-match-6388102-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="563" src="img/review/gb-rev-match-6388102-1440.webp" alt="A label on the plot gives the rpm change. Open full size."></a>
  <a href="img/review/gb-rev-match-932ca06-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="584" src="img/review/gb-rev-match-932ca06-1440.webp" alt="The starting and target speeds sit below the graph with the road speed. Open full size."></a>
</div>

**320 × 844 · Dark · D6 → D5 · 5,900 rpm in D5**

<div class="review-pair">
  <a href="img/review/gb-rev-match-6388102-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="381" src="img/review/gb-rev-match-6388102-320.webp" alt="A label on the plot gives the rpm change. Open full size."></a>
  <a href="img/review/gb-rev-match-932ca06-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="440" src="img/review/gb-rev-match-932ca06-320.webp" alt="The starting and target speeds sit below the graph with the road speed. Open full size."></a>
</div>

## Constant mesh

<!-- Compared: gearbox-kinds.md `img/gearbox-pairs.svg` -->

**Constant mesh · Ready for human review** · [Open the chapter](gearbox-kinds.md#manual-gearbox) · [See the checks](illustration-review.md#kinds-of-gearbox)

Start at the orange contacts. Both pairs span the same shaft spacing. The 16-tooth driver turns its partner half as fast. The 20-tooth driver turns its partner faster than that.

Chromium 156.0.8078.79 · Reduced motion · [Before (f85d076)](https://github.com/leaukojo/carlito/commit/f85d07617e1a43b26d67bddd59a4ddb2452e4309) · [After (a48110f)](https://github.com/leaukojo/carlito/commit/a48110f199f5558662fc318dc677ae0cedd69588)

**1440 × 900 · Light · Both pairs**

<div class="review-pair">
  <a href="img/review/mg-pairs-f85d076-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="337" src="img/review/mg-pairs-f85d076-1440.webp" alt="Oblique view of two helical pairs. Open full size."></a>
  <a href="img/review/mg-pairs-a48110f-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="683" src="img/review/mg-pairs-a48110f-1440.webp" alt="Opposite tooth slopes and tooth counts on parallel shafts. Open full size."></a>
</div>

**320 × 844 · Dark · Both pairs**

<div class="review-pair">
  <a href="img/review/mg-pairs-f85d076-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="197" src="img/review/mg-pairs-f85d076-320.webp" alt="Oblique view of two helical pairs. Open full size."></a>
  <a href="img/review/mg-pairs-a48110f-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="257" src="img/review/mg-pairs-a48110f-320.webp" alt="Opposite tooth slopes and tooth counts on parallel shafts. Open full size."></a>
</div>

## Dog clutch in section

<!-- Compared: gearbox-kinds.md `img/dog-clutch-free.svg` -->
<!-- Compared: gearbox-kinds.md `img/dog-clutch-locked.svg` -->

**Dog clutch in section · Ready for human review** · [Open the chapter](gearbox-kinds.md#manual-gearbox) · [See the checks](illustration-review.md#kinds-of-gearbox)

Hold the shaft and gear still in both pictures. The blue collar slides right until its dogs fill the pockets. The bearing stays under the gear.

Chromium 156.0.8078.79 · Reduced motion · [Before (f85d076)](https://github.com/leaukojo/carlito/commit/f85d07617e1a43b26d67bddd59a4ddb2452e4309) · [After (a48110f)](https://github.com/leaukojo/carlito/commit/a48110f199f5558662fc318dc677ae0cedd69588)

**1440 × 900 · Light · Disengaged and engaged**

<div class="review-pair">
  <a href="img/review/mg-dogs-f85d076-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="313" src="img/review/mg-dogs-f85d076-1440.webp" alt="Two perspective views with callouts. Open full size."></a>
  <a href="img/review/mg-dogs-a48110f-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="317" src="img/review/mg-dogs-a48110f-1440.webp" alt="Matching sections show the gap closing. Open full size."></a>
</div>

**320 × 844 · Dark · Disengaged and engaged**

<div class="review-pair">
  <a href="img/review/mg-dogs-f85d076-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="557" src="img/review/mg-dogs-f85d076-320.webp" alt="Two perspective views with callouts. Open full size."></a>
  <a href="img/review/mg-dogs-a48110f-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="562" src="img/review/mg-dogs-a48110f-320.webp" alt="Matching sections show the gap closing. Open full size."></a>
</div>

## Selecting a pair

<!-- Compared: gearbox-kinds.md Widget `manual-gearbox` (two pairs) -->

**Selecting a pair · Ready for human review** · [Open the chapter](gearbox-kinds.md#selecting-a-gear) · [See the checks](illustration-review.md#kinds-of-gearbox)

The two loose gears turn at 7 and 10 rpm. Follow the line through second gear. In neutral the line disappears and the unloaded output shaft is shown at rest.

Chromium 156.0.8078.79 · Reduced motion · [Before (f85d076)](https://github.com/leaukojo/carlito/commit/f85d07617e1a43b26d67bddd59a4ddb2452e4309) · [After (a48110f)](https://github.com/leaukojo/carlito/commit/a48110f199f5558662fc318dc677ae0cedd69588)

**1440 × 900 · Light · Second**

<div class="review-pair">
  <a href="img/review/mg-two-f85d076-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="620" src="img/review/mg-two-f85d076-1440.webp" alt="Speeds labelled beside each wheel. Open full size."></a>
  <a href="img/review/mg-two-a48110f-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="657" src="img/review/mg-two-a48110f-1440.webp" alt="Shaft speeds above the gears and a full-width collar control. Open full size."></a>
</div>

**320 × 844 · Dark · Neutral**

<div class="review-pair">
  <a href="img/review/mg-two-f85d076-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="262" src="img/review/mg-two-f85d076-320.webp" alt="Speeds labelled beside each wheel. Open full size."></a>
  <a href="img/review/mg-two-a48110f-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="416" src="img/review/mg-two-a48110f-320.webp" alt="Shaft speeds above the gears and a full-width collar control. Open full size."></a>
</div>

## Six forward gears

<!-- Compared: gearbox-kinds.md Widget `manual-gearbox` (six gears) -->

**Six forward gears · Ready for human review** · [Open the chapter](gearbox-kinds.md#more-than-two-gear-pairs) · [See the checks](illustration-review.md#kinds-of-gearbox)

Find the underlined gear number and the collar beside it. On the phone the shafts run down the page so the teeth and collars stay large enough to compare.

Chromium 156.0.8078.79 · Reduced motion · [Before (f85d076)](https://github.com/leaukojo/carlito/commit/f85d07617e1a43b26d67bddd59a4ddb2452e4309) · [After (a48110f)](https://github.com/leaukojo/carlito/commit/a48110f199f5558662fc318dc677ae0cedd69588)

**1440 × 900 · Light · Second**

<div class="review-pair">
  <a href="img/review/mg-six-f85d076-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="336" src="img/review/mg-six-f85d076-1440.webp" alt="Six pairs on horizontal shafts. Open full size."></a>
  <a href="img/review/mg-six-a48110f-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="491" src="img/review/mg-six-a48110f-1440.webp" alt="Numbered pairs with selected output speed. Open full size."></a>
</div>

**320 × 844 · Dark · Sixth**

<div class="review-pair">
  <a href="img/review/mg-six-f85d076-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="168" src="img/review/mg-six-f85d076-320.webp" alt="Six pairs on horizontal shafts. Open full size."></a>
  <a href="img/review/mg-six-a48110f-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="813" src="img/review/mg-six-a48110f-320.webp" alt="Numbered pairs with selected output speed. Open full size."></a>
</div>

## Reverse idler

<!-- Compared: gearbox-kinds.md Widget `manual-gearbox` (reverse) -->

**Reverse idler · Ready for human review** · [Open the chapter](gearbox-kinds.md#reverse-gear) · [See the checks](illustration-review.md#kinds-of-gearbox)

Count the contacts from input to output. The idler adds a second reversal while the two examples keep the same 2 to 1 reduction.

Chromium 156.0.8078.79 · Reduced motion · [Before (f85d076)](https://github.com/leaukojo/carlito/commit/f85d07617e1a43b26d67bddd59a4ddb2452e4309) · [After (a48110f)](https://github.com/leaukojo/carlito/commit/a48110f199f5558662fc318dc677ae0cedd69588)

**1440 × 900 · Light · Forward and reverse**

<div class="review-pair">
  <a href="img/review/mg-reverse-f85d076-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="329" src="img/review/mg-reverse-f85d076-1440.webp" alt="Direction arrows on the two trains. Open full size."></a>
  <a href="img/review/mg-reverse-a48110f-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="401" src="img/review/mg-reverse-a48110f-1440.webp" alt="Both trains with direction summaries and shared playback. Open full size."></a>
</div>

**320 × 844 · Dark · Forward and reverse**

<div class="review-pair">
  <a href="img/review/mg-reverse-f85d076-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="550" src="img/review/mg-reverse-f85d076-320.webp" alt="Direction arrows on the two trains. Open full size."></a>
  <a href="img/review/mg-reverse-a48110f-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="667" src="img/review/mg-reverse-a48110f-320.webp" alt="Both trains with direction summaries and shared playback. Open full size."></a>
</div>

## Selector rails

<!-- Compared: gearbox-kinds.md Widget `shift-linkage` -->

**Selector rails · Ready for human review** · [Open the chapter](gearbox-kinds.md#from-the-gear-lever-to-the-collar) · [See the checks](illustration-review.md#kinds-of-gearbox)

Select fifth, neutral and reverse. The same fork moves the blue collar to opposite sides of its centre position. The other two collars stay put.

Chromium 156.0.8078.79 · Reduced motion · [Before (1df3001)](https://github.com/leaukojo/carlito/commit/1df30011c4d0e21efee8e0959c555b773ffdd532) · [After (aef1fa6)](https://github.com/leaukojo/carlito/commit/aef1fa6c9029070391f4c6c5d24c54aa7fada6dd)

**1440 × 900 · Light · Fifth**

<div class="review-pair">
  <a href="img/review/sy-fork-1df3001-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="438" src="img/review/sy-fork-1df3001-1440.webp" alt="Three rails above a sloping shaft. Open full size."></a>
  <a href="img/review/sy-fork-aef1fa6-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="484" src="img/review/sy-fork-aef1fa6-1440.webp" alt="A moving fork label and an underlined gear identify the selected rail. Open full size."></a>
</div>

**320 × 844 · Dark · Reverse**

<div class="review-pair">
  <a href="img/review/sy-fork-1df3001-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="378" src="img/review/sy-fork-1df3001-320.webp" alt="Three rails above a sloping shaft. Open full size."></a>
  <a href="img/review/sy-fork-aef1fa6-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="421" src="img/review/sy-fork-aef1fa6-320.webp" alt="A moving fork label and an underlined gear identify the selected rail. Open full size."></a>
</div>

## Lift-up reverse lockout

<!-- Compared: gearbox-kinds.md `img/reverse-lockout.svg` (expand) -->

**Lift-up reverse lockout · Ready for human review** · [Open the chapter](gearbox-kinds.md#from-the-gear-lever-to-the-collar) · [See the checks](illustration-review.md#kinds-of-gearbox)

Follow the tab on the blue ring. It meets the side of the stop on the left. On the right it clears the top before the lever moves towards reverse.

Chromium 156.0.8078.79 · Reduced motion · [Before (1df3001)](https://github.com/leaukojo/carlito/commit/1df30011c4d0e21efee8e0959c555b773ffdd532) · [After (aef1fa6)](https://github.com/leaukojo/carlito/commit/aef1fa6c9029070391f4c6c5d24c54aa7fada6dd)

**1440 × 900 · Light · Ring down and raised**

<div class="review-pair">
  <a href="img/review/sy-lock-1df3001-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="429" src="img/review/sy-lock-1df3001-1440.webp" alt="Two small views of the ring and stop. Open full size."></a>
  <a href="img/review/sy-lock-aef1fa6-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="421" src="img/review/sy-lock-aef1fa6-1440.webp" alt="A fixed baseline and separate arrows for lifting and moving across. Open full size."></a>
</div>

**320 × 844 · Dark · Ring down and raised**

<div class="review-pair">
  <a href="img/review/sy-lock-1df3001-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="194" src="img/review/sy-lock-1df3001-320.webp" alt="Two small views of the ring and stop. Open full size."></a>
  <a href="img/review/sy-lock-aef1fa6-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="251" src="img/review/sy-lock-aef1fa6-320.webp" alt="A fixed baseline and separate arrows for lifting and moving across. Open full size."></a>
</div>

## Synchroniser contact

<!-- Compared: gearbox-kinds.md Widget `synchroniser` -->

**Synchroniser contact · Ready for human review** · [Open the chapter](gearbox-kinds.md#synchronising-speeds) · [See the checks](illustration-review.md#kinds-of-gearbox)

Look where the two bevels meet. The fork pushes right, but cone friction keeps a ring tooth in the way. At Blocked the gear is still turning 352 rpm faster than the sleeve.

Chromium 156.0.8078.79 · Reduced motion · [Before (1df3001)](https://github.com/leaukojo/carlito/commit/1df30011c4d0e21efee8e0959c555b773ffdd532) · [After (aef1fa6)](https://github.com/leaukojo/carlito/commit/aef1fa6c9029070391f4c6c5d24c54aa7fada6dd)

**1440 × 900 · Light · Upshift · Teeth · Blocked**

<div class="review-pair">
  <a href="img/review/sy-sync-1df3001-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="740" src="img/review/sy-sync-1df3001-1440.webp" alt="Shaded teeth with camera and stage menus. Open full size."></a>
  <a href="img/review/sy-sync-aef1fa6-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="674" src="img/review/sy-sync-aef1fa6-1440.webp" alt="The sleeve tip rests against the ring while the gear slows. Open full size."></a>
</div>

**320 × 844 · Dark · Upshift · Teeth · Blocked**

<div class="review-pair">
  <a href="img/review/sy-sync-1df3001-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="692" src="img/review/sy-sync-1df3001-320.webp" alt="Shaded teeth with camera and stage menus. Open full size."></a>
  <a href="img/review/sy-sync-aef1fa6-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="865" src="img/review/sy-sync-aef1fa6-320.webp" alt="The sleeve tip rests against the ring while the gear slows. Open full size."></a>
</div>

## Cone and ring


**Cone and ring · Ready for human review** · [Open the chapter](gearbox-kinds.md#synchronising-speeds) · [See the checks](illustration-review.md#kinds-of-gearbox)

Compare the two slopes at Contact. Move Progress back to Neutral to see the gap open. Raising Zoom keeps the upper wall in view.

Chromium 156.0.8078.79 · Reduced motion · [Before (1df3001)](https://github.com/leaukojo/carlito/commit/1df30011c4d0e21efee8e0959c555b773ffdd532) · [After (aef1fa6)](https://github.com/leaukojo/carlito/commit/aef1fa6c9029070391f4c6c5d24c54aa7fada6dd)

**1440 × 900 · Light · Upshift · Cone · Contact · 1× zoom**

<div class="review-pair">
  <a href="img/review/sy-cone-1df3001-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="773" src="img/review/sy-cone-1df3001-1440.webp" alt="Two coloured lines trace the tapered surfaces. Open full size."></a>
  <a href="img/review/sy-cone-aef1fa6-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="766" src="img/review/sy-cone-aef1fa6-1440.webp" alt="The ring bore and the outside of the cone meet along a slope. Open full size."></a>
</div>

**320 × 844 · Dark · Upshift · Cone · Contact · 1× zoom**

<div class="review-pair">
  <a href="img/review/sy-cone-1df3001-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="694" src="img/review/sy-cone-1df3001-320.webp" alt="Two coloured lines trace the tapered surfaces. Open full size."></a>
  <a href="img/review/sy-cone-aef1fa6-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="981" src="img/review/sy-cone-aef1fa6-320.webp" alt="The ring bore and the outside of the cone meet along a slope. Open full size."></a>
</div>

## Synchroniser parts

<!-- Compared: gearbox-kinds.md `img/synchroniser-exploded.svg` (expand) -->

**Synchroniser parts · Ready for human review** · [Open the chapter](gearbox-kinds.md#synchronising-speeds) · [See the checks](illustration-review.md#kinds-of-gearbox)

Follow the common axis from the sleeve to the hub, ring and gear. Find the taper on the same side of the gear as the dogs.

Chromium 156.0.8078.79 · Reduced motion · [Before (1df3001)](https://github.com/leaukojo/carlito/commit/1df30011c4d0e21efee8e0959c555b773ffdd532) · [After (aef1fa6)](https://github.com/leaukojo/carlito/commit/aef1fa6c9029070391f4c6c5d24c54aa7fada6dd)

**1440 × 900 · Light · Parts separated**

<div class="review-pair">
  <a href="img/review/sy-parts-1df3001-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="362" height="225" src="img/review/sy-parts-1df3001-1440.webp" alt="Oblique exploded assembly. Open full size."></a>
  <a href="img/review/sy-parts-aef1fa6-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="358" src="img/review/sy-parts-aef1fa6-1440.webp" alt="Separate sections label the cone and the dogs. Open full size."></a>
</div>

**320 × 844 · Dark · Parts separated**

<div class="review-pair">
  <a href="img/review/sy-parts-1df3001-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="129" src="img/review/sy-parts-1df3001-320.webp" alt="Oblique exploded assembly. Open full size."></a>
  <a href="img/review/sy-parts-aef1fa6-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="169" src="img/review/sy-parts-aef1fa6-320.webp" alt="Separate sections label the cone and the dogs. Open full size."></a>
</div>

## Synchroniser section

<!-- Compared: gearbox-kinds.md `img/synchroniser-section.svg` (expand) -->

**Synchroniser section · Ready for human review** · [Open the chapter](gearbox-kinds.md#synchronising-speeds) · [See the checks](illustration-review.md#kinds-of-gearbox)

Find the ring inside the sleeve’s path. Its tapered bore sits against the steel cone along the highlighted edges.

Chromium 156.0.8078.79 · Reduced motion · [Before (1df3001)](https://github.com/leaukojo/carlito/commit/1df30011c4d0e21efee8e0959c555b773ffdd532) · [After (aef1fa6)](https://github.com/leaukojo/carlito/commit/aef1fa6c9029070391f4c6c5d24c54aa7fada6dd)

**1440 × 900 · Light · Assembled**

<div class="review-pair">
  <a href="img/review/sy-section-1df3001-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="362" height="225" src="img/review/sy-section-1df3001-1440.webp" alt="Perspective cutaway of the assembly. Open full size."></a>
  <a href="img/review/sy-section-aef1fa6-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="418" src="img/review/sy-section-aef1fa6-1440.webp" alt="Axial section showing both cone contacts. Open full size."></a>
</div>

**320 × 844 · Dark · Assembled**

<div class="review-pair">
  <a href="img/review/sy-section-1df3001-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="189" src="img/review/sy-section-1df3001-320.webp" alt="Perspective cutaway of the assembly. Open full size."></a>
  <a href="img/review/sy-section-aef1fa6-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="198" src="img/review/sy-section-aef1fa6-320.webp" alt="Axial section showing both cone contacts. Open full size."></a>
</div>

## Blocked and aligned

<!-- Compared: gearbox-kinds.md Inline SVG of sleeve and ring (blocked, expand) -->
<!-- Compared: gearbox-kinds.md Inline SVG of sleeve and ring (aligned, expand) -->

**Blocked and aligned · Ready for human review** · [Open the chapter](gearbox-kinds.md#synchronising-speeds) · [See the checks](illustration-review.md#kinds-of-gearbox)

Keep the white mark at twelve o’clock. The ring turns through six degrees, moving the black mark to the left until a gap faces the sleeve tooth.

Chromium 156.0.8078.79 · Reduced motion · [Before (1df3001)](https://github.com/leaukojo/carlito/commit/1df30011c4d0e21efee8e0959c555b773ffdd532) · [After (aef1fa6)](https://github.com/leaukojo/carlito/commit/aef1fa6c9029070391f4c6c5d24c54aa7fada6dd)

**1440 × 900 · Light · Blocked and aligned**

<div class="review-pair">
  <a href="img/review/sy-ends-1df3001-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="369" src="img/review/sy-ends-1df3001-1440.webp" alt="Two layered end views with tooth marks. Open full size."></a>
  <a href="img/review/sy-ends-aef1fa6-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="287" src="img/review/sy-ends-aef1fa6-1440.webp" alt="Leaders identify the marks in the two labelled states. Open full size."></a>
</div>

**320 × 844 · Dark · Blocked and aligned**

<div class="review-pair">
  <a href="img/review/sy-ends-1df3001-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="130" src="img/review/sy-ends-1df3001-320.webp" alt="Two layered end views with tooth marks. Open full size."></a>
  <a href="img/review/sy-ends-aef1fa6-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="413" src="img/review/sy-ends-aef1fa6-320.webp" alt="Leaders identify the marks in the two labelled states. Open full size."></a>
</div>

## Sleeve tooth travel

<!-- Compared: gearbox-kinds.md `img/synchroniser-teeth.svg` (expand) -->

**Sleeve tooth travel · Ready for human review** · [Open the chapter](gearbox-kinds.md#synchronising-speeds) · [See the checks](illustration-review.md#kinds-of-gearbox)

Follow one sleeve tooth from the first sloping contact through the ring and into the gap between the dogs. The dogs start in line in this simplified view.

Chromium 156.0.8078.79 · Reduced motion · [Before (1df3001)](https://github.com/leaukojo/carlito/commit/1df30011c4d0e21efee8e0959c555b773ffdd532) · [After (aef1fa6)](https://github.com/leaukojo/carlito/commit/aef1fa6c9029070391f4c6c5d24c54aa7fada6dd)

**1440 × 900 · Light · Contact to engagement**

<div class="review-pair">
  <a href="img/review/sy-teeth-1df3001-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="1005" src="img/review/sy-teeth-1df3001-1440.webp" alt="Three shaded close-ups of tooth passage. Open full size."></a>
  <a href="img/review/sy-teeth-aef1fa6-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="630" src="img/review/sy-teeth-aef1fa6-1440.webp" alt="The blue tooth extends across the same three columns. Open full size."></a>
</div>

**320 × 844 · Dark · Contact to engagement**

<div class="review-pair">
  <a href="img/review/sy-teeth-1df3001-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="351" src="img/review/sy-teeth-1df3001-320.webp" alt="Three shaded close-ups of tooth passage. Open full size."></a>
  <a href="img/review/sy-teeth-aef1fa6-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="298" src="img/review/sy-teeth-aef1fa6-320.webp" alt="The blue tooth extends across the same three columns. Open full size."></a>
</div>

## Quick access reference

<!-- Compared: design-rules.md Widget `design-rules` -->

**Quick access reference · Ready for human review** · [Open the chapter](design-rules.md) · [See the checks](illustration-review.md#kinds-of-gearbox)

The writer’s example shares the chapter drawing and controls. Compare the green struts with the still section, which leaves them out. The chapter also has timed playback.

Chromium 156.0.8078.79 · Reduced motion · [Before (1df3001)](https://github.com/leaukojo/carlito/commit/1df30011c4d0e21efee8e0959c555b773ffdd532) · [After (aef1fa6)](https://github.com/leaukojo/carlito/commit/aef1fa6c9029070391f4c6c5d24c54aa7fada6dd)

**1440 × 900 · Light · Upshift · Section · Matching speeds**

<div class="review-pair">
  <a href="img/review/sy-demo-1df3001-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="624" src="img/review/sy-demo-1df3001-1440.webp" alt="Shaded section at matching speeds. Open full size."></a>
  <a href="img/review/sy-demo-aef1fa6-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="624" src="img/review/sy-demo-aef1fa6-1440.webp" alt="The same stage with the ring pressed onto the cone. Open full size."></a>
</div>

**320 × 844 · Dark · Upshift · Section · Matching speeds**

<div class="review-pair">
  <a href="img/review/sy-demo-1df3001-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="601" src="img/review/sy-demo-1df3001-320.webp" alt="Shaded section at matching speeds. Open full size."></a>
  <a href="img/review/sy-demo-aef1fa6-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="814" src="img/review/sy-demo-aef1fa6-320.webp" alt="The same stage with the ring pressed onto the cone. Open full size."></a>
</div>

## Double-clutching

<!-- Compared: gearbox-kinds.md `img/double-clutch-downshift.svg` (expand) -->
<!-- Compared: gearbox-kinds.md `img/double-clutch-upshift.svg` (expand) -->

**Double-clutching · Ready for human review** · [Open the chapter](gearbox-kinds.md#double-clutching) · [See the checks](illustration-review.md#kinds-of-gearbox)

Find the two gaps between the clutch faces. Between presses the pedal comes up in neutral. The engine and gearbox input then change speed together. Read the rising line for third to second and the falling line for second to third.

Chromium 156.0.8078.79 · Reduced motion · [Before (e6e4c0f)](https://github.com/leaukojo/carlito/commit/e6e4c0f7a84cc113a5c5899b01045f18ae01c1e8) · [After (74f703c)](https://github.com/leaukojo/carlito/commit/74f703c0a07b065f5d7289eff1f14ab59355e134)

**1440 × 900 · Light · Both shifts in neutral and in gear**

<div class="review-pair">
  <a href="img/review/dc-e6e4c0f-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="739" height="192" src="img/review/dc-e6e4c0f-1440.webp" alt="Tables list separate engine and input speeds. Open full size."></a>
  <a href="img/review/dc-74f703c-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="739" height="375" src="img/review/dc-74f703c-1440.webp" alt="Clutch faces open twice around the shared speed change. Open full size."></a>
</div>

**320 × 844 · Dark · Both shifts in neutral and in gear**

<div class="review-pair">
  <a href="img/review/dc-e6e4c0f-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="258" height="283" src="img/review/dc-e6e4c0f-320.webp" alt="Tables list separate engine and input speeds. Open full size."></a>
  <a href="img/review/dc-74f703c-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="258" height="543" src="img/review/dc-74f703c-320.webp" alt="Clutch faces open twice around the shared speed change. Open full size."></a>
</div>

## Truck gear knob

<!-- Compared: gearbox-kinds.md Inline SVG of the truck gear knob (expand) -->

**Truck gear knob · Ready for human review** · [Open the chapter](gearbox-kinds.md#ranges-and-splitters) · [See the checks](illustration-review.md#kinds-of-gearbox)

Compare the side button with the selector below the grip. A split keeps the lever in place. The range changes as the lever passes through neutral.

Chromium 156.0.8078.79 · Reduced motion · [Before (de1271b)](https://github.com/leaukojo/carlito/commit/de1271b58ba11cff52242afade6617b9b9875181) · [After (4369276)](https://github.com/leaukojo/carlito/commit/43692766af4c28540120f11e68bcd4159e3b7647)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tk-knob-de1271b-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="737" height="339" src="img/review/tk-knob-de1271b-1440.webp" alt="Small knob with three labels. Open full size."></a>
  <a href="img/review/tk-knob-4369276-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="737" height="363" src="img/review/tk-knob-4369276-1440.webp" alt="The splitter and range selector each have a leader and a shift cue. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tk-knob-de1271b-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="257" height="192" src="img/review/tk-knob-de1271b-320.webp" alt="Small knob with three labels. Open full size."></a>
  <a href="img/review/tk-knob-4369276-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="257" height="245" src="img/review/tk-knob-4369276-320.webp" alt="The splitter and range selector each have a leader and a shift cue. Open full size."></a>
</div>

## I-Shift forks

<!-- Compared: gearbox-kinds.md `img/anatomy/truck-gearbox-amt.jpg` -->

**I-Shift forks · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-automated-manual) · [See the checks](illustration-review.md#kinds-of-gearbox)

Find the three curved forks below the housing. Open the chapter photo to check the original without the markers.

Chromium 156.0.8078.79 · Reduced motion · [Before (de1271b)](https://github.com/leaukojo/carlito/commit/de1271b58ba11cff52242afade6617b9b9875181) · [After (4369276)](https://github.com/leaukojo/carlito/commit/43692766af4c28540120f11e68bcd4159e3b7647)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tk-forks-de1271b-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="318" src="img/review/tk-forks-de1271b-1440.webp" alt="Unmarked I-Shift gear-change unit. Open full size."></a>
  <a href="img/review/tk-forks-4369276-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="397" src="img/review/tk-forks-4369276-1440.webp" alt="Three markers identify the nested forks. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tk-forks-de1271b-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="294" src="img/review/tk-forks-de1271b-320.webp" alt="Unmarked I-Shift gear-change unit. Open full size."></a>
  <a href="img/review/tk-forks-4369276-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="325" src="img/review/tk-forks-4369276-320.webp" alt="Three markers identify the nested forks. Open full size."></a>
</div>

## Dual-clutch shafts

<!-- Compared: gearbox-kinds.md `img/dual-clutch-shafts.svg` -->

**Dual-clutch shafts · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-dual-clutch-gearbox) · [See the checks](illustration-review.md#kinds-of-gearbox)

Start at the solid line through clutch 1. Third drives the output. Follow the dashed line back through fourth and find the gap at clutch 2.

Chromium 156.0.8078.79 · Reduced motion · [Before (de1271b)](https://github.com/leaukojo/carlito/commit/de1271b58ba11cff52242afade6617b9b9875181) · [After (4369276)](https://github.com/leaukojo/carlito/commit/43692766af4c28540120f11e68bcd4159e3b7647)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tk-dual-de1271b-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="325" src="img/review/tk-dual-de1271b-1440.webp" alt="The two shaft paths share half the column. Open full size."></a>
  <a href="img/review/tk-dual-4369276-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="553" src="img/review/tk-dual-4369276-1440.webp" alt="Solid and dashed paths distinguish drive from backdrive. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tk-dual-de1271b-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="180" src="img/review/tk-dual-de1271b-320.webp" alt="The two shaft paths share half the column. Open full size."></a>
  <a href="img/review/tk-dual-4369276-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="335" src="img/review/tk-dual-4369276-320.webp" alt="Solid and dashed paths distinguish drive from backdrive. Open full size."></a>
</div>

## Sequential drum

<!-- Compared: gearbox-kinds.md `img/sequential-four-speed.svg` -->

**Sequential drum · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-sequential-gearbox) · [See the checks](illustration-review.md#kinds-of-gearbox)

Compare the two pins. As the drum turns, the straight groove keeps the left fork centred. The curved groove carries the right fork across to fourth.

Chromium 156.0.8078.79 · Reduced motion · [Before (de1271b)](https://github.com/leaukojo/carlito/commit/de1271b58ba11cff52242afade6617b9b9875181) · [After (4369276)](https://github.com/leaukojo/carlito/commit/43692766af4c28540120f11e68bcd4159e3b7647)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tk-drum-de1271b-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="973" src="img/review/tk-drum-de1271b-1440.webp" alt="Two shaded views of the drum and collars. Open full size."></a>
  <a href="img/review/tk-drum-4369276-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="955" src="img/review/tk-drum-4369276-1440.webp" alt="The gold pair changes as the right pin shifts along the drum. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tk-drum-de1271b-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="470" src="img/review/tk-drum-de1271b-320.webp" alt="Two shaded views of the drum and collars. Open full size."></a>
  <a href="img/review/tk-drum-4369276-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="603" src="img/review/tk-drum-4369276-320.webp" alt="The gold pair changes as the right pin shifts along the drum. Open full size."></a>
</div>

## Aprilia gearbox

<!-- Compared: gearbox-kinds.md `img/gearbox-sequential-aprilia.jpg` -->

**Aprilia gearbox · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-sequential-gearbox) · [See the checks](illustration-review.md#kinds-of-gearbox)

Follow the two dashed axes through the rows of gears. Compare them with the parallel input and output shafts in the drum drawing. Open the chapter photo for the unmarked original.

Chromium 156.0.8078.79 · Reduced motion · [Before (de1271b)](https://github.com/leaukojo/carlito/commit/de1271b58ba11cff52242afade6617b9b9875181) · [After (4369276)](https://github.com/leaukojo/carlito/commit/43692766af4c28540120f11e68bcd4159e3b7647)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tk-rows-de1271b-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="342" src="img/review/tk-rows-de1271b-1440.webp" alt="The gearbox on the workbench. Open full size."></a>
  <a href="img/review/tk-rows-4369276-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="516" src="img/review/tk-rows-4369276-1440.webp" alt="Two dashed guides trace the gear rows. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tk-rows-de1271b-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="379" src="img/review/tk-rows-de1271b-320.webp" alt="The gearbox on the workbench. Open full size."></a>
  <a href="img/review/tk-rows-4369276-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="410" src="img/review/tk-rows-4369276-320.webp" alt="Two dashed guides trace the gear rows. Open full size."></a>
</div>

## Automatic planetary drive

<!-- Compared: gearbox-kinds.md Widget `planetary-drive` (automatic) -->

**Automatic planetary drive · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-automatic-gearbox) · [See the checks](illustration-review.md#kinds-of-gearbox)

In reverse, the brake holds the blue carrier. Follow the white marks on the sun and ring as they turn in opposite directions. On the phone, look for the slipping ring clutch during the shift. The carrier stays connected to the output.

Chromium 156.0.8078.79 · Reduced motion · [Before (bfda44d)](https://github.com/leaukojo/carlito/commit/bfda44db6c3f06e8746c4d6eb622e62a94ea6af8) · [After (8773be4)](https://github.com/leaukojo/carlito/commit/8773be4af7d52c4fee0282592100cb6a7b879c98)

**1440 × 900 · Light · Reverse · −3:1**

<div class="review-pair">
  <a href="img/review/at-drive-bfda44d-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="769" height="925" src="img/review/at-drive-bfda44d-1440.webp" alt="The cutaway and connections share a panel. Open full size."></a>
  <a href="img/review/at-drive-8773be4-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="769" height="634" src="img/review/at-drive-8773be4-1440.webp" alt="The fixed pins let the planets spin while the carrier stands still. Open full size."></a>
</div>

**320 × 844 · Dark · Low to Direct · 60% · 2.50:1**

<div class="review-pair">
  <a href="img/review/at-drive-bfda44d-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="941" src="img/review/at-drive-bfda44d-320.webp" alt="The connection diagram sits above the cutaway. Open full size."></a>
  <a href="img/review/at-drive-8773be4-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="849" src="img/review/at-drive-8773be4-320.webp" alt="Connections shows the ring brake open and the clutch slipping. Open full size."></a>
</div>

## Planetary output clutches

<!-- Compared: gearbox-kinds.md `img/planetary-output-clutches.svg` (expand) -->

**Planetary output clutches · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-automatic-gearbox) · [See the checks](illustration-review.md#kinds-of-gearbox)

Look for the two plates that touch under the green output drum. From left to right the three clutches connect the ring, carrier and sun. On the phone choose Reverse or Overdrive to move the contact without moving the shafts.

Chromium 156.0.8078.79 · Reduced motion · [Before (bfda44d)](https://github.com/leaukojo/carlito/commit/bfda44db6c3f06e8746c4d6eb622e62a94ea6af8) · [After (8773be4)](https://github.com/leaukojo/carlito/commit/8773be4af7d52c4fee0282592100cb6a7b879c98)

**1440 × 900 · Light · All three outputs**

<div class="review-pair">
  <a href="img/review/at-clutch-bfda44d-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="737" height="854" src="img/review/at-clutch-bfda44d-1440.webp" alt="Three small sections with a shared key. Open full size."></a>
  <a href="img/review/at-clutch-8773be4-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="737" height="1261" src="img/review/at-clutch-8773be4-1440.webp" alt="The engaged clutch and held member are named above each section. Open full size."></a>
</div>

**320 × 844 · Dark · Low gear · 4:1**

<div class="review-pair">
  <a href="img/review/at-clutch-bfda44d-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="257" height="381" src="img/review/at-clutch-bfda44d-320.webp" alt="All three sections shrink to fit the phone. Open full size."></a>
  <a href="img/review/at-clutch-8773be4-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="257" height="381" src="img/review/at-clutch-8773be4-320.webp" alt="Low shows the carrier connected and ring held. All restores the comparison. Open full size."></a>
</div>

## Planetary sets in series

<!-- Compared: gearbox-kinds.md `img/planetary-series.svg` (expand) -->

**Planetary sets in series · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-automatic-gearbox) · [See the checks](illustration-review.md#kinds-of-gearbox)

Follow the three carrier turns down to the second set. Its sun is held, so the ring makes four turns. Twelve turns in and four out give 3:1.

Chromium 156.0.8078.79 · Reduced motion · [Before (bfda44d)](https://github.com/leaukojo/carlito/commit/bfda44db6c3f06e8746c4d6eb622e62a94ea6af8) · [After (8773be4)](https://github.com/leaukojo/carlito/commit/8773be4af7d52c4fee0282592100cb6a7b879c98)

**320 × 844 · Dark · 12 turns in · 4 out**

<div class="review-pair">
  <a href="img/review/at-series-bfda44d-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="257" height="182" src="img/review/at-series-bfda44d-320.webp" alt="A horizontal diagram compares one and two sets. Open full size."></a>
  <a href="img/review/at-series-8773be4-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="257" height="313" src="img/review/at-series-8773be4-320.webp" alt="Three turn marks on each carrier lead to four at the ring. Open full size."></a>
</div>

## Parking pawl

<!-- Compared: gearbox-kinds.md `img/parking-pawl.svg` -->

**Parking pawl · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-parking-pawl) · [See the checks](illustration-review.md#kinds-of-gearbox)

Follow the orange tip past the tooth tops. The pivot stays put while the tip moves into the gap.

Chromium 156.0.8078.79 · Reduced motion · [Before (6c2d9c0)](https://github.com/leaukojo/carlito/commit/6c2d9c0522912054dff2c6ea5ac252fe41036833) · [After (839105e)](https://github.com/leaukojo/carlito/commit/839105e52f6cbaecbd339f169a1fe82451d2192b)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/park-pawl-6c2d9c0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="315" src="img/review/park-pawl-6c2d9c0-1440.webp" alt="Two small gears side by side. Open full size."></a>
  <a href="img/review/park-pawl-839105e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="566" src="img/review/park-pawl-839105e-1440.webp" alt="Aligned gears with clearance marked above the first. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/park-pawl-6c2d9c0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="229" src="img/review/park-pawl-6c2d9c0-320.webp" alt="Two small gears side by side. Open full size."></a>
  <a href="img/review/park-pawl-839105e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="410" src="img/review/park-pawl-839105e-320.webp" alt="Aligned gears with clearance marked above the first. Open full size."></a>
</div>

## Powershift ranges

<!-- Compared: gearbox-kinds.md Widget `powershift-ranges` (expand) -->

**Powershift ranges · Ready for human review** · [Open the chapter](gearbox-kinds.md#partial-and-full-powershift) · [See the checks](illustration-review.md#kinds-of-gearbox)

Gear 4 uses step 4 and range A. Select 5 in the chapter to see both clutches change together.

Chromium 156.0.8078.79 · Reduced motion · [Before (6c2d9c0)](https://github.com/leaukojo/carlito/commit/6c2d9c0522912054dff2c6ea5ac252fe41036833) · [After (839105e)](https://github.com/leaukojo/carlito/commit/839105e52f6cbaecbd339f169a1fe82451d2192b)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/park-step-6c2d9c0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="737" height="782" src="img/review/park-step-6c2d9c0-1440.webp" alt="Gear 4 selected below two banks of clutches. Open full size."></a>
  <a href="img/review/park-step-839105e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="737" height="640" src="img/review/park-step-839105e-1440.webp" alt="The step and range stand out on a light panel above the compact gear grid. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/park-step-6c2d9c0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="257" height="603" src="img/review/park-step-6c2d9c0-320.webp" alt="Gear 4 selected below two banks of clutches. Open full size."></a>
  <a href="img/review/park-step-839105e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="257" height="557" src="img/review/park-step-839105e-320.webp" alt="The step and range stand out on a light panel above the compact gear grid. Open full size."></a>
</div>

## Belt CVT

<!-- Compared: gearbox-kinds.md Widget `belt-cvt` -->

**Belt CVT · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-belt-cvt) · [See the checks](illustration-review.md#kinds-of-gearbox)

Compare the short radius at the engine with the long one at the output. At 20 rpm in low, the output turns at 7.3 rpm.

Chromium 156.0.8078.79 · Reduced motion · [Before (6c2d9c0)](https://github.com/leaukojo/carlito/commit/6c2d9c0522912054dff2c6ea5ac252fe41036833) · [After (839105e)](https://github.com/leaukojo/carlito/commit/839105e52f6cbaecbd339f169a1fe82451d2192b)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/park-belt-6c2d9c0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="817" src="img/review/park-belt-6c2d9c0-1440.webp" alt="Speeds are inside the drawing. Open full size."></a>
  <a href="img/review/park-belt-839105e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="653" src="img/review/park-belt-839105e-1440.webp" alt="Separate speed labels and a longer phone slider frame the same low ratio. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/park-belt-6c2d9c0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="523" src="img/review/park-belt-6c2d9c0-320.webp" alt="Speeds are inside the drawing. Open full size."></a>
  <a href="img/review/park-belt-839105e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="557" src="img/review/park-belt-839105e-320.webp" alt="Separate speed labels and a longer phone slider frame the same low ratio. Open full size."></a>
</div>

## Pulley faces

<!-- Compared: gearbox-kinds.md `img/cvt-pulley.jpg` -->

**Pulley faces · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-belt-cvt) · [See the checks](illustration-review.md#kinds-of-gearbox)

The shaft runs across the photo. Follow the dark belt down between the two faces.

Chromium 156.0.8078.79 · Reduced motion · [Before (6c2d9c0)](https://github.com/leaukojo/carlito/commit/6c2d9c0522912054dff2c6ea5ac252fe41036833) · [After (839105e)](https://github.com/leaukojo/carlito/commit/839105e52f6cbaecbd339f169a1fe82451d2192b)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/park-cvt-pulley-6c2d9c0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="376" height="302" src="img/review/park-cvt-pulley-6c2d9c0-1440.webp" alt="Side view of a pulley. Open full size."></a>
  <a href="img/review/park-cvt-pulley-839105e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="376" height="526" src="img/review/park-cvt-pulley-839105e-1440.webp" alt="Opposing arrows pick out the narrow belt. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/park-cvt-pulley-6c2d9c0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="326" src="img/review/park-cvt-pulley-6c2d9c0-320.webp" alt="Side view of a pulley. Open full size."></a>
  <a href="img/review/park-cvt-pulley-839105e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="529" src="img/review/park-cvt-pulley-839105e-320.webp" alt="Opposing arrows pick out the narrow belt. Open full size."></a>
</div>

## Van Doorne transmission

<!-- Compared: gearbox-kinds.md `img/cvt-van-doorne.jpg` -->

**Van Doorne transmission · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-belt-cvt) · [See the checks](illustration-review.md#kinds-of-gearbox)

Start at the bottom right and look for the exposed metal beside the belt.

Chromium 156.0.8078.79 · Reduced motion · [Before (6c2d9c0)](https://github.com/leaukojo/carlito/commit/6c2d9c0522912054dff2c6ea5ac252fe41036833) · [After (839105e)](https://github.com/leaukojo/carlito/commit/839105e52f6cbaecbd339f169a1fe82451d2192b)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/park-cvt-van-doorne-6c2d9c0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="376" height="302" src="img/review/park-cvt-van-doorne-6c2d9c0-1440.webp" alt="Two belts behind a racing car. Open full size."></a>
  <a href="img/review/park-cvt-van-doorne-839105e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="376" height="526" src="img/review/park-cvt-van-doorne-839105e-1440.webp" alt="A leader points into the lower pulley groove. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/park-cvt-van-doorne-6c2d9c0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="294" src="img/review/park-cvt-van-doorne-6c2d9c0-320.webp" alt="Two belts behind a racing car. Open full size."></a>
  <a href="img/review/park-cvt-van-doorne-839105e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="325" src="img/review/park-cvt-van-doorne-839105e-320.webp" alt="A leader points into the lower pulley groove. Open full size."></a>
</div>

## Scooter belt

<!-- Compared: gearbox-kinds.md `img/cvt-scooter.jpg` -->

**Scooter belt · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-belt-cvt) · [See the checks](illustration-review.md#kinds-of-gearbox)

Trace the upper run from the small pulley to the large one and follow the lower run back.

Chromium 156.0.8078.79 · Reduced motion · [Before (6c2d9c0)](https://github.com/leaukojo/carlito/commit/6c2d9c0522912054dff2c6ea5ac252fe41036833) · [After (839105e)](https://github.com/leaukojo/carlito/commit/839105e52f6cbaecbd339f169a1fe82451d2192b)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/park-cvt-scooter-6c2d9c0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="376" height="302" src="img/review/park-cvt-scooter-6c2d9c0-1440.webp" alt="Scooter transmission with its cover off. Open full size."></a>
  <a href="img/review/park-cvt-scooter-839105e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="376" height="604" src="img/review/park-cvt-scooter-839105e-1440.webp" alt="Arrows locate the two straight runs of one belt. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/park-cvt-scooter-6c2d9c0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="294" src="img/review/park-cvt-scooter-6c2d9c0-320.webp" alt="Scooter transmission with its cover off. Open full size."></a>
  <a href="img/review/park-cvt-scooter-839105e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="325" src="img/review/park-cvt-scooter-839105e-320.webp" alt="Arrows locate the two straight runs of one belt. Open full size."></a>
</div>

## Toyota steel belt

<!-- Compared: gearbox-kinds.md `img/cvt-toyota-cutaway.jpg` -->

**Toyota steel belt · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-belt-cvt) · [See the checks](illustration-review.md#kinds-of-gearbox)

Look between the arrows below the original label. The narrow bright strip is the steel belt.

Chromium 156.0.8078.79 · Reduced motion · [Before (6c2d9c0)](https://github.com/leaukojo/carlito/commit/6c2d9c0522912054dff2c6ea5ac252fe41036833) · [After (839105e)](https://github.com/leaukojo/carlito/commit/839105e52f6cbaecbd339f169a1fe82451d2192b)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/park-cvt-toyota-cutaway-6c2d9c0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="376" height="302" src="img/review/park-cvt-toyota-cutaway-6c2d9c0-1440.webp" alt="A small upright cutaway. Open full size."></a>
  <a href="img/review/park-cvt-toyota-cutaway-839105e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="376" height="604" src="img/review/park-cvt-toyota-cutaway-839105e-1440.webp" alt="The enlarged cutaway shows the closely spaced steel elements. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/park-cvt-toyota-cutaway-6c2d9c0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="326" src="img/review/park-cvt-toyota-cutaway-6c2d9c0-320.webp" alt="A small upright cutaway. Open full size."></a>
  <a href="img/review/park-cvt-toyota-cutaway-839105e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="628" src="img/review/park-cvt-toyota-cutaway-839105e-320.webp" alt="The enlarged cutaway shows the closely spaced steel elements. Open full size."></a>
</div>

## Hydrostatic drive

<!-- Compared: gearbox-kinds.md Widget `hydrostatic` -->

**Hydrostatic drive · Ready for human review** · [Open the chapter](gearbox-kinds.md#hydrostatic-transmission-hst) · [See the checks](illustration-review.md#kinds-of-gearbox)

At a quarter pedal, the pump moves 10 mL per turn and the motor takes 40 mL. Compare 2,000 rpm with 500 rpm. On a phone choose Shaft end to follow the green piston or All to restore the full sequence.

Chromium 156.0.8078.79 · Reduced motion · [Before (6c2d9c0)](https://github.com/leaukojo/carlito/commit/6c2d9c0522912054dff2c6ea5ac252fe41036833) · [After (839105e)](https://github.com/leaukojo/carlito/commit/839105e52f6cbaecbd339f169a1fe82451d2192b)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/park-hst-6c2d9c0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="977" src="img/review/park-hst-6c2d9c0-1440.webp" alt="All three views follow the pedal. Open full size."></a>
  <a href="img/review/park-hst-839105e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="1033" src="img/review/park-hst-839105e-1440.webp" alt="The circuit is selected below the two speed readings. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/park-hst-6c2d9c0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="1287" src="img/review/park-hst-6c2d9c0-320.webp" alt="All three views follow the pedal. Open full size."></a>
  <a href="img/review/park-hst-839105e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="883" src="img/review/park-hst-839105e-320.webp" alt="The circuit is selected below the two speed readings. Open full size."></a>
</div>

## Power split

<!-- Compared: gearbox-kinds.md Widget `planetary-drive` (power split) -->

**Power split · Ready for human review** · [Open the chapter](gearbox-kinds.md#the-tractors-power-split-cvt) · [See the checks](illustration-review.md#kinds-of-gearbox)

In low range the ring turns at 600 rpm and the sun at 1,200 rpm. The carrier turns at 750 rpm. The full track lets you adjust the sun without changing the range.

Chromium 156.0.8078.79 · Reduced motion · [Before (6c2d9c0)](https://github.com/leaukojo/carlito/commit/6c2d9c0522912054dff2c6ea5ac252fe41036833) · [After (839105e)](https://github.com/leaukojo/carlito/commit/839105e52f6cbaecbd339f169a1fe82451d2192b)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/park-split-6c2d9c0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="644" src="img/review/park-split-6c2d9c0-1440.webp" alt="Sun speed control inside the hydraulic branch. Open full size."></a>
  <a href="img/review/park-split-839105e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="736" src="img/review/park-split-839105e-1440.webp" alt="Three ranges and a wide sun speed control above the branches. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/park-split-6c2d9c0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="541" src="img/review/park-split-6c2d9c0-320.webp" alt="Sun speed control inside the hydraulic branch. Open full size."></a>
  <a href="img/review/park-split-839105e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="624" src="img/review/park-split-839105e-320.webp" alt="Three ranges and a wide sun speed control above the branches. Open full size."></a>
</div>

## Porsche gearbox

<!-- Compared: gearbox-kinds.md `img/gearbox-cutaway-manual.jpg` -->

**Porsche gearbox · Ready for human review** · [Open the chapter](gearbox-kinds.md#gallery) · [See the checks](illustration-review.md#kinds-of-gearbox)

Follow both dashed lines across the cutaway to find the two rows of gears. Open the original photograph for an unobstructed view.

Chromium 156.0.8078.79 · Reduced motion · [Before (6c2d9c0)](https://github.com/leaukojo/carlito/commit/6c2d9c0522912054dff2c6ea5ac252fe41036833) · [After (839105e)](https://github.com/leaukojo/carlito/commit/839105e52f6cbaecbd339f169a1fe82451d2192b)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/park-gearbox-cutaway-manual-6c2d9c0-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="342" src="img/review/park-gearbox-cutaway-manual-6c2d9c0-1440.webp" alt="Small manual gearbox cutaway. Open full size."></a>
  <a href="img/review/park-gearbox-cutaway-manual-839105e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="447" src="img/review/park-gearbox-cutaway-manual-839105e-1440.webp" alt="Parallel guides across the larger gear pairs. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/park-gearbox-cutaway-manual-6c2d9c0-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="294" src="img/review/park-gearbox-cutaway-manual-6c2d9c0-320.webp" alt="Small manual gearbox cutaway. Open full size."></a>
  <a href="img/review/park-gearbox-cutaway-manual-839105e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="324" src="img/review/park-gearbox-cutaway-manual-839105e-320.webp" alt="Parallel guides across the larger gear pairs. Open full size."></a>
</div>

## Differential overview

<!-- Compared: differentials.md `img/differential-overview.svg` -->

**Differential overview · Ready for human review** · [Open the chapter](differentials.md) · [See the checks](illustration-review.md#differentials-and-four-wheel-drive)

Follow the drive shaft down to the pinion. The ring gear turns the carrier, and the two half-shafts lead out to the wheels.

Chromium 156.0.8078.79 · Reduced motion · [Before (87251e2)](https://github.com/leaukojo/carlito/commit/87251e287ab7ea2974ef907a3766c5174741a11c) · [After (f9c8609)](https://github.com/leaukojo/carlito/commit/f9c8609ed214a3aa3e796f46c0204e9d5535d58a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/axle-overview-87251e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="428" src="img/review/axle-overview-87251e2-1440.webp" alt="A side-to-side power path inside a car outline. Open full size."></a>
  <a href="img/review/axle-overview-f9c8609-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="524" src="img/review/axle-overview-f9c8609-1440.webp" alt="The rear axle fills the width, with the pinion directly above it. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/axle-overview-87251e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="253" src="img/review/axle-overview-87251e2-320.webp" alt="A side-to-side power path inside a car outline. Open full size."></a>
  <a href="img/review/axle-overview-f9c8609-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="332" src="img/review/axle-overview-f9c8609-320.webp" alt="The rear axle fills the width, with the pinion directly above it. Open full size."></a>
</div>

## Final drive

<!-- Compared: differentials.md Widget `final-drive` -->

**Final drive · Ready for human review** · [Open the chapter](differentials.md#the-final-drive) · [See the checks](illustration-review.md#differentials-and-four-wheel-drive)

Four turns of the ten-tooth pinion give one turn of the forty-tooth ring. Switch to From above in the chapter to see both half-shafts.

Chromium 156.0.8078.79 · Reduced motion · [Before (87251e2)](https://github.com/leaukojo/carlito/commit/87251e287ab7ea2974ef907a3766c5174741a11c) · [After (f9c8609)](https://github.com/leaukojo/carlito/commit/f9c8609ed214a3aa3e796f46c0204e9d5535d58a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/axle-final-87251e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="558" src="img/review/axle-final-87251e2-1440.webp" alt="The angled view has a short slider between counters. Open full size."></a>
  <a href="img/review/axle-final-f9c8609-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="549" src="img/review/axle-final-f9c8609-1440.webp" alt="The counters name the units and leave the full phone width for the slider. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/axle-final-87251e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="270" src="img/review/axle-final-87251e2-320.webp" alt="The angled view has a short slider between counters. Open full size."></a>
  <a href="img/review/axle-final-f9c8609-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="320" src="img/review/axle-final-f9c8609-320.webp" alt="The counters name the units and leave the full phone width for the slider. Open full size."></a>
</div>

## Wheel paths

<!-- Compared: differentials.md Widget `diff-turn` -->

**Wheel paths · Ready for human review** · [Open the chapter](differentials.md#why-wheels-need-to-turn-at-different-speeds) · [See the checks](illustration-review.md#differentials-and-four-wheel-drive)

At 20 km/h on an 8 m bend the front wheels need 18.8 and 21.9 km/h. Compare Without differential to see which way each tyre scrubs.

Chromium 156.0.8078.79 · Reduced motion · [Before (87251e2)](https://github.com/leaukojo/carlito/commit/87251e287ab7ea2974ef907a3766c5174741a11c) · [After (f9c8609)](https://github.com/leaukojo/carlito/commit/f9c8609ed214a3aa3e796f46c0204e9d5535d58a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/axle-turn-87251e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="634" src="img/review/axle-turn-87251e2-1440.webp" alt="The narrow selector cuts off the axle choice. Open full size."></a>
  <a href="img/review/axle-turn-f9c8609-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="750" src="img/review/axle-turn-f9c8609-1440.webp" alt="Two axle buttons and separate left and right readings. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/axle-turn-87251e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="345" src="img/review/axle-turn-87251e2-320.webp" alt="The narrow selector cuts off the axle choice. Open full size."></a>
  <a href="img/review/axle-turn-f9c8609-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="497" src="img/review/axle-turn-f9c8609-320.webp" alt="Two axle buttons and separate left and right readings. Open full size."></a>
</div>

## Differential racks

<!-- Compared: differentials.md Widget `diff-racks` -->

**Differential racks · Ready for human review** · [Open the chapter](differentials.md#the-open-differential) · [See the checks](illustration-review.md#differentials-and-four-wheel-drive)

Hold the left wheel. As the carrier moves, only the bottom rack travels. At the end of the stroke the pin pushes with 100 N and each rack pushes back with 50 N.

Chromium 156.0.8078.79 · Reduced motion · [Before (87251e2)](https://github.com/leaukojo/carlito/commit/87251e287ab7ea2974ef907a3766c5174741a11c) · [After (f9c8609)](https://github.com/leaukojo/carlito/commit/f9c8609ed214a3aa3e796f46c0204e9d5535d58a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/axle-racks-87251e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="481" src="img/review/axle-racks-87251e2-1440.webp" alt="The pin force arrow runs into the spider gear label. Open full size."></a>
  <a href="img/review/axle-racks-f9c8609-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="580" src="img/review/axle-racks-f9c8609-1440.webp" alt="Loads below the track and the stationary wheel at zero rpm. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/axle-racks-87251e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="298" src="img/review/axle-racks-87251e2-320.webp" alt="The pin force arrow runs into the spider gear label. Open full size."></a>
  <a href="img/review/axle-racks-f9c8609-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="418" src="img/review/axle-racks-f9c8609-320.webp" alt="Loads below the track and the stationary wheel at zero rpm. Open full size."></a>
</div>

## Open differential

<!-- Compared: differentials.md Widget `diff-open` -->

**Open differential · Ready for human review** · [Open the chapter](differentials.md#the-open-differential) · [See the checks](illustration-review.md#differentials-and-four-wheel-drive)

In a left turn the left wheel loses 30 rpm and the right gains 30. Follow the carrier and press Step to isolate rotation about the pin.

Chromium 156.0.8078.79 · Reduced motion · [Before (87251e2)](https://github.com/leaukojo/carlito/commit/87251e287ab7ea2974ef907a3766c5174741a11c) · [After (f9c8609)](https://github.com/leaukojo/carlito/commit/f9c8609ed214a3aa3e796f46c0204e9d5535d58a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/axle-open-87251e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="620" src="img/review/axle-open-87251e2-1440.webp" alt="Bevel gears above three unevenly spaced speeds. Open full size."></a>
  <a href="img/review/axle-open-f9c8609-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="612" src="img/review/axle-open-f9c8609-1440.webp" alt="Three equal columns show 90, 120 and 150 rpm. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/axle-open-87251e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="457" src="img/review/axle-open-87251e2-320.webp" alt="Bevel gears above three unevenly spaced speeds. Open full size."></a>
  <a href="img/review/axle-open-f9c8609-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="438" src="img/review/axle-open-f9c8609-320.webp" alt="Three equal columns show 90, 120 and 150 rpm. Open full size."></a>
</div>

## Differential cutaway

<!-- Compared: differentials.md `img/differential-cutaway.jpg` -->

**Differential cutaway · Ready for human review** · [Open the chapter](differentials.md#the-open-differential) · [See the checks](illustration-review.md#differentials-and-four-wheel-drive)

Look for the pinion entering from the right. Its teeth meet the ring gear behind it. Open the photo to see the original without labels.

Chromium 156.0.8078.79 · Reduced motion · [Before (87251e2)](https://github.com/leaukojo/carlito/commit/87251e287ab7ea2974ef907a3766c5174741a11c) · [After (f9c8609)](https://github.com/leaukojo/carlito/commit/f9c8609ed214a3aa3e796f46c0204e9d5535d58a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/axle-photo-87251e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="318" src="img/review/axle-photo-87251e2-1440.webp" alt="An unmarked differential with its housing cut away. Open full size."></a>
  <a href="img/review/axle-photo-f9c8609-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="438" src="img/review/axle-photo-f9c8609-1440.webp" alt="Leaders locate the teeth of the ring gear and pinion. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/axle-photo-87251e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="270" src="img/review/axle-photo-87251e2-320.webp" alt="An unmarked differential with its housing cut away. Open full size."></a>
  <a href="img/review/axle-photo-f9c8609-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="270" src="img/review/axle-photo-f9c8609-320.webp" alt="Leaders locate the teeth of the ring gear and pinion. Open full size."></a>
</div>

## Clutch differential

<!-- Compared: differentials.md Widget `diff-clutch` (expand) -->

**Clutch differential · Ready for human review** · [Open the chapter](differentials.md#clutch-lsd) · [See the checks](illustration-review.md#differentials-and-four-wheel-drive)

With clutches added, the left side gains 75 N·m and the right loses 75 N·m. Compare the unchanged speeds with the open differential above.

Chromium 156.0.8078.79 · Reduced motion · [Before (87251e2)](https://github.com/leaukojo/carlito/commit/87251e287ab7ea2974ef907a3766c5174741a11c) · [After (f9c8609)](https://github.com/leaukojo/carlito/commit/f9c8609ed214a3aa3e796f46c0204e9d5535d58a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/axle-clutch-87251e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="737" height="686" src="img/review/axle-clutch-87251e2-1440.webp" alt="Small speed labels inside the plate drawing. Open full size."></a>
  <a href="img/review/axle-clutch-f9c8609-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="737" height="661" src="img/review/axle-clutch-f9c8609-1440.webp" alt="The speed strip sits above the 250 and 100 N·m outputs. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/axle-clutch-87251e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="257" height="430" src="img/review/axle-clutch-87251e2-320.webp" alt="Small speed labels inside the plate drawing. Open full size."></a>
  <a href="img/review/axle-clutch-f9c8609-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="257" height="459" src="img/review/axle-clutch-f9c8609-320.webp" alt="The speed strip sits above the 250 and 100 N·m outputs. Open full size."></a>
</div>

## Paired pinions

<!-- Compared: differentials.md Widget `diff-open` (Torsen) (expand) -->

**Paired pinions · Ready for human review** · [Open the chapter](differentials.md#torsen) · [See the checks](illustration-review.md#differentials-and-four-wheel-drive)

Compare the left turn with the open differential. The same speeds now sit beneath a pair of helical pinions. Follow carrier is on.

Chromium 156.0.8078.79 · Reduced motion · [Before (87251e2)](https://github.com/leaukojo/carlito/commit/87251e287ab7ea2974ef907a3766c5174741a11c) · [After (f9c8609)](https://github.com/leaukojo/carlito/commit/f9c8609ed214a3aa3e796f46c0204e9d5535d58a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/axle-helical-87251e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="737" height="604" src="img/review/axle-helical-87251e2-1440.webp" alt="The right reading wraps between the number and its unit. Open full size."></a>
  <a href="img/review/axle-helical-f9c8609-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="737" height="596" src="img/review/axle-helical-f9c8609-1440.webp" alt="The two wheel speeds align on either side of 120 rpm. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/axle-helical-87251e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="257" height="487" src="img/review/axle-helical-87251e2-320.webp" alt="The right reading wraps between the number and its unit. Open full size."></a>
  <a href="img/review/axle-helical-f9c8609-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="257" height="466" src="img/review/axle-helical-f9c8609-320.webp" alt="The two wheel speeds align on either side of 120 rpm. Open full size."></a>
</div>

## Sideways thrust

<!-- Compared: differentials.md Widget `diff-torsen` (expand) -->

**Sideways thrust · Ready for human review** · [Open the chapter](differentials.md#torsen) · [See the checks](illustration-review.md#differentials-and-four-wheel-drive)

With More torque selected, follow the horizontal part of the white push to the right. The orange contact marks show where the gear presses on the carrier.

Chromium 156.0.8078.79 · Reduced motion · [Before (87251e2)](https://github.com/leaukojo/carlito/commit/87251e287ab7ea2974ef907a3766c5174741a11c) · [After (f9c8609)](https://github.com/leaukojo/carlito/commit/f9c8609ed214a3aa3e796f46c0204e9d5535d58a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/axle-torsen-87251e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="737" height="597" src="img/review/axle-torsen-87251e2-1440.webp" alt="The force key sits inside the small drawing. Open full size."></a>
  <a href="img/review/axle-torsen-f9c8609-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="737" height="583" src="img/review/axle-torsen-f9c8609-1440.webp" alt="A separate key identifies the tooth push and its sideways component. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/axle-torsen-87251e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="257" height="370" src="img/review/axle-torsen-87251e2-320.webp" alt="The force key sits inside the small drawing. Open full size."></a>
  <a href="img/review/axle-torsen-f9c8609-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="257" height="388" src="img/review/axle-torsen-f9c8609-320.webp" alt="A separate key identifies the tooth push and its sideways component. Open full size."></a>
</div>

## Locking pins

<!-- Compared: differentials.md Widget `diff-clutch` (lock) (expand) -->

**Locking pins · Ready for human review** · [Open the chapter](differentials.md#locking-mechanism) · [See the checks](illustration-review.md#differentials-and-four-wheel-drive)

With Lock selected, the pins enter the right side gear. All three readings now agree at 120 rpm.

Chromium 156.0.8078.79 · Reduced motion · [Before (87251e2)](https://github.com/leaukojo/carlito/commit/87251e287ab7ea2974ef907a3766c5174741a11c) · [After (f9c8609)](https://github.com/leaukojo/carlito/commit/f9c8609ed214a3aa3e796f46c0204e9d5535d58a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/axle-lock-87251e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="737" height="556" src="img/review/axle-lock-87251e2-1440.webp" alt="Three small speed labels above the engaged lock. Open full size."></a>
  <a href="img/review/axle-lock-f9c8609-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="737" height="524" src="img/review/axle-lock-f9c8609-1440.webp" alt="A single row aligns the equal shaft and carrier speeds. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/axle-lock-87251e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="257" height="299" src="img/review/axle-lock-87251e2-320.webp" alt="Three small speed labels above the engaged lock. Open full size."></a>
  <a href="img/review/axle-lock-f9c8609-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="257" height="338" src="img/review/axle-lock-f9c8609-320.webp" alt="A single row aligns the equal shaft and carrier speeds. Open full size."></a>
</div>

## Tyre force on ice

<!-- Compared: differentials.md `img/differential.svg` -->

**Tyre force on ice · Ready for human review** · [Open the chapter](differentials.md#locking-differentials) · [See the checks](illustration-review.md#differentials-and-four-wheel-drive)

Read down the dry rows. With the ice tyre at 250 N, a 2.5 to 1 bias permits 625 N on dry road. The lock lets the dry tyre reach 2,500 N when enough torque is available.

Chromium 156.0.8078.79 · Reduced motion · [Before (87251e2)](https://github.com/leaukojo/carlito/commit/87251e287ab7ea2974ef907a3766c5174741a11c) · [After (f9c8609)](https://github.com/leaukojo/carlito/commit/f9c8609ed214a3aa3e796f46c0204e9d5535d58a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/axle-force-87251e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="487" src="img/review/axle-force-87251e2-1440.webp" alt="Bar lengths indicate the available force. Open full size."></a>
  <a href="img/review/axle-force-f9c8609-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="484" src="img/review/axle-force-f9c8609-1440.webp" alt="All six bars use the same scale and give the force in newtons. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/axle-force-87251e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="250" src="img/review/axle-force-87251e2-320.webp" alt="Bar lengths indicate the available force. Open full size."></a>
  <a href="img/review/axle-force-f9c8609-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="333" src="img/review/axle-force-f9c8609-320.webp" alt="All six bars use the same scale and give the force in newtons. Open full size."></a>
</div>

## Centre differential

<!-- Compared: differentials.md Widget `diff-centre` -->

**Centre differential · Ready for human review** · [Open the chapter](differentials.md#the-centre-differential) · [See the checks](illustration-review.md#differentials-and-four-wheel-drive)

With the centre locked on a 6.7 m bend, compare the speeds the shafts would need for free rolling. The 33 rpm difference explains why a locked driveline can wind up.

Chromium 156.0.8078.79 · Reduced motion · [Before (87251e2)](https://github.com/leaukojo/carlito/commit/87251e287ab7ea2974ef907a3766c5174741a11c) · [After (f9c8609)](https://github.com/leaukojo/carlito/commit/f9c8609ed214a3aa3e796f46c0204e9d5535d58a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/axle-centre-87251e2-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="565" src="img/review/axle-centre-87251e2-1440.webp" alt="Free-rolling speeds in a paragraph beneath a narrow control. Open full size."></a>
  <a href="img/review/axle-centre-f9c8609-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="641" src="img/review/axle-centre-f9c8609-1440.webp" alt="Front and rear readings above the consequence of locking. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/axle-centre-87251e2-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="415" src="img/review/axle-centre-87251e2-320.webp" alt="Free-rolling speeds in a paragraph beneath a narrow control. Open full size."></a>
  <a href="img/review/axle-centre-f9c8609-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="473" src="img/review/axle-centre-f9c8609-320.webp" alt="Front and rear readings above the consequence of locking. Open full size."></a>
</div>

## Fuel delivery and gauge

<!-- Compared: fuel.md `img/fuel-tank-gauge.svg` -->

**Fuel delivery and gauge · Ready for human review** · [Open the chapter](fuel.md#the-tank-and-the-gauge) · [See the checks](illustration-review.md#fuel)

Follow the pump outlet through the filter to the injectors. Below it, compare the two float positions. As the float drops, the contact at the opposite end of the arm moves up the track.

Chromium 156.0.8078.79 · Reduced motion · [Before (6bb7ce5)](https://github.com/leaukojo/carlito/commit/6bb7ce5d9eadc554effb3b9198c330ea18492055) · [After (0a0b8d8)](https://github.com/leaukojo/carlito/commit/0a0b8d8134c65c454b70117980563c3e6d41f7ab)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tank-gauge-6bb7ce5-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="549" src="img/review/tank-gauge-6bb7ce5-1440.webp" alt="Two small sender views sit side by side. Open full size."></a>
  <a href="img/review/tank-gauge-0a0b8d8-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="823" src="img/review/tank-gauge-0a0b8d8-1440.webp" alt="Aligned pivots and gauges show the change from a high level to a low one. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tank-gauge-6bb7ce5-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="235" src="img/review/tank-gauge-6bb7ce5-320.webp" alt="Two small sender views sit side by side. Open full size."></a>
  <a href="img/review/tank-gauge-0a0b8d8-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="463" src="img/review/tank-gauge-0a0b8d8-320.webp" alt="Aligned pivots and gauges show the change from a high level to a low one. Open full size."></a>
</div>

## Tank baffles and jet pump

<!-- Compared: fuel.md `img/fuel-tank-baffles.svg` (expand) -->

**Tank baffles and jet pump · Ready for human review** · [Open the chapter](fuel.md#the-tank-and-the-gauge) · [See the checks](illustration-review.md#fuel)

Open “Is it bad to drive with an almost empty tank?” The reservoir keeps the pickup covered. The enlargement shows how the return jet draws more fuel in from below.

Chromium 156.0.8078.79 · Reduced motion · [Before (6bb7ce5)](https://github.com/leaukojo/carlito/commit/6bb7ce5d9eadc554effb3b9198c330ea18492055) · [After (0a0b8d8)](https://github.com/leaukojo/carlito/commit/0a0b8d8134c65c454b70117980563c3e6d41f7ab)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tank-baffles-6bb7ce5-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="737" height="261" src="img/review/tank-baffles-6bb7ce5-1440.webp" alt="A single cutaway fits the nozzle and both inlets inside the tank. Open full size."></a>
  <a href="img/review/tank-baffles-0a0b8d8-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="737" height="603" src="img/review/tank-baffles-0a0b8d8-1440.webp" alt="The blue jet and orange pickup stream meet in the enlarged passage. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tank-baffles-6bb7ce5-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="257" height="140" src="img/review/tank-baffles-6bb7ce5-320.webp" alt="A single cutaway fits the nozzle and both inlets inside the tank. Open full size."></a>
  <a href="img/review/tank-baffles-0a0b8d8-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="257" height="313" src="img/review/tank-baffles-0a0b8d8-320.webp" alt="The blue jet and orange pickup stream meet in the enlarged passage. Open full size."></a>
</div>

## Spark and self-ignition

<!-- Compared: fuel.md `img/fuel-ignition.svg` (new) -->

**Spark and self-ignition · Ready for human review** · [Open the chapter](fuel.md#diesel-grades-and-cetane) · [See the checks](illustration-review.md#fuel)

New comparison at the start of the cetane section. Read across each row. The second petrol cylinder shows a separate ignition ahead of the flame. The diesel row starts with injection into hot air.

Chromium 156.0.8078.79 · Reduced motion · [Before (6bb7ce5)](https://github.com/leaukojo/carlito/commit/6bb7ce5d9eadc554effb3b9198c330ea18492055) · [After (0a0b8d8)](https://github.com/leaukojo/carlito/commit/0a0b8d8134c65c454b70117980563c3e6d41f7ab)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tank-ignition-6bb7ce5-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="76" src="img/review/tank-ignition-6bb7ce5-1440.webp" alt="The original opening sentence compares petrol and diesel. Open full size."></a>
  <a href="img/review/tank-ignition-0a0b8d8-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="811" src="img/review/tank-ignition-0a0b8d8-1440.webp" alt="Three pairs of cylinders show normal petrol ignition, knock and diesel ignition. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tank-ignition-6bb7ce5-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="134" src="img/review/tank-ignition-6bb7ce5-320.webp" alt="The original opening sentence compares petrol and diesel. Open full size."></a>
  <a href="img/review/tank-ignition-0a0b8d8-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="546" src="img/review/tank-ignition-0a0b8d8-320.webp" alt="Three pairs of cylinders show normal petrol ignition, knock and diesel ignition. Open full size."></a>
</div>

## Fuel consumption by speed

<!-- Compared: fuel.md Widget `fuel-burn` -->

**Fuel consumption by speed · Ready for human review** · [Open the chapter](fuel.md#speed-and-fuel-consumption) · [See the checks](illustration-review.md#fuel)

At 90 km/h on level ground in still air the orange point reads 5.0 L/100 km. The green ring marks 2.9 L/100 km at 46 km/h, where Auto selects sixth. Open the shift list for the speed of each change.

Chromium 156.0.8078.79 · Reduced motion · [Before (6bb7ce5)](https://github.com/leaukojo/carlito/commit/6bb7ce5d9eadc554effb3b9198c330ea18492055) · [After (0a0b8d8)](https://github.com/leaukojo/carlito/commit/0a0b8d8134c65c454b70117980563c3e6d41f7ab)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tank-plot-6bb7ce5-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="659" src="img/review/tank-plot-6bb7ce5-1440.webp" alt="The sawtooth curve has two unlabelled markers. Open full size."></a>
  <a href="img/review/tank-plot-0a0b8d8-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="751" src="img/review/tank-plot-0a0b8d8-1440.webp" alt="A key identifies the markers and dashed guides line up with the five shifts. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tank-plot-6bb7ce5-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="483" src="img/review/tank-plot-6bb7ce5-320.webp" alt="The sawtooth curve has two unlabelled markers. Open full size."></a>
  <a href="img/review/tank-plot-0a0b8d8-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="736" src="img/review/tank-plot-0a0b8d8-320.webp" alt="A key identifies the markers and dashed guides line up with the five shifts. Open full size."></a>
</div>

## Headwind at the same speed

**Headwind at the same speed · Ready for human review** · [Open the chapter](fuel.md#speed-and-fuel-consumption) · [See the checks](illustration-review.md#fuel)

Keep the speed at 90 km/h and set a 50 km/h headwind. The same car now needs 8.1 L/100 km. The minimum moves to 38 km/h in fifth. Compare the axis limits as well as the dots.

Chromium 156.0.8078.79 · Reduced motion · [Before (6bb7ce5)](https://github.com/leaukojo/carlito/commit/6bb7ce5d9eadc554effb3b9198c330ea18492055) · [After (0a0b8d8)](https://github.com/leaukojo/carlito/commit/0a0b8d8134c65c454b70117980563c3e6d41f7ab)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tank-wind-6bb7ce5-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="659" src="img/review/tank-wind-6bb7ce5-1440.webp" alt="The long wind value squeezes the three tracks. Open full size."></a>
  <a href="img/review/tank-wind-0a0b8d8-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="751" src="img/review/tank-wind-0a0b8d8-1440.webp" alt="The wind reading sits above a full-width track on phones. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tank-wind-6bb7ce5-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="483" src="img/review/tank-wind-6bb7ce5-320.webp" alt="The long wind value squeezes the three tracks. Open full size."></a>
  <a href="img/review/tank-wind-0a0b8d8-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="736" src="img/review/tank-wind-0a0b8d8-320.webp" alt="The wind reading sits above a full-width track on phones. Open full size."></a>
</div>

## Cooling circuit

<!-- Compared: cooling.md `img/cooling-circuit.svg` -->

**Cooling circuit · Ready for human review** · [Open the chapter](cooling.md#the-radiator-and-the-coolant) · [See the checks](illustration-review.md#engine-cooling)

Start at the pump and trace the water jacket up to the thermostat. The dashed route skips the radiator when cold. The heater core has its own return.

Chromium 156.0.8078.79 · Reduced motion · [Before (4862712)](https://github.com/leaukojo/carlito/commit/48627120a9e4545fc33afbc6b3059297c0082601) · [After (73dfc9b)](https://github.com/leaukojo/carlito/commit/73dfc9b7528e7a3747cc39f3696eab10655b6ae3)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/cool-loop-4862712-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="499" src="img/review/cool-loop-4862712-1440.webp" alt="Small labels surround a wide circuit diagram. Open full size."></a>
  <a href="img/review/cool-loop-73dfc9b-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="585" src="img/review/cool-loop-73dfc9b-1440.webp" alt="The bypass runs down the middle and joins the return before the pump. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/cool-loop-4862712-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="187" src="img/review/cool-loop-4862712-320.webp" alt="Small labels surround a wide circuit diagram. Open full size."></a>
  <a href="img/review/cool-loop-73dfc9b-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="319" src="img/review/cool-loop-73dfc9b-320.webp" alt="The bypass runs down the middle and joins the return before the pump. Open full size."></a>
</div>

## Radiator cutaway

<!-- Compared: cooling.md `img/radiator-cutaway.svg` -->

**Radiator cutaway · Ready for human review** · [Open the chapter](cooling.md#the-radiator-and-the-coolant) · [See the checks](illustration-review.md#engine-cooling)

Find the radiator on the right of the small circuit. Follow the four tubes down, then look between the middle two. The arrows trace heat through the wall and folded fin into the air.

Chromium 156.0.8078.79 · Reduced motion · [Before (4862712)](https://github.com/leaukojo/carlito/commit/48627120a9e4545fc33afbc6b3059297c0082601) · [After (73dfc9b)](https://github.com/leaukojo/carlito/commit/73dfc9b7528e7a3747cc39f3696eab10655b6ae3)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/cool-core-4862712-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="448" src="img/review/cool-core-4862712-1440.webp" alt="The tube bank and a small section sit side by side. Open full size."></a>
  <a href="img/review/cool-core-73dfc9b-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="655" src="img/review/cool-core-73dfc9b-1440.webp" alt="An enlarged fin section below the core separates heat arrows from air flowing out of the page. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/cool-core-4862712-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="168" src="img/review/cool-core-4862712-320.webp" alt="The tube bank and a small section sit side by side. Open full size."></a>
  <a href="img/review/cool-core-73dfc9b-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="357" src="img/review/cool-core-73dfc9b-320.webp" alt="An enlarged fin section below the core separates heat arrows from air flowing out of the page. Open full size."></a>
</div>

## Wax thermostat

<!-- Compared: cooling.md `img/wax-thermostat.svg` -->

**Wax thermostat · Ready for human review** · [Open the chapter](cooling.md#the-thermostat) · [See the checks](illustration-review.md#engine-cooling)

Look at the gaps above and below the two discs. Follow the orange arrow from the engine in each view. Which outlet can coolant reach?

Chromium 156.0.8078.79 · Reduced motion · [Before (e35db55)](https://github.com/leaukojo/carlito/commit/e35db55518525022142a3a0dcd7233f6789966d5) · [After (a137df8)](https://github.com/leaukojo/carlito/commit/a137df8f9fb4367f5a6366b2f7221feabf61b61a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/cool-end-wax-e35db55-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="454" src="img/review/cool-end-wax-e35db55-1440.webp" alt="Two thermostat sections share one row. Open full size."></a>
  <a href="img/review/cool-end-wax-a137df8-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="888" src="img/review/cool-end-wax-a137df8-1440.webp" alt="Aligned sections show the spring shortening and the open route switching from bypass to radiator. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/cool-end-wax-e35db55-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="170" src="img/review/cool-end-wax-e35db55-320.webp" alt="Two thermostat sections share one row. Open full size."></a>
  <a href="img/review/cool-end-wax-a137df8-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="484" src="img/review/cool-end-wax-a137df8-320.webp" alt="Aligned sections show the spring shortening and the open route switching from bypass to radiator. Open full size."></a>
</div>

## Engine compartment airflow

<!-- Compared: cooling.md `img/engine-compartment-airflow.svg` (expand) -->

**Engine compartment airflow · Ready for human review** · [Open the chapter](cooling.md#the-fan) · [See the checks](illustration-review.md#engine-cooling)

Expand **How air flows through the engine compartment**. Follow the lower arrow into the grille, then trace the same route through the three cores and fan in the enlarged view.

Chromium 156.0.8078.79 · Reduced motion · [Before (e35db55)](https://github.com/leaukojo/carlito/commit/e35db55518525022142a3a0dcd7233f6789966d5) · [After (a137df8)](https://github.com/leaukojo/carlito/commit/a137df8f9fb4367f5a6366b2f7221feabf61b61a)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/cool-end-air-e35db55-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="737" height="318" src="img/review/cool-end-air-e35db55-1440.webp" alt="The heat exchangers sit inside a full side view of the car. Open full size."></a>
  <a href="img/review/cool-end-air-a137df8-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="737" height="655" src="img/review/cool-end-air-a137df8-1440.webp" alt="A detail below the car separates the grille, three heat exchangers and fan. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/cool-end-air-e35db55-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="257" height="111" src="img/review/cool-end-air-e35db55-320.webp" alt="The heat exchangers sit inside a full side view of the car. Open full size."></a>
  <a href="img/review/cool-end-air-a137df8-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="257" height="319" src="img/review/cool-end-air-a137df8-320.webp" alt="A detail below the car separates the grille, three heat exchangers and fan. Open full size."></a>
</div>

## Tyre parts

<!-- Compared: tyres.md `img/tyre-parts.svg` -->

**Tyre parts · Ready for human review** · [Open the chapter](tyres.md#the-contact-patch) · [See the checks](illustration-review.md#tyres-and-grip)

Find the flat section touching the road. In the face view, compare the width of the groove between blocks with the thin cut in each block.

Chromium 156.0.8078.79 · Reduced motion · [Before (cd1abe5)](https://github.com/leaukojo/carlito/commit/cd1abe53568901af5d2ecaa2cdcbb0d93fa413a8) · [After (30f01ca)](https://github.com/leaukojo/carlito/commit/30f01caad8db3985d46dde2c392387ad7755f4fb)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tyre-static-parts-cd1abe5-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="506" src="img/review/tyre-static-parts-cd1abe5-1440.webp" alt="A circular wheel and a rectangular tread sample. Open full size."></a>
  <a href="img/review/tyre-static-parts-30f01ca-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="523" src="img/review/tyre-static-parts-30f01ca-1440.webp" alt="The flattened contact patch has a bracket and the tread detail distinguishes grooves from thin cuts. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tyre-static-parts-cd1abe5-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="209" src="img/review/tyre-static-parts-cd1abe5-320.webp" alt="A circular wheel and a rectangular tread sample. Open full size."></a>
  <a href="img/review/tyre-static-parts-30f01ca-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="284" src="img/review/tyre-static-parts-30f01ca-320.webp" alt="The flattened contact patch has a bracket and the tread detail distinguishes grooves from thin cuts. Open full size."></a>
</div>

## Sources of grip

<!-- Compared: tyres.md `img/tyre-grip-sources.svg` -->

**Sources of grip · Ready for human review** · [Open the chapter](tyres.md#grip-comes-from-friction) · [See the checks](illustration-review.md#tyres-and-grip)

Follow the push back from the sloping face of the stone. The dashed circle picks out a much smaller region where molecules attract each other.

Chromium 156.0.8078.79 · Reduced motion · [Before (cd1abe5)](https://github.com/leaukojo/carlito/commit/cd1abe53568901af5d2ecaa2cdcbb0d93fa413a8) · [After (30f01ca)](https://github.com/leaukojo/carlito/commit/30f01caad8db3985d46dde2c392387ad7755f4fb)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tyre-static-grip-cd1abe5-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="345" src="img/review/tyre-static-grip-cd1abe5-1440.webp" alt="A molecular inset sits beside a road bump. Open full size."></a>
  <a href="img/review/tyre-static-grip-30f01ca-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="622" src="img/review/tyre-static-grip-30f01ca-1440.webp" alt="The slope and molecular attractions have separate rows. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tyre-static-grip-cd1abe5-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="148" src="img/review/tyre-static-grip-cd1abe5-320.webp" alt="A molecular inset sits beside a road bump. Open full size."></a>
  <a href="img/review/tyre-static-grip-30f01ca-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="353" src="img/review/tyre-static-grip-30f01ca-320.webp" alt="The slope and molecular attractions have separate rows. Open full size."></a>
</div>

## Grip limit

<!-- Compared: tyres.md `img/tyre-mu-limit.svg` -->

**Grip limit · Ready for human review** · [Open the chapter](tyres.md#the-coefficient-of-friction) · [See the checks](illustration-review.md#tyres-and-grip)

Start at the contact patch. The solid arrow shows the current push. The dotted line shows how much more push is available in the dry asphalt example.

Chromium 156.0.8078.79 · Reduced motion · [Before (cd1abe5)](https://github.com/leaukojo/carlito/commit/cd1abe53568901af5d2ecaa2cdcbb0d93fa413a8) · [After (30f01ca)](https://github.com/leaukojo/carlito/commit/30f01caad8db3985d46dde2c392387ad7755f4fb)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/tyre-static-limit-cd1abe5-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="487" src="img/review/tyre-static-limit-cd1abe5-1440.webp" alt="The push arrow sits beside the wheel. Open full size."></a>
  <a href="img/review/tyre-static-limit-30f01ca-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="449" src="img/review/tyre-static-limit-30f01ca-1440.webp" alt="A horizontal scale runs from the contact patch to the grip limit. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/tyre-static-limit-cd1abe5-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="202" src="img/review/tyre-static-limit-cd1abe5-320.webp" alt="The push arrow sits beside the wheel. Open full size."></a>
  <a href="img/review/tyre-static-limit-30f01ca-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="259" src="img/review/tyre-static-limit-30f01ca-320.webp" alt="A horizontal scale runs from the contact patch to the grip limit. Open full size."></a>
</div>

## Slip ratio

<!-- Compared: slip.md `img/slip-ratio.svg` -->

**Slip ratio · Ready for human review** · [Open the chapter](slip.md#slip-ratio-along-the-wheel) · [See the checks](illustration-review.md#slip-and-the-grip-curve)

Hold the car speed at 20 m/s. Read the three tyre speeds and check how the sign of the ratio changes.

Chromium 156.0.8078.79 · Reduced motion · [Before (5c3957b)](https://github.com/leaukojo/carlito/commit/5c3957b0c8a44bba392005507e3698fe58dbd50a) · [After (ff4694e)](https://github.com/leaukojo/carlito/commit/ff4694e61bacae1f8cd354a0388899baf6cb58a5)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/slip-static-ratio-5c3957b-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="509" src="img/review/slip-static-ratio-5c3957b-1440.webp" alt="Horizontal bars compare car and tyre speeds. Open full size."></a>
  <a href="img/review/slip-static-ratio-ff4694e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="572" src="img/review/slip-static-ratio-ff4694e-1440.webp" alt="Vertical bars share a scale and give the speeds for ratios 0, +1 and −1. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/slip-static-ratio-5c3957b-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="234" src="img/review/slip-static-ratio-5c3957b-320.webp" alt="Horizontal bars compare car and tyre speeds. Open full size."></a>
  <a href="img/review/slip-static-ratio-ff4694e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="350" src="img/review/slip-static-ratio-ff4694e-320.webp" alt="Vertical bars share a scale and give the speeds for ratios 0, +1 and −1. Open full size."></a>
</div>

## Slip angle

<!-- Compared: slip.md `img/slip-angle.svg` -->

**Slip angle · Ready for human review** · [Open the chapter](slip.md#slip-angle-across-the-wheel) · [See the checks](illustration-review.md#slip-and-the-grip-curve)

Compare the dashed heading with the blue travel arrow. The right angle shows why the lateral force points slightly backwards relative to travel.

Chromium 156.0.8078.79 · Reduced motion · [Before (5c3957b)](https://github.com/leaukojo/carlito/commit/5c3957b0c8a44bba392005507e3698fe58dbd50a) · [After (ff4694e)](https://github.com/leaukojo/carlito/commit/ff4694e61bacae1f8cd354a0388899baf6cb58a5)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/slip-static-angle-5c3957b-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="487" src="img/review/slip-static-angle-5c3957b-1440.webp" alt="Heading and travel meet above the wheel. Open full size."></a>
  <a href="img/review/slip-static-angle-ff4694e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="511" src="img/review/slip-static-angle-ff4694e-1440.webp" alt="The marked right angle connects the sideways force to the tyre heading. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/slip-static-angle-5c3957b-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="226" src="img/review/slip-static-angle-5c3957b-320.webp" alt="Heading and travel meet above the wheel. Open full size."></a>
  <a href="img/review/slip-static-angle-ff4694e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="316" src="img/review/slip-static-angle-ff4694e-320.webp" alt="The marked right angle connects the sideways force to the tyre heading. Open full size."></a>
</div>

## Grip curve

<!-- Compared: slip.md `img/grip-curve.svg` -->

**Grip curve · Ready for human review** · [Open the chapter](slip.md#the-grip-curve) · [See the checks](illustration-review.md#slip-and-the-grip-curve)

Compare the force at the peak with the force at a locked wheel. The horizontal scale uses the size of the slip, so both −1 and +1 land at the right edge.

Chromium 156.0.8078.79 · Reduced motion · [Before (5c3957b)](https://github.com/leaukojo/carlito/commit/5c3957b0c8a44bba392005507e3698fe58dbd50a) · [After (ff4694e)](https://github.com/leaukojo/carlito/commit/ff4694e61bacae1f8cd354a0388899baf6cb58a5)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/slip-static-curve-5c3957b-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="561" src="img/review/slip-static-curve-5c3957b-1440.webp" alt="Small notes sit above and below the curve. Open full size."></a>
  <a href="img/review/slip-static-curve-ff4694e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="450" src="img/review/slip-static-curve-ff4694e-1440.webp" alt="The peak and the endpoint have direct labels on a plot of slip magnitude. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/slip-static-curve-5c3957b-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="229" src="img/review/slip-static-curve-5c3957b-320.webp" alt="Small notes sit above and below the curve. Open full size."></a>
  <a href="img/review/slip-static-curve-ff4694e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="259" src="img/review/slip-static-curve-ff4694e-320.webp" alt="The peak and the endpoint have direct labels on a plot of slip magnitude. Open full size."></a>
</div>

## Friction ellipse

<!-- Compared: slip.md `img/friction-ellipse.svg` -->

**Friction ellipse · Ready for human review** · [Open the chapter](slip.md#sharing-grip-between-braking-and-turning) · [See the checks](illustration-review.md#slip-and-the-grip-curve)

Trace the dashed lines back to the axes. The orange arrow reaches the boundary with less braking and less turning than either blue arrow alone.

Chromium 156.0.8078.79 · Reduced motion · [Before (5c3957b)](https://github.com/leaukojo/carlito/commit/5c3957b0c8a44bba392005507e3698fe58dbd50a) · [After (ff4694e)](https://github.com/leaukojo/carlito/commit/ff4694e61bacae1f8cd354a0388899baf6cb58a5)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/slip-static-ellipse-5c3957b-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="579" src="img/review/slip-static-ellipse-5c3957b-1440.webp" alt="Three lines show separate and combined forces. Open full size."></a>
  <a href="img/review/slip-static-ellipse-ff4694e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="549" src="img/review/slip-static-ellipse-ff4694e-1440.webp" alt="Dashed projections show the two components of the combined force. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/slip-static-ellipse-5c3957b-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="236" src="img/review/slip-static-ellipse-5c3957b-320.webp" alt="Three lines show separate and combined forces. Open full size."></a>
  <a href="img/review/slip-static-ellipse-ff4694e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="313" src="img/review/slip-static-ellipse-ff4694e-320.webp" alt="Dashed projections show the two components of the combined force. Open full size."></a>
</div>

## Load sensitivity

<!-- Compared: slip.md `img/load-sensitivity.svg` -->

**Load sensitivity · Ready for human review** · [Open the chapter](slip.md#a-tyre-pressed-harder-grips-more-but-not-in-proportion) · [See the checks](illustration-review.md#slip-and-the-grip-curve)

Read the two blue lengths against the same scale. The hatched gap shows how far the example falls short of twice the original grip.

Chromium 156.0.8078.79 · Reduced motion · [Before (5c3957b)](https://github.com/leaukojo/carlito/commit/5c3957b0c8a44bba392005507e3698fe58dbd50a) · [After (ff4694e)](https://github.com/leaukojo/carlito/commit/ff4694e61bacae1f8cd354a0388899baf6cb58a5)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/slip-static-load-5c3957b-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="487" src="img/review/slip-static-load-5c3957b-1440.webp" alt="Stacked weights sit above two bars. Open full size."></a>
  <a href="img/review/slip-static-load-ff4694e-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="390" src="img/review/slip-static-load-ff4694e-1440.webp" alt="The horizontal grip bars end at 1 and 1.8, leaving a hatched gap to 2. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/slip-static-load-5c3957b-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="202" src="img/review/slip-static-load-5c3957b-320.webp" alt="Stacked weights sit above two bars. Open full size."></a>
  <a href="img/review/slip-static-load-ff4694e-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="227" src="img/review/slip-static-load-ff4694e-320.webp" alt="The horizontal grip bars end at 1 and 1.8, leaving a hatched gap to 2. Open full size."></a>
</div>

## Tyre treads

<!-- Compared: surfaces.md `img/tyre-treads.svg` -->

**Tyre treads · Ready for human review** · [Open the chapter](surfaces.md#tyre-classes) · [See the checks](illustration-review.md#ground-and-tyre-types)

Compare the two winter rows. Look for the metal pins between the fine cuts. Then compare the open spaces between mud blocks and tractor lugs.

Chromium 156.0.8078.79 · Reduced motion · [Before (3278a77)](https://github.com/leaukojo/carlito/commit/3278a770433df2f7d87400d71bafb3adeb59ca29) · [After (b571d22)](https://github.com/leaukojo/carlito/commit/b571d2264f684b0d3a93b86227973627cea12535)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/ground-static-tread-3278a77-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="634" src="img/review/ground-static-tread-3278a77-1440.webp" alt="Eight samples share two rows with names below. Open full size."></a>
  <a href="img/review/ground-static-tread-b571d22-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="788" src="img/review/ground-static-tread-b571d22-1440.webp" alt="Each sample has a short feature label. The two winter tyres share the same blocks and cuts. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/ground-static-tread-3278a77-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="280" src="img/review/ground-static-tread-3278a77-320.webp" alt="Eight samples share two rows with names below. Open full size."></a>
  <a href="img/review/ground-static-tread-b571d22-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="579" src="img/review/ground-static-tread-b571d22-320.webp" alt="Each sample has a short feature label. The two winter tyres share the same blocks and cuts. Open full size."></a>
</div>

## Surface grip

<!-- Compared: surfaces.md `img/surface-grip.svg` -->

**Surface grip · Ready for human review** · [Open the chapter](surfaces.md#how-the-class-changes-grip-and-drag) · [See the checks](illustration-review.md#ground-and-tyre-types)

Find the longest bar on dry asphalt, then on ice. The scale stays fixed across all five surfaces, so the similar lengths in mud are meaningful too.

Chromium 156.0.8078.79 · Reduced motion · [Before (3278a77)](https://github.com/leaukojo/carlito/commit/3278a770433df2f7d87400d71bafb3adeb59ca29) · [After (b571d22)](https://github.com/leaukojo/carlito/commit/b571d2264f684b0d3a93b86227973627cea12535)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/ground-static-grip-3278a77-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="579" src="img/review/ground-static-grip-3278a77-1440.webp" alt="A four-colour key identifies the clustered bars. Open full size."></a>
  <a href="img/review/ground-static-grip-b571d22-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="806" src="img/review/ground-static-grip-b571d22-1440.webp" alt="Each bar has a tyre name and a value relative to the all-season tyre on dry asphalt. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/ground-static-grip-3278a77-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="260" src="img/review/ground-static-grip-3278a77-320.webp" alt="A four-colour key identifies the clustered bars. Open full size."></a>
  <a href="img/review/ground-static-grip-b571d22-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="591" src="img/review/ground-static-grip-b571d22-320.webp" alt="Each bar has a tyre name and a value relative to the all-season tyre on dry asphalt. Open full size."></a>
</div>

## Cornering force

<!-- Compared: steering.md `img/speed-squared.svg` -->

**Cornering force · Ready for human review** · [Open the chapter](steering.md#from-the-steering-wheel-to-the-road-wheels) · [See the checks](illustration-review.md#steering-and-ackermann)

Compare one step with two in the same time. The dots show where the car would go straight ahead. The short arrows measure the gaps to the bend.

Chromium 156.0.8078.79 · Reduced motion · [Before (4e32a45)](https://github.com/leaukojo/carlito/commit/4e32a45ce87a323b11262c495c6e1cf4f5a4632e) · [After (4eb85a2)](https://github.com/leaukojo/carlito/commit/4eb85a22eea37e1e51eba67a458cc928106bbda3)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/steering-static-speed-4e32a45-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="344" src="img/review/steering-static-speed-4e32a45-1440.webp" alt="Two side-by-side bends compare gaps labelled 1 and 4. Open full size."></a>
  <a href="img/review/steering-static-speed-4eb85a2-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="575" src="img/review/steering-static-speed-4eb85a2-1440.webp" alt="Aligned arcs separate the approximate gap ratio from the fourfold force. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/steering-static-speed-4e32a45-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="148" src="img/review/steering-static-speed-4e32a45-320.webp" alt="Two side-by-side bends compare gaps labelled 1 and 4. Open full size."></a>
  <a href="img/review/steering-static-speed-4eb85a2-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="328" src="img/review/steering-static-speed-4eb85a2-320.webp" alt="Aligned arcs separate the approximate gap ratio from the fourfold force. Open full size."></a>
</div>

## Bicycle model

<!-- Compared: steering.md `img/bicycle-model.svg` -->

**Bicycle model · Ready for human review** · [Open the chapter](steering.md#one-angle-the-bicycle-model) · [See the checks](illustration-review.md#steering-and-ackermann)

Follow the two side forces to the shared centre. The blue arc is the path of the rear wheel.

Chromium 156.0.8078.79 · Reduced motion · [Before (4e32a45)](https://github.com/leaukojo/carlito/commit/4e32a45ce87a323b11262c495c6e1cf4f5a4632e) · [After (4eb85a2)](https://github.com/leaukojo/carlito/commit/4eb85a22eea37e1e51eba67a458cc928106bbda3)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/steering-static-bike-4e32a45-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="561" src="img/review/steering-static-bike-4e32a45-1440.webp" alt="Two wheel normals extend to the turn centre. Open full size."></a>
  <a href="img/review/steering-static-bike-4eb85a2-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="469" src="img/review/steering-static-bike-4eb85a2-1440.webp" alt="Right angle marks show how each force relates to its wheel. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/steering-static-bike-4e32a45-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="229" src="img/review/steering-static-bike-4e32a45-320.webp" alt="Two wheel normals extend to the turn centre. Open full size."></a>
  <a href="img/review/steering-static-bike-4eb85a2-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="269" src="img/review/steering-static-bike-4eb85a2-320.webp" alt="Right angle marks show how each force relates to its wheel. Open full size."></a>
</div>

## Wider turns at speed

<!-- Compared: steering.md `img/speed-wider-circle.svg` -->

**Wider turns at speed · Ready for human review** · [Open the chapter](steering.md#one-angle-the-bicycle-model) · [See the checks](illustration-review.md#steering-and-ackermann)

Start with the same heading. Compare the tight dashed path with the wider blue path and the orange slide.

Chromium 156.0.8078.79 · Reduced motion · [Before (4e32a45)](https://github.com/leaukojo/carlito/commit/4e32a45ce87a323b11262c495c6e1cf4f5a4632e) · [After (4eb85a2)](https://github.com/leaukojo/carlito/commit/4eb85a22eea37e1e51eba67a458cc928106bbda3)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/steering-static-paths-4e32a45-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="549" src="img/review/steering-static-paths-4e32a45-1440.webp" alt="Three curves start at a small rectangle. Open full size."></a>
  <a href="img/review/steering-static-paths-4eb85a2-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="538" src="img/review/steering-static-paths-4eb85a2-1440.webp" alt="A top view of the car sets the starting direction for the three labelled paths. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/steering-static-paths-4e32a45-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="249" src="img/review/steering-static-paths-4e32a45-320.webp" alt="Three curves start at a small rectangle. Open full size."></a>
  <a href="img/review/steering-static-paths-4eb85a2-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="331" src="img/review/steering-static-paths-4eb85a2-320.webp" alt="A top view of the car sets the starting direction for the three labelled paths. Open full size."></a>
</div>

## Ackermann linkage

<!-- Compared: steering.md `img/ackermann-linkage.svg` -->

**Ackermann linkage · Ready for human review** · [Open the chapter](steering.md#two-wheels-two-circles-ackermann-steering) · [See the checks](illustration-review.md#steering-and-ackermann)

Find the steering arms behind the pivots. Compare the solid tyres with the dashed outlines as the rod moves left.

Chromium 156.0.8078.79 · Reduced motion · [Before (4e32a45)](https://github.com/leaukojo/carlito/commit/4e32a45ce87a323b11262c495c6e1cf4f5a4632e) · [After (4eb85a2)](https://github.com/leaukojo/carlito/commit/4eb85a22eea37e1e51eba67a458cc928106bbda3)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/steering-static-rod-4e32a45-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="447" src="img/review/steering-static-rod-4e32a45-1440.webp" alt="The two front axles sit side by side. Open full size."></a>
  <a href="img/review/steering-static-rod-4eb85a2-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="785" src="img/review/steering-static-rod-4eb85a2-1440.webp" alt="Aligned pivots show the same rod length with different wheel angles. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/steering-static-rod-4e32a45-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="210" src="img/review/steering-static-rod-4e32a45-320.webp" alt="The two front axles sit side by side. Open full size."></a>
  <a href="img/review/steering-static-rod-4eb85a2-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="507" src="img/review/steering-static-rod-4eb85a2-320.webp" alt="Aligned pivots show the same rod length with different wheel angles. Open full size."></a>
</div>

## Compliance steer

<!-- Compared: steering.md `img/compliance-steer.svg` -->

**Compliance steer · Ready for human review** · [Open the chapter](steering.md#the-suspension-steers-a-little-too) · [See the checks](illustration-review.md#steering-and-ackermann)

Compare the red pins with the dashed centres. The softer front bush moves farther, turning the front of the wheel towards the body.

Chromium 156.0.8078.79 · Reduced motion · [Before (4e32a45)](https://github.com/leaukojo/carlito/commit/4e32a45ce87a323b11262c495c6e1cf4f5a4632e) · [After (4eb85a2)](https://github.com/leaukojo/carlito/commit/4eb85a22eea37e1e51eba67a458cc928106bbda3)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/steering-static-bush-4e32a45-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="423" src="img/review/steering-static-bush-4e32a45-1440.webp" alt="A small wheel outline shows the change in angle. Open full size."></a>
  <a href="img/review/steering-static-bush-4eb85a2-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="506" src="img/review/steering-static-bush-4eb85a2-1440.webp" alt="Two enlarged bushes show the unequal displacements beside the wheel. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/steering-static-bush-4e32a45-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="202" src="img/review/steering-static-bush-4e32a45-320.webp" alt="A small wheel outline shows the change in angle. Open full size."></a>
  <a href="img/review/steering-static-bush-4eb85a2-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="314" src="img/review/steering-static-bush-4eb85a2-320.webp" alt="Two enlarged bushes show the unequal displacements beside the wheel. Open full size."></a>
</div>

## Steering taper

<!-- Compared: steering.md `img/steer-taper.svg` (expand) -->

**Steering taper · Ready for human review** · [Open the chapter](steering.md#what-carlito-simulates) · [See the checks](illustration-review.md#steering-and-ackermann)

Expand **Simplification list**. Read each dot against the common speed scale to find where the steering limit stops falling.

Chromium 156.0.8078.79 · Reduced motion · [Before (4e32a45)](https://github.com/leaukojo/carlito/commit/4e32a45ce87a323b11262c495c6e1cf4f5a4632e) · [After (4eb85a2)](https://github.com/leaukojo/carlito/commit/4eb85a22eea37e1e51eba67a458cc928106bbda3)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/steering-static-lock-4e32a45-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="697" height="528" src="img/review/steering-static-lock-4e32a45-1440.webp" alt="Three lines share a single set of axes. Open full size."></a>
  <a href="img/review/steering-static-lock-4eb85a2-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="697" height="761" src="img/review/steering-static-lock-4eb85a2-1440.webp" alt="Separate plots use matching scales and mark each change of slope. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/steering-static-lock-4e32a45-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="217" height="233" src="img/review/steering-static-lock-4e32a45-320.webp" alt="Three lines share a single set of axes. Open full size."></a>
  <a href="img/review/steering-static-lock-4eb85a2-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="217" height="409" src="img/review/steering-static-lock-4eb85a2-320.webp" alt="Separate plots use matching scales and mark each change of slope. Open full size."></a>
</div>

## Suspension overview

<!-- Compared: suspension.md `img/suspension.svg` -->

**Suspension overview · Ready for human review** · [Open the chapter](suspension.md#a-spring-and-a-damper-at-each-corner) · [See the checks](illustration-review.md#suspension)

Compare the exposed damper rods and the spaces between coils. Follow the orange bar from one short link through the body mounts to the other link.

Chromium 156.0.8078.79 · Reduced motion · [Before (d3fdc9e)](https://github.com/leaukojo/carlito/commit/d3fdc9e42f248683a8d4515112885950046c03df) · [After (c7fa378)](https://github.com/leaukojo/carlito/commit/c7fa378c8d2d945fe8b24f2190f6b05dffb33676)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/susp-static-axle-d3fdc9e-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="768" height="542" src="img/review/susp-static-axle-d3fdc9e-1440.webp" alt="Both wheels sit on level ground with a bar drawn between the hubs. Open full size."></a>
  <a href="img/review/susp-static-axle-c7fa378-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="768" height="536" src="img/review/susp-static-axle-c7fa378-1440.webp" alt="The wheel on the bump has a shorter spring and less exposed damper rod. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/susp-static-axle-d3fdc9e-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="288" height="246" src="img/review/susp-static-axle-d3fdc9e-320.webp" alt="Both wheels sit on level ground with a bar drawn between the hubs. Open full size."></a>
  <a href="img/review/susp-static-axle-c7fa378-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="288" height="330" src="img/review/susp-static-axle-c7fa378-320.webp" alt="The wheel on the bump has a shorter spring and less exposed damper rod. Open full size."></a>
</div>

## Damper valves

<!-- Compared: suspension.md `img/damper-valves.svg` (expand) -->

**Damper valves · Ready for human review** · [Open the chapter](suspension.md#how-stiff-and-how-soft) · [See the checks](illustration-review.md#suspension)

Expand **How a damper can be firmer one way than the other**. Follow each blue arrow through the piston and past the lifted discs. Check which opening stays shut.

Chromium 156.0.8078.79 · Reduced motion · [Before (d3fdc9e)](https://github.com/leaukojo/carlito/commit/d3fdc9e42f248683a8d4515112885950046c03df) · [After (c7fa378)](https://github.com/leaukojo/carlito/commit/c7fa378c8d2d945fe8b24f2190f6b05dffb33676)

**1440 × 900 · Light**

<div class="review-pair">
  <a href="img/review/susp-static-oil-d3fdc9e-1440.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="737" height="592" src="img/review/susp-static-oil-d3fdc9e-1440.webp" alt="Two full tubes show the piston and oil flow. Open full size."></a>
  <a href="img/review/susp-static-oil-c7fa378-1440.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="737" height="579" src="img/review/susp-static-oil-c7fa378-1440.webp" alt="Enlarged piston sections show the wide bump port and the narrower rebound port. Open full size."></a>
</div>

**320 × 844 · Dark**

<div class="review-pair">
  <a href="img/review/susp-static-oil-d3fdc9e-320.webp" target="_blank" rel="noopener"><strong>Before</strong><img loading="lazy" width="257" height="250" src="img/review/susp-static-oil-d3fdc9e-320.webp" alt="Two full tubes show the piston and oil flow. Open full size."></a>
  <a href="img/review/susp-static-oil-c7fa378-320.webp" target="_blank" rel="noopener"><strong>After</strong><img loading="lazy" width="257" height="322" src="img/review/susp-static-oil-c7fa378-320.webp" alt="Enlarged piston sections show the wide bump port and the narrower rebound port. Open full size."></a>
</div>

## Pending illustrations

124 placements still need review. Shared illustrations appear under each chapter that uses them.

<details class="review-list"><summary>Driving basics · 1</summary>

[Open Driving basics](driving-basics.md)

- Widget `cockpit`

</details>

<details class="review-list"><summary>Mechanical engineering basics · 7</summary>

[Open Mechanical engineering basics](mechanical-basics.md)

- `img/spanner-torque.svg`
- `img/seesaw-balance.svg`
- `img/gear-pair.svg`
- `img/planetary-parts.svg`
- `img/planetary-shafts.svg`
- Widget `planetary-drive` (basics)
- `img/sprag-clutch.svg`

</details>

<details class="review-list"><summary>Electrical and electronic engineering basics · 3</summary>

[Open Electrical and electronic engineering basics](electronics-basics.md)

- `img/alternator-regulation.svg`
- `img/rotation-sensors.svg`
- `img/rotation-reference.svg`

</details>

<details class="review-list"><summary>The trucks · 5</summary>

[Open The trucks](truck.md)

- `img/tanker-baffles.svg` (expand)
- Widget `cockpit`
- `img/cockpit/truck-clutch-pedal.jpg`
- `img/cockpit/truck-gear-lever-manual.jpg`
- Widget `anatomy`

</details>

<details class="review-list"><summary>The tractors · 3</summary>

[Open The tractors](tractor.md)

- Widget `cockpit`
- `img/cockpit/white-tractor-cab.jpg`
- Widget `anatomy`

</details>

<details class="review-list"><summary>The cars · 1</summary>

[Open The cars](car.md)

- Widget `anatomy`

</details>

<details class="review-list"><summary>Controls and who drives · 1</summary>

[Open Controls and who drives](controls.md)

- `img/input-pipeline.svg`

</details>

<details class="review-list"><summary>Illustration styles · 2</summary>

[Open Illustration styles](illustration-styles.md)

- Widget `illustration-styles` — Fine Line disc reference
- Widget `illustration-styles` — comparison gallery, seven choices across ten styles, including `img/brake-disc-caliper.jpg` (expand)

</details>

<details class="review-list"><summary>A stop in slow motion (hidden) · 8</summary>

[Open A stop in slow motion](braking-study.md)

- Widget `illustration-styles` — hidden study selector, all ten editions
- Panel `car`
- Panel `pipes`
- Panel `disc`
- Panel `section`
- Panel `photo` — locator on `img/brake-disc-caliper.jpg`
- Panel `curve`
- Panel `turn`

</details>

<details class="review-list"><summary>Overview · 1</summary>

[Open Overview](driveline.md)

- Widget `driveline`

</details>

<details class="review-list"><summary>Tyres and grip · 5</summary>

[Open Tyres and grip](tyres.md)

- `img/tyre-footprint-pressure.jpg`
- `img/tyre-racing-slicks.jpg`
- `img/tyre-road-tread.jpg`
- `img/tyre-winter-sipes.jpg`
- `img/tyre-tractor-lugs.jpg`

</details>

<details class="review-list"><summary>Slip and the grip curve · 1</summary>

[Open Slip and the grip curve](slip.md)

- Widget `slip-grip`

</details>

<details class="review-list"><summary>Ground and tyre types · 7</summary>

[Open Ground and tyre types](surfaces.md)

- `img/tractor-tracks-mud.jpg`
- `img/tyre-road-tread.jpg`
- `img/tyre-winter-sipes.jpg`
- `img/tyre-studded.jpg`
- `img/tyre-mud-terrain.jpg`
- `img/tyre-tractor-lugs.jpg`
- `img/tyre-racing-slicks.jpg`

</details>

<details class="review-list"><summary>Steering and Ackermann · 1</summary>

[Open Steering and Ackermann](steering.md)

- Widget `ackermann`

</details>

<details class="review-list"><summary>Suspension · 5</summary>

[Open Suspension](suspension.md)

- `img/suspension-spring-damper-cutaway.jpg`
- `img/suspension-sway-bar.jpg`
- Widget `anti-roll-bar`
- Widget `anti-dive`
- Widget `swing-axle`

</details>

<details class="review-list"><summary>Understeer and oversteer · 3</summary>

[Open Understeer and oversteer](understeer.md)

- `img/understeer.svg`
- `img/car-oversteer-wet.jpg`
- Widget `steer-balance` (expand)

</details>

<details class="review-list"><summary>Air and rolling resistance · 2</summary>

[Open Air and rolling resistance](resistance.md)

- `img/resistance.svg`
- `img/racing-car-wings-side.jpg`

</details>

<details class="review-list"><summary>Wind and conditions · 2</summary>

[Open Wind and conditions](conditions.md)

- `img/windsock-motorway.jpg`
- `img/wind-from.svg`

</details>

<details class="review-list"><summary>Brakes · 14</summary>

[Open Brakes](brakes.md)

- `img/brake-hardware.svg`
- `img/brake-disc-caliper.jpg` (expand)
- `img/drum-brake-shoes-backplate.jpg` (expand)
- Widget `brake-energy-split` (expand)
- `img/brake-axle-lock.svg`
- `img/brake-two-ways.svg`
- `img/brake-drum-in-hat.svg` (expand)
- `img/car-oversteer-wet.jpg` (expand)
- `img/brake-fade.svg`
- Widget `brake-energy`
- `img/air-brake-chamber.svg`
- `img/oil-retarder.svg`
- `img/exhaust-brake.svg`
- `img/compression-release-brake.svg`

</details>

<details class="review-list"><summary>ABS, traction and stability control · 8</summary>

[Open ABS, traction and stability control](driver-aids.md)

- `img/abs-grip-curve.svg`
- `img/abs-steering.svg`
- `img/abs-hydraulic-layout.svg`
- Widget `abs-modulator` (expand)
- `img/abs-split-grip.svg` (expand)
- `img/esc.svg`
- `img/truck-roll-stability.svg`
- `img/esc-off.svg`

</details>

<details class="review-list"><summary>Holding still · 3</summary>

[Open Holding still](holding.md)

- Widget `holding-slope`
- `img/auto-hold.svg`
- `img/park-on-ice.svg` (expand)

</details>

<details class="review-list"><summary>Towing · 8</summary>

[Open Towing](towing.md)

- `img/hitch-motion.svg`
- `img/fifth-wheel-plate.jpg`
- Widget `fifth-wheel`
- `img/semi-coupling.svg` (expand)
- `img/rig-corner-paths.svg`
- Widget `off-tracking`
- `img/jackknife.svg`
- `img/trailer-brakes.svg`

</details>

<details class="review-list"><summary>Implements and the PTO · 17</summary>

[Open Implements and the PTO](implements.md)

- `img/five-connections.svg`
- `img/anatomy/tractor-drawbar.jpg`
- `img/drawbar-eye.svg`
- Widget `drawbar`
- `img/anatomy/tractor-hitch.jpg`
- Widget `hitch-points`
- `img/hitch-lift-chain.svg`
- Widget `mower-joints`
- Widget `implement-load`
- `img/tractor-plough-hitch.jpg`
- `img/draft-weight-transfer.svg`
- `img/position-draft-control.svg`
- `img/anatomy/tractor-pto.jpg`
- `img/pto-shaft-guard-topper.jpg`
- `img/pto-driveshaft.svg`
- `img/hydraulic-remote.svg`
- `img/anatomy/tractor-isobus.jpg`

</details>

<details class="review-list"><summary>Compressed-air supply · 3</summary>

[Open Compressed-air supply](truck-air.md)

- `img/truck-air-overview.svg`
- `img/anatomy/truck-air-tanks.jpg`
- `img/truck-air-purge.svg`

</details>

<details class="review-list"><summary>Climate control · 1</summary>

[Open Climate control](climate-control.md)

- `img/demisting-airflow.svg`

</details>

<details class="review-list"><summary>Position, heading and distance · 12</summary>

[Open Position, heading and distance](position.md)

- Widget `trilateration`
- Widget `trilateration-3d`
- Widget `gps-clock`
- Widget `gps-clock-3d`
- `img/latitude-longitude.svg`
- Widget `latlon-globe`
- `img/geodetic-latitude.svg` (expand)
- `img/satellite-geometry.svg`
- `img/ground-speed-radar.svg`
- Widget `odometer`
- `img/imu-sensors.svg`
- `img/navigation-sensor-fusion.svg`

</details>
