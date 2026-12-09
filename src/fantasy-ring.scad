// Fantasy Football Championship Ring, v2
// Modeled after the reference ring photos (football top with a pavé border,
// blue inset, marquise "trophy" stone, gold pavé year, FANTASY / CHAMPION
// edge strips, and engraved side panels).
//
// Datums (mm): origin = center of the finger hole.
//   Y = finger axis (the ring is worn along Y)
//   Z = up through the top face
//   +X side = CHAMPION strip + Side A names, -X side = FANTASY strip + Side B names
// The football top's long axis runs along Y, like the reference ring.

/* [Personalization] */
year       = "2026";
// Side A (+X, under the CHAMPION strip)
side_a_1   = "CHUBA";
side_a_2   = "HUBBARD";
// Side B (-X, under the FANTASY strip)
side_b_1   = "CHRISTIAN";
side_b_2   = "WATSON";
strip_a    = "CHAMPION";
strip_b    = "FANTASY";

/* [Fit] */
// US 8.5 = 18.5 mm inside diameter
ring_size_id   = 18.5;
// Extra opening for printing shrink. Wide rings fit snug, so this errs loose.
fit_clearance  = 0.4;

/* [Shape] */
// Band thickness at the bottom of the ring
shank_thick  = 2.3;
// Band width (along the finger) at the bottom of the ring
shank_width  = 7;
// Height of the top face above the finger hole
top_height   = 7.0;
// Football top: half-length along the finger, half-width across
football_a   = 11;
football_b   = 8.5;

/* [Preview] */
show_colors = true;

/* [Hidden] */
$fn = 96;
eps = 0.02;
digit_font = "Arial Black";
text_font  = "Arial Black";

r_i  = (ring_size_id + fit_clearance) / 2;   // finger hole radius
r_o  = r_i + shank_thick;                    // band outer radius at the bottom
top_z = r_i + top_height;                    // flat top plateau height

plateau_hx = football_b + 0.5;               // flat top half-width (X)
crown_hx   = 12.8;                           // side panel plane (X)
crown_hy   = football_a + 0.5;              // half-width of the head along the finger
bevel_drop = 2.6;                            // drop from top plateau to side panels
crown_top_z = top_z - bevel_drop;
crown_bot_z = 1.5;                           // bottom of the flat side panels
corner_r   = 3;

inset_depth = 0.6;                           // blue inset recess
floor_z     = top_z - inset_depth;

bevel_run   = crown_hx - plateau_hx;
bevel_ang   = atan(bevel_drop / bevel_run);
bevel_len   = sqrt(bevel_run * bevel_run + bevel_drop * bevel_drop);

panel_lo = crown_bot_z + 0.7;
panel_hi = crown_top_z - 0.65;
panel_hy = crown_hy - corner_r - 0.7;
panel_depth = 0.7;

silver = "#C9D0D8";
gold   = "#E2B140";
blue   = "#1D3FB8";
dark   = "#1A2030";
stone  = "#F4F7FB";

assert(ring_size_id >= 14 && ring_size_id <= 25, "Inside diameter should be 14 to 25 mm");
assert(crown_hx > r_o, "Side panels must sit outside the band");
assert(panel_hi - panel_lo > 9, "Side panels are too short for two lines of text");
assert(floor_z - r_i > 4, "Top is too thin over the finger hole");

// ---------- 2D helpers ----------

// Football (vesica) shape: half-length a along Y, half-width b along X.
function vesica_R(a, b) = (a * a + b * b) / (2 * b);
function vesica(a, b, n = 40) =
    let(R = vesica_R(a, b), c = R - b, phi = asin(a / R))
    concat(
        [for (i = [0 : n])     let(t = -phi + 2 * phi * i / n) [-c + R * cos(t),  R * sin(t)]],
        [for (i = [1 : n - 1]) let(t = -phi + 2 * phi * i / n) [ c - R * cos(t), -R * sin(t)]]
    );

