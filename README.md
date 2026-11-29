# SERVER PANIC

IT infrastructure & cybersecurity tycoon.

Build. Scale. Defend. Survive.

Godot 4 / Windows PC / single-player. All incidents are fictional simulations.

## RC13 development
Raster floors, modular wall material, six staff rows (36 poses mirrored to four facings), eight furniture variants and four mascot poses. Existing equipment art and simulation rules are retained. CI exports a development executable and 36 runtime captures; release packaging requires an explicit manual launch-only option.


## RC14 Campaign Edition
- Six standalone, sequentially unlocked campaign chapters, two timed challenges, three disaster scenarios and an endless preset. The existing new-company mode remains the original sandbox.
- Scheduled fictional incidents, deadlines, progress and one-time rewards use the existing simulation. Scenario state is saved in version 10; older saves load as sandbox. Campaign unlock is stored in settings.
- AI-era goals use existing compute and cooling research, not a new GPU equipment type. Chapter presets start a new company rather than carrying buildings between chapters.
- Release packaging remains opt-in only. Development CI retains Windows EXE and screenshot artifacts.

## RC15 Gameplay & Balance
- Scenario incident countdowns, immediate failure when the incident target is no longer achievable, retry confirmation, result summaries, automatic result saves and best completion records per difficulty.
- Lean startup starts with $8,500 at Standard, preserving the difficulty scaling. Old saves remain readable. Release packaging stays opt-in.

- CI exercises all 11 finite scenarios at each of the three difficulties with two fixed seeds (66 routes), including public gameplay actions and save/load during the run. It also checks impossible incident failure and endless mode.

## RC16 Enterprise Edition
- Three buildable equipment types (GPU rack, liquid cooling, storage array), seven optional cloud/AI products with price tiers and shared capacity/SLA penalties, and three abstract regional facilities with capacity upgrades, active-active/DR routing and regional incidents.
- Opt-in workforce policies affect fatigue, morale and costs. Market share uses service volume, reputation and availability; three rival shares are a simplified distribution, not independently simulated companies. Legacy campaign goals and local capacity remain unchanged. Save v11 accepts older saves. Regions are capacity investments, not separate editable construction maps.

- RC16 CI adds enterprise-specific tests and one additional runtime screenshot (39 capture cases total). Rival weights evolve with simulated market changes; the competitors remain aggregate market actors rather than fully modeled companies.

### RC16 expanded enterprise systems
- Every purchased region has a separate 8/16/24-slot modular construction floor plan with local power/cooling constraints, equipment sales, and compute/GPU/storage/database capacity. Base facility capacity remains compatible with older saves. Regional grids are simplified modular layouts, not copies of the main isometric campus.
- Rival firms maintain cash, capacity, price, quality and profit and independently invest or change prices. Employees can be promoted individually at skill levels 2 and 3, increasing payroll and role effectiveness. Regional fire and insider breach may impose losses; Fire suppression/firewall modules reduce duration and expense. Save compatibility retained with optional v11 fields.

- Regional floor-plan dialog adds a 40th runtime screenshot. Fire suppression currently uses the cooling-equipment icon as a placeholder.

## RC17 Premium UI & Visual
- Enterprise navigation splits business, regions, market and people; dashboard shows cloud net profit, SLA, share and regional capacity, with per-product daily delivery results and rival market meters.
- Regional construction uses an interactive depth-sorted isometric tile view, equipment preview, hover states, buy/sell interactions and dedicated suppression art. It remains a regional module grid rather than the full local campus editor (no regional manual cabling).
- Four-language labels and 41 runtime capture cases. Existing campaign and save version maintained; per-product results are optional fields. Release packaging stays opt-in.

## RC18 Performance & Balance
- Derived network graph and equipment atlas caching; steady map redraw capped at 30 Hz (zoom remains responsive); unchanged crew controls reused; hidden maps stop processing. No hardware FPS or RAM claim until measured.
- Enterprise workload cannot exceed available shared capacity; storage/database local power constraints; final outage day preserved for DR; market share requires actual delivered workload. Rival growth bounded and four lifetime enterprise milestones tracked.
- Save v12 preserves RNG seed/state as strings for exact 64-bit JSON round trips, copies journal entries, and checks staged JSON before replacing a save. Older saves supported. Long-run and regression CI added.

