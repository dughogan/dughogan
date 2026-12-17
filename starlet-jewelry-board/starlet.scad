// STARLET v6: simple arch jewelry organiser
// Clean arch-mirror silhouette, no applied ornament.
//   * Arch frame holds a PULL-OFF earring panel (holes all over) that fills the
//     whole arch: pull it straight off, put studs + backs on in your hand, press it back.
//   * Row of necklace pegs, row of bracelet pegs, lift-off tray with "Emma".
// Prints flat with no supports. Units mm.
// Frame coords: x across, y up the wall, z out from the wall (bed = wall side).
use <fonts/Poppins-Medium.ttf>

part = "frame";   // "frame" | "panel" | "tray" | "guide" | "assembly"

/* [Board] */
W       = 120;
H       = 210;
r_bot   = 12;
board_t = 7;
edge_r  = 2;

/* [Arch frame + earring panel] */
frame_y0 = 80;    // bottom of the arch frame
rim      = 6;     // frame width
gap      = 10;    // space behind the panel for earring backs
panel_t  = 3;
hole_d   = 2.2;
pitch    = 7;
cl       = 0.4;   // gap between panel and frame
pin_x    = 4.5*7;  pin_ys = [93 + 10*7 + 3.5 - 63, 93 + 9*7 + 3.5];  // pegs sit between holes, so the pattern is unbroken
pin_d    = 4.0; pin_len = 4; sock_d = 4.25; shoulder_d = 6;
rib      = 0.2;   // light crush ribs on the pegs: they locate the panel, the latches hold it

/* [Click latches] */
latch_x0   = 18;   // spring arm starts here (attached end) ...
latch_len  = 24;   // ... and runs outward this far (free end carries the catch)
arm_h      = 2.4;  // arm depth: thicker = stiffer click
slot_w     = 1.0;  // room for the arm to flex
catch_w    = 5;
catch_out  = 1.0;  // how far the catch sticks out below the panel edge
groove_d   = 1.0;  // groove depth in the frame (catch_out - cl = 0.6 mm of snap)

/* [Pegs] */
neck_y = 64; neck_n = 5; neck_dx = 21; neck_L = 24; peg_d = 6;
brac_y = 44; brac_n = 4; brac_dx = 24; brac_L = 14;
tip    = 5;

/* [Tray] */
tray_w = W;   tray_dp = 20; tray_ht = 24; tray_wall = 2.4; tray_r = 6;
tray_y0 = 0;   // tray sits flush with the bottom of the board, full width
name = "Emma"; name_font = "Poppins:style=Medium"; name_size = 8; name_depth = 0.8;
post_x = 30; post_head = 9.4; post_stem = 4.6;
kh_head = 10; kh_slot = 5.2; kh_z = 11; kh_len = 7;

/* [Wall mounting] */
key_x = 15; key_y = 140;
screw_head = 8.6; screw_shank = 4.4; slot_len = 7;
guide_t = 3;      // hanging guide thickness = how far the screw heads should stand off the wall
guide_h = 70;     // guide covers the top 70 mm of the board

$fn = 64;
pz      = board_t + gap;            // panel back face
rim_top = pz + panel_t + 2;
yc      = H - W/2;                  // arch centre

// ---------- 2D ----------
module outline(o=0) offset(r=o) hull() {
  translate([0, yc]) circle(d=W, $fn=180);
  for (s=[-1,1]) translate([s*(W/2 - r_bot), r_bot]) foot();
}
// bottom corner: round, but the last few mm turn into a 45-degree chamfer so the
// tray (which shares this outline and prints upright) needs no supports
module foot() intersection() {
  hull() { circle(r=r_bot); translate([0, -r_bot*sqrt(2)]) square(0.01, center=true); }
  translate([-2*r_bot, -r_bot]) square(4*r_bot);
}
module arch_zone() intersection() { outline(); translate([-W, frame_y0]) square([2*W, H]); }
module window() intersection() { outline(-rim); translate([-W, frame_y0 + rim]) square([2*W, H]); }
module panel2d() offset(r=-cl) window();

// soft edge on a convex 2D shape, extruded to h
module soft(h, r) hull() {
  translate([0,0,0]) linear_extrude(0.01) offset(r=-0.5) children();
  translate([0,0,0.5]) linear_extrude(h - r - 0.5) children();
  for (i=[1:6]) let(a=90*i/6) translate([0,0,h - r + r*sin(a)]) linear_extrude(0.01) offset(r=-(r - r*cos(a))) children();
}

