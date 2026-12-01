# Cable Cleanup Simulator — v1.0 Alpha

- Nine jobs: the eight legacy jobs plus **Full PC service**, an unfolded front/rear representation of one chassis. Each lead is a single continuous cable crossing an aperture; no separate front and rear inventories. The unfolded display is not a true 360-degree chassis or a first-person room.
- In job 09, select Reconnect, click a secured lead, press R to turn its connector in 90-degree increments, and click the numbered matching socket. Esc cancels the selection. The keyed socket model is a simplified identity and rotation check, not an electrical or dimensional ATX simulation. Other jobs keep their original click-to-connect interaction.
- Shift+click with the strap or tie tool in job 09 keeps the two or three selected ropes active under XPBD, pinned to their common strap frame at separate offsets. The cable sections remain subject to gravity and approximate contact until the power check. The strap is an anchored frame, not a free-moving deformable or compressible binding. Power completion renders the committed geometric route for stable before/after comparison; other stages retain the original guide-based bundles. Knots and exact two-way rope contacts are not implemented.
- Workmanship grading (S/A/B/C), 0–100 score, best score saved. Completion, route efficiency and action count determine the score. No time penalty or changes to existing rewards. Job 09 pays 480 credits once. Save schema is additive.
- New `tests/alpha.gd`; CI runs it alongside the legacy tests and requests 16 actual engine screenshots including the integrated job. Godot 4.4.1 is not installed and GitHub DNS fails in this environment. Engine import, execution, performance, actual captures and repository upload are **unverified**. The GitHub migration helper prepares a separate replacement branch on an authenticated machine and does not force-push main.
- Art remains procedural; the glove and tool proxies are inherited. No new high-quality character assets, cinematic camera or Steam release in this build.

---

Historical changelog follows; earlier limitations and stage counts describe those versions.

# v0.9 — Immersive Interaction Edition

New in this version:
- Shift + click with Velcro / Cable tie to secure adjacent eligible routed leads (2–3). One group band is rendered at the existing guides; it does not physically compress or bind moving rope particles. Release removes the entire group before any member is reconnected.
- In close view (F), a procedural low-poly glove follows the actual XPBD grab point, and short tool actions show strap / cutter proxies. Not a rigged first-person hand or an imported model.
- Synthesized friction and click transients, and a fading completion banner.
- A new interaction regression test is wired into CI; existing eight jobs, physics, art, save and smoke tests remain.
- Front and rear jobs are still separate; no full port-orientation simulation or cinematic camera yet.

Run `godot --headless --path . --script res://tests/interaction.gd` with Godot 4.4.1 after importing. Runtime validation is pending.

---

# Cable Cleanup Simulator — prototype v0.7 Physics Workshop

Independent Godot 4.4.1 / GL Compatibility game project. Windows PC and Steam are target platforms, not yet exported or released.

## Run locally
Open `project.godot` in Godot 4.4.1 and press F6 for the main scene or F5 for the project. Choose Play or select Korean from the title screen. The game uses procedural original geometry and synthesized sound effects, with no external asset dependencies. Korean UI requires a suitable installed font (e.g. Malgun Gothic or Noto Sans CJK KR); technical part names and 3D labels remain English.

## Play
Choose one of eight jobs (six PC front/rear jobs, gaming desk, dual monitor desk). Open a closed PC rear panel. Select tools with buttons or number keys 1–6. Left click a cable to disconnect, then drag to the guide using Route. Apply Velcro or a cable tie, optionally remove it before reconnecting using Release tie, and reconnect. Use the power test after all cables are done. Right drag to orbit and mouse wheel to zoom. Before/after toggles the original routing and the completed routing. Main menu returns to the same in-memory job.

One-time job rewards, best action counts, language and the purchased guide persist in `user://scores.cfg`. The workshop sells a single precision guide for 250 credits; it increases drop tolerance from 27 to 43 screen pixels. No real-money purchases. Job selection is currently unrestricted.

## Changes since 0.3
- Two procedural desk scenes with monitor, desktop tower, keyboard, tray and power strip geometry.
- Six tools, including removing fasteners before reconnection.
- Damped spring drag response, connector slide tween, synthesized click and completion sounds.
- Title screen, Korean/English UI switch, workshop upgrade, existing career save compatibility.
- Expanded smoke test for all eight jobs, six tools, reward idempotency, upgrade and Korean text.

## Test
`godot --headless --path . --editor --import --quit`
`godot --headless --path . --script res://tests/smoke.gd`

GitHub Actions workflow included; not executed in this environment. The project was inspected and archived, but Godot was not installed and the download endpoint was unreachable. No runtime or visual quality verification yet. Spring response is a visual approximation, not a physical rope, collision or entanglement solver. Routing still uses designated guides. Sound is synthetic, not recorded ASMR. No Steam integration, full inventory or free-placement mode yet.