## RC19 Fun & Polish
- Contextual operations status strip, actionable panel shortcuts, equipment guidance, animated build rings and rack activity, rank marks, recovery and achievement sound cues.
- Optional short customer opportunities in sandbox/endless; accept, maintain capacity and uptime for several days, collect a one-time bonus. Campaign routes remain unaffected. Four-language UI. RNG save precision fix uses exact 32-bit words; legacy string fallback retained. Runtime visual and human playtest verification pending.

- Adds optional-opportunity integration tests and 42nd actual runtime capture. New visual feedback is drawn in-engine; not a full art replacement.

## RC19.1 Gameplay Experience QA
`--capture-playthrough` records the actual game viewport at deterministic scenario checkpoints, sharing the existing successful campaign action routes. Includes every campaign, challenge and disaster scenario, an unprepared blackout failure, endless days 30/100/365 and a separate sandbox build. Each PNG is paired with live model values in `build/playthrough/manifest.json`. Existing showroom screenshots are retained but distinguished from gameplay evidence. No release packaging or fabricated outcome.

## RC19.2 Campaign Depth
New campaigns require real operating outcomes: staff, stable days, GPU/liquid/office, paid AI workload, SOC, two equipped regional facilities and consecutive cloud profit. Legacy active campaigns retain revision 1 rules. New saved streaks and goal progress; incident-specific emergency lighting, infected rack particles and traffic pressure rings. Endless QA route uses earned cash for later expansion, workspaces, staffing and regional modules. Actual CI and human playtest still required.

- Four opt-in sandbox/endless growth milestones reward actual campus staffing, regional modules, AI inference and long-term cloud profit. CI asserts AI and regional outcomes and late-game physical expansion in captured state.

## RC22 World Experience (combined RC20–22)
- Six campaign-specific presentation palettes and district scenery, three campus growth tiers and localized facility names. These are visual profiles, not different simulation rules or independently playable maps.
- Live device state lamps, cooling fan motion, emergency generator exhaust, traffic-dependent data packets and staff work particles reuse existing sprites and navigation. Placement ghost uses the actual equipment placement and affordability predicates.
- HUD metric accents, larger equipment icons, active category indication, district/size in scenario selection, F1–F6 shortcuts (Overview, Goals, SOC, Team, Enterprise, reset camera).
- Real playthrough capture includes all six campaign exterior completions and three endless exterior checkpoints; metadata records district, tier and camera mode. Existing captures retained. No release packaging.
- Visual profiles and device state assertions run in the existing polish regression test. Human playtest, visual review, performance benchmark and Windows CI still required. Not a complete new asset suite, day/night cycle, staff schedule system or UI redesign.

## RC25 Business Depth (combined RC23–25, first iteration)
Optional sandbox/endless premium contracts add real demand, require a refundable bond, fail on any daily SLA/equipment breach, and pay once on success. Five rotating sectors, six persistent career awards, and finite scenario completion medals by difficulty. Existing finite scenario goals, ordinary clients and save version unchanged; old saves default to no bid and no medal. UI shows risk and headroom. New regression test covers live traffic, success/failure, JSON restore and medals. This is not a full financing system, continuous campaign, autonomous rivals or multi-campus map. Windows CI and interactive balance testing pending; release packaging remains launch-only.

## RC27 Immersion & QA
Original synthesized crisis music layer, power-outage generator ambience, incident-specific warning sounds, save/failure cues and priority protection for alarms. Graphics settings persist low/balanced/high map refresh targets (20/30/60 Hz), simplified particles/shadows in low mode and cached shadow vectors. CI adds audio metadata and settings assertions plus two actual rendering benchmarks at 1440x900 and 1920x1080, with per-quality FPS, p95 frame interval, map redraws and static memory counters and screenshots. CI runner measurements do not establish Windows hardware FPS or RAM guarantees. Existing long-run and campaign tests retained; no launch packaging. Listening tests, interactive playtests and physical PC benchmarks remain pending.

