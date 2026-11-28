# Data Center Tycoon — 1.0 RC28 / Launch Candidate

Windows x64 release candidate, built using Godot 4.3. Extract the entire ZIP before launching DataCenterTycoon.exe. Verify SHA256SUMS.txt if desired. No installer required.

## Play
- Start a new company with Relaxed, Standard or Expert difficulty. Select a save slot in the menu.
- Advance days, purchase equipment, connect network devices, sign clients and manage power/cooling.
- Hire staff, build rectangular rooms or designate open floor zones, research upgrades, respond to simulated security incidents.
- Click an installed device with no active build tool to open the Device panel. Sell requires confirmation and returns 60% of purchase price; infected devices cannot be sold. Switch Exterior/Interior and Auto light/Daylight/Night in the view toolbar. Exterior view is inspection-only. Use the equipment shop collapse button to enlarge the map. RC5 uses native pixel artwork, nearest-neighbor filtering, and a 2:1 isometric grid; prior saves retain their equipment and rooms. Use Turn to switch the visible front face of installed equipment without changing network connections. Use Rooms to select two opposite corners, minimum 2x2; toggle walls or demolish a room. Use Stats for daily operating charts (7/30/90 days). Complete missions and the Cloud Champion objective. You can keep playing after victory.
- Mouse wheel zoom; middle drag pan; right-click cancel. Settings offers window sizes, fullscreen and separate music, effects and fan ambience volume sliders.
- Three independent save slots, with separate autosaves and previous-save backups. Slot 1 preserves old files. Do not delete original saves before testing migration.
- English, Korean, Japanese and Simplified Chinese interface; system fonts required. Some strings may fall back to English.

## Release gates (not yet verified)
- Manual Windows 10/11 testing, several resolutions, CJK fonts, sound, save recovery and full playthrough on all difficulties.
- Performance at 12x12 with maximum equipment; graphics readability and UX review.
- Translation review by native speakers, accessibility and balancing.
- Steamworks account/app ID, store capsule art, trailer, screenshots, pricing, depot setup, upload and review. No Steam credentials or SDK integration in this RC. No public release or Steam submission has occurred.
- Original vector art and procedural audio; Lucide license in package. No paid assets. The source retains 2.5D renderer, cutaway rooms and shared-floor zones, door-aware reserved-tile visual worker routing rather than individual task simulation.

## Package
Executable, screenshots, asset notices, README and executable SHA-256 checksum. This is a test release candidate, not a final commercial build.

## Pixel Edition art
Regenerate original art using `node tools/generate_pixel_assets.js` from the repository root. The concept images are not playable screenshots; the actual game is rendered from separate assets and simulation state. No gameplay model or save schema changes. The 20 actual capture scenarios include expanded campus and night exterior views. CI and manual playtest are release gates.

## Premium Pixel Edition
The Focus button hides the management sidebar and collapses the equipment shop; Exit focus restores the previous shop visibility. Selecting an installed device returns to management view for its details. The title shows a live rendered campus, not a static concept image. Regenerate RC6 art with `node tools/generate_premium_assets.js` from repository root. Existing simulation, navigation, sound, localization and v9 saved company format are retained. CI includes 21 actual captures, including the new night focus view. Visual comparison to the concept and manual Windows playtest are still required.

## RC7 Diorama Edition
City scenery, roads and cars have been removed from both title and gameplay. The facility stands on a small presentation plinth with a subdued day/night backdrop. Interior glass, floor cable trays, directional staff sprites, equipment trim and localized lighting emphasize the working facility. Focus mode remains available. New title/showcase demo uses real build, connection and hiring APIs; it is not the starting company and does not alter saved companies. Regenerate the new assets with `node tools/generate_diorama_assets.js`. Existing save, economy, navigation and audio remain unchanged. Automated captures: 23 (previous 21 plus DioramaDay and DioramaDetail). Build and visual validation required before declaring release readiness.

## RC8 Studio Edition
The isolated RC7 diorama remains. A narrower icon-first construction rail, compact equipment dock and two-column facility status rows make more room for the game view. Hover an icon for its localized label; shop cards retain names, counts and prices. Wheel zoom holds the world position beneath the cursor; plus/minus zoom about the viewport center. Reset returns to default framing. Updated rack panels, SOC displays, office details, night lighting and roof penthouse are visual enhancements. The existing game rules, v9 save format, worker navigation and audio are unchanged. Generate assets with `node tools/generate_rc8_assets.js` after RC6 assets exist. CI requires 25 actual game captures, including StudioDay and StudioNight, and a cursor-anchored zoom regression. Build and visual inspection are required before release.

