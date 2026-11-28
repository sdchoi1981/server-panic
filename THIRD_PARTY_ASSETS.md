# Third-party assets

| Asset | Source | License | Changes |
|---|---|---|---|
| Lucide server, database, network, shield, hard-drive, users SVG icons | https://github.com/lucide-icons/lucide/tree/main/icons | ISC; Feather-derived icons MIT | Fixed stroke color for Godot SVG import |

The upstream copyright and permission notices are preserved in assets/lucide/LICENSE. The Windows artifact includes these notices.

The isometric facility floor, rack geometry, LED indicators and traffic animation are original procedural drawings in src/construction_map.gd. No paid assets are used. Kenney model packs are not yet imported; their selection is a future art task.

## Controls
- Select equipment in the left panel, then click an empty floor tile to purchase and place.
- MOVE: click the floor tile containing a rack, then an empty tile.
- EXPAND: buy one extra row and column (maximum 8 by 8).
- Mouse wheel: zoom; middle drag: pan; right-click: cancel tool.
- Existing v0.1 saves migrate automatically to the new layout.
