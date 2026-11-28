# Third-party assets

| Asset | Source | License | Changes |
|---|---|---|---|
| Lucide server, database, network, shield, hard-drive, users SVG icons | https://github.com/lucide-icons/lucide/tree/main/icons | ISC; Feather-derived icons MIT | Fixed stroke color for Godot SVG import |

The upstream copyright and permission notices are preserved in assets/lucide/LICENSE. The Windows artifact includes these notices.

The isometric facility floor, rack geometry, LED indicators and traffic animation are original procedural drawings in src/construction_map.gd. No paid assets are used. Kenney model packs are not yet imported; their selection is a future art task.

## Controls
- Select equipment in the bottom shop, then click an empty floor tile to purchase and place.
- MOVE: click the floor tile containing a rack, then an empty tile.
- EXPAND: buy one extra row and column (maximum 8 by 8).
- Mouse wheel: zoom; middle drag: pan; right-click: cancel tool.
- Existing v0.1 saves migrate automatically to the new layout.

## v0.3 art
Original procedural room walls, windows, plants, miniature equipment, chibi staff and incident bubbles supplement the free Lucide SVG icons. Staff walking is ambient decoration; hired security engineers retain their existing economic effects. No paid or unlicensed external assets are included. The generated concept artwork is a visual target, not an in-game texture or screenshot.

## v0.4 art polish
`assets/art/equipment.svg` contains eight original vector illustrations: compute rack, database, cache, network, firewall, DDoS guard, backup and engineer. `assets/art/mascot.svg` is an original cat engineer mascot. These are created for this project without paid assets and are not copied from the earlier concept illustration. Lucide icons and notices remain included. No external font or third-party 3D model has been added. The facility uses 2.5D sprites, not a 3D engine scene.

## v0.5 living facility
Original procedural door, wall cooler, monitor, lights, desk and sleeping cat decorations are drawn outside or along the build grid. They are decorative, not functional cooling or management equipment. The music loop and four game sound effects are original synthesized PCM generated in `src/cozy_audio.gd`, without samples or third-party compositions. Existing Lucide notices remain included. No paid assets, third-party font or external 3D model is introduced in this iteration.

## v0.6 infrastructure
The six original SVG illustrations in assets/art/infrastructure.svg depict router, switch, load balancer, UPS, generator and cooler. No purchased or additional external assets. Use CABLE to select two network devices, and repeat the same pair to remove a link. MOVE preserves attached cables. The HEAT view displays the facility-wide thermal state, not individual rack temperatures. Core / Security / Utilities tabs organize the build shop. Legacy saves are automatically wired on first load. Router, switch and load balancer currently act as forwarding nodes; detailed per-port limits and load-balancing algorithms are future work. UPS contributes a simplified outage power budget, not a battery discharge simulation.

## v0.7 Data Center Tycoon
The game is now named Data Center Tycoon (Korean title: 데이터센터 타이쿤). The original three IDS, IPS and SIEM illustrations in assets/art/cyber.svg are free project-created artwork. Existing SVG shadows use explicit opacity for compatibility. SOC is a simplified fictional gameplay model, not real cybersecurity tooling. The SOC tab shows incident stage, detection and compromised devices; use its paid mitigation, containment and restore actions, or ISOLATE on the map. Existing firewall equipment includes WAF. Save v4 adds incident response state and migrates older schemas. A previous save is copied from the old application directory when the new save is absent. No paid assets or external models added.

## v0.8 Studio & Staff
Original 2.5D vector artwork in assets/art/studio_equipment.svg is a unified 1280 x 1024 atlas (256px cells) for all 17 equipment types. No paid assets or external 3D models. Existing artwork is retained. Team tab hires, assigns and dismisses up to eight workers; Operations reduces facility-wide wear, Security enables paid daily auto-response, and Research advances one technology project at a time. Lab upgrades compute, power efficiency and cooling up to L3. Worker sprites use role colors and names on available walkable routes, rather than full individual pathfinding. The coffee corner is decorative. Save schema v5 preserves v1–v4 compatibility. UI is still English; full localization, detailed room building, individual rack maintenance and dedicated working animations are future work.