## RC9 Architecture Edition
- Taller and thicker modular walls, glass entrance, raised roof parapets and existing studio diorama; no city, roads or vehicles.
- Parallel rack rows and larger 10×10 live showroom for title and new captures only. Existing saved layouts and the new-company starting layout are not rearranged. Rack IDs are derived from actual cell coordinates. Colored aisle indicators are visual hints, not physical thermal simulation.
- Overhead cable tray view follows actual network links. Toggle from the view bar; hidden automatically during construction, wiring, heat, movement and isolation modes. Floor links remain visible.
- Role-based animated work gestures face nearby real devices or furniture. Existing navigation and worker sprites are preserved. SOC displays use current uptime, traffic/capacity and power usage.
- Operations overview: capacity, power, cooling, availability, finance, payroll, contracts, research, incident and profit history. Existing detailed tabs remain accessible.
- Default camera fit reserves more vertical space for the taller architecture. Zoom can still intentionally crop for close inspection; reset fits the facility.
- CI requires 28 real captures including Architecture, ArchitectureExterior and Overview. New framing and overlay nonmutation tests supplement previous tests. Visual inspection and manual Windows testing are pending.

## RC10 Visual Master Edition
- Original double-resolution equipment (17 types), furniture (6 types), and 144 directional worker animation frames (3 roles × 4 variants × 6 frames × 2 directions); generated SVG pixel-style atlases, rasterized by Godot at import. Old atlases are retained.
- New structural roof sections and facade piers, continuous live SOC wall display, zone-specific floor tint and light, stronger contact/directional shadows, deduplicated ceiling tray segments and supports. Existing simulation remains authoritative; decorations do not affect pathfinding or cost.
- Night title presentation, framed HUD metrics, grouped live overview, larger camera framing. Existing saves, menu actions and localization retained.
- CI captures 32 PNG scenarios, including MasterDay, MasterNight, MasterClean (trays hidden), MasterDetail (zoom). Atlas, camera, simulation, navigation, save and overhead-mode checks remain required. Actual visual review and manual Windows playtest pending.

## RC11 Art Director Edition
- 16 original image-generated transparent raster sprites embedded as a cached PNG in src/rc11_art.gd: eight equipment categories, four furniture items, three SD staff roles and one illustrated glass facade panel. 512×512 runtime atlas, 128×128 cells. Other nine equipment types retain RC10 visuals; all simulation and save data retained. Staff uses single illustrated poses with mirrored facing, movement bob and work pulses, not new directional walk-cycle frames. RC10 directional frames remain a fallback.
- Illustrated furniture and SOC consoles retain live wall displays and status indicators. Cutaway walls remain geometry, with an image panel on the exterior. No changes to occupancy, room placement or navigation.
- Brighter title live diorama, reduced night tint, stronger local lights, rounded UI and gold title accent. Four added real runtime captures: ArtDay, ArtNight, ArtExterior, ArtOverview (36 total). CI and manual quality review pending.

## RC12 Steam Premium Edition
- Nine additional original equipment illustrations; all 17 device types have dedicated sprites. RC11 raster artwork remains for eight devices and furniture.
- 36 original worker frames (three roles, two views, six frames, mirrored for four directions), revised icon atlas, shop layout, keyboard focus, title branding and palette.
- Exterior campus apron, parking/vehicles, greenery, service equipment, roof fans and facade trim; SOC display and night light refinements; eased anchored zoom. Visual-only geometry; simulation, save and navigation are unchanged.
- Existing 36 screenshot scenarios retained; art showroom exercises additional equipment where placement is available. CI and manual Windows playtest must be verified before release.

## RC12 World Art Edition — raster pass
- Original generated 16-cell transparent PNG atlas (512×512 runtime): nine remaining devices, glass facade, roof HVAC, entrance, sofa, plant, workstation and sleeping mascot. Existing eight RC11 raster devices and SOC live displays are preserved.
- New atlas used by construction and shop equipment rendering, rooftop, exterior, selected office/break-room furniture and mascot. Existing directional staff SVG, floors, walls, UI skin and lighting remain the Steam Premium baseline for now. Simulation, save and navigation unchanged. CI and visual review pending.

## RC28 status
Development only. RC28 local achievements and demo mode are not Steam integration. Do not publish or package until the owner approves release gates in STEAM_LAUNCH.md. Historic sections above describe prior iterations, not current release readiness.
