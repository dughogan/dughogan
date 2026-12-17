# Starlet: wall jewelry organiser for Emma

![front](render_front.png)

A simple arch, like an arch mirror. It's 120 × 210 mm and stands about 4 cm off the wall at the hooks.

| Section | What it does |
|---|---|
| **Earring panel** | 204 holes on a 7 mm grid, filling the whole arch. **Clicks on, pulls off**: put studs and backs on in your hand or on a table, then press it back on. When it's hung, there's a 10 mm gap behind it for the backs. |
| **Necklace pegs** | Top row of 5 longer pegs. |
| **Bracelet pegs** | Lower row of 4 shorter pegs. |
| **Tray** | Full width of the board and flush with its bottom edge, so its outline continues the board's. Lifts off. Holds spare studs and rings, with "Emma" engraved on the front. |

![panel off](render_panel_off.png)

## Using it
- **Earring panel:** put a finger in the scoop at the bottom of the arch and pull the panel firmly toward you. It unclips. To put it back, line up the 4 pegs on the back with the holes in the board and press until you hear both bottom corners click.
- **How it stays put:** shoulders around the 4 pegs rest on the board, so the panel can't be pushed in too far. The pegs keep it from sliding sideways. Two small spring arms cut into the bottom edge of the panel each have a bump that snaps into a groove in the frame. That's what holds it on. The arms and bumps print flat with the panel, so there are no extra parts.
- **Tray:** lift it about 7 mm and pull it off. To put it back, hang it on the two posts and let it drop.
- **On the wall:** print the hanging guide (`starlet_hanging_guide.stl`, about 10 minutes). It's the same shape as the top of the board.
  1. Hold the guide on the wall where you want the top of the board. Put a level on its straight bottom edge.
  2. Mark through the two holes with a pencil. Those are the screw spots (30 mm apart).
  3. Drive two #6 / 3.5 mm screws into the marks (use anchors in drywall).
  4. Slide the fork on the side of the guide under each screw head. Tighten the screw until the head just touches the fork, then pull the fork out. The heads now stand 3 mm off the wall, which is what the keyholes need.
  5. Put the board over the screws (the holes on the back have funnels, so you can find them by feel) and slide it down about 7 mm. It ends up exactly where the guide was.

## Printing: 3 parts, no supports
| Part | File | Orientation | Colour idea |
|---|---|---|---|
| Frame | `starlet_frame.stl` | flat back on the bed, as exported | pastel glow |
| Earring panel | `starlet_panel.stl` | front face down, pegs up, as exported | duochrome |
| Hanging guide | `starlet_hanging_guide.stl` | flat, as exported | any (not on display) |
| Tray | `starlet_tray.stl` | upright, open top, as exported (the bottom corners are 45° chamfers, so no supports) | duochrome |

- 0.2 mm layers, 3–4 walls, 15 % infill, **supports OFF**.
- The frame is 210 mm tall, so it needs a 220 mm or larger bed.
- **Click too weak** (the panel falls off): raise `catch_out` (1.0 → 1.2) or `arm_h` (2.4 → 2.8).
- **Click too stiff** (the panel is hard to take off): lower `catch_out` (to 0.8) or `arm_h` (to 2.0).
- Both of these change only the panel, so reprint just the panel. The pegs have light crush ribs (`rib`, 0.2 mm) that locate the panel; they don't hold it.
- Print the panel with at least 3 perimeters so the spring arms are solid plastic. PETG or PLA both work; PETG survives more on/off cycles.

## Customising (`starlet.scad`, OpenSCAD)
- `name` and `name_font` set the engraving on the tray. Poppins Medium is included (SIL Open Font License).
- `neck_n`, `neck_L`, `brac_n` and `brac_L` set the number and length of the pegs.
- `pitch` sets the earring hole spacing (smaller means more holes).
- `tray_dp` and `tray_ht` set the tray's depth and height.
- `tools/render_blender.py` makes the preview renders.
