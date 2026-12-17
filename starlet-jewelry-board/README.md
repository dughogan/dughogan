# Starlet: wall jewelry board

Old-Hollywood vanity arch that mounts flat to the wall. It's 110 × 150 mm and 10 mm thick, and the bulbs stick out 16 mm from the front.

- **Earrings:** 62 holes (2.4 mm) in the arch fit studs and hooks. A hidden channel behind each row leaves room for earring backs (posts up to about 10 mm).
- **Necklaces:** 5 "vanity bulb" pegs along the bottom, so necklaces hang below the board.
- **Mounting:** 2 keyholes on the back for #6 / 3.5 mm screws. Leave the screw heads about 3 mm out from the wall, hang the board on them, and slide it down.

## Printing: one part, no supports, no assembly
1. Load `starlet.stl` **exactly as it is** (flat back on the bed, bulbs pointing up).
2. Settings: 0.2 mm layers, 3–4 walls (4 makes the bulbs stronger), 15 % infill, **supports OFF**.
3. **Two-tone (optional):** add a filament change at **z = 10.0 mm**, the first layer above the flat front face.
   - Bambu Studio / OrcaSlicer: drag the layer slider to 10.0 mm, right-click, and choose *Add pause / Change filament*.
   - PrusaSlicer: click the "+" on the layer slider at 10.0 mm.
   - Everything below that is colour 1 (e.g. glow pastel). The bulbs and the pinstripe border print in colour 2 (e.g. duochrome).
4. Use a brim only if your bed is fussy; the board has a big flat footprint.

### Why it prints easily
- The back is flat on the bed, with a small chamfer to prevent elephant's foot.
- The earring channels and keyhole pockets are bridged by short spans of 6–9 mm.
- The bulbs have a flared base, a 45° slope under the cap and a domed top, so there are no overhangs past 45°.
- The rounded front edge is on top, where curves print cleanly.

## Customising (`starlet.scad`, OpenSCAD)
- `name = "Mia";` adds a raised script name above the bulbs, which prints in colour 2.
- `W`, `H` set the size. `n_bulbs` and `bulb_dx` set the number and spacing of bulbs. `hole_dx` and `row_dy` set the earring spacing.
- `pinstripe = false;` removes the border line.
