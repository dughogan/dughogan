# Starlet: wall jewelry frame

An Old-Hollywood vanity arch: 110 × 165 mm, standing 19 mm off the wall.

- **Earrings:** 4 removable slats with 11 holes each (44 spots). Lift a slat out, put the studs and backs on in your hand, and drop it back in. Each slat also has a 10 mm gap behind it for quick changes, and fish hooks hang through the holes.
- **Necklaces:** 4 "vanity bulbs" along the open bottom, so chains hang straight down with nothing in the way.
- **Crown panel:** optional raised name, such as `name = "Emmy";`.
- **Mounting:** 2 keyholes on the back for #6 / 3.5 mm screws. Leave the screw heads about 3 mm out from the wall, hang the frame on them, and slide it down. It lifts off the wall in one motion.

## Using the slats
- **Take out:** lift the slat about 7 mm, then pull it toward you.
- **Put back:** push the slat's ends into the raised openings, then let it drop down. The frame's lip holds it in place.

## Printing: no supports, no assembly beyond dropping in the slats
| Part | File | Colour idea |
|---|---|---|
| Frame | `starlet_frame.stl`, flat back on the bed as exported | glow-in-the-dark pastel |
| Slats ×4 | `starlet_slats.stl`, flat as exported | duochrome |

- 0.2 mm layers, 3–4 walls, 15 % infill, **supports OFF**.
- The only bridges are short spans of 5–9 mm (the slat locking pockets and keyhole pockets). The bulbs have 45° undersides.
- If the slats are too tight or too loose, change `cl` in the .scad file (0.3 mm by default) and reprint only the frame.

## Customising (`starlet.scad`, OpenSCAD)
- `name` sets the name on the crown. `n_bulbs` and `bulb_dx` set the number and spacing of bulbs.
- `slat_ys` sets the number and height of the slats. `hole_dx` sets the hole spacing. `slat_z` sets the gap behind the slats.
