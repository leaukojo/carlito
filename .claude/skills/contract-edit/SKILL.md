---
name: contract-edit
description: Steps for any edit to contract/carlito_contract.json or a new ST_* status bit (version bump, test assert, sloppyCAN copy, paired promote).
---

Rules: `contract/CLAUDE.md`. Steps:

1. Edit `contract/carlito_contract.json`; bump `version`.
2. Re-number the version assert in `tests/test_contract.gd`'s `test_real_contract_is_valid`.
3. A new `ST_*` bit appends at bit 12+ in `src/vehicles/base/vehicle_telemetry.gd` and gets its
   `status.bits` entry (a new `PA_*` / roster bit likewise); never renumber.
4. A new "out" signal needs a matching telemetry member var (`to_bridge_dict` walks the property
   list); a new "in" signal needs its `bridge_source.gd` key and arbitration in `src/input/`.
5. Review sibling edits before running `node tools/gen_js_contract.mjs`. Commit the generated
   copy in `../sloppycan`. The pre-commit hook only checks the working copy when present.
6. Run `tests/test_contract.gd`, `test_telemetry.gd`, `test_dashboard.gd`, then the full suite.
7. Tell the user: the change lands on `dev` in both `carlito` and `sloppycan` and is promoted
   together (`docs/deploying.md` § Contract changes are a paired deploy).
