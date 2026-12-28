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

**Approval still to verify** for the other 21 candidates, including the two Start pages, Overview, Engine and Coupling. Keep them separate from reviewed material until there is evidence of sign-off. The earlier Start notes below are provisional.

## Review method

- Default to one page per focused fresh session. Closely related, sufficiently short pages may be batched when they share relevant evidence and context remains manageable, with a separate audit record and review disposition for each page. Never load and audit the entire guide in one session. Split an unusually long or technical page into bounded sections if needed, then reconcile that page before progressing. Read only the relevant linked sections, sources and simulator evidence needed for the claims.
- Check all factual claims, calculations and units, examples, terminology, mechanisms, qualifications, historical/model-specific statements, and what the simulator actually does. Look for fabricated or unsupported details, contradictions, misleading explanations, incorrect causal/physical relationships, false precision, and overgeneralizations. Include examples in collapsed text.
- Use reliable primary technical sources where feasible (manufacturer documentation, standards, original research, engineering textbooks and actual simulator code for implementation claims). Verify that sources really support the claim; distinguish confirmed, incorrect, misleading, disputed and not verifiable. Do not invent citations or infer that an unverified claim is false. Record uncertainty and coverage gaps instead of certifying perfection.
- **Do not edit any human-approved prose**, including headings, definitions, examples, equations, captions, links or references in the article. If an issue concerns text, report the exact passage, evidence, severity and proposed correction for Camille's separate decision. A factual problem is not permission to make a prose correction. Do not remove human-review warnings or change simulator behaviour.
- Change only this report. Run the documentation checker, inspect the diff and push only to the authorised guide branch.
- Final reconciliation: every currently approved reader-facing page must have its own completed review result, with any open unresolved issue explicitly tracked. A review may conclude that no correction is needed; that is a successful outcome.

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
| [The engine](engine.md) | Not started | — |
| [Clutch and torque converter](coupling.md) | Not started | — |
| [Other couplings](other-couplings.md) | Not started | — |
| [Gearbox and shifting](gearbox.md) | Not started | — |
| [Kinds of gearbox](gearbox-kinds.md) | Not started | — |
| [Differentials and four-wheel drive](differentials.md) | Not started | — |
| [Fuel](fuel.md) | Not started | — |
| [Engine cooling](cooling.md) | Not started | — |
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
| [Holding still](holding.md) | Not started | — |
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

