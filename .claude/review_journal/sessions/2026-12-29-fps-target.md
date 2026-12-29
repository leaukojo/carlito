# Unit 18, frame-rate target only

At 3cbb19e the unmodified docs passed at 14/14. For each probe append
one line in memory to the docs/deploying.md measurement scan only.

- "Carlito targets 60 fps (16.67 ms per frame)." failed at 16/14.
  With 4780c7a it passes at 14/14.
- "The 60 fps goal (16.7 ms) was missed. We measured 60 fps and 16.7 ms.
  Repeat: 60 fps." on one line still fails at 17/14. Both measured fps
  occurrences and the measured time are reported.

Only explicit goal or target phrasing for 60 fps and an adjacent parenthesized
frame budget are excluded. No budget change, doc edits or device measurement.
