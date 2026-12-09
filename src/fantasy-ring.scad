// Fantasy football championship ring
// Parametric OpenSCAD source. Units: millimeters.
//
// Datums: the finger hole runs along the Y axis, centered on the origin.
// +Z is "up" through the top face. The two flat sides face +Y and -Y.

/* [Fit] */
ring_size_us   = 8.5;
// Inside diameter for US 8.5 is about 18.5 mm (circumference about 58.3 mm).
inner_d_nominal = 18.5;
// Extra clearance because printed holes come out a little small.
fit_allowance  = 0.2;

/* [Band] */
band_bottom_width = 7;    // width of the band under the finger
band_thickness    = 2.4;  // wall thickness at the bottom of the band
side_width        = 17;   // width across the flat sides near the top

/* [Top face] */
top_length  = 22;   // across the finger (X)
top_height  = 7.0;  // top face height above the finger hole
corner_cut  = 2.0;  // chamfer on the top face corners (octagon look)
rim_width   = 0.9;  // raised border around the top face

/* [Text] */
year_text    = "2026";
top_line     = "FANTASY";
bottom_line  = "CHAMPION";
side_a_lines = ["CHUBA", "HUBBARD"];
side_b_lines = ["CHRISTIAN", "WATSON"];
font         = "Liberation Sans:style=Bold";
year_size    = 4.6;
small_size   = 1.9;
side_size    = 2.0;
relief       = 0.6;  // how far raised lettering stands up

$fn = 120;

// ---------- derived ----------
inner_r = (inner_d_nominal + fit_allowance) / 2;
outer_r = inner_r + band_thickness;
top_z   = inner_r + top_height;

assert(inner_r > 7 && inner_r < 13, "Inner diameter looks wrong for a ring");
assert(side_width > band_bottom_width, "Sides should be wider than the band");
assert(top_length > 2 * outer_r - 6, "Top should overhang the band a bit");

// Octagonal top plate outline in XY.
module top_outline(inset = 0) {
    offset(delta = -inset) octagon();
}

module octagon() {
    L = top_length;
    W = side_width;
    c = corner_cut;
    polygon([[-L/2 + c, -W/2], [L/2 - c, -W/2], [L/2, -W/2 + c], [L/2, W/2 - c],
             [L/2 - c, W/2], [-L/2 + c, W/2], [-L/2, W/2 - c], [-L/2, -W/2 + c]]);
}

module ring_body() {
    hull() {
        // narrow band all the way round
        rotate([90, 0, 0]) cylinder(r = outer_r, h = band_bottom_width, center = true);
        // wide upper half with flat sides
        intersection() {
            rotate([90, 0, 0]) cylinder(r = outer_r + 1.2, h = side_width, center = true);
            translate([-50, -50, -1]) cube([100, 100, 100]);
        }
        // top plate
        translate([0, 0, top_z - 1]) linear_extrude(1) top_outline();
    }
}

module finger_hole() {
    rotate([90, 0, 0]) cylinder(r = inner_r, h = 100, center = true);
    // small comfort chamfers on both edges of the hole
    for (s = [-1, 1])
        translate([0, s * band_bottom_width / 2, 0])
            rotate([s * 90, 0, 0]) cylinder(r1 = inner_r + 0.5, r2 = inner_r - 0.6, h = 1.1, center = true);
}

module top_decoration() {
    translate([0, 0, top_z]) {
        // raised rim
        linear_extrude(relief) difference() { top_outline(0.3); top_outline(0.3 + rim_width); }
        // big year in the middle
        linear_extrude(relief)
            text(year_text, size = year_size, font = font, halign = "center", valign = "center");
        // small lines above and below
        translate([0,  5.3, 0]) linear_extrude(relief)
            text(top_line, size = small_size, font = font, halign = "center", valign = "center", spacing = 1.05);
        translate([0, -5.3, 0]) linear_extrude(relief)
            text(bottom_line, size = small_size, font = font, halign = "center", valign = "center", spacing = 1.05);
        // thin divider bars
        for (s = [-1, 1]) translate([-7, s * 3.6 - 0.2, 0]) cube([14, 0.4, relief * 0.7]);
    }
}

// Two lines of raised text on a flat side.
// side = +1 puts it on the +Y face, -1 on the -Y face; both read upright from outside.
module side_text(lines, side) {
    face_y = side * side_width / 2;
    center_z = (inner_r + top_z) / 2 + 0.3;
    gap = side_size * 1.3;
    translate([0, face_y, center_z])
        rotate([0, 0, side > 0 ? 180 : 0])
            rotate([90, 0, 0])
                for (i = [0 : len(lines) - 1])
                    translate([0, gap / 2 - i * gap, -0.01])
                        linear_extrude(relief + 0.01)
                            text(lines[i], size = side_size, font = font, halign = "center", valign = "center");
}

module fantasy_ring() {
    difference() {
        union() {
            ring_body();
            top_decoration();
            side_text(side_a_lines, -1);
            side_text(side_b_lines,  1);
        }
        finger_hole();
    }
}

fantasy_ring();
