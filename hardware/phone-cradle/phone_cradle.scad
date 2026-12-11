// MAULT phone cradle for the Pi 3A+ / phone build
//
// Two parts, both print with no supports:
//   part = "tray"  : holds the phone flat, screen up, back camera looking down through the shroud
//   part = "clamp" : bolts to MAULT's printed "Camera Mount" arm with the 1/4"-20 screw the webcam used
// Join them with 2x M3x16 screws and 2x M3 nuts (the nuts slide into the clamp's side slots).
// Measure your phone WITH its case, set the values below, then export each part.

/* [Part to export] */
part = "tray"; // [tray, clamp, assembly]

/* [Phone, measured with its case] */
phone_length = 165;      // top edge to bottom (USB) edge
phone_width  = 77;
phone_thickness = 9.5;   // not counting the camera bump
fit_clearance = 0.8;

/* [Main camera lens, seen from the BACK of the phone with the top edge up] */
lens_from_top  = 22;     // top edge to the centre of the main lens
lens_from_left = 22;     // left edge to the centre of the main lens
lens_window_length = 48; // opening for the camera bump, along the phone
lens_window_width  = 44; // opening for the camera bump, across the phone

/* [Full-width camera bar (Pixel 6/7/8 style). Leave length at 0 for phones with a corner bump] */
camera_bar_from_top = 0; // top edge of the phone to the top edge of the bar
camera_bar_length   = 0; // bar height along the phone, plus clearance

/* [Sorter geometry, measured from MAULT's Card Sorter.step] */
lens_from_arm_face = 38; // arm inner face to the centre of the shroud opening
arm_width = 25;
arm_fit_clearance = 0.3;
tab_drop = 30;           // clamp top to the 1/4"-20 hole; the arm slot adds about 16 mm of height adjustment

/* [Print settings] */
floor_thickness = 2.6;
wall_thickness  = 2.4;
lip_overhang    = 1.2;
bridge_thickness = 5;
flange_thickness = 5;
tab_thickness   = 9;
rib_depth       = 5;
quarter_20_hole = 6.7;
quarter_20_nut_across_flats = 11.6;
quarter_20_nut_depth = 5.8;
m3_hole = 3.4;
m3_nut_across_flats = 5.8;
m3_nut_slot_height = 2.8;
m3_nut_below_flange = 3;

$fn = 48;

inner_length = phone_length + fit_clearance;
inner_width  = phone_width + fit_clearance;
wall_height  = phone_thickness + fit_clearance + 0.6;
minimum_bridge_length = 12;

phone_top_x = min(-lens_from_arm_face + lens_from_top, -wall_thickness - minimum_bridge_length);
phone_bottom_x = phone_top_x - inner_length;
phone_y_min = -lens_from_left;
phone_y_max = phone_y_min + inner_width;
bridge_start_x = phone_top_x + wall_thickness;

clamp_half_width = arm_width / 2 + arm_fit_clearance + 3;
clamp_top_z = -floor_thickness;
flange_bottom_z = clamp_top_z - flange_thickness;
quarter_20_hole_z = clamp_top_z - tab_drop;
tab_bottom_z = quarter_20_hole_z - 10;
m3_screw_x = -tab_thickness / 2;
m3_screw_y = [-7, 7];

module rounded_box(size, radius) {
    hull() for (x = [radius, size[0] - radius], y = [radius, size[1] - radius])
        translate([x, y, 0]) cylinder(r = radius, h = size[2]);
}