## RC28 Launch Candidate (development)
- 23 stable local achievement IDs across campaign completions, gold medals, career awards and growth. Not Steam achievements until registered and a Steamworks runtime adapter is implemented.
- Demo mode (`-- --demo` or a custom Godot export feature named `demo`) restricts normal play to chapter 1 and uses separate settings and save paths. This is not DRM and no public demo depot has been created.
- New project icon, original draft store capsules in four required dimensions, native 1920×1080 real-game capture route, and CI verification. Store drafts need manual art review; no upload to Steam.
- See STEAM_LAUNCH.md for cloud root paths, store copy, trailer storyboard and remaining gates. RC27 software-rendered CI observed about 17–23 FPS; no 60 FPS claim. Physical Windows, human playtests, audio/translation review, SDK and Steam account configuration are outstanding. Release packaging is still manual launch-only.

## RC29 Commercial Quality — first iteration
New 20-device SVG atlas used in the real map, ghost placement and shop; grouped management navigation, larger shop illustrations, overview-first default and scenario debrief overlay. Three opt-in management decisions use daily uptime and infrastructure conditions, with actual cash investment and rewards, persisted separately and disabled in finite campaigns. CI captures the real debrief and decision lifecycle. No release packaging. See QUALITY_GATES.md: not a verified 90/100 score, not a complete overhaul or human playtest.

## RC30 Customer Market — gameplay first
New sandbox/endless companies activate a competitive market; legacy saves may opt in. Four rotating customer sectors, three price bids, reputation/quality/capacity/competition scoring, sector infrastructure gates, up to three recurring time-limited leases, actual daily demand/revenue/penalties in operating history, two consecutive SLA misses cause churn, and automatic pause for new bids/churn. Local AI lease capacity is reserved before enterprise workload allocation. Finite scenarios unchanged. Adds four real lifecycle captures and regression coverage. RC29 legacy atlas assertion updated. No release packaging. This does not yet implement financing, full autonomous competitor bidding, geographic tariffs or free-form customer renewal; actual balance and human fun testing pending.

## RC31 Market Economy — gameplay first
Four deterministic seven-day market phases change electricity tariffs and new customer prices; accepted lease prices stay fixed. Two amortizing loans, interest in operating costs and principal separate from profit; early repayment and one loan at a time. Rival firms quote individually, book lost/skipped tenders, reserve actual capacity and earn daily payments or penalties. Rival base operations deduct reserved capacity. New sandbox/endless companies activate the feature; existing saves can opt in; finite campaigns retain their prior balance. Adds four live capture checkpoints, debt accounting tests and a remaining RC29 enterprise-atlas assertion fix. No release packaging; build and player balance testing still required. Market phases are deterministic, not a stochastic macroeconomic simulation; equity financing and renewals are not implemented.

## RC37 Strategic Growth — integrated RC32–37 first iteration
Spatial layout metrics affect actual heat/power; hot equipment clusters raise load, adjacent coolers reduce it, and local heat map shows cell-level conditions. Four business profiles trade power, compute, GPU, security and research; paid employee role certification takes three days. Three recurring boardroom events have paid/free options, operational effects and real outcomes; launch rental creates actual demand and revenue. Regional capacity and base site costs differ. Four career milestones require stable profit, actual customer wins, certifications, story outcomes, equipped regions and cloud profit. Strategy headquarters, contextual actionable guidance, employee training, regional detail, heat legend, F7 shortcut and scroll reset improve UX. Six 100-day automated strategy routes report wins/losses and financial results; four additional actual gameplay checkpoints. Legacy saves opt in and finite campaigns keep prior rules. No release packaging. Not a full human-balanced campaign rewrite, original animation/architecture overhaul or verified 90-point quality; real playtesting and visual comparison still required.

## RC38 Strategy Balance
RC37 CI passed and captured 87 runtime images. Six 100-day simulations ended with $672,153–$721,548 cash; four won no customer tenders and five completed no strategic milestones. Rendering benchmark in CI: roughly 16 FPS at 1440x900, 12 FPS with a 1920x1080 window. RC38 addresses those findings: three-day tender deadlines when strategic rules are active, specialization points and product margins, expansion overhead, sector win counters, improved benchmark decision policy, frame-local projection caching and reduced optional low-quality rendering effects. Existing finite campaigns and non-strategic saves retain original balance. CI remeasurement required; no claim of human enjoyment, final balancing, or improved FPS until tested. No release packaging.