// ---------- frame ----------
module peg(L) {
  cylinder(d1=peg_d+4, d2=peg_d, h=2.5);
  cylinder(d=peg_d, h=L);
  hull() { translate([0,0,L]) sphere(d=peg_d); translate([0,tip,L+tip]) sphere(d=peg_d); }
}
module post() {
  sl = tray_wall + 0.8;
  cylinder(d=post_stem, h=sl);
  translate([0,0,sl]) cylinder(d1=post_stem, d2=post_head, h=(post_head-post_stem)/2);
  translate([0,0,sl+(post_head-post_stem)/2]) cylinder(d1=post_head, d2=post_head-2, h=1);
}
module frame() difference() {
  union() {
    soft(board_t, edge_r) outline();
    // arch frame: same silhouette as the board, hollow in the middle
    difference() {
      soft(rim_top, edge_r) arch_zone();
      translate([0,0,board_t]) linear_extrude(50) window();
    }
    for (i=[0:neck_n-1]) translate([(i-(neck_n-1)/2)*neck_dx, neck_y, board_t-0.3]) peg(neck_L);
    for (i=[0:brac_n-1]) translate([(i-(brac_n-1)/2)*brac_dx, brac_y, board_t-0.3]) peg(brac_L);
    for (s=[-1,1]) translate([s*post_x, tray_y0 + kh_z + kh_len, board_t-0.3]) post();
  }
  // sockets for the panel pegs
  for (x=[-pin_x, pin_x], y=pin_ys) translate([x, y, board_t - pin_len - 0.5]) cylinder(d=sock_d, h=pin_len + 1, $fn=32);
  // latch grooves in the bottom of the frame window, with an entry chamfer above
  for (s=[-1,1]) mirror([s < 0 ? 1 : 0, 0, 0]) {
    xg = latch_x0 + latch_len - catch_w - 1.5;
    translate([xg, frame_y0 + rim - groove_d, pz - 0.3]) cube([catch_w + 2, groove_d + 0.01, panel_t + 0.6]);
    hull() {
      translate([xg, frame_y0 + rim - 0.01, pz + panel_t + 0.6]) cube([catch_w + 2, 0.02, 0.01]);
      translate([xg, frame_y0 + rim - 0.8, rim_top]) cube([catch_w + 2, 0.81, 0.02]);
    }
  }
  // finger scoop in the bottom of the frame to grab the panel
  translate([0, frame_y0 + rim/2, rim_top + 6]) scale([1.6, 1, 1]) sphere(r=10.5, $fn=64);
  // wall keyholes (behind the panel)
  for (s=[-1,1]) translate([s*key_x, key_y, 0]) {
    translate([0,0,-1]) cylinder(d=screw_head, h=1 + 5.2);
    // 45-degree funnel so the screw head finds the hole by feel (prints fine: 45 deg)
    translate([0,0,-0.01]) cylinder(d1=screw_head + 5, d2=screw_head, h=2.5);
    translate([0,0,-1]) hull() { cylinder(d=screw_shank, h=2.8); translate([0,slot_len,0]) cylinder(d=screw_shank, h=2.8); }
    translate([0,0,1.8]) hull() { cylinder(d=screw_head, h=3.4); translate([0,slot_len,0]) cylinder(d=screw_head, h=3.4); }
  }
}

// ---------- hanging guide (prints flat) ----------
// A ghost of the top of the board. Hold it on the wall where the board's top should be,
// level its straight bottom edge, and mark through the two holes: that's where the
// screws go (the board slides down onto them, so it lands exactly here).
// The fork on the side sets the screw depth: slip it under the head and drive the screw
// until the head just touches it.
y_screw = key_y + slot_len;           // where the screws end up, in board coordinates
module guide() linear_extrude(guide_t) difference() {
  union() {
    difference() {
      intersection() { outline(); translate([-W, H - guide_h]) square([2*W, guide_h + 1]); }
      // lighten: open the middle, keep a ring plus a bar through the screw marks
      difference() {
        offset(r=-8) outline();
        translate([-W, 0]) square([2*W, y_screw + 8]);
      }
    }
    // depth-gauge fork on the right side
    translate([W/2 - 2, H - guide_h]) square([16, 16]);
  }
  // screw marks
  for (s=[-1,1]) translate([s*key_x, y_screw]) circle(d=3.5, $fn=24);
  // centre notches, top and bottom, for lining up with a centre line
  for (y=[H, H - guide_h]) translate([0, y]) rotate(45) square(3, center=true);
  // fork slot: fits around the screw shank, not the head
  translate([W/2 + 6, H - guide_h + 8]) { circle(d=screw_shank + 0.4, $fn=24); translate([0, -(screw_shank+0.4)/2]) square([20, screw_shank + 0.4]); }
}