module tray() {
    difference() {
        union() {
            translate([phone_bottom_x, phone_y_min - wall_thickness, -floor_thickness])
                rounded_box([inner_length + wall_thickness, inner_width + 2 * wall_thickness, floor_thickness + wall_height], 3);
            translate([phone_bottom_x, phone_y_min - wall_thickness, wall_height - 1.2])
                cube([inner_length + wall_thickness, wall_thickness + lip_overhang, 1.2]);
            translate([phone_bottom_x, phone_y_max - lip_overhang, wall_height - 1.2])
                cube([inner_length + wall_thickness, wall_thickness + lip_overhang, 1.2]);
            translate([bridge_start_x - 0.01, phone_y_min - wall_thickness, -floor_thickness])
                rounded_box([-bridge_start_x + 0.01, inner_width + 2 * wall_thickness, bridge_thickness], 2);
        }
        translate([phone_bottom_x - 1, phone_y_min, 0])
            cube([inner_length + 1, inner_width, wall_height + 1]);
        intersection() {
            translate([phone_bottom_x, phone_y_min, -floor_thickness - 1])
                cube([inner_length, inner_width, floor_thickness + 2]);
            translate([-lens_from_arm_face - lens_window_length / 2, -lens_window_width / 2, -floor_thickness - 1])
                rounded_box([lens_window_length, lens_window_width, floor_thickness + 2], 4);
        }
        if (camera_bar_length > 0)
            translate([phone_top_x - camera_bar_from_top - camera_bar_length, phone_y_min, -floor_thickness - 1])
                cube([camera_bar_length, inner_width, floor_thickness + 2]);
        translate([phone_bottom_x + 25, phone_y_min + 12, -floor_thickness - 1])
            rounded_box([inner_length - 95, inner_width - 24, floor_thickness + 2], 6);
        for (x = [phone_bottom_x + 30, phone_top_x - 60])
            for (y = [phone_y_min - wall_thickness - 1, phone_y_max - 1])
                translate([x, y, wall_height - 4]) cube([6, wall_thickness + 2, 5]);
        for (y = m3_screw_y)
            translate([m3_screw_x, y, -floor_thickness - 1]) cylinder(d = m3_hole, h = bridge_thickness + 2);
    }
}

module clamp_solid() {
    translate([bridge_start_x, -clamp_half_width, flange_bottom_z])
        cube([-bridge_start_x, 2 * clamp_half_width, flange_thickness]);
    translate([-tab_thickness, -clamp_half_width, tab_bottom_z])
        cube([tab_thickness + rib_depth, 2 * clamp_half_width, clamp_top_z - tab_bottom_z]);
    hull() {
        translate([bridge_start_x, -clamp_half_width, flange_bottom_z - 0.01]) cube([0.01, 2 * clamp_half_width, 0.01]);
        translate([-tab_thickness - 0.01, -clamp_half_width, tab_bottom_z + 12]) cube([0.01, 2 * clamp_half_width, 0.01]);
        translate([-tab_thickness - 0.01, -clamp_half_width, flange_bottom_z - 0.01]) cube([0.01, 2 * clamp_half_width, 0.01]);
    }
}

module clamp() {
    difference() {
        clamp_solid();
        translate([0, -arm_width / 2 - arm_fit_clearance, tab_bottom_z - 1])
            cube([rib_depth + 1, arm_width + 2 * arm_fit_clearance, clamp_top_z - tab_bottom_z + 2]);
        translate([-tab_thickness - 1, 0, quarter_20_hole_z]) rotate([0, 90, 0])
            cylinder(d = quarter_20_hole, h = tab_thickness + 2);
        translate([-tab_thickness - 0.01, 0, quarter_20_hole_z]) rotate([0, 90, 0]) rotate([0, 0, 30])
            cylinder(d = quarter_20_nut_across_flats / cos(30), h = quarter_20_nut_depth, $fn = 6);
        for (y = m3_screw_y) {
            translate([m3_screw_x, y, flange_bottom_z - m3_nut_below_flange - m3_nut_slot_height - 4])
                cylinder(d = m3_hole, h = flange_thickness + m3_nut_below_flange + m3_nut_slot_height + 5);
            translate([-tab_thickness - 1, y - m3_nut_across_flats / 2, flange_bottom_z - m3_nut_below_flange - m3_nut_slot_height])
                cube([tab_thickness / 2 + 1 + m3_nut_across_flats / 2 + 0.5, m3_nut_across_flats, m3_nut_slot_height]);
        }
    }
}

if (part == "tray") translate([0, 0, floor_thickness]) tray();
else if (part == "clamp") translate([0, 0, clamp_half_width]) rotate([90, 0, 0]) clamp();
else { color("green") tray(); color("orange") clamp(); }
