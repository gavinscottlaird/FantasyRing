// Fantasy Football Championship Ring, v3
// Modeled on the reference "Fantasy League Champion" ring photos:
//   - raised football-shaped top, ringed by large round stones, with a polished
//     inner rim, blue inset, big marquise "trophy" stone + silver base, and a
//     large gold year paved with stones
//   - curved FANTASY / CHAMPION strips running along the long sides of the football
//   - tapered side panels on the shank with sunburst ridges, two lines of text
//     and a helmet emblem
//
// Datums (mm): origin = center of the finger hole.
//   Y = finger axis, Z = up through the top face.
//   +X = CHAMPION strip + Side A names, -X = FANTASY strip + Side B names.
//
// Recessed details are cut with a thin "skin" of the body (body minus a slightly
// shrunken copy) intersected with prisms projected sideways, so the dark channels
// and raised letters follow the curved and sloped surfaces like the cast ring.

/* [Personalization] */
year       = "2026";
side_a_1   = "CHUBA";       // Side A (+X), upper line
side_a_2   = "HUBBARD";     // Side A (+X), lower line
side_b_1   = "CHRISTIAN";   // Side B (-X), upper line
side_b_2   = "WATSON";      // Side B (-X), lower line
strip_a    = "CHAMPION";
strip_b    = "FANTASY";

/* [Fit] */
ring_size_id   = 18.5;   // US 8.5
fit_clearance  = 0.4;    // print allowance; wide rings fit snug

/* [Shape] */
shank_thick  = 2.2;      // band thickness at the bottom
shank_width  = 8;        // band width (along the finger) at the bottom
top_height   = 7.0;      // top face height above the finger hole
football_a   = 11;       // football half-length (along the finger)
football_b   = 8.4;      // football half-width (across)
head_hx      = 12.2;     // side panel plane (X) where the strips end
head_flat_hy = 8.5;      // half-length of the flat side panels at their top
strip_drop   = 4.4;      // vertical height of the curved strips

/* [Preview] */
show_colors = true;

/* [Hidden] */
$fn = 96;
eps = 0.02;
digit_font = "Arial Black";
text_font  = "Arial Black";

r_i   = (ring_size_id + fit_clearance) / 2;
r_o   = r_i + shank_thick;
top_z = r_i + top_height;
chamfer_z = top_z - 0.6;
base_z = chamfer_z - strip_drop;     // bottom of the strips / top of side panels

skin       = 0.6;                    // depth of dark recesses
ridge_skin = 0.3;                    // depth of the sunburst ridges' tops
inset_depth = 0.6;

silver = "#C9D0D8";
gold   = "#E2B140";
blue   = "#1D3FB8";
dark   = "#161B28";
stone  = "#F5F8FC";

assert(ring_size_id >= 14 && ring_size_id <= 25, "Inside diameter should be 14 to 25 mm");
assert(head_hx > r_o, "Side panels must sit outside the band");
assert(top_z - inset_depth - r_i > 5, "Top is too thin over the finger hole");

// ---------- 2D helpers ----------

function vesica_R(a, b) = (a * a + b * b) / (2 * b);
function vesica(a, b, n = 48) =
    let(R = vesica_R(a, b), c = R - b, phi = asin(a / R))
    concat(
        [for (i = [0 : n])     let(t = -phi + 2 * phi * i / n) [-c + R * cos(t),  R * sin(t)]],
        [for (i = [1 : n - 1]) let(t = -phi + 2 * phi * i / n) [ c - R * cos(t), -R * sin(t)]]
    );

// Evenly spaced points along a football outline grown by d (negative = inset).
function vesica_ring_pts(a, b, d, spacing) =
    let(R = vesica_R(a, b), c = R - b, Ri = R + d,
        tmax = acos(c / Ri),
        k = max(2, round(2 * tmax * PI / 180 * Ri / spacing)))
    concat(
        [for (i = [0 : k - 1]) let(t = -tmax + 2 * tmax * i / k) [-c + Ri * cos(t),  Ri * sin(t)]],
        [for (i = [0 : k - 1]) let(t = -tmax + 2 * tmax * i / k) [ c - Ri * cos(t), -Ri * sin(t)]]
    );

