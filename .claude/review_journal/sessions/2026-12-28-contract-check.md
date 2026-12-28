# Unit 9, paired contract check

Scope is the generator CLI and its callers at ae9882a. No contract or runtime edits.
The old check compared the copy, wrote on mismatch, then exited 1. Exercise the CLI under
a temporary parent with a synthetic contract and disposable sibling directory.

483e14b fixes three reproduced failures. The old --check overwrote local edits and created
a missing file. A typo (--chek) silently generated one. Only the no-argument command now
writes. Both checks fail on a missing or stale copy in an existing sibling. Local --check
still reports a skip without the sibling. For a release, run --check-required from the
clean Carlito candidate beside the clean sloppycan candidate. It verifies content, so
the operator must still select and confirm both exact revisions.

Three of five Node fixture tests failed before the fix. All five passed afterwards,
including repeated checks, LF and CRLF, and explicit generation. The old and new generators
produced identical 129,013-byte JS files from a temporary copy of v69 (163 signals).
Documentation and orphan checks passed. No PowerShell runtime here to exercise the
preflight or Stop hook directly. No real sibling or release revisions used.