// Evenly spaced points along a football outline, inset by d.
function vesica_ring_pts(a, b, d, spacing) =
    let(R = vesica_R(a, b), c = R - b, Ri = R - d,
        tmax = acos(c / Ri),
        k = max(2, round(2 * tmax * PI / 180 * Ri / spacing)))
    concat(
        [for (i = [0 : k - 1]) let(t = -tmax + 2 * tmax * i / k) [-c + Ri * cos(t),  Ri * sin(t)]],
        [for (i = [0 : k - 1]) let(t = -tmax + 2 * tmax * i / k) [ c - Ri * cos(t), -Ri * sin(t)]]
    );

module rrect(w, h, r) {
    offset(r = r) square([w - 2 * r, h - 2 * r], center = true);
}

// Text squeezed or stretched to an exact box, centered.
module fit_text(s, w, h, font = text_font) {
    resize([w, h]) text(s, size = 10, font = font, halign = "center", valign = "center");
}

function text_w(s, per_char, max_w) = min(max_w, len(s) * per_char);

// ---------- 3D pieces ----------

module gem(r = 0.6) {
    // Small round "stone": a low dome
    color(stone) translate([0, 0, -0.1]) scale([1, 1, 0.85]) sphere(r = r, $fn = 12);
}

module head_and_band() {
    hull() {
        rotate([90, 0, 0]) cylinder(r = r_o, h = shank_width, center = true);
        translate([0, 0, crown_bot_z])
            linear_extrude(crown_top_z - crown_bot_z) rrect(2 * crown_hx, 2 * crown_hy, corner_r);
        translate([0, 0, top_z - eps])
            linear_extrude(eps) rrect(2 * plateau_hx, 2 * crown_hy, corner_r);
    }
}

// Places children on the +X bevel: local X runs down the slope (outward),
// local Y = finger axis, local Z = outward surface normal.
module on_bevel_a() {
    translate([(plateau_hx + crown_hx) / 2, 0, (top_z + crown_top_z) / 2])
        rotate([0, bevel_ang, 0]) children();
}

// Places children on the +X side panel: local X = +Y, local Y = +Z, local Z = +X.
module on_panel_a() {
    translate([crown_hx, 0, 0]) rotate([90, 0, 90]) children();
}

// ----- top face -----

module top_cuts() {
    // Blue inset inside the stone border
    color(blue) translate([0, 0, floor_z])
        linear_extrude(inset_depth + 1) offset(delta = -1.6) polygon(vesica(football_a, football_b));
}

module top_details() {
    // Pavé border around the football
    for (p = vesica_ring_pts(football_a, football_b, 0.85, 1.42))
        translate([p[0], p[1], top_z]) gem(0.62);
    // Corner stones between the football and the edge strips
    for (sx = [-1, 1], sy = [-1, 1], p = [[6.3, 9.9], [7.7, 8.7], [8.0, 7.1]])
        translate([sx * p[0], sy * p[1], top_z]) gem(0.55);

    // Trophy: marquise stone on top, stem, and silver base
    color(stone) translate([0, 5.7, floor_z - eps])
        hull() {
            linear_extrude(0.35) polygon(vesica(3.7, 2.05, 24));
            translate([0, 0, 1.35]) linear_extrude(0.05) polygon(vesica(2.4, 0.5, 12));
        }
    color(silver) translate([0, 0, floor_z - eps]) {
        linear_extrude(0.5) translate([-0.45, -4.2]) square([0.9, 6.6]);
        linear_extrude(inset_depth + 0.3)
            polygon([[-1.7, -4.2], [1.7, -4.2], [2.3, -7.4], [-2.3, -7.4]]);
    }

    // Gold year with pavé stones on the digits
    year_h = top_z + 0.9;
    color(gold) translate([0, -0.6, floor_z - eps])
        linear_extrude(year_h - floor_z + eps) rotate(-8) year_2d();
    intersection() {
        translate([0, -0.6, year_h - 0.2])
            linear_extrude(1.2) rotate(-8) offset(r = -0.4) year_2d();
        for (x = [-10 : 1.2 : 10], y = [-4 : 1.2 : 4])
            translate([x + (abs(round(y / 1.2)) % 2) * 0.6, y - 0.6, year_h]) gem(0.5);
    }
}