## RC39 Customer Growth — customer-led opening
RC38 CI passed (87 captures); rendering measured 25.15 / 22.22 FPS at 1440x900 low/high and 19.05 / 17.04 FPS at 1920x1080 window low/high. The 100-day routes still had four zero-win routes and no strategic milestones. New sandbox/endless companies now use customer-led growth: starting legacy contracts retained (including the endless preset), new legacy signings blocked, tenders require realistic headroom, cloud demand grows with active and completed competitive leases. First completed lease plus one employee grants a one-time $1800 milestone. Tutorial, missions, champion criteria and contextual bid guidance updated. Existing saves retain previous rules. Revised six-route benchmark uses targeted capacity spending and the new economy, so results are not a controlled like-for-like comparison. Four additional actual runtime checkpoints and focused regression tests. CI and human playtesting pending; no release packaging.

## RC40 Customer Success — reliability and recurring contracts
RC39 passed, captured 91 actual runtime images and achieved 152 new wins / 86 churn events across six 100-day routes. All six achieved strategic milestones. RC40 adds a paid standby policy ($90/day with active leases, +$450 on eligible incidents), 6 kW emergency power, reduced surge/hardware impacts, one paid service credit per contract term that clears a consecutive-miss streak without erasing SLA history, and explicit renewal in the last three days subject to SLA record and 15% headroom. The next term has a locked 95% market-adjusted price; completed terms and renewals tracked separately. No automatic free recovery; unresolved consecutive failures still cause churn. Existing non-customer-led saves and finite campaigns retain the old rules. Actual first-client capture and benchmark policy now use protection and credits; renewal, costs and save regression tests added. No release packaging. CI remeasurement and real human playtesting pending; benchmark policy changed so results are not controlled comparisons.

## RC41 Visual Operations
RC40 fix passed all CI checks (91 actual captures); six 100-day routes recorded 49 churn events, 91 completed terms, 25 renewals and 69 credits. RC41 adds original rooftop solar/chiller/backup-service sprites for facility tiers, employee work pulses, live device and incident status accents, contract duration bars with actual fees/SLA/load, cached per-frame telemetry and staff depth buckets, cached overhead cable topology and texture-based soft shadows. Map CPU p95 is now measured separately from end-to-end rendered frame time. Four additional renderer checkpoints use a controlled campus fixture (funded for art inspection and scripted outage), not an organically earned campaign route. No simulation balance changes or release packaging. Performance improvement and visual quality remain unverified until CI and direct visual review.

## RC42 Operations Review and actual gameplay film
New utility/traffic incidents pause the customer-led simulation and direct players to Overview, just as cyber incidents direct them to SOC. The guidance button explains its target in a tooltip. A QA-only capture mode continuously renders a deterministic startup, first customer payment and outcome, blackout and ransomware campaigns and night campus, including actual employee movement and incident animations. It calls existing model APIs with seed 42; no pre-generated screenshot montage, fabricated balances, or real-time FPS claim. The separate GitHub Actions workflow RC42 Real Gameplay Video records with Godot Movie Maker at fixed 24 fps, encodes H.264 MP4 with FFmpeg, validates duration, dimensions, chapter state and file size, and uploads MP4, poster and chapter manifest. To record locally: create build/video, run godot --path . --resolution 1280x800 --write-movie build/video/gameplay.avi --fixed-fps 24 -- --capture-video; then convert AVI to MP4. No release packaging. Full RC41 rerun and RC42 verification were pending at development time.

## RC43 Industrial Art
Replaces all 20 equipment cells with a new industrial 256px SVG atlas: detailed server bays, storage drawers, network ports, power enclosures and cooling fans. Replaces floor textures and 36 worker frames with original assets; simplifies insulated metal walls, warning beacons and controls; removes decorative cats from map and advice panel. Does not change simulation or purchasing footprint. The existing 11-chapter automated movie is retained and renamed RC43 for like-for-like inspection. No release packaging. Visual quality and runtime performance require actual rendered review; this remains an isometric 2D game, not a 3D redesign.

