# Starlet: wall jewelry organiser for Emma

An Old-Hollywood vanity arch: 120 × 200 mm. The board is 7 mm thick, and the hooks reach about 40 mm off the wall.

| Section | What it does |
|---|---|
| **EMMA** | Raised upright marquee letters on the crown (no script). |
| **Earring panel** | ~100 holes on a 7 mm grid, so pairs sit side by side. **Lifts off**: put studs and backs on in your hand or on a table, then drop it back in. When it's hung, there's a 10 mm gap behind it for the backs. |
| **Necklace hooks** | Top row of 5 long hooks. Necklaces hang in front of everything below them. |
| **Bracelet hooks** | Lower row of 4 shorter hooks. |
| **Tray** | Lifts off. Holds spare studs, rings and anything that doesn't fit elsewhere. |

## Using it
- **Earring panel:** hold the little handle, lift the panel about 7 mm, and pull it toward you. To put it back, push it in at the top and let it drop; the frame's lip locks it.
- **Tray:** lift it about 7 mm and pull it off. To put it back, hang it on the two posts and let it drop.
- **On the wall:** use 2 × #6 / 3.5 mm screws with the heads about 3 mm out from the wall. Hang the board on them and slide it down.

## Printing: 3 parts, no supports
| Part | File | Orientation | Colour idea |
|---|---|---|---|
| Frame | `starlet_frame.stl` | flat back on the bed, as exported | pastel glow, with an optional filament swap (below) |
| Earring panel | `starlet_panel.stl` | flat, as exported | duochrome |
| Tray | `starlet_tray.stl` | upright, open top, as exported | duochrome |

- 0.2 mm layers, 4 walls (makes the hooks strong), 15 % infill, **supports OFF**.
- The frame is 200 mm tall, so it needs a 220 mm or larger bed.
- **Two-tone frame:** add a filament change at **z = 7.0 mm**. The board prints pastel, and EMMA, the window frame and the hooks print in the accent colour.
- Overhangs: the hooks have 45° upturned tips, and the tray posts have 45° heads. The only bridges are the short locking pockets and keyholes.
- If the panel is too tight or too loose, change `cl` in the .scad file (0.3 mm by default) and reprint the frame.

## Customising (`starlet.scad`, OpenSCAD)
- `name`, `name_font` and `name_size` set the name.
- `neck_n`, `neck_L`, `brac_n` and `brac_L` set the number and length of the hooks.
- `pitch` sets the earring hole spacing (smaller means more holes).
- `tray_dp` and `tray_ht` set the tray's depth and height.
