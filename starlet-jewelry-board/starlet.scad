// STARLET: wall jewelry board, Old-Hollywood vanity arch
// ONE PIECE. Prints face-up exactly as exported: no supports, no assembly.
// Two-tone with a single filament change at z = T (see README):
// the board prints in colour 1; the bulbs, pinstripe and name print in colour 2.
// Units: mm. z=0 is the wall side (on the bed); the front face is at z=T.

/* [Size] */
W        = 110;   // overall width
H        = 150;   // overall height (top of arch)
r_bot    = 18;    // bottom corner radius
T        = 10;    // board thickness (colour change happens here)
r_edge   = 3;     // rounded front edge
chamfer  = 0.6;   // bed-side chamfer (prevents elephant's foot)

/* [Earrings] */
hole_d   = 2.4;   // stud & hook holes
hole_dx  = 10;    // spacing along a row
row_dy   = 9;     // row spacing
field_inset = 12; // keep holes this far inside the outline
field_y0 = 64;    // lowest row
chan_h   = 6;     // hidden channel behind each row for earring backs
chan_d   = 7;     // channel depth from wall (max post length about chan_d + 3)

/* [Necklace bulbs] */
n_bulbs  = 5;
bulb_dx  = 20;
bulb_y   = 22;
stem_d   = 8;
stem_l   = 8;     // usable hanging length
globe_d  = 12;

/* [Accents (colour 2)] */
accent_h  = 0.6;  // raised height of pinstripe & name
pinstripe = true;
name      = "";   // e.g. "Mia": raised script above the bulbs
name_font = "Liberation Serif:style=Bold Italic";
name_size = 10;

/* [Mounting] */
key_x    = 28;
key_y    = 44;
screw_head  = 8.6;   // #6 / 3.5 mm pan or wafer head
screw_shank = 4.4;
slot_len    = 7;

$fn = 64;

// ---------- 2D ----------
module outline(o=0) {
  offset(r=o) hull() {
    translate([0, H - W/2]) circle(d=W, $fn=160);
    for (s=[-1,1]) translate([s*(W/2 - r_bot), r_bot]) circle(r=r_bot);
  }
}

// ---------- board ----------
module body() {
  steps = 10;
  hull() {
    linear_extrude(0.01) outline(-chamfer);
    translate([0,0,chamfer]) linear_extrude(T - r_edge - chamfer) outline(0);
    for (i=[0:steps]) let(a = 90*i/steps)
      translate([0,0,T - r_edge + r_edge*sin(a)])
        linear_extrude(0.01) outline(-(r_edge - r_edge*cos(a)));
  }
}

function inside(x,y,m) =
  (y >= field_y0) &&
  ((y > H - W/2) ? (norm([x, y-(H-W/2)]) <= W/2 - m) : (abs(x) <= W/2 - m));

function row_xs(r) = [for (c=[-12:12]) let(x = c*hole_dx + ((r%2) ? hole_dx/2 : 0))
                      if (inside(x, field_y0 + r*row_dy, field_inset + hole_d/2)) x];

module earrings() {
  for (r=[0:12]) let(y = field_y0 + r*row_dy, xs = row_xs(r)) if (len(xs) >= 3) {
    // holes through the front skin
    for (x=xs) translate([x, y, -1]) cylinder(d=hole_d, h=T+2, $fn=24);
    // channel behind the row, open to the wall (prints as a short bridge)
    translate([0, y, -1]) hull() for (x=[min(xs), max(xs)])
      translate([x, 0, 0]) cylinder(d=chan_h, h=chan_d + 1);
  }
}

module keyholes() {
  for (s=[-1,1]) translate([s*key_x, key_y, 0]) {
    // screw head enters here, then the board drops onto the shank slot
    translate([0,0,-1]) cylinder(d=screw_head, h=1 + 1.8 + 3.2);
    translate([0,0,-1]) hull() { cylinder(d=screw_shank, h=1 + 1.8);
                                 translate([0,slot_len,0]) cylinder(d=screw_shank, h=1 + 1.8); }
    translate([0,0,1.8]) hull() { cylinder(d=screw_head, h=3.2);
                                  translate([0,slot_len,0]) cylinder(d=screw_head, h=3.2); }
  }
}

module board() difference() { body(); earrings(); keyholes(); }

// ---------- colour-2 parts (everything above z = T) ----------
module bulb() {
  rs = stem_d/2; rg = globe_d/2; L = stem_l;
  // root flare -> stem -> 45deg cone -> rounded cap.  All overhangs <= 45deg.
  pts = concat(
    [[0,-0.5],[rs+1.5,-0.5],[rs+1.5,0],[rs,1.5],[rs,L],[rg,L+(rg-rs)]],
    [for (i=[0:12]) let(a=90*i/12) [rg*cos(a), L+(rg-rs)+rg*sin(a)]]
  );
  rotate_extrude($fn=64) polygon(pts);
}

function bulb_xs() = [for (i=[0:n_bulbs-1]) (i - (n_bulbs-1)/2) * bulb_dx];

module accents() {
  for (x=bulb_xs()) translate([x, bulb_y, T]) bulb();
  if (pinstripe) translate([0,0,T-0.5]) linear_extrude(accent_h + 0.5)
    difference() { outline(-5.5); outline(-6.9); }
  if (name != "") translate([0, key_y + 4, T-0.5]) linear_extrude(accent_h + 0.5)
    text(name, size=name_size, font=name_font, halign="center", valign="center");
}

board();
accents();
