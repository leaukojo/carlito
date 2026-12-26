[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Factual review

<p class="lead">An independent, page-by-page accuracy audit after the Fine Line illustration migration. The human-approved text is the reference: review it, do not rewrite it.</p>

## When to start

Begin after the [illustration migration](illustration-review.md) and its final placement reconciliation. Recheck the current [page list](pages.json) and actual human-review status. The queue below records 31 reader-facing pages without an awaiting-review marker in their opening lines at `947bce0`; these are candidates, not proof of approval. Confirm eligibility from review history or explicit human approval. Do not review any page bearing an AI-generated/awaiting-human-review banner. Add such a page to the queue only after actual human approval and removal of the banner. Writer-only planning/style pages and unfinished chapters are out of scope.

**Next up — after migration: first confirmed human-approved page in the queue.**

## Review method

- Default to one page per focused fresh session. Closely related, sufficiently short pages may be batched when they share relevant evidence and context remains manageable, with a separate audit record and review disposition for each page. Never load and audit the entire guide in one session. Split an unusually long or technical page into bounded sections if needed, then reconcile that page before progressing. Read only the relevant linked sections, sources, illustrations and simulator/implementation evidence needed for the claims.
- Check all factual claims, calculations and units, examples, terminology, mechanisms, qualifications, historical/model-specific statements, and what the simulator actually does. Look for fabricated or unsupported details, contradictions, misleading explanations, incorrect causal/physical relationships, false precision, and overgeneralizations. Inspect all illustrations and live interactive states on that page, including hidden examples and shared assets.
- Use reliable primary technical sources where feasible (manufacturer documentation, standards, original research, engineering textbooks and actual simulator code for implementation claims). Verify that sources really support the claim; distinguish confirmed, incorrect, misleading, disputed and not verifiable. Do not invent citations or infer that an unverified claim is false. Record uncertainty and coverage gaps instead of certifying perfection.
- **Do not edit any human-approved prose**, including headings, definitions, examples, equations, captions, links or references in the article. If an issue concerns text, report the exact passage, evidence, severity and proposed correction for Camille's separate decision. A factual problem is not permission to make a prose correction. Do not remove human-review warnings or change simulator behaviour.
- Illustrations alone may be corrected when there is a demonstrated factual or presentation error. Preserve supported mechanics, units and original educational intent; use Fine Line conventions and render/verify the affected desktop and phone views, themes and states. For shared assets, check every placement affected. Change widget code only for the illustration itself, not the underlying simulator. If a necessary correction requires prose or simulator changes, record it and stop at the recommendation.
- Record the reviewed page and exact commit, evidence and issue dispositions here; link to the before/after gallery for any illustration changes. Run the documentation checker and commit a coherent reviewed page checkpoint. Keep user-approved prose unchanged; verify the diff before pushing. Use only the authorised guide branch. Do not reopen pages with no identified issue just to rewrite them.
- Final reconciliation: every currently approved reader-facing page must have its own completed review result, with any open unresolved issue explicitly tracked. A review may conclude that no correction is needed; that is a successful outcome.

## Page queue

| Human-approved candidate | Audit status | Findings / review revision |
| --- | --- | --- |
| [About this guide](index.md) | Not started | — |
| [How to read this guide](reading-guide.md) | Not started | — |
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
| [Brakes](brakes.md) | Not started | — |
| [ABS, traction and stability control](driver-aids.md) | Not started | — |
| [Holding still](holding.md) | Not started | — |
| [Towing](towing.md) | Not started | — |
| [Implements and the PTO](implements.md) | Not started | — |
| [Compressed-air supply](truck-air.md) | Not started | — |
| [Electrical supply and instruments](auxiliary.md) | Not started | — |
| [Climate control](climate-control.md) | Not started | — |
| [Position, heading and distance](position.md) | Not started | — |
| [Forces on a vehicle](forces.md) | Not started | — |
| [All sloppyCAN signals](signals.md) | Not started | — |

### Not yet eligible

The following reader-facing pages still had an awaiting-human-review marker when the queue was created: [Driving basics](driving-basics.md), [Mechanical engineering basics](mechanical-basics.md), [Electrical and electronic engineering basics](electronics-basics.md), [The trucks](truck.md), [The tractors](tractor.md), [The cars](car.md), [Glossary](glossary.md), [What the simulator keeps simple](simplifications.md), [How the simulator is built](how-its-built.md), [How the simulation works](simulation.md), [Controls and who drives](controls.md), [The chassis view](chassis-view.md), [Making a level](making-a-level.md). Recheck after human approval; do not silently extend the audit to unapproved prose. The in-progress electric and hybrid page is also deferred.

## Finding format

For each page, record only actionable findings:

- **Location:** section and exact claim (or figure/widget).
- **Verdict:** incorrect, potentially misleading, unsupported/unverified, or no issue.
- **Evidence:** source link and what it establishes; include calculation/code reference if appropriate.
- **Disposition:** illustration corrected and verified; text correction proposed for human approval; disputed or unresolved; no action warranted.

A page without findings receives a short record of evidence checked and its reviewed revision. No claim of exhaustive truth verification; make the limitations inspectable.