### RC43 staff restoration
At the player’s request, restore the original RC42 worker sprite atlas and exact rendering/animation function. Keep the RC43 equipment, floor, walls, UI and cat removal. Align the legacy simulation art-bound assertion with the active 256px RC43 equipment atlas; continue testing actual texture bounds. No release packaging.

## RC44 Infrastructure Design
Optional sandbox/endless architecture rules in Strategy. Place 2–6 racks in a straight row, select front direction and WEB/WAS/DB/Storage/AI/DR farm, preview total real purchase cost and front/rear access. Opposing rack fronts and backs classify hot/cold aisles; blocked access raises modeled heat. Existing network uplink and switch devices represent backbone and ToR roles; auto-wire links to up to two switches and uplinks using normal cable APIs. Logical summary counts actual online racks, two distinct ToR paths and uplinks, and direct links. Bounded layout heat/power/throughput modifiers are applied to simulation only when enabled. Power and SLA overlays are global supply and modeled risk, not detailed PDU circuits or per-service SLA. Farm labels are logical assignments, not separate WEB/WAS request processing. Four logical facing arrows are not four distinct art rotations. Old saves and finite campaigns stay unchanged. Real recorded design fixture uses explicitly controlled cash, 14 video chapters and two additional screenshots. New regression tests verify costs, access, graph, isolation, persistence and legacy mode. Existing RC42 employee art and cat removal remain. No release packaging.

## RC45 Grounded Facility
RC44 rendered the front-bottom vertex of the rack atlas at the tile center, shifting the actual footprint backwards. RC45 uses measured atlas ground-plane centroids (137,204.5 cabinets; 149,201.5 utilities), exact mirrored footprints, tighter contact shadows, mounting plates and bolts. All twenty equipment sprites now have physical steel plinths; tall cabinets have ventilated roof panels. Larger cabinet scale remains inside the tile and uses the same target for placement previews. Cold aisles have inset perforated panels, hot aisles use warm boundary trims. Overhead trays default off to avoid hiding equipment and are toggled via the existing control; supported tray height matches cabinet roof and two colored visual cable bundles are not new power circuits. Logical design remains unchanged. The RC42 staff sprite/animation is untouched. Fixture uses actual purchases, added generation/cooling, staffed SOC and enlarged map view; 15 actual in-engine video chapters, three design screenshots and dedicated geometry tests. Controlled fixture budget is not earned gameplay. No packaging, no claim of matching the generated visual concept exactly.

## RC46 Founder Journey
Separate guided startup mode on the title screen. Start with no customers or installed equipment, name the company, choose a lease with real deposit and daily rent, install or manually wire starter assets, sign the first paying customer, choose full launch traffic versus paid traffic shaping, hire an operator, compete for a retailer tender with live capacity and price/score/margin tradeoffs and a five-day deadline, then prove three consecutive profitable service days. Paid capacity upgrade is optional; failure loses the launch bonus rather than locking progression. Graduation pays a one-time grant and unlocks the existing customer-driven economy. Advanced modes stay gated during the journey, with existing finite campaigns and sandbox saves unchanged. Tests cover both launch routes, under-provisioning, actual costs, pricing and save/load. Twenty in-engine video chapters include the five new founder stages. The 30-minute engagement target is a design goal, not a measured playtime or proof of fun. No release packaging; RC42 employee art and RC45 rack rendering retained.

## RC47 Main Game Entry
New Game is the primary founder journey, not a separate tutorial. First launch prepares an empty founder company; New Game starts it from day one with zero assets and clients. Graduation flows into the existing customer-driven business simulation. Sandbox is a separate free-build entry with the original starting facility; scenario/campaign and demo routes remain distinct. Continue resumes the current session or the latest valid save in the selected slot, falling back to the other save type if needed; legacy saves remain supported. Actual menu-button regression tests run in isolated user storage, and the recording enters the founder sequence through the primary title button. No release packaging.

## RC48 Casual Tycoon
Practical one-line equipment benefits in English, Korean, Japanese and Simplified Chinese, with live price/upkeep/power in shop tooltips and installed device details. Hover previews use the existing build hint. Founder manual placement auto-connects network devices by default; the checkbox allows manual wiring. Existing starter kits and upgrade actions still work. Founder prompts explain the first revenue, launch risk, bid outcome and consecutive profitable days in simpler language. No encyclopedia or release packaging; existing simulation and art retained. The default-entry regression now checks help coverage and wiring on/off. Human playtesting and CI remain necessary.

