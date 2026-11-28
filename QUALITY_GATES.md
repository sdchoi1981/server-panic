# Commercial quality gates — development, not launch approval
RC29 is the first corrective iteration after RC28. Earlier 55/60/60/45/50 ratings were subjective estimates, not measurements. Do not label the game 90/100 based on commits or automated test results.
| Dimension | Target | Acceptance evidence |
|---|---|---|
| Graphics | 92/100 | Side-by-side real playthrough screenshots at matching checkpoints; consistent original silhouettes, legible buildings, readable state indicators, convincing small-to-large growth; independent visual review |
| UI/UX | 93/100 | New players complete building, wiring, cooling, contract acceptance, recovery and save/load without coaching; target ≥90% task completion with no critical blockers; record clicks, time, errors and comments |
| Fun | 92/100 | New players try 30 minutes, then a voluntary longer session; observe meaningful trade-offs, varied layouts and event responses; collect anonymous 1–10 enjoyment ratings; don't infer fun from simulation tests |
| Presentation | 92/100 | Review real incident, recovery, chapter-completion and failure sequences; audio listening review; distinguish successes and failures without relying on color alone |
| Commercial appeal | 90/100 | Independent review of screenshots and demo; honest willingness-to-buy feedback at proposed price; no invented sales projections |
## Current iteration
20 new equipment sprite cells, grouped navigation, three optional daily management investments, chapter result overlay. Existing rooms, staff sprites, architecture, and underlying economy mostly retained. Not full art/UI redesign. CI checks coverage and actual decision states, not perceived visual quality or enjoyment.
## Next work
1. New architecture/furniture/worker art, actual side-by-side early/mid/late campus review.
2. First 30 minutes: interactive guided actions, actual capacity feedback, meaningful choices rather than text-heavy objectives.
3. Customer and campaign story events with consequence, competing strategies, progression pacing and stronger milestone celebration.
4. Physical Windows performance and input tests, 4K readability, audio, native translation and external playtest.
Record test cases with build SHA, capture paths, actual frame measurements, observer feedback and unresolved defects. Prioritize fixes over release features. No packaging or store submission until owner explicitly approves.