module football2d(grow = 0) {
    if (grow > 0) offset(r = grow) polygon(vesica(football_a, football_b));
    else if (grow < 0) offset(delta = grow) polygon(vesica(football_a, football_b));
    else polygon(vesica(football_a, football_b));
}

// Outline of the head where the strips meet the side panels: the football grown
// outward, squared off into flat side panels.
module head_base2d() {
    hull() {
        football2d(1.6);
        offset(r = 2.5) square([2 * head_hx - 5, 2 * head_flat_hy - 1], center = true);
    }
}

module fit_text(s, w, h, font = text_font) {
    resize([w, h]) text(s, size = 10, font = font, halign = "center", valign = "center");
}
function text_w(s, per_char, max_w) = min(max_w, len(s) * per_char);

module rounded(r) { offset(r = r) offset(delta = -r) children(); }

// ---------- body ----------

module slice(z) { translate([0, 0, z - eps]) linear_extrude(eps) children(); }

// shrink > 0 gives the inner copy used to cut recesses into the surface
module body(shrink = 0) {
    hull() {
        rotate([90, 0, 0]) cylinder(r = r_o - shrink, h = shank_width - 2 * shrink, center = true);
        slice(top_z)     offset(delta = -shrink) football2d(0.8);
        slice(chamfer_z) offset(delta = -shrink) football2d(1.15);
        slice(base_z)    offset(delta = -shrink) head_base2d();
    }
}

module skin_of(depth) { difference() { body(-0.5); body(depth); } }   // grown outward so the cut never shares a surface with the body

// A 2D shape drawn as seen from +X (right = +Y, up = +Z), pushed through the +X half.
module prism_x() { rotate([90, 0, 90]) linear_extrude(30) children(); }

// Recess on the +X side: the 2D shape is cut 'depth' deep, following the surface.
module side_recess(depth) { intersection() { skin_of(depth); prism_x() children(); } }

// ---------- stones ----------

module gem(r = 0.72) {
    color(stone) translate([0, 0, -0.12]) scale([1, 1, 0.8]) sphere(r = r, $fn = 12);
}

// ---------- top face ----------

lip_out = -1.0;     // polished rim inside the stone ring
lip_in  = -1.45;
year_center = [0, -0.9];
year_angle  = -12;

module year2d() { fit_text(year, 18.0, 5.9, digit_font); }

module top_cuts() {
    color(blue) translate([0, 0, top_z - inset_depth])
        linear_extrude(inset_depth + 1) football2d(lip_in);
}

module top_details() {
    floor_z = top_z - inset_depth;
    // Big round stones around the football, right at its edge
    for (p = vesica_ring_pts(football_a, football_b, 0.0, 1.55))
        translate([p[0], p[1], top_z]) gem(0.72);
    // Polished inner rim
    color(silver) translate([0, 0, top_z - eps]) linear_extrude(0.25 + eps)
        difference() { football2d(lip_out); football2d(lip_in); }

    // Marquise stone (the trophy's football)
    color(stone) translate([0, 4.9, floor_z - eps])
        hull() {
            linear_extrude(0.4) polygon(vesica(3.4, 2.0, 24));
            translate([0, 0, 1.7]) linear_extrude(0.05) polygon(vesica(2.2, 0.45, 12));
        }
    // Trophy base below the year
    color(silver) translate([0, 0, floor_z - eps]) linear_extrude(inset_depth + 0.35)
        polygon([[-1.6, -4.0], [1.6, -4.0], [2.3, -7.3], [-2.3, -7.3]]);

    // Gold year: solid digits, tops dished and filled with stones
    year_top = top_z + 0.7;
    translate([year_center[0], year_center[1], 0]) rotate(year_angle) {
        color(gold) difference() {
            translate([0, 0, floor_z - eps]) linear_extrude(year_top - floor_z + eps) year2d();
            translate([0, 0, year_top - 0.3]) linear_extrude(1) offset(delta = -0.35) year2d();
        }
        intersection() {
            translate([0, 0, year_top - 0.35]) linear_extrude(1) offset(delta = -0.42) year2d();
            for (x = [-9.5 : 1.15 : 9.5], j = [-3 : 3])
                translate([x + (abs(j) % 2) * 0.575, j * 1.0, year_top - 0.25]) gem(0.6);
        }
    }
}

// ---------- curved strips (FANTASY / CHAMPION) ----------

