[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Factual review

<p class="lead">Independent fact-checks of human-approved guide text. Corrections here are proposals for Camille to decide.</p>

## Scope and sequence

On 27 December, Camille paused the [illustration migration](illustration-review.md) until they can work on it directly and approved starting the text audit now. This supersedes the earlier sequence for this report. Review prose, tables and expandable text only. Leave illustrations, captions, widgets, simulator and all other pages untouched. No visual review is implied by a completed text check.

**Next up** — finish the remaining sections of [Brakes](brakes.md) in bounded passes, then reconcile the page. The air-brake sections below are already checked.

## Eligibility

Recheck [pages.json](pages.json), banners and approval history before each batch. Exclude every bannered page, writer material and unfinished chapters. A missing banner alone does not establish approval.

At ac7ad3d the 54 listed files comprise 31 unmarked reader candidates, 13 marked reader chapters, 1 marked work in progress and 9 marked writer pages. The queue below matches all 31 candidates. No marked article was reviewed.

**Documented review milestones** cover [Brakes](https://github.com/leaukojo/carlito/commit/b089293), [Driver aids](https://github.com/leaukojo/carlito/commit/8119cb7), [Holding still](https://github.com/leaukojo/carlito/commit/260343b), [Towing](https://github.com/leaukojo/carlito/commit/16b2c16), [Implements](https://github.com/leaukojo/carlito/commit/96a782a), [Fuel](https://github.com/leaukojo/carlito/commit/6c3777d), [Compressed-air supply](https://github.com/leaukojo/carlito/commit/f8c7527), [Engine cooling](https://github.com/leaukojo/carlito/commit/5c12597), [Electrical supply](https://github.com/leaukojo/carlito/commit/2403ad7) and [Position](https://github.com/leaukojo/carlito/commit/93115f0). Check later changes against those milestones.

Camille also confirmed prior review of The engine, Fuel and Engine cooling. This brings the total with review evidence to 11.

**Approval still to verify** for the other 20 candidates, including the two Start pages, Overview and Coupling. Keep them separate from reviewed material until there is evidence of sign-off. The earlier Start notes below are provisional.

## Review method

- Default to one page per focused fresh session. Closely related, sufficiently short pages may be batched when they share relevant evidence and context remains manageable, with a separate audit record and review disposition for each page. Never load and audit the entire guide in one session. Split an unusually long or technical page into bounded sections if needed, then reconcile that page before progressing. Read only the relevant linked sections, sources and simulator evidence needed for the claims.
- Check all factual claims, calculations and units, examples, terminology, mechanisms, qualifications, historical/model-specific statements, and what the simulator actually does. Look for fabricated or unsupported details, contradictions, misleading explanations, incorrect causal/physical relationships, false precision, and overgeneralizations. Include examples in collapsed text.
- Use reliable primary technical sources where feasible (manufacturer documentation, standards, original research, engineering textbooks and actual simulator code for implementation claims). Verify that sources really support the claim; distinguish confirmed, incorrect, misleading, disputed and not verifiable. Do not invent citations or infer that an unverified claim is false. Record uncertainty and coverage gaps instead of certifying perfection.
- **Do not edit any human-approved prose**, including headings, definitions, examples, equations, captions, links or references in the article. If an issue concerns text, report the exact passage, evidence, severity and proposed correction for Camille's separate decision. A factual problem is not permission to make a prose correction. Do not remove human-review warnings or change simulator behaviour.
- Change only this report. Run the documentation checker, inspect the diff and push only to the authorised guide branch.
- Final reconciliation: every currently approved reader-facing page must have its own completed review result, with any open unresolved issue explicitly tracked. A review may conclude that no correction is needed; that is a successful outcome.

## Engine power, fuel and heat

**Text checked at [2490f9e](https://github.com/leaukojo/carlito/tree/2490f9eb78e603ebd66c746f4e0e7af985f06f35/docs/guide).** All three pages were unmarked. This pass follows the accelerator request through fuel consumption to heat rejection. Eight proposed changes await human approval, including two from the follow-up pass. Simulator checks use source code, without running a vehicle.

### The engine

**First pass.** Checked the idle explanation (129–145), distinction between the two limiters (548–560) and the linked pedal, load, speed and fuel readings (802–820). The [load calculation](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/vehicle_telemetry.gd#L260-L266) does divide by peak torque, so a fully pressed pedal need not produce a 100% load reading. The completion record below covers the remaining sections.

**E1 · Overgeneralisation · medium severity · high confidence.** [Line 550](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/docs/guide/engine.md#L550) says “There are two limiters in a vehicle”. A road-speed cap is optional. [Ford’s manual](https://www.fordservicecontent.com/Ford_Content/Catalog/owner_information/CG3854en-202012-20210414143637.pdf#page=295) identifies the speed limiter as optional and explains that a descent can take the vehicle past its setting. [Carlito also supports an unset limit](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/vehicle_spec.gd#L138).

**Replace the introductory line with** “Two different limits can affect how fast a vehicle goes. A vehicle may have one or both.”

**E2 · Missing sign convention · medium severity · high confidence.** [Line 810](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/docs/guide/engine.md#L810) says “The pedal amount applied. It can read 100 even when a limiter cuts fuel.” A reader comparing this with the unsigned accelerator input has no explanation for a negative reading. The [router](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/input/input_router.gd#L973-L980) negates the request in reverse. [Telemetry](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/base_vehicle.gd#L266) retains that sign and [the contract](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/contract/carlito_contract.json#L46) permits −100 to +100.

**Replace the description with** “The accelerator request in percent. Half pedal reads 50 in forward gear and −50 in reverse. The reading can stay at 100 even when a limiter cuts fuel.”

**E3 · Misleading scope · medium severity · high confidence.** [Line 812](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/docs/guide/engine.md#L812) says “The governor’s road-speed setting. Zero means there is no limit set.” The [published value](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/base_vehicle.gd#L84) comes from the vehicle specification. For example, the [semi’s setting](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/truck/semi_spec.tres#L306) is 90 km/h. With a tipping body raised, [the towing system](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/tow_host.gd#L118-L129) requests a [5 km/h cap](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/tow_host.gd#L29) through [the semi](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/truck/semi.gd#L109). The [governor](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/drivetrain.gd#L315-L325) uses the lower value without changing the signal.

**Replace the description with** “The vehicle’s usual road-speed limit. Zero means no limit is configured for the vehicle itself. A temporary limit, such as 5 km/h with a tipper raised, does not appear here.”

### Fuel

**First pass.** Checked selected energy and consumption claims in lines 397–614. [US DOE fuel properties](https://afdc.energy.gov/fuels/properties) give approximately 31–32, 36 and 21 MJ/L for petrol, diesel and ethanol on a lower-heating-value basis. [Toyota](https://global.toyota/en/mobility/tnga/powertrain2018/engine/) and [Scania](https://www.scania.com/group/en/home/newsroom/news/2022/the-beating-heart-of-the-new-powertrain.html) support the named 40% and 50% peak efficiencies. The freight comparison gives 1,188 ÷ 11,200 ≈ 10.6%. At 200 g/kWh and 100 kW the engine consumes 20 kg/h. The 100 km trips consume 10, 5 and 10 L using unrounded times. The [fuel model](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/vehicle_telemetry.gd#L188-L216) and [constants](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/vehicle_telemetry.gd#L21-L34) support the rated tank duration and indicated efficiencies. See the completion record for tank hardware, grades, restart studies and limits on the efficiency evidence.

**F1 · Misleading generalisation · medium severity · high confidence.** [Line 488](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/docs/guide/fuel.md#L488) says “Although an idling engine produces no power to move the vehicle, it still consumes fuel”. Zero wheel power applies while stationary. [Ford’s automatic transmission instructions](https://www.fordservicecontent.com/Ford_Content/catalog/owner_guides/ENUSA_CG3441_Fusion_og_200711.pdf#page=91) explain why a higher cold idle increases creep in gear.

**Replace the sentence with** “When the car is stopped with the engine [idling](engine.md#idling), it burns fuel without travelling anywhere. In Drive, some automatic cars can creep forward at idle when the brakes are released.” **Change the table label at line 407** from “Idling” to “Idling while stationary”.

**F2 · Incorrect absolute · medium severity · high confidence.** [Line 535](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/docs/guide/fuel.md#L535) says “All its energy ultimately comes from fuel, but less of it is wasted.” On a descent, a car can gain battery energy as it loses height, even if it starts the trip at the top. [Lexus describes making room in the battery before a long downhill stretch](https://assets.sia.toyota.com/publications/en/om-s/OMF6028U/pdf/OMF6028U.pdf#page=33).

**Replace that sentence with** “It can charge its battery using the engine or by recovering energy as it slows down or travels downhill.”

**F3 · Incorrect warning boundary · low severity · high confidence.** [Line 612](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/docs/guide/fuel.md#L612) says “warning below 15 %”. The [contract](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/contract/carlito_contract.json#L61) sets a low threshold of 15. The [dashboard bar](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/ui/dash_bar.gd#L30-L33) includes equality. It [reads the underlying value](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/ui/dashboard.gd#L1136-L1142), while the [outgoing percentage is rounded](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/vehicle_telemetry.gd#L336-L361). A transmitted 15 can therefore represent 15.4% with no dashboard warning.

**Replace the description with** “Remaining fuel, rounded to a whole percent. Carlito’s dashboard warns when the unrounded level reaches 15% or less.”

### Engine cooling

**No change proposed for the claims checked.** Checked wax thermostat operation, the coolant mixture example, temperature differences, Siberian cold and the simulation and signal sections. [MAHLE’s thermostat guide](https://mpulse.mahle.com/assets/Artikelbilder/Thermostate/EN_48_1803_Thermostat_Broschuere_EN_2024_WEB_Doppelseiten.pdf#page=3) supports the wax mechanism. [Mobil’s 50/50 data](https://www.mobil.com/en-us/commercial-vehicle-lube/pds/na-us-mobil-heavy-duty-sca-precharged-5050-prediluted-coolantantifreeze) give −37 °C, 226 °F (107.8 °C) at normal pressure and 129 °C with a 15 psi cap (about 1.03 bar above atmosphere). The stated 70 and 40 °C differences follow from 90 − 20 and 90 − 50. [WMO](https://wmo.int/asu-map?map=Temp_005) records −67.8 °C in Russia.

[Fuel rate divided by rated burn](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/base_vehicle.gd#L300-L314) drives a [clamped target](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/vehicle_telemetry.gd#L218-L229). At half rated burn this gives 99 °C. With [2 °C/s](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/src/vehicles/base/base_vehicle.gd#L20) and no overshoot, the 108 °C maximum stays below the [110 °C warning](https://github.com/leaukojo/carlito/blob/2490f9eb78e603ebd66c746f4e0e7af985f06f35/contract/carlito_contract.json#L62). The completion record below covers the other cooling claims.

### Completion of the three text reviews

The remaining prose, tables and expandable explanations were reviewed at [68292ea](https://github.com/leaukojo/carlito/tree/68292ea7d569cf9616f36bf8ed4966ba6a96b06b/docs/guide). All three article files were unchanged since 2490f9e. The findings above remain open. Completion means every section received a text pass. It does not imply independent measurement of every example or approval of the proposed wording.

#### Engine cooling — no correction proposed

- **Heat flow and temperature control, lines 11–116 and 159–161.** [HELLA’s cooling circuit](https://www.hella.com/techworld/en/technical/car-cooling-system/engine-cooling/) and [MAHLE’s condenser explanation](https://www.mahle-aftermarket.com/media/homepage/facelift/media-center/klima/kompaktwissen-ac-fahrzeugklimatisierung-en-screen.pdf#page=8) support coolant circulation, heat rejection through the radiator and the separate refrigerant circuit. The table correctly distinguishes heat production under load from airflow due to road speed. [Voith’s Aquatarder](https://www.voith.com/corp-de/VT_PERSPECTIVES_01_12_EN.pdf#page=23) connects braking to the cooling circuit, so the radiator can have substantial work to do with no fuel being injected. [DOE’s cold-weather analysis](https://fueleconomy.gov/feg/coldweather.shtml) supports the extra friction with cold oil.
- **Fan power, line 107.** [Bosch](https://www.bosch-mobility.com/en/solutions/electric-motors/ec-motors-for-electric-cooling-fans/) lists 300–450 W and 500–850 W drives. [Advanced Thermal Solutions](https://www.eetimes.com/thermal-management-in-automotive-applications/) gives 35–50 kW for large trucks. These support the scale of the comparison. The full 150–800 W interval as a typical passenger-car electrical draw remains unverified. A motor rating alone does not measure actual draw across a fleet.
- **Extreme temperatures, lines 118–157.** [Ford’s Cologne facility](https://media.ford.com/content/dam/fordmedia/Europe/de/2020/09/90Jahre/PM-90-Jahre-Chronik-final1.pdf#page=7) can simulate −40 to +55 °C, encompassing both examples. This establishes test capability, not a guaranteed operating range. Ford documents [coolant protection](https://www.fordservicecontent.com/Ford_Content/Catalog/owner_information/CG3791en-202008-20200908094046.pdf#page=474), [reduced power during overheating](https://www.fordservicecontent.com/Ford_Content/Catalog/owner_information/2026-Mustang-OM-enUSA-V2.pdf#page=309) and [an electric block heater](https://www.fordservicecontent.com/Ford_Content/Catalog/owner_information/26MY_Nautilus_OM_ENG_V1.pdf#page=185). [Webasto’s fuel-fired heater](https://dealers.webasto.com/service/files_content.aspx?Files_FileId=30965#page=4) connects to the coolant and fuel circuits and runs independently of the engine. No specific reduction in wear or guarantee of starting can be derived from these examples.

#### Fuel — two additional proposals

**F4 · Misleading comparison · medium severity · high confidence.** [Line 278](https://github.com/leaukojo/carlito/blob/68292ea/docs/guide/fuel.md#L278) says “Unlike premium petrol, drivers can benefit from these properties even if their engine was designed for ordinary diesel.” This mixes up ignition quality and deposit control. [Shell UK](https://www.shell.co.uk/fuels-oils-and-coolants/shell-fuels/v-power-unleaded.html) describes extra cleaning additives in a premium petrol. [TOP TIER](https://perform.toptiergas.com/consumer-frequently-asked-questions/) requires participating brands to meet its detergent standard across octane grades. A petrol engine designed for regular fuel can also benefit from detergents. The premium label alone cannot predict a benefit.

**Replace the middle sentence with** “A diesel engine designed for ordinary fuel may still start more easily in the cold with a higher cetane number. Cleaning additives can help keep injectors clean in both petrol and diesel engines.”

**F5 · Misleading emissions comparison · medium severity · high confidence.** [LPG advantages, line 369](https://github.com/leaukojo/carlito/blob/68292ea/docs/guide/fuel.md#L369) lists “lower CO₂ and particulate emissions than petrol”. [EIA’s coefficients](https://www.eia.gov/environment/emissions/CO2_vol_mass.php) give about 63 kg CO₂ per million Btu for propane and 71 for finished motor gasoline. That compares fuel energy. It cannot establish emissions per kilometre or particle output. [DOE on propane emissions](https://afdc.energy.gov/vehicles/propane-emissions) notes comparable tailpipe emissions with modern controls.

**Replace the advantages cell with** “Often inexpensive. Burning propane releases less CO₂ than burning petrol for the same amount of heat. Petrol engines can be adapted.” **Add after the table** “Emissions per kilometre also depend on the engine and exhaust treatment.”

**Other checks**

- **Tank, delivery and misfuelling, lines 11–58 and 138–161.** [Bosch’s 2,500 bar system](https://www.bosch-mobility.com/media/global/solutions/passenger-cars-and-light-commercial-vehicles/powertrain-solutions/diesel-common-rail-system-magnet/ps_summary_common-rail-system-with-solenoid-injectors_en_16x9_20250818.pdf#page=1) supports the pressure example. [Donaldson](https://afs.donaldson.com/content/dam/donaldson/engine-hydraulics-bulk/catalogs/Engine-Liquid/australasia/fuel/f113047/Fuel-Filtration-Guide-Flow-Rates-up-to-606lph.pdf#page=2) covers contaminants and water separation. [Ford](https://www.fordservicecontent.com/Ford_Content/catalog/owner_guides/12204og1e.pdf#page=303) documents a lifetime tank filter and [the AA](https://www.theaa.com/breakdown-cover/advice/wrong-fuel-advice) explains loss of diesel pump lubrication. The guide appropriately describes several possible layouts. Their market shares and typical maintenance intervals were not established.
- **Composition and grades, lines 60–137 and 163–308.** Each hypothetical blend totals 100%. [EIA](https://www.eia.gov/energyexplained/gasoline/octane-in-depth.php) supports the distinction between octane and energy content. The AKI example gives (98 + 88) ÷ 2 = 93. [Adaptive knock research](https://saemobilus.sae.org/papers/a-table-update-method-adaptive-knock-control-2006-01-0607) supports learning timing corrections. The New Zealand [GTI](https://www.volkswagen.co.nz/idhub/content/dam/onehub_pkw/importers/nz/pv/spec-sheets/feb-2024/Golf%20GTI%20MY24%20Spec%20Sheet%20-%2008%20Feb.pdf#page=1) and [Golf R](https://www.volkswagen.co.nz/idhub/content/dam/onehub_pkw/importers/nz/pv/spec-sheets/sept-2024/Golf%20R%20MY24%20Spec%20Sheet%20-%2015%20Sep.pdf#page=1) sheets confirm the minimum grades and the 30.6% power difference. [Idemitsu](https://www.idemitsu.com/en/business/factory/hokkaido/quality/index.html) matches all five Japanese pour points. The [Northwest Territories procurement table](https://www.inf.gov.nt.ca/en/services/fuel-services/fuel-specifications) specifies −48 °C maximum cloud point for automotive diesel. These are different tests.
- **Alternative fuels, lines 310–395.** [UK fuel labels](https://assets.publishing.service.gov.uk/media/5b51b210ed915d439454b4c2/e10-petrol-consumer-protection-fuel-pump-labelling.pdf#page=18), [Toyota’s import advice](https://mag.toyota.co.uk/e10-petrol-what-is-it-and-can-i-use-it/comment-page-52/), [DOE on flex fuel](https://afdc.energy.gov/vehicles/flexible-fuel-availability), [renewable diesel production](https://afdc.energy.gov/files/u/publication/biodiesel_handling_use_guide.pdf#page=9) and [Porsche’s pilot plant](https://newsroom.porsche.com/en/2022/company/porsche-highly-innovative-fuels-hif-opening-efuels-pilot-plant-haru-oni-chile-synthetic-fuels-30732.html) support the distinctions between blend limits, compatibility and manufacturing route. The regional examples illustrate use, not prevalence estimates.
- **Efficiency and stopping, lines 397–594.** [The Japanese study](https://www.jstage.jst.go.jp/article/jie1992/83/1/83_1_64/_article) gives 1.2 mL ÷ 0.17 mL/s ≈ 7.1 seconds. [DOE](https://www.energy.gov/cmei/vehicles/articles/fotw-1239-may-23-2022-idling-engine-little-10-seconds-will-use-more-fuel) supports the other end of the 7–10 second example. Neither establishes a universal restart threshold. The chapter distinguishes shaft efficiency from energy reaching the wheels. The complete efficiency intervals, especially for tractors and marine engines, and the Japanese Fiat 500 specification remain unconfirmed. No contrary evidence was established.

#### The engine — no additional correction proposed

- **Combustion, starting and load, lines 12–311.** The four-stroke intervals all equal 720° divided by the cylinder count for even firing. The 2 L example gives 500 cc per cylinder. Using angular speed in radians per second, 400 × 4,000 × 2π ÷ 60 gives 167.55 kW and 300 × 8,000 × 2π ÷ 60 gives 251.33 kW. The unrounded ratio is exactly 1.5. [Fiat](https://www.media.stellantis.com/em-en/fiat/press/fiat-500-and-500c-with-the-revolutionary-twinair-85-hp-two-cylinder-engine), [Toyota](https://newsroom.toyota.eu/world-debut-of-the-new-toyota-gr-yaris-at-the-2024-tokyo-auto-salon/) and [Deere](https://www.deere.com/assets/pdfs/region-1/products/tractors/4p-tractor-6m-eng.pdf#page=4) support the two-, three-, four- and six-cylinder examples. [DENSO](https://assets.denso-am.eu/production/attachments/Starter-Alternator-Manual-English.pdf#page=37), [Bosch](https://www.bosch-mobility.com/en/solutions/valves/fuel-injector-manifold/) and [the Le Mans organiser](https://www.24h-lemans.com/en/news/30-cars-and-90-years-of-the-24-hours-of-le-mans-8-30-the-audi-r10-tdi-2006-9436) support starter operation, port injection and the 2006 diesel win.
- **Torque, speed and governing, lines 312–565.** [Garrett](https://www.garrettmotion.com/knowledge-center-category/oem/basic/) supports the shared turbine and compressor shaft. [Woodward](https://www.woodward.com/products/wp-content/uploads/sites/3/2024/08/26260_NEW.pdf#page=19) explains speed droop under load. The speed table agrees with [Cummins’ emergency vehicle X15](https://mart.cummins.com/imagelibrary/data/assetfiles/0070491.pdf#page=2), [Porsche](https://newsroom.porsche.com/en_US/motorsport/porsche-911-gt3-cup-new-model-season-2021-premiere-23202.html), [Ferrari](https://www.ferrari.com/content/dam/ferrari-fcom/old/pdf/CS_Ferrari_12Cilindri_gbr.pdf#page=11), [Gordon Murray](https://www.gordonmurray.com/press/t50-global-reveal), [BMW](https://www.press.bmwgroup.com/global/article/detail/T0403947EN/the-new-bmw-s-1000-rr?language=en) and [Honda’s 2007 limit](https://global.honda/en/POWEREDbyHONDA/2007_ra807e/). Cummins also lists [2,000 rpm for other X15 versions](https://mart.cummins.com/imagelibrary/data/assetfiles/0059609.pdf#page=5), so the linked example should not be used as a family-wide specification. The neutral-coasting example is conditional on avoiding subsequent acceleration. No general fuel saving was inferred.
- **Valve train and surrounding systems, lines 566–778.** One cam revolution per two crank revolutions gives 1,500 rpm at 3,000 rpm. [Toyota’s VVT-i description](https://global.toyota/en/detail/7893162) supports changing phase and overlap. [Gates](https://cms.gates.com/~/media/Files/Gates/Automotive/Catalogs/Automotive/TimingBeltReplacementGuide.pdf#page=75) distinguishes piston contact in interference engines. [Bosch](https://www.boschaftermarket.com/xrm/media/images/parts/sensors_2/pdf_41/en_7/poster_lambda_sensors_injection_system.pdf#page=1) confirms the upstream mixture-control and downstream diagnostic roles. The relative popularity of individual cam layouts and historical idle mechanisms was not quantified.
- **Carlito, lines 779–826.** The road vehicle specifications and [pedal maps](https://github.com/leaukojo/carlito/blob/68292ea/src/vehicles/base/pedal_map.gd#L58-L77) distinguish petrol torque requests, linear diesel demand and governed speed. Half pedal is a request before limits and idle compensation. [CVT travel demand](https://github.com/leaukojo/carlito/blob/68292ea/src/vehicles/base/drivetrain.gd#L760-L772) and [idle protection and starting](https://github.com/leaukojo/carlito/blob/68292ea/src/vehicles/base/drivetrain.gd#L1304-L1323) support the tractor and ignition simplifications. These checks do not cover interactive demonstrations or their outputs.

## Truck air brakes

**Text checked at [ac7ad3d](https://github.com/leaukojo/carlito/tree/ac7ad3d26f80121a42650cb12f31b8e808720e03/docs/guide).** The batch follows the air from the compressor to the truck and trailer brakes. The numbers in the simulation sections describe Carlito, not operating instructions for a real truck.

### Compressed-air supply

**Two proposals for human approval.** Checked the chapter including the expandable model parameters and signal table. The post-review circuit clarification at d601e3d agrees with the distinction between a trailer command and its stored air.

**1. Incorrect threshold · low severity · high confidence.** [What you see in sloppyCAN, line 100](https://github.com/leaukojo/carlito/blob/ac7ad3d26f80121a42650cb12f31b8e808720e03/docs/guide/truck-air.md#L100) says “warning below 5 bar.” The [signal contract](https://github.com/leaukojo/carlito/blob/ac7ad3d26f80121a42650cb12f31b8e808720e03/contract/carlito_contract.json#L117-L118) gives both outputs a low warning threshold of 5 bar. [Carlito’s dashboard](https://github.com/leaukojo/carlito/blob/ac7ad3d26f80121a42650cb12f31b8e808720e03/src/ui/dashboard.gd#L801-L813) passes this to a [comparison that includes equality](https://github.com/leaukojo/carlito/blob/ac7ad3d26f80121a42650cb12f31b8e808720e03/src/ui/dash_bar.gd#L26-L33). At exactly 5 bar the bar warns. At exactly 3 bar it still warns but the [spring brake test](https://github.com/leaukojo/carlito/blob/ac7ad3d26f80121a42650cb12f31b8e808720e03/src/vehicles/truck/truck_telemetry.gd#L76-L78) is false if the other circuit is healthy. The transmitted values are pressures. This check concerns Carlito’s display only.

**Replace the final cell with** “The two reservoir pressures. Carlito’s dashboard warns when either pressure is 5 bar or lower.”

**2. Potentially misleading generalisation · low severity · high confidence.** [Purging the air dryer, line 56](https://github.com/leaukojo/carlito/blob/ac7ad3d26f80121a42650cb12f31b8e808720e03/docs/guide/truck-air.md#L56) says “A small quantity of previously dried compressed air, stored specifically for this purpose, then flows backwards through the desiccant.” That accurately explains one design. A reader could infer that every dryer needs a dedicated air store. [Bendix, Air Dryers, pp. 11–12](https://static.nhtsa.gov/odi/inv/2020/INRD-PE20003-10835.pdf#page=12) distinguishes the AD-9’s internal store from the AD-SP’s use of the supply and secondary reservoirs.

**Replace that sentence with** “A little dry air then flows backwards through the desiccant. Some dryers keep this air in a separate space inside the dryer. Others take it from the truck’s air tanks.”

**Other checks.** [Bendix on compressors and governors](https://static.nhtsa.gov/odi/inv/2020/INRD-PE20003-10835.pdf#page=8) and [Utah’s commercial driver manual, §§5.1–5.2](https://dld.utah.gov/cdl-manual-section-5-air-brakes/) support engine drive, pressure control, reserve capacity, water and freezing risks, dual circuits and gauges. The 12/10 bar pair is presented as an example. Its prevalence, the exact 8–12 bar range across fleets and each accessory design were not independently established. No correction inferred from those gaps.

[Truck settings and arithmetic](https://github.com/leaukojo/carlito/blob/ac7ad3d26f80121a42650cb12f31b8e808720e03/src/vehicles/truck/truck_telemetry.gd#L7-L22) agree with 7 bar initially and a 12 bar ceiling. With no demand, (12 − 7) ÷ 0.45 gives about 11.1 seconds to fill. The [pressure step](https://github.com/leaukojo/carlito/blob/ac7ad3d26f80121a42650cb12f31b8e808720e03/src/vehicles/truck/truck_telemetry.gd#L54-L73) deducts 0.70 and 0.55 bar for a rise from zero to full service braking, before simultaneous replenishment. Holding steady does not repeat the deduction. [Truck inputs](https://github.com/leaukojo/carlito/blob/ac7ad3d26f80121a42650cb12f31b8e808720e03/src/vehicles/truck/truck.gd#L73-L89) and [trailer charging](https://github.com/leaukojo/carlito/blob/ac7ad3d26f80121a42650cb12f31b8e808720e03/src/vehicles/truck/semi.gd#L148-L155) confirm the separate eight-second load. These are source checks, not a timed driving test.

### Brakes

**No correction proposed in the checked sections.** [Air and spring brakes, lines 440–503](https://github.com/leaukojo/carlito/blob/ac7ad3d26f80121a42650cb12f31b8e808720e03/docs/guide/brakes.md#L440-L503) and the air thresholds at lines 710–711 and 734 distinguish service air applying the brakes from spring-chamber air holding the springs back. [Utah §§5.1.14–15 and 5.2](https://dld.utah.gov/cdl-manual-section-5-air-brakes/) support automatic application before all pressure is lost and stopping safely at the warning. The signal row correctly says “below 3” for Carlito. The rest of the chapter remains open.

### Towing

**No correction proposed in the checked section.** [How the pedal reaches the trailer, lines 153–175](https://github.com/leaukojo/carlito/blob/ac7ad3d26f80121a42650cb12f31b8e808720e03/docs/guide/towing.md#L153-L175) separates the supply hose, control pressure and local reservoir. [Utah §§6.2.4–6.2.6](https://dld.utah.gov/cdl-manual-section-6-combination-vehicles/) confirms the relay valve uses local air and loss of the supply line triggers emergency braking. This checks the two-hose explanation only. The rest of Towing remains open.

## Holding still

**Full text checked at [c5df98f](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/docs/guide/holding.md).** This unbannered reader page is in [pages.json](pages.json). Since [human review](https://github.com/leaukojo/carlito/commit/260343b), [d5a62d5](https://github.com/leaukojo/carlito/commit/d5a62d5) added the red-light cross-reference at line 60. Included that addition, all four expandable passages, the signal table and the closing links. Six proposals remain open for Camille.

### Temporary stops and parking

**H1 · Potentially misleading · medium severity · high confidence.** [Lines 127–129](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/docs/guide/holding.md#L127-L129) say “For longer stops, applying the parking brake avoids these transmission losses.”

[The power-flow study, §3.1](https://www.mdpi.com/2071-1050/15/14/10809) ties return flow to the transmission’s operating point. [The hydrostatic loss model](https://www.mdpi.com/2077-0472/15/22/2325) relates leakage to pressure and friction to running components. Applying a brake establishes another way to support the load. Neither source establishes that the brake command ends active standstill or eliminates all losses.

**Replace the sentence with** “If the parking brake takes over and the transmission stops holding the tractor, the transmission no longer has to supply holding torque. Components that keep turning can still waste energy.”

**H2 · Unsupported citation · low severity · high confidence.** [Line 174](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/docs/guide/holding.md#L174) cites “[Mazda's manual transmission instructions](https://www.mazdausa.com/static/manuals/2025/mazda3/contents/65740200.html)” for differing parking recommendations. That section covers shifting and stalling. [Ford](https://www.fordservicecontent.com/Ford_Content/vdirsnet/OwnerManual/Home/Content?ProcUid=G1521671&Uid=G1601061&buildtype=web&countryCode=USA&div=f&languageCode=en&userMarket=GBR&vFilteringEnabled=False&variantid=2933) specifies gears by slope direction. Mazda’s 2024 manual gives a choice of first or reverse with the parking brake.

**Replace just the Mazda reference with** “[Mazda3 owner’s manual on parking in first or reverse, p. 171 of the PDF](https://www.mazdausa.com/siteassets/pdf/owners-optimized/2024/mazda3-sedan/2024-mazda3-sedan-owners-manual.pdf#page=171)”.

### Simulator and signals

**H3 · Potentially misleading · medium severity · high confidence.** [Line 225](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/docs/guide/holding.md#L225) says “**No P from local controls.** Only sloppyCAN can select it.” The [local shift ladder](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/input/input_router.gd#L675) omits P, but [bridge-only mode](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/input/input_router.gd#L385-L391) calls [locked_idle](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/input/input_router.gd#L728-L736) when the bridge is unavailable and developer keys are off.

**Replace the bullet with** “**No P from local controls.** The driver can request P through sloppyCAN. In bridge-only mode with developer keys off, Carlito also requests P and applies the handbrake if the connection is absent or lost.”

**H4 · Incorrect · medium severity · high confidence.** [Line 247](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/docs/guide/holding.md#L247) says “P only while a pawl is engaged; N where a P request found none.” [Telemetry](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/vehicles/base/base_vehicle.gd#L259-L262) copies the gearbox byte. [A missing pawl changes P to N](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/vehicles/base/drivetrain.gd#L1097-L1099), but [pawl torque](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/vehicles/base/wheel_drive.gd#L299-L306) has a separate [1 m/s cutoff](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/vehicles/base/wheel_drive.gd#L25). The [tests](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/tests/test_drivetrain.gd#L105-L141) cover both behaviours.

**Replace the output description with** “P reports the selected gear. The pawl supplies no holding torque at longitudinal speeds of 1 m/s or more in either direction. A P request gives N if there is no pawl.”

**H5 · Potentially misleading · medium severity · high confidence.** [Line 249](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/docs/guide/holding.md#L249) says “Bit 5 is the handbrake; bit 2 clears when the vehicle stops moving.” The [status calculation](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/vehicles/base/base_vehicle.gd#L329-L332) compares the magnitude of [longitudinal speed](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/vehicles/base/base_vehicle.gd#L255-L260) with [0.3 m/s](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/vehicles/base/base_vehicle.gd#L23). At 0.2 m/s the vehicle can travel a metre in five seconds with the bit clear.

**Replace the status description with** “Bit 5 indicates a handbrake request. Bit 2 is set only when the vehicle moves faster than 0.3 m/s along its length, forwards or backwards.”

**H6 · Incorrect · low severity · high confidence.** [Line 262](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/docs/guide/holding.md#L262) promises “[Glossary](glossary.md): every term on this page.” The [glossary at this revision](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/docs/guide/glossary.md) covers active standstill and auto hold but omits power recirculation and timing chains.

**Replace the link description with** “[Glossary](glossary.md) — definitions of active standstill, auto hold and hill-start assist.”

### Other checks

- **Slope and parking.** Downhill force divided by normal load is tan θ = 0.20. Restricting the hold to half that normal load gives 0.40. Mass cancels from the grip requirement, while total holding torque scales with mass at fixed radius and grade. With a locked carrier, equal side gears require opposite wheel speeds. Equal ideal axle torques explain the low-grip limit. The [Highway Code, rule 252](https://www.gov.uk/guidance/the-highway-code/waiting-and-parking-238-to-252) supports the directional gear example. Either choice back-drives the engine backwards during downhill roll with the clutch engaged. The [Cayenne workshop warning](https://charm.li/Porsche/2005/Cayenne%20%289PA%29%20V6-3.2L/Repair%20and%20Diagnosis/Engine%2C%20Cooling%20and%20Exhaust/Engine/Service%20and%20Repair/Overhaul/Timing%20Chains/Removing%20Timing%20Chains/) supports a chain-jump risk on that engine. It gives no probability for a parked vehicle or evidence for a particular belt drive.
- **Temporary stops.** [Bosch](https://www.bosch-mobility.com/en/solutions/braking-systems/esp-value-added-functions/) and [Mazda](https://owners-manual.mazda.com/gen/en/cx-5/cx-5_8hy1eo20a/contents/05050300.html) support the brief pressure hold. [Mazda AUTOHOLD](https://www.mazdausa.com/static/manuals/2023/cx-5/contents/05050700.html?hw=hold&kw=hold) supports remaining in Drive, automatic release and parking-brake takeover after about ten minutes. These examples establish operation, without measuring market prevalence. [Fendt](https://www.fendt.com/uk/agricultural-machinery/tractors/fendt-200-vario) confirms active stopping on slopes. For the [illustrative gearing](gearbox-kinds.md#the-tractors-power-split-cvt), zero carrier speed requires ring and sun speeds weighted by tooth count to sum to zero. The power-flow example assumes a resisting load and fixed engine speed and torque when comparing circulating power. No inference about the Fendt’s internal layout.
- **Implementation.** Checked the [tyre spring](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/vehicles/base/wheel.gd#L584), [vehicle parameters](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/vehicles/base/ground_drive_spec.gd#L136-L185), [cold grade test](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/tests/test_vehicle_catalog.gd#L650-L669), [brake hold](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/vehicles/base/hill_hold.gd#L16-L51), [CVT hold](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/vehicles/base/drivetrain.gd#L913-L925), [local latch](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/input/input_router.gd#L502-L504), [auto hold](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/input/input_router.gd#L430-L452) and [signal definitions](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/contract/carlito_contract.json#L28-L59). The late-release comparison concerns the torque test alone. Timed assist can expire independently. The [neutral notice](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/src/input/input_router.gd#L626-L628) responds to throttle, not rollback. The three scenario descriptions match the [named presets](https://github.com/leaukojo/carlito/blob/c5df98fb01ac2d6189d575079bb1de567888dcb8/docs/guide/widgets/forces.js#L542-L549). Static review only, with no simulator run or visual assessment.

## Start pages

**Preliminary notes at [ea2cd3d](https://github.com/leaukojo/carlito/tree/ea2cd3d9a4f723c3bcb3d42bfc3bb2b479e0def3/docs/guide).** The [author’s update](https://github.com/leaukojo/carlito/commit/45a3e130d7c27ecc6c6640f4cc718f4c5626080a) rewrote the introduction and added the reading guide together without warnings. Neither file history separately establishes approval. These notes do not count as audits.

### About this guide

**Potentially misleading · medium severity · high confidence in the status mismatch.** [Opening, line 11](https://github.com/leaukojo/carlito/blob/ea2cd3d9a4f723c3bcb3d42bfc3bb2b479e0def3/docs/guide/index.md#L11) says “I did review each page manually, and they required many iterations.” A beginner could take that assurance to include the linked drafts. Eleven of the reading guide’s 20 destinations still display a warning, including all three Basics links. The banners establish current review status. They cannot tell us what the author has read privately.

**Proposed replacement for human approval** — “Some pages are still waiting for human review. You’ll see a warning at the top of those pages.”

The Web target appears in [the export presets](https://github.com/leaukojo/carlito/blob/ea2cd3d9a4f723c3bcb3d42bfc3bb2b479e0def3/export_presets.cfg#L1-L4). Carlito [samples torque at the current engine speed](https://github.com/leaukojo/carlito/blob/ea2cd3d9a4f723c3bcb3d42bfc3bb2b479e0def3/src/vehicles/base/drivetrain.gd#L276-L279) and [models tyre grip as a function of load](https://github.com/leaukojo/carlito/blob/ea2cd3d9a4f723c3bcb3d42bfc3bb2b479e0def3/src/vehicles/base/wheel.gd#L1143-L1148). These checks establish that the models exist. Real-world accuracy and personal development history remain unverified.

### How to read this guide

**Potentially misleading · low severity · high confidence.** [Automotive topics, line 12](https://github.com/leaukojo/carlito/blob/ea2cd3d9a4f723c3bcb3d42bfc3bb2b479e0def3/docs/guide/reading-guide.md#L12) says “**Instruments and auxiliary systems** covers [fuel, coolant, battery and air](auxiliary.md) and readings such as [speed and position](position.md).” All 20 links resolve to registered pages. This one sends readers looking for three systems to a chapter that mentions gauges and [points elsewhere for the mechanisms](auxiliary.md#related). The [sidebar list](pages.json) puts Fuel and Engine cooling under Engine and driveline and Compressed-air supply under Trucks and Tractors. A beginner looking for “air” could also reasonably expect cabin ventilation.

**Proposed replacement for human approval** — “**Instruments and auxiliary systems** covers [the battery and instruments](auxiliary.md), [climate control](climate-control.md) and [speed and position](position.md). For the systems behind the gauges, see [Fuel](fuel.md), [Engine cooling](cooling.md) and [Compressed-air supply](truck-air.md).”

Both recommendations remain open. No article or illustration has changed.

## Page queue

| Human-approved candidate | Audit status | Findings / review revision |
| --- | --- | --- |
| [About this guide](index.md) | Preliminary check only | [Start pages](#start-pages) · ea2cd3d |
| [How to read this guide](reading-guide.md) | Preliminary check only | [Start pages](#start-pages) · ea2cd3d |
| [Overview](driveline.md) | Not started | — |
| [The engine](engine.md) | Text reviewed, three proposals | [Completion record](#completion-of-the-three-text-reviews) · 68292ea |
| [Clutch and torque converter](coupling.md) | Not started | — |
| [Other couplings](other-couplings.md) | Not started | — |
| [Gearbox and shifting](gearbox.md) | Not started | — |
| [Kinds of gearbox](gearbox-kinds.md) | Not started | — |
| [Differentials and four-wheel drive](differentials.md) | Not started | — |
| [Fuel](fuel.md) | Text reviewed, five proposals | [Completion record](#completion-of-the-three-text-reviews) · 68292ea |
| [Engine cooling](cooling.md) | Text reviewed, no correction | [Completion record](#completion-of-the-three-text-reviews) · 68292ea |
| [Tyres and grip](tyres.md) | Not started | — |
| [Slip and the grip curve](slip.md) | Not started | — |
| [Ground and tyre types](surfaces.md) | Not started | — |
| [Steering and Ackermann](steering.md) | Not started | — |
| [Suspension](suspension.md) | Not started | — |
| [Weight transfer and rollover](weight-transfer.md) | Not started | — |
| [Understeer and oversteer](understeer.md) | Not started | — |
| [Air and rolling resistance](resistance.md) | Not started | — |
| [Wind and conditions](conditions.md) | Not started | — |
| [Brakes](brakes.md) | Air sections only | [Truck air brakes](#truck-air-brakes) · ac7ad3d |
| [ABS, traction and stability control](driver-aids.md) | Not started | — |
| [Holding still](holding.md) | Text checked, six open proposals | [Holding still](#holding-still) · c5df98f |
| [Towing](towing.md) | Trailer air brakes only | [Truck air brakes](#truck-air-brakes) · ac7ad3d |
| [Implements and the PTO](implements.md) | Not started | — |
| [Compressed-air supply](truck-air.md) | Text checked, two open proposals | [Truck air brakes](#truck-air-brakes) · ac7ad3d |
| [Electrical supply and instruments](auxiliary.md) | Not started | — |
| [Climate control](climate-control.md) | Not started | — |
| [Position, heading and distance](position.md) | Not started | — |
| [Forces on a vehicle](forces.md) | Not started | — |
| [All sloppyCAN signals](signals.md) | Not started | — |

### Not yet eligible

The following reader-facing pages still had an awaiting-human-review marker when the queue was created: [Driving basics](driving-basics.md), [Mechanical engineering basics](mechanical-basics.md), [Electrical and electronic engineering basics](electronics-basics.md), [The trucks](truck.md), [The tractors](tractor.md), [The cars](car.md), [Glossary](glossary.md), [What the simulator keeps simple](simplifications.md), [How the simulator is built](how-its-built.md), [How the simulation works](simulation.md), [Controls and who drives](controls.md), [The chassis view](chassis-view.md), [Making a level](making-a-level.md). Recheck after human approval; do not silently extend the audit to unapproved prose. The in-progress electric and hybrid page is also deferred.

## Finding format

For each page, record only actionable findings:

- **Location:** section and exact text.
- **Verdict:** include severity and confidence. Classify as incorrect, potentially misleading, unsupported/unverified, or no issue.
- **Evidence:** source link and what it establishes; include calculation/code reference if appropriate.
- **Disposition:** proposed wording for human approval, unresolved question or no action warranted.

A page without findings receives a short record of evidence checked and its reviewed revision. No claim of exhaustive truth verification; make the limitations inspectable.