## v0.5 Workshop Edition (changes from v0.4)
- All eight jobs and existing save format retained. Original procedural meshes now have additional chassis trim, vents, motherboard details, monitor feet, desk mat, mouse, and a physical work surface. Lighting, orbit starting angle, materials and UI styles revised.
- Cable tube cross-sections now follow the local 3D tangent, with 16 sides, separate mutable materials, varied initial cable depth, rounded route corners and detailed connector meshes.
- Optional custom routing: while dragging with Route, move to an intermediate position and press **G** to add up to 3 waypoints; **Backspace** removes the last one. Release at the matching clip to commit. An invalid drop resets that cable's route. The final guide is still required. This is not an unrestricted physical rope solver; no collision or cable-length simulation is implemented.
- Six original SVG tool icons and selected button styles. Before/after comparison also restores unpowered lighting in the before view.
- Smoke test expanded to check waypoint duplication, undo, persistence, and comparison. Capture script and CI steps added to produce nine actual Godot screenshots (title and four before/after pairs). Run locally with a graphical session: `godot --path . --script res://tests/capture.gd`. Output is in `captures/`.
- Validation in the authoring environment is static only; Godot unavailable and GitHub download DNS failed. Neither smoke test nor capture script has been executed here. No actual visual quality claims or Steam readiness implied. GitHub repository has not been created/pushed.

## v0.6 Precision Routing
- Eight jobs, six tools, bilingual UI and existing save format retained. Added eight routing waypoints (G), undo (Backspace), depth adjustment (Q/E) and cancel (Esc), with a live cable-length percentage. Matching final clips remain mandatory.
- Routes are subdivided and checked against selected component AABBs. The constraint solver lifts intermediate samples over the component, keeps both ports fixed, checks inflated segment intersections and rejects impossible routes. Both loose and seated plug paths must pass the length/contact checks. Invalid drops and cancel restore the last committed route. Initial messy cable poses remain authored curves; no continuous rope-to-rope contact, knots, self-contact or true slack simulation. Depth controls are for waypoints and the current drag position, not unrestricted 3D physics.
- Original procedural woven sleeve texture, longitudinal cable UVs, GPU/SSD trim, desk speakers and updated cool blue UI palette. No external purchased or licensed models.
- New `tests/constraints.gd` plus rollback assertions in `tests/smoke.gd`; CI runs both and captures actual engine screenshots. Run with Godot 4.4.1 using `godot --headless --path . --script res://tests/constraints.gd`. Godot unavailable in the authoring environment; engine tests and captures have not run. No GitHub push or Steam export.

## v0.7 Physics Workshop
- Godot 4.4.1 Jolt backend with static collision shapes for components and Jolt ray queries for swept particles.
- Custom XPBD distance and two-hop bend constraints, Verlet integration at 60 Hz, a free disconnected plug, drag pin with reach limit, approximate particle/segment contact and damping.
- Fixed routes and existing eight job objectives remain intact. Guide snapping still commits a validated geometric route rather than a fully simulated bundled rope. Waypoints affect committed routes, not persistent physics pins. Cable-cable contacts use previous-tick snapshots; they are not a fully coupled knot solver.
- Existing procedural visuals are retained; no concept art assets are represented as implemented.
- New `tests/rope.gd` checks gravity, pins, stretch and component contacts. Existing tests and engine screenshot workflow target Godot 4.4.1. Runtime results are pending.

## v0.8 Visual Workshop
- Original walnut, brushed metal, powder coat, and abstract mountain wallpaper textures (PNG); textured workshop environment with pegboard, shelves, lamp, and storage boxes. New curved fan meshes and RGB ring, board traces and chip details. All eight jobs remain; the scenery is decorative and does not introduce new cable obstacles.
- F toggles perspective close-work / orthographic overview; middle-mouse drag pans, wheel zooms in both modes; right-drag orbits. These are orbit-based work cameras, **not** a walking first-person controller or hand rig. Existing guide and routing behavior remains unchanged.
- Warm neutral UI palette, warm key and cool fill lighting; completed desk displays use an original wallpaper and restore the off material in before/after mode. Procedural models remain, not photorealistic imported assets or the concept-art image.
- Existing Jolt/XPBD scripts unchanged. `tests/visual.gd` checks all eight art layers, camera toggles, zoom and screen materials. `tests/capture.gd` requests 13 real engine screenshots (title and four overview/close/after triples). CI must run before release.
- Validation: ZIP integrity, resource paths, original physics files and workflow/test presence can be checked statically. Godot is not installed and GitHub DNS resolution is unavailable in the authoring container; no actual engine runs, screenshots, FPS or GitHub PR are claimed. Use `python tools/import_to_github.py` with authenticated Git/gh from a connected machine to prepare a separate replacement branch after confirming the RC76 archive exists.
