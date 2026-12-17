# Starlet: wall jewelry board

Old-Hollywood vanity arch. Mounts flat to the wall: 110 × 150 mm, 11 mm deep, and the bulbs stick out about 21 mm more.

- **Earrings:** 70 staggered 2.2 mm holes in the arch fit studs and hooks. The 8 mm gap behind the plate leaves room for earring backs.
- **Necklaces:** 5 "vanity bulb" pegs along the bottom, so necklaces hang below the board instead of over the earrings.
- **Mounting:** 2 hidden keyholes for #6 / 3.5 mm screws (pan or wafer head). Leave the screw head about 4 mm out from the wall, hang the board on it, and slide it down.

## Printing
| Part | File | Orientation | Filament idea |
|---|---|---|---|
| Plate | `starlet_plate.stl` | as exported (front face down) | glow-in-the-dark pastel |
| Bulbs ×5 | `starlet_pegs_x5.stl` | as exported (peg end down) | duochrome / silk |

- 0.2 mm layers, 3 walls, 15–20 % infill. No supports needed for either part.
- A textured PEI plate gives the front a nice sheen. Smooth PEI gives it a glassy look.
- The bulbs press-fit with crush ribs. If one is loose, add a drop of CA glue, or change `fit` in the .scad and reprint.

## Customising (`starlet.scad`, OpenSCAD)
- `name = "Mia";` engraves a name in script above the bulbs.
- `W`, `H` set the overall size. `n_bulbs`, `bulb_dx` set the number and spacing of bulbs.
- `hole_dx` sets the earring-hole spacing.
