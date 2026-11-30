# RC57 standalone 3D visual reboot

The approved concept is the visual target, not a shipped screenshot. This independent Godot 3D project replaces the legacy renderer and UI architecture. Launch with `godot --path reboot`. It has real editable 3D geometry, paid placement, contracts, daily revenue, hiring, upgrades, basic expansion and rank grants. Title showroom is separate from the new company. Screenshots are generated from the running project in CI, not from concept art.

This is a first interactive prototype, not a 1:1 recreation: models use procedural primitives and simple materials, UI lacks custom icon illustrations and visual effects, rooms are decorative, saves/Continue are not implemented, and the original game modes and complete catalog are not ported yet. The original project remains available for comparison; release packaging is intentionally disabled. Do not treat this as ready for launch.

## RC58 integrated premium pass
20 equipment types with five paid levels, category shop with live price/detail panel, JSON save and Continue, paid furnishings, original sound cues, transparent window materials, textured surfaces, mechanical fan geometry and expanded cutaway architecture. Existing capture workflow produces seven real engine screenshots. These are procedural models and shared family illustrations, not 100 unique bespoke meshes; music, advanced animations, full economic depth, localization and professional art production remain unfinished. No release packaging. Visual acceptance is based on actual screenshots, not commit count.

## RC69 Blender art pipeline (first production pass)
Run `blender --background --python-exit-code 1 --python reboot/tools/bake_art.py -- reboot/assets/baked` from the repository root, then import `reboot` in Godot. Generated GLBs and transparent PNGs are CI artifacts, not checked in. Without them the local dev build uses the older equipment meshes and SVG dock icons. The capture job requires all baked assets and verifies imported models are instantiated. This pass covers equipment and dock icons; building shells, animated staff and city assets are still existing assets. The legacy root project is not replaced or packaged.

## Casual art direction pass
Bright toy-like campus, cyan and cream HUD, orange primary actions, bolder labels, gold-selected shop tiles, colorful landscape and rounded equipment shells. First implementation pass; not pixel-exact recreation of mockups. Simulation and save logic unchanged.

### Casual silhouette and skin pass
The art job now bakes rounded vehicle, tree and fascia props, crops product icon alpha margins and generates nine-slice gradient UI skins. These are generated artifacts. The reference remains the approved casual mockup; exact visual parity is not claimed.

## RC70 production art modules
Thirteen original Blender GLB modules: rounded entrance, swept curved glazing, solar roof, blossom, cloud fountain, bench, flower planter, street lamp, sofa, monitor, mascot, and two full-body character prototypes. The world loads the first eleven where applicable; staff walking rigs remain the existing animated Godot models with updated colors/proportions, while the full-body Blender character art is used in the staff dock and is not yet a skeletal animated runtime replacement. CI produces 39 individual PNG renders and a contact sheet and checks asset import/instantiation. The art is scripted original 3D geometry, not hand-sculpted final studio art. Exact mockup parity still requires visual review.

## RC71 — curved campus and articulated staff
Four building sizes (6/8/10/12) each use a continuous curved GLB shell and independent removable roof. Duplicate legacy wall/roof builders are bypassed when the generated assets exist. Four imported staff roles use named articulated GLB transform joints and runtime walk/inspection poses; this is rigid-part articulation, not a skinned armature or ten finished work animations. Existing staff count, grid, economy and save schema are retained. CI validates the eight campus files and four staff hierarchies, instantiation and actual joint motion, plus a staff close-up. Rendering remains Compatibility for this pass. No release packaging.

## RC72 character sculpt iteration
A dedicated staff geometry source replaces the former sphere-based character. Continuous subdivided face and torso profiles, separate eyes and blinking, hairstyle, tailored clothing, costume details and role-specific tools. Four GLBs use hierarchical rigid-part head, eye, shoulder, elbow, hip and knee pivots. Runtime walk, idle, inspection, low-health repair gesture and profit celebration poses are visual only; repair gestures do not change business health. A staff roster and native 640 px studio renders are added. Still a procedural art pipeline rather than manually sculpted/skinned studio assets; human visual acceptance is required. No release packaging.

