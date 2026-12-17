# Starlet: wall jewelry organiser for Emma

![front](render_front.png)

A simple arch, like an arch mirror. It's 120 × 210 mm and stands about 4 cm off the wall at the hooks.

| Section | What it does |
|---|---|
| **Earring panel** | 206 holes on a 7 mm grid, filling the whole arch. **Pulls straight off**: put studs and backs on in your hand or on a table, then press it back on. When it's hung, there's a 10 mm gap behind it for the backs. |
| **Necklace pegs** | Top row of 5 longer pegs. |
| **Bracelet pegs** | Lower row of 4 shorter pegs. |
| **Tray** | Lifts off. Holds spare studs and rings, with "Emma" engraved on the front. |

![panel off](render_panel_off.png)

## Using it
- **Earring panel:** put a finger in the scoop at the bottom of the arch and pull the panel straight toward you. To put it back, line up the 4 pegs on the back with the holes in the board and press.
- **Tray:** lift it about 7 mm and pull it off. To put it back, hang it on the two posts and let it drop.
- **On the wall:** use 2 × #6 / 3.5 mm screws with the heads about 3 mm out from the wall (they sit behind the earring panel). Hang the frame on them and slide it down.

## Printing: 3 parts, no supports
| Part | File | Orientation | Colour idea |
|---|---|---|---|
| Frame | `starlet_frame.stl` | flat back on the bed, as exported | pastel glow |
| Earring panel | `starlet_panel.stl` | front face down, pegs up, as exported | duochrome |
| Tray | `starlet_tray.stl` | upright, open top, as exported | duochrome |

- 0.2 mm layers, 3–4 walls, 15 % infill, **supports OFF**.
- The frame is 210 mm tall, so it needs a 220 mm or larger bed.
- The panel pegs have small crush ribs. If the panel is too loose or too tight, change `rib` in `starlet.scad` (0.35 mm by default) and reprint only the panel.

## Customising (`starlet.scad`, OpenSCAD)
- `name` and `name_font` set the engraving on the tray. Poppins Medium is included (SIL Open Font License).
- `neck_n`, `neck_L`, `brac_n` and `brac_L` set the number and length of the pegs.
- `pitch` sets the earring hole spacing (smaller means more holes).
- `tray_dp` and `tray_ht` set the tray's depth and height.
- `tools/render_blender.py` makes the preview renders.