strip_lo = base_z + 0.45;
strip_hi = chamfer_z - 0.4;
strip_hy = 9.6;

module strip_letters(s) {
    // Upside down from the side, so the letters read from above with their tops
    // toward the outside edge, like the reference ring.
    translate([0, (strip_lo + strip_hi) / 2]) rotate(180)
        fit_text(s, text_w(s, 2.1, 2 * strip_hy - 2.4), strip_hi - strip_lo - 0.9);
}

module strip_cut(s) {
    color(dark) side_recess(skin)
        difference() {
            translate([0, (strip_lo + strip_hi) / 2]) rounded(1.0)
                square([2 * strip_hy, strip_hi - strip_lo], center = true);
            strip_letters(s);
        }
}

// ---------- side panels ----------

panel_top = base_z - 0.6;
panel_bot = 0.6;
// Half-width of the flat side face at height z (it tapers from the head down to the band)
function face_hw(z) = shank_width / 2 + (head_flat_hy - shank_width / 2) * (z + 0.55) / (base_z + 0.55);

module panel2d() {
    rounded(1.2) polygon([
        [-(face_hw(panel_bot) - 1.0), panel_bot], [face_hw(panel_bot) - 1.0, panel_bot],
        [face_hw(panel_top) - 1.0, panel_top], [-(face_hw(panel_top) - 1.0), panel_top]]);
}

line1_z = panel_top - 2.0;
line2_z = panel_top - 5.4;
emblem_z = panel_bot + 2.0;

module names2d(l1, l2) {
    translate([0, line1_z]) fit_text(l1, text_w(l1, 2.0, 2 * face_hw(line1_z) - 2.6), 2.8);
    translate([0, line2_z]) fit_text(l2, text_w(l2, 2.0, 2 * face_hw(line2_z) - 2.6), 2.8);
}

// Small football helmet, facing right
module helmet2d() {
    translate([-0.5, 0]) {
        difference() {
            union() {
                circle(r = 1.7, $fn = 40);
                translate([0.3, -1.6]) square([1.5, 1.2]);
            }
            translate([1.0, -0.9]) square([2, 0.55]);   // face opening
            translate([-0.2, -0.25]) circle(r = 0.4, $fn = 20);  // ear hole
        }
        translate([2.0, -1.6]) square([0.35, 1.6]);    // face mask
        translate([1.1, -1.25]) square([1.25, 0.3]);
    }
}

module ridges2d() {
    for (a = [12 : 12 : 168])
        translate([0, emblem_z]) rotate(a) translate([0, -0.22]) square([20, 0.44]);
}

// Sunburst ridges, kept clear of the names and the helmet
module ridges_clear2d(l1, l2) {
    offset(r = 0.12) offset(delta = -0.12) difference() {   // drops slivers too thin to print
        ridges2d();
        offset(r = 0.7) names2d(l1, l2);
        translate([0, emblem_z]) offset(r = 0.6) helmet2d();
    }
}

module panel_cuts(l1, l2) {
    // Background down to full depth, leaving names, helmet and ridges standing
    color(dark) side_recess(skin) difference() {
        panel2d();
        names2d(l1, l2);
        translate([0, emblem_z]) helmet2d();
        intersection() { offset(delta = -0.3) panel2d(); ridges_clear2d(l1, l2); }
    }
    // Ridges sit lower than the names
    // (grown slightly into the background cut so the two cuts never share a wall)
    color("#7E8796") side_recess(ridge_skin) intersection() {
        offset(delta = -0.25) panel2d();
        offset(delta = 0.05) ridges_clear2d(l1, l2);
    }
}

// ---------- assembly ----------

module side_cuts_a() { strip_cut(strip_a); panel_cuts(side_a_1, side_a_2); }
module side_cuts_b() { rotate([0, 0, 180]) { strip_cut(strip_b); panel_cuts(side_b_1, side_b_2); } }

module ring() {
    difference() {
        color(silver) body();
        rotate([90, 0, 0]) cylinder(r = r_i, h = 60, center = true);
        top_cuts();
        side_cuts_a();
        side_cuts_b();
    }
    top_details();
}

// Preview-only turn of the whole ring, for matching photo angles
preview_rotate = [0, 0, 0];

rotate(preview_rotate)
    if (show_colors) ring();
    else union() ring();
