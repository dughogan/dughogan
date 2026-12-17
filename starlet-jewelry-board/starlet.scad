// STARLET v4: wall jewelry organiser, Old-Hollywood vanity arch
//   * Lift-off EARRING PANEL full of holes: take it off, put studs + backs on
//     in your hand or on the table, drop it back in.
//   * Top row of hooks = necklaces, lower shorter row = bracelets.
//   * Lift-off TRAY at the bottom for extras.
//   * Name on the crown in upright marquee letters.
// Every part prints flat as exported with NO supports.
// Units mm.  Frame coords: x across, y up the wall, z out from the wall (bed = wall side).

use <fonts/Limelight-Regular.ttf>
use <fonts/CinzelDecorative-Bold.ttf>

part = "frame";
piece = -1;   // build helper: -1 = everything; >=0 exports one primitive (see build.py)
function want(id) = piece < 0 || piece == id;   // "frame" | "panel" | "tray" | "assembly"

/* [Board] */
W       = 120;
H       = 208;
r_bot   = 14;
board_t = 7;
r_edge  = 2.5;
chamfer = 0.6;

/* [Name] */
name      = "Emma";
name_font = "Limelight";          // Old-Hollywood marquee face (or "Cinzel Decorative:style=Bold")
name_size = 11;
name_spacing = 1.08;
name_y    = 177;
name_h    = 1.2;

/* [Ornament] */
scallop_r  = 5;     // scalloped outer edge
scallop_dx = 9;
bead_d     = 5;     // "vanity bulb" pearls around the crown
bead_dx    = 8.6;
pearl_d    = 3.2;   // pearls on the window frame
pearl_dx   = 6.2;
ray_h      = 0.8;   // sunburst relief
orn_h      = 1.2;   // cartouche / pinstripe relief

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
neck_y = 64;  neck_n = 5; neck_dx = 21; neck_L = 26; neck_d = 6.5;
brac_y = 44;  brac_n = 4; brac_dx = 26; brac_L = 14; brac_d = 6;
tip    = 6;   // 45-degree upturn on each hook

/* [Tray] */
tray_w = 100; tray_dp = 20; tray_ht = 24; tray_wall = 2.4; tray_r = 6;
tray_y0 = 4;          // tray bottom height on the board
post_x  = 30;         // tray hangs on two mushroom posts at +/- post_x
post_head = 9.4; post_stem = 4.6;
kh_head = 10; kh_slot = 5.2; kh_z = 11; kh_len = 7;   // keyholes in tray back

/* [Wall mounting] */
key_x = 30; key_y = 170;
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
module base_outline(o=0) {
  offset(r=o) hull() {
    translate([0, H - W/2]) circle(d=W, $fn=160);
    for (s=[-1,1]) translate([s*(W/2 - r_bot), r_bot]) circle(r=r_bot);
  }
}
// points every ~d mm around the base outline, inset by `ins`
function arcpts(c, r, a0, a1, d) = let(n = max(1, round(abs(a1-a0)*PI/180*r/d)))
  [for (i=[0:n-1]) let(a = a0 + (a1-a0)*i/n) c + r*[cos(a), sin(a)]];
function linepts(p0, p1, d) = let(L = norm(p1-p0), n = max(1, round(L/d)))
  [for (i=[0:n-1]) p0 + (p1-p0)*i/n];
function perim(ins, d) = let(R = W/2 - ins, rb = r_bot - ins, yc = H - W/2)
  concat(arcpts([0,yc], R, 0, 180, d),
         linepts([-R, yc], [-R, r_bot], d),
         arcpts([-(W/2-r_bot), r_bot], rb, 180, 270, d),
         linepts([-(W/2-r_bot), r_bot-rb], [W/2-r_bot, r_bot-rb], d),
         arcpts([W/2-r_bot, r_bot], rb, 270, 360, d),
         linepts([R, r_bot], [R, yc], d));
module outline(o=0) {
  offset(r=o) offset(r=1) offset(r=-1) union() {
    base_outline(-2);
    for (p = perim(2, scallop_dx)) translate(p) circle(r=scallop_r, $fn=40);
  }
}
module rrect(x0,y0,x1,y1,r) translate([x0+r,y0+r]) offset(r=r) square([x1-x0-2*r, y1-y0-2*r]);

module rounded_slab(h, r) {   // flat back, soft stepped-round front edge (non-convex safe)
  steps = 10;
  if (want(0)) linear_extrude(chamfer) offset(r=-chamfer*0.6) outline(0);
  if (want(1)) translate([0,0,chamfer-0.01]) linear_extrude(h - r - chamfer + 0.02) outline(0);
  for (i=[1:steps]) if (want(1+i)) let(z0 = h - r + r*(i-1)/steps, a = asin((i-0.5)/steps))
    translate([0,0,z0]) linear_extrude(r/steps + 0.01) outline(-(r - r*cos(a)));
}

