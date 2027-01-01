# Garage keyboard focus after pointer motion

Partial unit 10 at 62b364f. In VehicleSelect under UiScale, choose the
semi on a boat-only level and press DRIVE IN FLATLAND. With the prompt
laid out, move the pointer to (5, 5) and press Tab twice. Viewport input
clears focus and lands on CAR then TRUCK behind the open question.
The new test fails both Tab assertions at baseline (exit 100). The
existing neighbour paths only work while a prompt button has focus.

ad56eeb excludes the background column from focus while the prompt is
open. UiScale checks each candidate's effective focus mode, including
its ancestors. The same presses reach LOAD then CANCEL. Cancelling
restores focus to DRIVE. No layout or destination changes.

Pinned 4.7.1, bash tools/review_tests.sh tests/test_shell_menus.gd
passes 83/83, exit 0, no skips or orphans. The debugger port and
intentional missing level still log errors. Focused run only.
No browser, physical input, small-screen visual check or export.
The workspace pin's export template directory is empty.