module year_2d() { fit_text(year, 19.5, 6.8, digit_font); }

// ----- edge strips (FANTASY / CHAMPION) -----

strip_w = 3.2;
strip_len = 2 * (crown_hy - corner_r) - 1.8;
strip_depth = 0.55;

module strip_cut() {
    color(dark) on_bevel_a() translate([0, 0, -strip_depth])
        linear_extrude(1) rrect(strip_w, strip_len, 0.8);
}

module strip_text(s) {
    // Letter tops face outward, reading along the strip like the reference
    color(silver) on_bevel_a() translate([0, 0, -strip_depth - eps])
        linear_extrude(strip_depth + eps) rotate(-90)
            fit_text(s, text_w(s, 1.9, strip_len - 1.6), 2.3);
}

// ----- side panels (names) -----

module panel_cut() {
    color(dark) on_panel_a() translate([0, (panel_lo + panel_hi) / 2, -panel_depth])
        linear_extrude(1) rrect(2 * panel_hy, panel_hi - panel_lo, 2);
}

module names_2d(line1, line2) {
    translate([0, panel_hi - 2.0]) fit_text(line1, text_w(line1, 2.3, 2 * panel_hy - 1), 3.0);
    translate([0, panel_hi - 6.0]) fit_text(line2, text_w(line2, 2.3, 2 * panel_hy - 1), 3.0);
}

module emblem_2d() { rotate(90) polygon(vesica(3.0, 1.35, 20)); }

module panel_details(line1, line2) {
    ph = panel_hi - panel_lo;
    on_panel_a() {
        // Sunburst ridges behind the names
        // (kept clear of the letters and emblem so the names read cleanly)
        color(silver) translate([0, 0, -panel_depth - eps]) linear_extrude(0.35 + eps)
            difference() {
                intersection() {
                    translate([0, (panel_lo + panel_hi) / 2]) offset(delta = -0.4) rrect(2 * panel_hy, ph, 2);
                    for (a = [12 : 8 : 168])
                        translate([0, panel_lo + 1.6]) rotate(a) translate([0, -0.22]) square([20, 0.44]);
                }
                offset(r = 0.6) names_2d(line1, line2);
                translate([0, panel_lo + 1.6]) offset(r = 0.6) emblem_2d();
            }
        // Names, raised to just proud of the panel
        color(silver) translate([0, 0, -panel_depth - eps]) linear_extrude(panel_depth + 0.05 + eps)
            names_2d(line1, line2);
        // Small football emblem at the bottom of the panel
        color(silver) translate([0, panel_lo + 1.6, -panel_depth - eps]) difference() {
            linear_extrude(panel_depth + 0.1) emblem_2d();
            translate([0, 0, panel_depth - 0.2]) linear_extrude(1) {
                square([3.0, 0.3], center = true);
                for (x = [-1, -0.33, 0.33, 1]) translate([x, 0]) square([0.25, 1.1], center = true);
            }
        }
    }
}

// ---------- assembly ----------

module side_a_features() { strip_text(strip_a); panel_details(side_a_1, side_a_2); }
module side_b_features() { rotate([0, 0, 180]) { strip_text(strip_b); panel_details(side_b_1, side_b_2); } }

module ring() {
    difference() {
        color(silver) head_and_band();
        rotate([90, 0, 0]) cylinder(r = r_i, h = 60, center = true);
        top_cuts();
        strip_cut();
        rotate([0, 0, 180]) strip_cut();
        panel_cut();
        rotate([0, 0, 180]) panel_cut();
    }
    // Keep everything added on top of the head out of the finger hole
    difference() {
        union() {
            top_details();
            side_a_features();
            side_b_features();
        }
        rotate([90, 0, 0]) cylinder(r = r_i, h = 60, center = true);
    }
}

if (show_colors) ring();
else union() ring();
