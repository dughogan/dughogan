// STARLET — wall jewelry board, Old-Hollywood vanity arch
// Units: mm.  Plate is modelled FRONT-FACE-DOWN (z=0 = front face), which is
// also the print orientation: smooth glossy front on the bed, no supports.
// Bulb pegs are a separate part: print in a contrasting filament (duochrome!)
// and press-fit into the sockets.

part = "plate";          // "plate" | "peg" | "pegs" | "assembly"

/* [Size] */
W        = 110;   // overall width
H        = 150;   // overall height (top of arch)
r_bot    = 18;    // bottom corner radius
t_front  = 3;     // front plate thickness
standoff = 8;     // gap behind plate (room for earring backs)
rim      = 3;     // back rim wall
r_edge   = 3;     // soft rounded front edge

/* [Earrings] */
hole_d   = 2.2;   // stud & hook holes
hole_dx  = 10;    // spacing
field_inset = 11; // keep holes this far inside the outline
field_y0 = 64;    // holes start above this height

/* [Necklace bulbs] */
n_bulbs  = 5;
bulb_dx  = 20;
bulb_y   = 22;
sock_d   = 6.0;   // socket in plate
fit      = 0.15;  // press-fit interference (raise if loose, lower if tight)
stem_d   = 8;
stem_l   = 9;     // usable hanging length
globe_d  = 12;

/* [Personalise] */
name      = "";        // engraved in the band above the bulbs, e.g. "Mia"
name_font = "Liberation Serif:style=Italic";
name_size = 9;

/* [Mounting] */
key_x    = 28;    // keyholes at +/- key_x
key_y    = 44;
screw_head = 8.6; // #6 / 3.5mm pan or wafer head
screw_shank = 4.4;

$fn = 64;
T = t_front + standoff;

// ---------- 2D ----------
module outline(o=0) {
  offset(r=o) hull() {
    translate([0, H - W/2]) circle(d=W, $fn=160);
    for (s=[-1,1]) translate([s*(W/2 - r_bot), r_bot]) circle(r=r_bot);
  }
}

// printable fillet: 45 deg chamfer that blends into a quarter-round
function inset(z) = max(r_edge - sqrt(max(0, r_edge*r_edge - (r_edge - z)*(r_edge - z))),
                        r_edge*(2 - sqrt(2)) - z, 0);

module body() {
  steps = 12;
  hull() {
    for (i=[0:steps]) let(z = r_edge*i/steps)
      translate([0,0,z]) linear_extrude(0.01) outline(-inset(z));
    translate([0,0,T-0.6]) linear_extrude(0.01) outline(0);
    translate([0,0,T-0.01]) linear_extrude(0.01) outline(-0.6); // tiny back chamfer
  }
}

function bulb_xs() = [for (i=[0:n_bulbs-1]) (i - (n_bulbs-1)/2) * bulb_dx];

// earring holes: staggered rows, only whole holes inside the arch
function inside(x,y,m) =
  (y >= field_y0) &&
  ((y > H - W/2) ? (norm([x, y-(H-W/2)]) <= W/2 - m) : (abs(x) <= W/2 - m));
module earring_holes() {
  dy = hole_dx * sqrt(3)/2;
  m = field_inset + hole_d/2;
  for (r=[0:30]) for (c=[-12:12]) {
    x = c*hole_dx + ((r%2) ? hole_dx/2 : 0);
    y = field_y0 + r*dy;
    if (inside(x,y,m)) translate([x, y, -1]) cylinder(d=hole_d, h=T*3, $fn=20);
  }
}

module plate() {
  difference() {
    union() {
      difference() {
        body();
        // hollow back
        translate([0,0,t_front]) linear_extrude(T) outline(-rim);
      }
      // bulb bosses
      for (x=bulb_xs()) translate([x, bulb_y, 0]) cylinder(d=sock_d+6, h=T);
      // keyhole bosses
      for (s=[-1,1]) translate([s*key_x, key_y, 0])
        hull() { cylinder(d=screw_head+6, h=T);
                 translate([0,7,0]) cylinder(d=screw_head+6, h=T); }
    }
    // bulb sockets (blind, stop 1.5mm short of the wall side)
    for (x=bulb_xs()) translate([x, bulb_y, -1]) cylinder(d=sock_d, h=T - 1.5 + 1);
    // keyholes, cut from the back: head pocket + upward slot
    for (s=[-1,1]) translate([s*key_x, key_y, 0]) {
      translate([0,0,t_front+0.8]) cylinder(d=screw_head, h=T);           // head entry
      translate([0,0,t_front+0.8]) hull() { cylinder(d=screw_head, h=standoff-2.6);
                                           translate([0,7,0]) cylinder(d=screw_head, h=standoff-2.6); }
      translate([0,0,T-1.8]) hull() { cylinder(d=screw_shank, h=5);
                                      translate([0,7,0]) cylinder(d=screw_shank, h=5); }
    }
    earring_holes();
    if (name != "") translate([0, key_y + 3.5, -1]) mirror([1,0,0])   // mirrored: we model front-down
      linear_extrude(1 + 0.6) text(name, size=name_size, font=name_font, halign="center", valign="center");
    // engraved Art-Deco pinstripe following the arch
    translate([0,0,-1]) linear_extrude(1 + 0.6) difference() {
      outline(-5.5); outline(-6.7);
    }
  }
}

// ---------- bulb peg (prints tenon-down, no supports) ----------
module peg() {
  tenon_d = sock_d + fit;
  tenon_l = T - 2;
  // tenon with chamfered tip and 3 crush ribs
  cylinder(d1=tenon_d-1, d2=tenon_d, h=0.8);
  translate([0,0,0.8]) cylinder(d=tenon_d - 0.3, h=tenon_l - 0.8);
  for (a=[0:120:240]) rotate(a) translate([(tenon_d-0.3)/2, 0, 0.8])
    cylinder(d=0.8, h=tenon_l - 0.8, $fn=12);
  translate([0,0,tenon_l]) {
    // shoulder that hides the socket
    rotate_extrude() polygon([[0,0],[stem_d/2+1.2,0],[stem_d/2+1.2,0.8],[stem_d/2,1.8],[stem_d/2,1.8+stem_l],[0,1.8+stem_l]]);
    // globe: 45deg cone underneath, round on top
    translate([0,0,1.8+stem_l]) hull() {
      cylinder(d=stem_d, h=0.01);
      translate([0,0,(globe_d-stem_d)/2 + 0.6]) sphere(d=globe_d);
    }
  }
}

module pegs() {
  for (i=[0:n_bulbs-1]) translate([(i%3)*18, floor(i/3)*18, 0]) peg();
}

if (part == "plate") plate();
else if (part == "peg") peg();
else if (part == "pegs") pegs();
else if (part == "front") rotate([0,180,0]) {   // front-facing preview
  color("#f6d6e6") plate();
  for (x=bulb_xs()) translate([x, bulb_y, T-2]) mirror([0,0,1]) color("#b9a7e8") peg();
}
else if (part == "assembly") {
  color("#f6d6e6") plate();
  for (x=bulb_xs()) translate([x, bulb_y, T-2]) mirror([0,0,1]) color("#b9a7e8") peg();
}
