// STARLET v3: wall jewelry frame, Old-Hollywood vanity arch
// - Earrings go on REMOVABLE SLATS: lift a slat out, put studs + backs on in
//   your hand, drop it back in. There is also a 10 mm gap behind each slat.
// - Necklaces hang on the bulbs along the open bottom.
// Parts (all print flat, as exported, no supports):
//   part="frame"  colour 1 (e.g. glow pastel)
//   part="slats"  colour 2 (e.g. duochrome), 4 pieces
// Units mm. Frame: z=0 is the wall side (on the bed).

part = "frame";   // "frame" | "slat" | "slats" | "assembly"

/* [Size] */
W       = 110;
H       = 165;
r_bot   = 14;
T       = 19;     // frame depth off the wall
plate_t = 3;      // back plate
rim_w   = 8;      // frame width
r_edge  = 3.5;    // rounded front edge of the frame
chamfer = 0.6;

/* [Earring slats] */
slat_ys = [52, 68, 84, 100];  // slat centre heights
slat_h  = 9;      // slat height
slat_t  = 3;      // slat thickness
slat_z  = 13;     // slat back face distance from wall (gap behind = slat_z - plate_t)
tab_h   = 6;      // end-tab height
tab_d   = 4.5;    // how far tabs go into the frame
drop    = 7;      // slat drops this far to lock
cl      = 0.3;    // clearance
hole_d  = 2.4;
hole_dx = 8;

/* [Necklace bulbs] */
n_bulbs = 4;
bulb_dx = 22;
bulb_y  = 20;
stem_d  = 8;
stem_l  = 9;
globe_d = 12;

/* [Header + mounting] */
header_y  = 117;  // solid crown of the arch starts here
header_t  = 15;
key_x     = 20;
key_y     = 132;
screw_head  = 8.6;  // #6 / 3.5 mm pan or wafer head
screw_shank = 4.4;
slot_len    = 7;
name      = "";     // raised name on the crown, e.g. "Emmy"
name_font = "Liberation Serif:style=Bold Italic";
name_size = 9;

$fn = 64;
R_in = W/2 - rim_w;

// ---------- 2D ----------
module outline(o=0) {
  offset(r=o) hull() {
    translate([0, H - W/2]) circle(d=W, $fn=160);
    for (s=[-1,1]) translate([s*(W/2 - r_bot), r_bot]) circle(r=r_bot);
  }
}
// opening inside the frame: open at the bottom (horseshoe)
module opening() {
  union() {
    translate([0, H - W/2]) circle(r=R_in, $fn=160);
    translate([-R_in, -10]) square([2*R_in, H - W/2 + 10]);
  }
}

module rounded_body(h, o=0) {
  steps = 10;
  hull() {
    linear_extrude(0.01) outline(o - chamfer);
    translate([0,0,chamfer]) linear_extrude(h - r_edge - chamfer) outline(o);
    for (i=[0:steps]) let(a = 90*i/steps)
      translate([0,0,h - r_edge + r_edge*sin(a)])
        linear_extrude(0.01) outline(o - (r_edge - r_edge*cos(a)));
  }
}

module slot_cut(s, yc) {
  x0 = s > 0 ? R_in - 0.5 : -(R_in + tab_d + cl);
  wx = tab_d + cl + 0.5;
  // locking pocket
  translate([x0, yc - tab_h/2 - cl, slat_z - cl])
    cube([wx, tab_h + drop + 2*cl, slat_t + 2*cl]);
  // entry channel, open to the front
  translate([x0, yc + drop - tab_h/2 - cl, slat_z - cl])
    cube([wx, tab_h + 2*cl, T]);
}

module bulb() {
  rs = stem_d/2; rg = globe_d/2; L = stem_l;
  pts = concat(
    [[0,-0.5],[rs+1.5,-0.5],[rs+1.5,0],[rs,1.5],[rs,L],[rg,L+(rg-rs)]],
    [for (i=[0:12]) let(a=90*i/12) [rg*cos(a), L+(rg-rs)+rg*sin(a)]]
  );
  rotate_extrude($fn=64) polygon(pts);
}

module frame() {
  difference() {
    union() {
      difference() {
        rounded_body(T);
        // open the inside down to the back plate
        translate([0,0,plate_t]) linear_extrude(T) difference() {
          opening();
          translate([-W, header_y]) square([2*W, H]);   // keep the crown
        }
        // crown is only header_t deep
        translate([0,0,header_t]) linear_extrude(T) intersection() {
          opening(); translate([-W, header_y]) square([2*W, H]);
        }
      }
      for (i=[0:n_bulbs-1]) translate([(i-(n_bulbs-1)/2)*bulb_dx, bulb_y, plate_t]) bulb();
    }
    for (s=[-1,1], y=slat_ys) slot_cut(s, y);
    // keyholes (cut from the wall side)
    for (s=[-1,1]) translate([s*key_x, key_y, 0]) {
      translate([0,0,-1]) cylinder(d=screw_head, h=1 + 2 + 3.5);
      translate([0,0,-1]) hull() { cylinder(d=screw_shank, h=3);
                                   translate([0,slot_len,0]) cylinder(d=screw_shank, h=3); }
      translate([0,0,2]) hull() { cylinder(d=screw_head, h=3.5);
                                  translate([0,slot_len,0]) cylinder(d=screw_head, h=3.5); }
    }
  }
  if (name != "") translate([0, (header_y + H - rim_w)/2 - 4, header_t - 0.5])
    linear_extrude(1.1) text(name, size=name_size, font=name_font, halign="center", valign="center");
}

// ---------- slat (prints flat) ----------
module slat() {
  bodyw = 2*(R_in - 0.4);
  tipw  = 2*(R_in + tab_d - 0.2);
  difference() {
    union() {
      hull() for (s=[-1,1]) translate([s*(bodyw/2 - slat_h/2), 0, 0]) cylinder(d=slat_h, h=slat_t);
      hull() for (s=[-1,1]) translate([s*(tipw/2 - tab_h/2), 0, 0]) cylinder(d=tab_h - 0.2, h=slat_t);
    }
    for (x=[-floor((R_in-6)/hole_dx):floor((R_in-6)/hole_dx)])
      translate([x*hole_dx, 0, -1]) cylinder(d=hole_d, h=slat_t+2, $fn=24);
    // small chamfer on the front edges
  }
}

module slats() for (i=[0:len(slat_ys)-1]) translate([0, i*(slat_h + 4), 0]) slat();

if (part == "frame") frame();
else if (part == "slat") slat();
else if (part == "slats") slats();
else if (part == "assembly") {
  color("#f7d3e3") frame();
  for (y=slat_ys) translate([0, y, slat_z]) color("#a98be0") slat();
}