## v0.9 Growth & Release
Original campus key art (assets/art/campus_brand.svg) and procedural room furniture retain the 2.5D isometric style. Room painting designates Server, SOC, Office, and Break zones within the shared 5x5–12x12 floor. Three empty tiles of a matching zone give one staff-role bonus when that role is staffed; this is not independent room construction or staff pathfinding. Seven claim-once missions and six state-based tutorial steps persist in schema v6. Autosave occurs every third game day in a separate file with one previous backup; manual saves remain separate. Language preference and autosave toggle persist in settings.cfg. English, Korean, Japanese, and Simplified Chinese catalogs cover primary menus, HUD, tutorial, missions, staff and room tools, with English fallback for remaining logs and strings. Fonts use installed system fonts, with Noto CJK installed only on CI; Windows CJK display requires manual verification. No paid assets or third-party bundled fonts added. CI captures 11 scenarios including three CJK locales. Commercial visual quality, complete localization, Steam packaging and manual Windows testing remain release gates.

## v1.0 RC1
The original 2.5D artwork remains in use. Dark game UI, procedural rack lighting, tile shading and illustrative staff tablet work poses were added. No external or paid assets added. Existing Lucide notices apply. System fonts are used for CJK languages; manual Windows verification remains required.

## v1.0 RC2 — Studio Edition
The 1920x1536 original SVG atlas assets/art/rc2_equipment.svg replaces the prior 17-equipment atlas with 384px cells. Original toolbar icons are in assets/art/rc2_toolbar.svg. Cutaway partitions, door thresholds, floor detail and varied staff skin/hair and role apparel are procedural. No paid assets or external artwork introduced. Rooms are paid 2x2-or-larger rectangles within the existing facility, with visual walls and occupancy validation. Open floor zones remain available; room demolition removes the partitions and zoning without destroying racks. Staff navigation still uses illustrative routes, not doorway-aware pathfinding. Stats store up to 90 days of actual operating revenue, expenses, profit, closing cash, traffic and uptime. Capital purchases and mission payouts are excluded from operating profit. Save v8 reads previous saves; earlier saves begin with empty history and no constructed rooms. CI requires 14 captures. Commercial quality, manual Windows testing and Steam review remain unverified.

## v1.0 RC3 — Immersion Edition
Original six 384px interior sprites (assets/art/rc3_interior.svg) add office workstation, dual-monitor SOC desk, sofa, vending machine, coffee table and plant. Furnishing layouts are generated with circulation aisles. No purchased assets. Device turn toggles the two visible isometric front directions using a mirrored sprite, not a four-direction 3D rotation, and preserves cable endpoints; save schema v9 stores orientations. Employee visual routes use breadth-first search, exclude occupied equipment/furniture tiles, and cross room boundaries only at doors. Unreachable destinations leave workers waiting. Movement is visual; task productivity remains the day-based simulation, and staff do not yet avoid one another. Original synthesized fan ambience is a four-second loop with load-dependent pitch and separate volume. Actual sound quality requires listening on a playable build. CI includes 15 real captures. Commercial art quality and Windows playtesting remain unverified.

## v1.0 RC4 — City Campus
New original SVG assets rc4_city.svg and rc4_logo.svg supply layered city art and path-based wordmark. Existing original equipment and interior assets remain. Procedural landscaped campus lot, building facade, roof equipment and two lighting looks are rendered in the existing 2.5D view. Automatic lighting uses every fourth game day as night; manual daylight and night overrides are visual only. Workers use fixed-step tile/edge reservations and doorway-aware BFS, wait/yield at congestion, and have distinct spawn and destination cells. Tile collisions and swaps are blocked; screen-space sprite overlap, navigation starvation in crowded layouts and exact task productivity integration are not guaranteed. Equipment sales return 60% of purchase price, clear links and orientation/isolation state, and reject infected devices. Schema v9 remains compatible. Incident rings and recovery banner are visual only. New left tool rail, palette and equipment inspector are original UI. CI requires 18 actual captures. Manual playtesting and professional commercial art quality assessment remain outstanding. No paid assets.
