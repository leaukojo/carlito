---
name: review-continue
description: Continue Carlito’s review from the journal, prioritizing reproducible simulator faults.
---

Read the [project rules](../../CLAUDE.md) and [journal summary](../../review_journal/summary.md).
Read only the linked evidence needed for the chosen item. Check the requested branch, HEAD and
working tree before editing. Existing changes belong to the user. A queue entry grants no permission
to push, change branches, write another repository, deploy or use hardware.

## Choose one useful outcome

1. Honor user scope, pauses, stages, dependencies and approvals. Leave blocked work queued.
   Prefer a reproducible failure in physics, telemetry or controls, then a significant coverage
   gap. Skip cosmetic churn. If nothing actionable emerges, move to the next ready candidate.
2. Break ties by queue order, first unreviewed land unit, then most changes since review
   (`git rev-list --count <reviewed-at>..HEAD -- <paths>`). Leave BETA families until no land
   work qualifies. Read relevant tests and docs alongside the implementation.
3. For a **plan** item, get agreement on the approach before restructuring. For **diagnose**,
   follow the section below. **Auto** means a scoped review or fix within existing authority.

## Prove the problem

- Reproduce the symptom on the baseline. Prefer an existing headless fixture. Test a meaningful
  boundary or control case and check the same observations after the fix. For a coverage gap,
  show a plausible fault the current tests miss. Restore any temporary mutation immediately.
- Trace a suspect filter, clamp, lag or special case to the value it hides. Distinguish a real
  model or a required stability limit from a workaround. Measure the raw signal safely in
  isolation. Fix the producer and guard the invariant. Avoid masking a fault in a display,
  telemetry, test tolerance or settling delay.
- Before removing code, search scripts, scenes, resources, settings, tools and CI. Before
  deleting a test, show duplication or a fault it fails to detect. Simplify only with a
  concrete benefit and identical results or full coverage of the touched paths. Compare
  tick arithmetic and measured figures before and after. Leave third-party gdUnit4 alone.
- A real COMPROMISE describes a known modelling limit and the cost to remove it. Separate
  intentional choices from fixable debt. Record specific evidence for any reclassification.

## Decide and verify

Fix bounded, proven defects. Put larger or cross-unit work in the queue with a reproduction,
target, expected result, dependencies and stop condition. Tag it auto, plan or diagnose.
Keep new feature ideas in [suggestions](../../review_journal/suggestions.md). Review adds no features.

Use [proposals](../../review_journal/proposals.md) for unapproved changes to handling, player-visible
or audible behavior, contracts, human-reviewed guide prose, standing rules or real compromises.
Also propose deleting a whole test file or more than about 300 lines of production code.
Give evidence, cost and risk. Keep deferred decisions intact. Apply approvals only within scope.
Use the project’s domain checklists, including paired contract checks and bake freshness.
A checklist describes dependencies. If a paired write is outside scope, keep the change
pending and report what remains. Do not ship one side of a contract change.

On Linux, use [the review runner](../../../docs/machine_setup.md#headless-checks) for setup and tests.
Pass focused suite paths together to `bash tools/review_tests.sh`. Run it without arguments
once for the full suite on final runtime changes. For workflow or docs
only, run `node tools/check_docs.mjs` and check changed links, including skill and journal paths
outside the guard’s scan. Check named commits with `git cat-file -e <hash>^{commit}`.

## Diagnose only

Use this for a failed fix reaching its stop condition, a physical inconsistency, or a proposed
restructure of the wheel, drivetrain or towing tick. If baseline figures are missing, queue
their collection first. Trace the fault with one decisive run or test. Record the fixture,
observed values and cause. Queue a fix with the function, expected change, comparisons, stop
condition and approval needs. Commit only the journal. Do not commit a failing test.
If a normal fix hits its stop condition, undo only your attempt and put its diagnosis first
in the same stage. Preserve the trace so the next review can start there.

## Leave a usable handoff

- Check whether each material fix changes a study's assumptions, measured results or design recommendations. Update the operative study or link a qualification to the fix and baseline; retain historical evidence. Rerun only affected checks when practical, otherwise mark stale conclusions and specify what evidence is missing. Surface consequential changes to prior design decisions before relying on them; do not silently rewrite approved decisions.
- Record significant evidence as you go in `.claude/review_journal/sessions/YYYY-MM-DD-topic.md`.
  Include baseline, commands, results, limitations, decisions and fix commits. Keep historical
  sessions. Use the summary as the index so routine reviews need no archive scan.
- Update the relevant result and queue. Set Reviewed at only for a complete unit read.
  For partial work give a precise resume point. Update COMPROMISE counts when affected.
  Put genuine manual checks under Please verify. Keep pending decisions linked in proposals.md.
- When authorized, stage explicit paths, run the pre-commit gates and group related fixes
  into coherent `review:` commits. Record their hashes in the final journal commit.
  Push only to the requested branch when authorized.
- Report the outcome, evidence, remaining decisions or checks and next useful item.