// ---------- earring panel (prints flat) ----------
// modelled as fitted: back face at z=0, pegs reach back to the board (negative z)
y_pb = frame_y0 + rim + cl;   // panel bottom edge
module latch_catch() {   // ramped on the back (snap in) and the front (pull out)
  xc = latch_x0 + latch_len - catch_w - 0.5;
  hull() {
    translate([xc, y_pb - 0.1,       0])    cube([catch_w, 0.11, 0.01]);
    translate([xc, y_pb - catch_out, 1.2])  cube([catch_w, catch_out + 0.01, 0.8]);
    translate([xc, y_pb - 0.4,       panel_t - 0.01]) cube([catch_w, 0.41, 0.01]);
  }
}
module panel_fitted() difference() {
  union() {
    difference() {
      linear_extrude(panel_t) panel2d();
      // cut the spring arms free (slot behind each arm + cut at its free end)
      for (s=[-1,1]) mirror([s < 0 ? 1 : 0, 0, 0]) translate([0,0,-1]) linear_extrude(panel_t + 2) {
        translate([latch_x0, y_pb + arm_h]) square([latch_len + slot_w, slot_w]);
        translate([latch_x0 + latch_len, y_pb - 1]) square([slot_w, arm_h + 1 + slot_w]);
      }
    }
    for (s=[-1,1]) mirror([s < 0 ? 1 : 0, 0, 0]) latch_catch();
    for (x=[-pin_x, pin_x], y=pin_ys) translate([x, y, 0]) {
      translate([0,0,-gap]) cylinder(d=shoulder_d, h=gap + 0.01, $fn=40);                 // standoff
      translate([0,0,-gap - pin_len]) cylinder(d=pin_d, h=pin_len + 0.01, $fn=32);         // peg
      for (a=[0:120:240]) rotate(a) translate([pin_d/2, 0, -gap - pin_len + 0.8])
        cylinder(r=rib, h=pin_len - 0.8, $fn=12);                                         // crush ribs
    }
  }
  translate([0,0,-gap - pin_len - 1]) for (x=[-pin_x, pin_x], y=pin_ys) translate([x, y, 0])   // tip chamfer
    difference() { cylinder(d=pin_d + 3, h=1.6); cylinder(d1=pin_d - 1.4, d2=pin_d + 2, h=1.6 + 1.7, $fn=32); }
  m = cl + 4.5;   // whole holes only, clear of the edge and the pegs
  R = W/2 - rim - m;
  for (c=[-8:8], r=[0:20]) let(x = c*pitch, y = frame_y0 + rim + 7 + r*pitch)
    if (abs(x) <= R && (y <= yc || norm([x, y - yc]) <= R)
        && min([for (px=[-pin_x, pin_x], py=pin_ys) norm([x-px, y-py])]) > shoulder_d/2 + hole_d/2 + 0.4)
      translate([x, y, -1]) cylinder(d=hole_d, h=panel_t+2, $fn=16);
}
// print orientation: front face down on the bed, pegs pointing up
module panel() rotate([180,0,0]) translate([0,0,-panel_t]) panel_fitted();

// ---------- tray (prints upright, open top) ----------
// local coords: x across, y = depth (back wall at y=0), z up
module tray2d(o=0) translate([-tray_w/2+tray_r, tray_r]) offset(r=tray_r+o) square([tray_w-2*tray_r, tray_dp-2*tray_r]);
// front silhouette of the tray = the board's own outline, so the two read as one piece
module tray_prof(o=0) offset(r=o) intersection() {
  translate([0, -tray_y0]) outline();
  translate([-W, 0]) square([2*W, tray_ht + 10]);
}
module along_y(o) translate([0, tray_dp + 1, 0]) rotate([90,0,0]) linear_extrude(tray_dp + 2) tray_prof(o);
module tray() difference() {
  intersection() { linear_extrude(tray_ht) tray2d(); along_y(0); }
  intersection() { translate([0,0,tray_wall]) linear_extrude(tray_ht) tray2d(-tray_wall); along_y(-tray_wall); }
  for (s=[-1,1]) translate([s*post_x, -1, 0]) rotate([-90,0,0]) mirror([0,1,0]) {
    translate([0,kh_z,0]) cylinder(d=kh_head, h=tray_wall+2);
    hull() { translate([0,kh_z,0]) cylinder(d=kh_slot, h=tray_wall+2); translate([0,kh_z+kh_len,0]) cylinder(d=kh_slot, h=tray_wall+2); }
  }
  if (name != "") translate([0, tray_dp - name_depth, tray_ht/2]) rotate([-90,0,0]) rotate([0,0,180]) mirror([1,0,0])
    linear_extrude(name_depth + 1) text(name, size=name_size, font=name_font, halign="center", valign="center");
}
module tray_mapped() multmatrix([[1,0,0,0],[0,0,1,0],[0,1,0,0],[0,0,0,1]]) tray();

if (part == "frame") frame();
else if (part == "panel") panel();
else if (part == "panel_fitted") panel_fitted();
else if (part == "tray") tray();
else if (part == "guide") guide();
else if (part == "assembly") {
  color("#f3c9d8") frame();
  color("#c9b6ef") translate([0,0,pz]) panel_fitted();
  color("#c9b6ef") translate([0, tray_y0, board_t+0.05]) tray_mapped();
}