// hook: straight arm out from the board, 45deg upturned tip, flared root
module rosette(d) {
  linear_extrude(1.4) offset(r=0.4) union() {
    circle(d=d*0.62);
    for (a=[0:45:315]) rotate(a) translate([d*0.33,0]) circle(d=d*0.36, $fn=24);
  }
  translate([0,0,1.4]) cylinder(d1=d*0.55, d2=d*0.45, h=0.6);
}
module hook(L, d) {
  rosette(d + 9);
  cylinder(d1=d+3.5, d2=d, h=3.5);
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
  if (want(20)) translate([0,0,board_t - 0.5]) linear_extrude(rim_top - board_t + 0.5 - 1.5) rim2d(0);
  for (i=[1:6]) if (want(20+i)) let(a = asin((i-0.5)/6))
    translate([0,0,rim_top - 1.5 + 1.5*(i-1)/6]) linear_extrude(1.5/6 + 0.01) rim2d(1.5 - 1.5*cos(a));
}
module rim2d(ins) difference() {
  offset(r=-ins) rrect(-win_hw, win_y0, win_hw, win_y1, win_r);
  offset(r=ins) rrect(-in_hw, in_y0, in_hw, in_y1, win_r - win_rim/2);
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
// deco cartouche: rounded plaque with cut-in corners
module cartouche_shape(w, h, o=0) offset(r=o) difference() {
  translate([-w/2, -h/2]) offset(r=3) offset(r=-3) square([w, h]);
  for (sx=[-1,1], sy=[-1,1]) translate([sx*w/2, sy*h/2]) circle(r=4);
}
cart_w = 78; cart_h = 21;
module crown_ornament() {
  yc = H - W/2;
  // sunburst rays fanning out behind the nameplate
  if (want(30)) linear_extrude(ray_h + 0.3) difference() {
    intersection() {
      for (a=[18:8:162]) translate([0, name_y - 8]) rotate(a)
        polygon([[0,-0.4],[60,-1.6],[60,1.6],[0,0.4]]);
      translate([0, yc]) circle(r = W/2 - 2 - 11.5, $fn=120);
      translate([-W, win_y1 + 3]) square([2*W, H]);
    }
    translate([0, name_y]) cartouche_shape(cart_w, cart_h, 2.2);
  }
  // nameplate frame: bold outer line + fine inner line
  if (want(31)) linear_extrude(orn_h + 0.3) {
    translate([0, name_y]) difference() { cartouche_shape(cart_w, cart_h, 0); cartouche_shape(cart_w, cart_h, -1.4); }
    translate([0, name_y]) difference() { cartouche_shape(cart_w, cart_h, -2.6); cartouche_shape(cart_w, cart_h, -3.2); }
  }
  // name
  if (name != "" && want(32)) translate([0, name_y - 0.3]) linear_extrude(name_h + 0.3)
    text(name, size=name_size, font=name_font, spacing=name_spacing, halign="center", valign="center");
  // vanity-bulb pearls around the arch
  bp = concat(arcpts([0, yc], W/2 - 2 - 7.5, 20, 160, bead_dx), [arcpts([0, yc], W/2 - 2 - 7.5, 160, 161, 10)[0]]);
  for (i=[0:len(bp)-1]) if (want(100+i)) translate(bp[i]) scale([1,1,0.8]) sphere(d=bead_d, $fn=32);
}
// fine pinstripe that follows the scalloped edge
module pinstripe() if (want(33)) linear_extrude(0.6 + 0.3) difference() {
  outline(-4.2); outline(-5.0);
  translate([-tray_w/2 - 2, -10]) square([tray_w + 4, tray_y0 + tray_ht + 12]);   // hidden behind the tray
}

function rr_path(x0,y0,x1,y1,r,d) = concat(
  linepts([x0+r,y0],[x1-r,y0],d), arcpts([x1-r,y0+r],r,270,360,d),
  linepts([x1,y0+r],[x1,y1-r],d), arcpts([x1-r,y1-r],r,0,90,d),
  linepts([x1-r,y1],[x0+r,y1],d), arcpts([x0+r,y1-r],r,90,180,d),
  linepts([x0,y1-r],[x0,y0+r],d), arcpts([x0+r,y0+r],r,180,270,d));

module frame_add() {
  rounded_slab(board_t, r_edge);
  translate([0,0,board_t - 0.3]) { crown_ornament(); pinstripe(); }
  window_rim();
  pp = rr_path(-win_hw + win_rim/2, win_y0 + win_rim/2, win_hw - win_rim/2, win_y1 - win_rim/2, win_r - win_rim/2, pearl_dx);
  for (i=[0:len(pp)-1]) if (want(200+i)) translate([pp[i][0], pp[i][1], rim_top - 0.2]) scale([1,1,0.75]) sphere(d=pearl_d, $fn=24);
  for (i=[0:neck_n-1]) if (want(400+i)) translate([(i-(neck_n-1)/2)*neck_dx, neck_y, board_t - 0.3]) hook(neck_L, neck_d);
  for (i=[0:brac_n-1]) if (want(420+i)) translate([(i-(brac_n-1)/2)*brac_dx, brac_y, board_t - 0.3]) hook(brac_L, brac_d);
  for (k=[0:1]) if (want(440+k)) translate([(2*k-1)*post_x, tray_y0 + kh_z + kh_len, board_t - 0.3]) post();
}
module frame_cut() { panel_slots(); wall_keyholes(); }
module frame() difference() { frame_add(); frame_cut(); }

// ---------- earring panel (prints flat) ----------
module panel() {
  bw = 2*(in_hw - 0.4);
  difference() {
    union() {
      linear_extrude(panel_t) rrect(-bw/2, 0, bw/2, panel_h, win_r - win_rim/2 + 1.5);
      for (s=[-1,1], tr=tab_rel) translate([s > 0 ? bw/2 - 1 : -bw/2 - tab_d + 0.2, tr - tab_h/2 + 0.1, 0])
        cube([tab_d + 0.8, tab_h - 0.2, panel_t]);
      // fine border line
      translate([0,0,panel_t - 0.01]) linear_extrude(0.6) difference() {
        offset(r=-1.2) rrect(-bw/2, 0, bw/2, panel_h, win_r - win_rim/2 + 1.5);
        offset(r=-2.0) rrect(-bw/2, 0, bw/2, panel_h, win_r - win_rim/2 + 1.5);
      }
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
    union() {
      linear_extrude(tray_ht) rrect(-tray_w/2, 0, tray_w/2, tray_dp, tray_r);
      // scalloped crest along the front
      for (x=[-tray_w/2 + tray_r + 4 : 9 : tray_w/2 - tray_r - 3])
        translate([x, tray_dp - tray_wall, tray_ht - 0.01]) rotate([-90,0,0]) cylinder(r=4.5, h=tray_wall, $fn=40);
      // flutes on the front face
      for (x=[-tray_w/2 + tray_r + 3 : 6 : tray_w/2 - tray_r - 2])
        translate([x, tray_dp - 0.4, 3]) cylinder(d=2.6, h=tray_ht - 7, $fn=20);
      // base band
      translate([0,0,0]) linear_extrude(2.2) offset(r=0.8) rrect(-tray_w/2, 0, tray_w/2, tray_dp, tray_r);
    }
    translate([0,0,tray_wall]) linear_extrude(tray_ht + 10) offset(r=-tray_wall) rrect(-tray_w/2, 0, tray_w/2, tray_dp, tray_r);
    translate([-tray_w, -10, 0]) cube([2*tray_w, 10, 50]);   // keep the back flat against the wall
    // keyholes through the back wall: big hole low, slot above
    for (s=[-1,1]) translate([s*post_x, -1, 0]) rotate([-90,0,0]) mirror([0,1,0]) {
      translate([0,kh_z,0]) cylinder(d=kh_head, h=tray_wall+2);
      hull() { translate([0,kh_z,0]) cylinder(d=kh_slot, h=tray_wall+2);
               translate([0,kh_z+kh_len,0]) cylinder(d=kh_slot, h=tray_wall+2); }
    }
  }
}

if (part == "frame") frame();
else if (part == "frame_add") frame_add();
else if (part == "frame_cut") frame_cut();
else if (part == "panel") panel();
else if (part == "tray") tray();
else if (part == "assembly") {
  color("#f7d3e3") frame();
  color("#a98be0") translate([0, in_y0 + cl, pz]) panel();
  color("#a98be0") translate([0, tray_y0, board_t]) rotate([90,0,0]) mirror([0,0,1]) rotate([0,0,0]) tray_mapped();
}
// tray in frame coords: tray z(up) -> frame y, tray y(depth) -> frame z
module tray_mapped() multmatrix([[1,0,0,0],[0,0,1,0],[0,1,0,0],[0,0,0,1]]) tray();
