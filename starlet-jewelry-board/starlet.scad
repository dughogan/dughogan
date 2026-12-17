// STARLET v4: wall jewelry organiser, Old-Hollywood vanity arch
//   * Lift-off EARRING PANEL full of holes: take it off, put studs + backs on
//     in your hand or on the table, drop it back in.
//   * Top row of hooks = necklaces, lower shorter row = bracelets.
//   * Lift-off TRAY at the bottom for extras.
//   * Name on the crown in upright marquee letters.
// Every part prints flat as exported with NO supports.
// Units mm.  Frame coords: x across, y up the wall, z out from the wall (bed = wall side).

part = "frame";   // "frame" | "panel" | "tray" | "assembly"

/* [Board] */
W       = 120;
H       = 200;
r_bot   = 14;
board_t = 7;
r_edge  = 3;
chamfer = 0.6;

/* [Name] */
name      = "EMMA";
name_font = "Liberation Sans:style=Bold";
name_size = 13;
name_spacing = 1.35;
name_y    = 180;
name_h    = 1.2;

/* [Earring panel] */
win_y0  = 78;      // window outer bottom
win_y1  = 162;     // window outer top
win_hw  = 54;      // window outer half-width
win_rim = 7;
win_r   = 10;      // window corner radius
gap     = 10;      // room behind the panel for earring backs
panel_t = 3;
hole_d  = 2.2;
pitch   = 7;       // hole grid
tab_h   = 6;
tab_d   = 4;
tab_rel = [10, 48];  // tab heights on the panel
drop    = 7;
cl      = 0.3;

/* [Hooks] */
neck_y = 64;  neck_n = 5; neck_dx = 22; neck_L = 26; neck_d = 6.5;
brac_y = 44;  brac_n = 4; brac_dx = 26; brac_L = 14; brac_d = 6;
tip    = 6;   // 45-degree upturn on each hook

/* [Tray] */
tray_w = 100; tray_dp = 20; tray_ht = 24; tray_wall = 2.4; tray_r = 6;
tray_y0 = 4;          // tray bottom height on the board
post_x  = 30;         // tray hangs on two mushroom posts at +/- post_x
post_head = 9.4; post_stem = 4.6;
kh_head = 10; kh_slot = 5.2; kh_z = 11; kh_len = 7;   // keyholes in tray back

/* [Wall mounting] */
key_x = 30; key_y = 166;
screw_head = 8.6; screw_shank = 4.4; slot_len = 7;

$fn = 48;

// derived
in_hw  = win_hw - win_rim;
in_y0  = win_y0 + win_rim;
in_y1  = win_y1 - win_rim;
panel_h = (in_y1 - in_y0) - drop - 2*cl;
pz     = board_t + gap;          // panel back face
rim_top = pz + panel_t + 2;

// ---------- helpers ----------
module outline(o=0) {
  offset(r=o) hull() {
    translate([0, H - W/2]) circle(d=W, $fn=160);
    for (s=[-1,1]) translate([s*(W/2 - r_bot), r_bot]) circle(r=r_bot);
  }
}
module rrect(x0,y0,x1,y1,r) translate([x0+r,y0+r]) offset(r=r) square([x1-x0-2*r, y1-y0-2*r]);

module rounded_slab(h, r) {   // board with soft front edge, flat back
  steps = 8;
  hull() {
    linear_extrude(0.01) outline(-chamfer);
    translate([0,0,chamfer]) linear_extrude(h - r - chamfer) outline(0);
    for (i=[0:steps]) let(a=90*i/steps)
      translate([0,0,h - r + r*sin(a)]) linear_extrude(0.01) outline(-(r - r*cos(a)));
  }
}

// hook: straight arm out from the board, 45deg upturned tip, flared root
module hook(L, d) {
  cylinder(d1=d+5, d2=d, h=2.5);
  cylinder(d=d, h=L);
  hull() { translate([0,0,L]) sphere(d=d); translate([0,tip,L+tip]) sphere(d=d); }
}

// mushroom post the tray hangs on (45deg under the head)
module post() {
  stem_l = tray_wall + 0.8;
  cylinder(d=post_stem, h=stem_l);
  translate([0,0,stem_l]) cylinder(d1=post_stem, d2=post_head, h=(post_head-post_stem)/2);
  translate([0,0,stem_l+(post_head-post_stem)/2]) cylinder(d1=post_head, d2=post_head-2, h=1);
}