## RC73 one-character pilot
Facilities engineer only: voxel-welded continuous shirt, trousers, skin, hands, hair and helmet; smooth armature vertex weights; real GLB skin and five named keyframed clips. Simpler inset eyes, short neck, small smile. Godot AnimationPlayer drives the pilot and captures it alone. Other three roles remain RC72 placeholders until the pilot is visually accepted. This is still original scripted sculpture, not external artist-authored art; quality is unverified until renders are reviewed. No release packaging.

## RC74 painted diorama pilot
Original engineer now uses tapered cross-section sleeves and trousers, polished continuous surfaces, smaller portrait proportions, painted facial expression and fabric grain in three embedded UV textures, matte costume and helmet, and a warmer balanced environment. GLB skin and five animation clips retained. Compatibility renderer remains the default for current CI/hardware; Forward+ AO/indirect lighting and DOF are deferred until separately benchmarked. Other staff, buildings, equipment and UI remain previous art. No automatic video or release packaging. Visual acceptance pending.

## RC75 diorama refinement and renderer comparison
Remove stale UV channels, project the thin smile directly onto the face, seat eyes against the sculpt, add restrained cloth folds and hair relief. Review the character on a physical shadow-catching stage. A separate optional Vulkan Forward+ capture uses filmic tone mapping, SSAO and SSIL; failure does not invalidate the main compatibility build. DOF and production renderer switch remain deferred. Gameplay, existing roles and automatic video policy unchanged. Actual visual acceptance remains pending.

## RC76 diorama world integration
Four original staff now use the same weighted skeleton pipeline, with role-specific skin/cloth colors, hairstyle, headset, badge, folio and uniform silhouettes. All export five named clips and painted face/fabric UVs. Existing building, equipment and production props receive a cohesive matte paint palette; three rack models gain mounting rails/feet/tags; welded tree crown and vehicle trim are added. Runtime floors/roads/grass use subdued colors and repeatable noise, UI baked skins and major panels move to ivory/slate/amber. Forward+ optional review adds four-role lineup; Compatibility remains default. Existing business logic and no-video policy preserved. This is a first integration pass, not a complete hand-authored environment rebuild; camera DOF and target GPU performance are deferred. Visual review pending.

## RC77 premium diorama
Compact HUD, two clear review-company aisles with facing rack banks, perimeter cooling/power, occupied-cell worker avoidance, shared ground contact textures, revised direct/fill lighting, world-aligned floor and grass textures, architectural skyline detailing, role-specific height/eyes/nose/fringe and replacement of old character props. P toggles optional Forward+ depth of field, F resets camera. Extra actual photo capture without HUD. Default Compatibility and business rules retained. No release packaging or gameplay videos. Visual acceptance and hardware performance still pending; not a full navigation/pathfinding redesign.

## RC78 reference-led casual presentation rebuild
User-supplied bright blue rounded casual campus concept. Rebuilt integrated top HUD with icon-first status chips, action glyphs, glossy outer frame, enlarged six-icon dock, paired staff portrait, framed company journey and opportunity. New rack enclosure/crown/status geometry, blue cloud entrance, rounded campus bands, lush foreground and brighter materials. Existing business.gd, save schema, commands and grid preserved. Visual acceptance pending; not an exact reconstruction of generated concept art. No video or release packaging.

## RC79 sculpted casual fidelity pass
New rounded equipment bodies, raised visible status bars and top vents, side/rear details, 3D dock and mascot imagery, glass office icon and layered opportunity render. Larger skinned staff with sculpt-following iris/pupil, safety trim and white hardhats; forward review poses use actual existing employees. Layered clustered foliage, flowering trees, fountain streams and planted foreground; remove duplicate legacy facade, disable transparent glazing shadow casts, revise lighting and reduce noise. Business rules and save schema unchanged. Visual quality and hardware performance pending; no packaging or videos.