## RC49 Equipment Evolution
20 existing equipment types × five levels = 100 distinct stat variants. Buy the base level, select an installed device and pay the price difference to upgrade it in place. Higher levels unlock with founder progress and facility size (L2 after first customer, L3 at 7×7, L4 at 9×9, L5 at 11×11). Physical device counts remain unchanged; upgraded strength affects the real service, utility and security models, with higher operating and power costs. The inspector previews the next level and map badges show upgraded tiers. Existing sprites remain; this is not 100 distinct cabinet models. Save data stores levels by cell and old saves default to L1. Regression covers all variants, cost, network, persistence, move/sale and unlock. No release packaging.

## RC50 Customer First
Inspired by the garage-to-company progression of Game Dev Tycoon, approachable operational goals of Two Point Hospital, and business investment decisions of Software Inc. Original assets and simulation retained. Default founder HUD emphasizes customer count, service health and a contextual next action. Real customer orders display payment, daily revenue, readiness checklist and launch rewards. Main actions use existing contract/installation functions; optional 12-second founder days pause at decisions. Title options are collapsed by default, while entry modes remain. Localized in four languages; actual-button regression covers order-to-graduation and sandbox isolation. Real video records the customer order. No release packaging or claim of human-tested fun.

## RC51 Living Tycoon
Larger rounded UI, prominent next-step action, customer portraits and visitor animation using existing character sprites, collapsible technical information, kit and manual placement delivery effects, model-driven milestone celebrations, facility growth feedback, colored tier rack accents, landscaping and a workplace furnishing shortcut into existing room construction. Adds real kit and first contract captures and expands actual-button tests. No new independent furniture catalog, unique sprites for all equipment tiers, or human-validated gameplay balance. No release packaging.

## RC52 Visual Growth
Fixes RC51's mismatched founder-details identifier. Existing room furniture slots can be customized through six priced furniture choices with actual asset thumbnails, valid-placement feedback and saved selections. Replacement uses existing blocked footprints to preserve employee walkways. Adds a post-founder checklist for facility expansion, market wins and staffing, stronger tier tint with matching inspector preview, localization and customer-first regression coverage. Does not claim a new independent sprite set, free furniture placement, or human-validated fun. No release packaging.

## RC53 Customer Stories
Graduated founder companies receive optional, lease-specific customer requests for game launches, retail festivals, banking trials and AI premieres. Paid support reduces extra demand and reward; full hosting retains the full load and potential payout. Two days of real service performance determine success; revenue enters daily settlement. Decline, expiry and failure do not invent rewards. Save/load persists choices. Original campaign and sandbox balance remain unchanged. No new random incident generator or art overhaul; human playtest still required.

## RC54 Business Empire
Five permanent founder company ranks (startup, regional, enterprise, cloud, global). Each promotion is an explicit once-only grant gated by real facility size, market wins, staff, reputation, completed leases, event successes and connected GPU strength. The existing facility-based equipment unlocks remain unchanged. Shows a live checklist and actual rival bid totals. Legacy saves begin with unclaimed ranks. Single-site progression only; no multi-site relocation or additional asset overhaul. No release packaging. Human playtest pending.

## RC55 Premium Edition
Refines the title, business identity HUD, equipment benefit/price strip, keyboard shortcuts (Space, N, B, G, F8 and F9), framed real milestone celebrations with particles, isometric delivery crates and staff activity indicators. Original layered music and separate contract, promotion and upgrade cues retain existing volume and accessibility settings. Includes regression checks. Existing assets and simulation retained; not a full art replacement, not human playtested, and no release packaging.

## RC56 Quality Assurance
Nine real founder routes across three difficulties and seeds, through day 180 where solvent, with 30/90/180 checkpoints, JSON roundtrip checks, financial outcomes, service health, ranks, event outcomes and tick timings. Insolvency and blocked routes are reported rather than concealed; invariants fail CI. Render benchmarks cover 1280x800, 1440x900 and 1920x1080. Fixes duplicate daily story processing and misleading launch failure feedback. No human playtest, native Windows performance certification, or release packaging.