// ---------- frame ----------
module window_rim() {
  translate([0,0,board_t - 0.5]) linear_extrude(rim_top - board_t + 0.5) difference() {
    rrect(-win_hw, win_y0, win_hw, win_y1, win_r);
    rrect(-in_hw, in_y0, in_hw, in_y1, win_r - win_rim/2);
  }
}
module panel_slots() {
  for (s=[-1,1], tr=tab_rel) let(yc = in_y0 + cl + tr) {
    x0 = s > 0 ? in_hw - 0.5 : -(in_hw + tab_d + cl);
    wx = tab_d + cl + 0.5;
    translate([x0, yc - tab_h/2 - cl, pz - cl]) cube([wx, tab_h + drop + 2*cl, panel_t + 2*cl]);
    translate([x0, yc + drop - tab_h/2 - cl, pz - cl]) cube([wx, tab_h + 2*cl, 50]);
  }
}
module wall_keyholes() {
  for (s=[-1,1]) translate([s*key_x, key_y, 0]) {
    translate([0,0,-1]) cylinder(d=screw_head, h=1 + 5.2);
    translate([0,0,-1]) hull() { cylinder(d=screw_shank, h=2.8); translate([0,slot_len,0]) cylinder(d=screw_shank, h=2.8); }
    translate([0,0,1.8]) hull() { cylinder(d=screw_head, h=3.4); translate([0,slot_len,0]) cylinder(d=screw_head, h=3.4); }
  }
}
module frame() {
  difference() {
    union() {
      rounded_slab(board_t, r_edge);
      window_rim();
      for (i=[0:neck_n-1]) translate([(i-(neck_n-1)/2)*neck_dx, neck_y, board_t - 0.3]) hook(neck_L, neck_d);
      for (i=[0:brac_n-1]) translate([(i-(brac_n-1)/2)*brac_dx, brac_y, board_t - 0.3]) hook(brac_L, brac_d);
      for (s=[-1,1]) translate([s*post_x, tray_y0 + kh_z + kh_len, board_t - 0.3]) post();
      if (name != "") translate([0, name_y, board_t - 0.3]) linear_extrude(name_h + 0.3)
        text(name, size=name_size, font=name_font, spacing=name_spacing, halign="center", valign="center");
    }
    panel_slots();
    wall_keyholes();
  }
}

// ---------- earring panel (prints flat) ----------
module panel() {
  bw = 2*(in_hw - 0.4);
  difference() {
    union() {
      linear_extrude(panel_t) rrect(-bw/2, 0, bw/2, panel_h, win_r - win_rim/2 + 1.5);
      for (s=[-1,1], tr=tab_rel) translate([s > 0 ? bw/2 - 1 : -bw/2 - tab_d + 0.2, tr - tab_h/2 + 0.1, 0])
        cube([tab_d + 0.8, tab_h - 0.2, panel_t]);
      // lift handle at the top
      translate([0, panel_h - 4, panel_t - 0.01]) hull() for (s=[-1,1]) translate([s*12,0,0]) cylinder(d=4.5, h=3);
    }
    cols = floor((bw/2 - 4)/pitch);
    for (c=[-cols:cols], r=[0:20]) let(x=c*pitch, y=6+r*pitch)
      if (y < panel_h - 3 && !(abs(x) < 17 && y > panel_h - 9))
        translate([x, y, -1]) cylinder(d=hole_d, h=panel_t+2, $fn=16);
  }
}

// ---------- tray (prints upright, open top) ----------
// local coords: x across, y = depth out from wall (back wall at y=0), z up
module tray() {
  difference() {
    linear_extrude(tray_ht) rrect(-tray_w/2, 0, tray_w/2, tray_dp, tray_r);
    translate([0,0,tray_wall]) linear_extrude(tray_ht) offset(r=-tray_wall) rrect(-tray_w/2, 0, tray_w/2, tray_dp, tray_r);
    // keyholes through the back wall: big hole low, slot above
    for (s=[-1,1]) translate([s*post_x, -1, 0]) rotate([-90,0,0]) mirror([0,1,0]) {
      translate([0,kh_z,0]) cylinder(d=kh_head, h=tray_wall+2);
      hull() { translate([0,kh_z,0]) cylinder(d=kh_slot, h=tray_wall+2);
               translate([0,kh_z+kh_len,0]) cylinder(d=kh_slot, h=tray_wall+2); }
    }
  }
}

if (part == "frame") frame();
else if (part == "panel") panel();
else if (part == "tray") tray();
else if (part == "assembly") {
  color("#f7d3e3") frame();
  color("#a98be0") translate([0, in_y0 + cl, pz]) panel();
  color("#a98be0") translate([0, tray_y0, board_t]) rotate([90,0,0]) mirror([0,0,1]) rotate([0,0,0]) tray_mapped();
}
// tray in frame coords: tray z(up) -> frame y, tray y(depth) -> frame z
module tray_mapped() multmatrix([[1,0,0,0],[0,0,1,0],[0,1,0,0],[0,0,0,1]]) tray();
