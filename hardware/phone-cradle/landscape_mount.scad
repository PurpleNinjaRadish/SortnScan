// SortnScan landscape phone mount for MAULT's camera shroud
//
// The phone lies landscape across the sorter, screen up, on two of MAULT's "Camera Mount" arms:
// the usual arm on the shroud's high (downhill) side and a second copy bolted to the matching
// 2 holes on the opposite side. Each arm gets a bracket (M5 bolt and nut through the arm's slot,
// about 32 mm of height adjustment). Each bracket carries a jaw that holds one long edge of the
// phone. The jaws sit on M3 screws in 30 mm slots, so the phone slides +/-15 mm left and right.
//
// Coordinates: the shroud's own frame, measured from MAULT's Card Sorter.step and Camera Mount.step.
// z points up the camera axis (the shroud mouth is tilted 30 degrees), x runs between the two arms
// (+x is the original arm, the downhill side), y runs across the sorter.
//
// Parts (export each):
//   bracket_downhill, bracket_uphill   (mirror images, one per arm)
//   tray: one piece with a solid floor, closed top end and camera bar slot, slides on both bracket shelves
//   holder: the same as an open frame (three crossbars instead of a floor), lighter and quicker to print
//   jaw_downhill, jaw_uphill: the same holder as two separate jaws (smaller prints)
//   assembly (preview only)

/* [Part to export] */
part = "assembly"; // [assembly, tray, holder, bracket_downhill, bracket_uphill, jaw_downhill, jaw_uphill]

/* [Phone (default: bare Pixel 7 Pro)] */
phone_length = 162.9;
phone_width = 76.6;
phone_thickness = 8.9;
fit_clearance = 0.6;
lens_from_top = 26;        // phone's top edge to the centre of the main lens
camera_bar_notch = 36;     // gap in the ledges for a full-width camera bar; 0 for none
camera_bar_depth = 2.8;    // how far the bar sticks out of the back

/* [Sorter geometry (from MAULT's CAD, don't change)] */
centre_x = -21.35;         // middle between the two arms' mounting holes
arm_inner_x = 16.8;        // face of the arm towards the shroud opening
arm_outer_x = 23.8;
arm_y0 = 23.5;
arm_y1 = 48.5;
arm_top_z = 378.8;
slot_bottom_z = 333.8;     // centres of the arm slot's two ends
slot_top_z = 366.4;
lens_y = 36;               // middle of the shroud opening across the sorter

/* [Hardware] */
m5_hole = 5.5;
m5_nut_flats = 8.1;
m5_nut_depth = 4.3;
m3_hole = 3.4;
m3_nut_flats = 5.8;
m3_nut_depth = 2.8;
slide_travel = 15;         // each way

/* [Print] */
plate_thickness = 7;
shelf_thickness = 6;
flange_thickness = 3.2;
ledge_depth = 5;
wall_thickness = 2.4;
lip_overhang = 1.6;
lip_thickness = 1.4;
uphill_wall_height = 3;

$fn = 48;

edge_x = centre_x + (phone_width + fit_clearance) / 2;   // phone's downhill long edge
shelf_bottom_z = arm_top_z + 1.2;                        // with the bolt at the bottom of the slot
bolt_min_z = slot_bottom_z + 4;                         // the arm's foot fillet stops the plate lower down
bolt_drop = shelf_bottom_z - bolt_min_z;
shelf_top_z = shelf_bottom_z + shelf_thickness;
phone_back_z = shelf_top_z + flange_thickness;
plate_x0 = arm_outer_x;
plate_x1 = arm_outer_x + plate_thickness;
plate_y0 = arm_y0 - 5;
plate_y1 = arm_y1 + 5;
plate_bottom_z = bolt_min_z - 8;
fillet_line = arm_outer_x + slot_bottom_z + 0.8;           // bevel x + z = this clears the arm's 45 degree foot fillet
shelf_x0 = edge_x - ledge_depth - 3;
screw_x = arm_outer_x + 0.4;
screw_y = [lens_y + 34, lens_y + 64];
shelf_y0 = lens_y - lens_from_top - 8;
shelf_y1 = lens_y + 64 + slide_travel + 12;
rib_x0 = plate_x1 - 3;
jaw_y0 = lens_y - lens_from_top - fit_clearance / 2 - 3;
jaw_y1 = lens_y + 105;
wall_x0 = edge_x + 0.4;
wall_x1 = wall_x0 + wall_thickness;

module slot_y(x, y, length, d, z0, h) {
    hull() for (dy = [-length / 2, length / 2]) translate([x, y + dy, z0]) cylinder(d = d, h = h);
}

module hex_pocket(flats, depth) {
    cylinder(d = flats / cos(30), h = depth, $fn = 6);
}

module bracket() {
    difference() {
        union() {
            translate([shelf_x0, shelf_y0, shelf_bottom_z])
                cube([plate_x1 - shelf_x0, shelf_y1 - shelf_y0, shelf_thickness]);
            translate([plate_x0, plate_y0, plate_bottom_z])
                cube([plate_thickness, plate_y1 - plate_y0, shelf_top_z - plate_bottom_z]);
            translate([rib_x0, shelf_y0, shelf_bottom_z - 10])
                cube([plate_x1 - rib_x0, shelf_y1 - shelf_y0, 10.01]);
            for (y = [plate_y0, plate_y1 - 4])
                hull() {
                    translate([plate_x0, y, shelf_bottom_z - 0.01]) cube([plate_thickness, 4, 0.01]);
                    translate([plate_x0, y, shelf_bottom_z - 18]) cube([0.01, 4, 0.01]);
                    translate([plate_x0 - 12, y, shelf_bottom_z - 0.01]) cube([0.01, 4, 0.01]);
                }
        }
        translate([plate_x0 - 1, lens_y, bolt_min_z]) rotate([0, 90, 0]) cylinder(d = m5_hole, h = plate_thickness + 2);
        translate([0, plate_y1 + 1, 0]) rotate([90, 0, 0]) linear_extrude(plate_y1 - plate_y0 + 2)
            polygon([[plate_x0 - 1, fillet_line - (plate_x0 - 1)], [plate_x1 + 1, fillet_line - (plate_x1 + 1)],
                     [plate_x1 + 1, plate_bottom_z - 10], [plate_x0 - 1, plate_bottom_z - 10]]);
        translate([plate_x1 - m5_nut_depth, lens_y, bolt_min_z]) rotate([0, 90, 0]) rotate([0, 0, 30])
            hex_pocket(m5_nut_flats, m5_nut_depth + 1);
        for (y = screw_y) {
            translate([screw_x, y, shelf_bottom_z - 11]) cylinder(d = m3_hole, h = shelf_thickness + 12);
            translate([screw_x, y, shelf_bottom_z - 11]) rotate([0, 0, 30]) hex_pocket(m3_nut_flats, 11 + m3_nut_depth);
        }
    }
}

module jaw(lipped) {
    wall_top = phone_back_z + phone_thickness + fit_clearance + (lipped ? lip_thickness : 0);
    difference() {
        union() {
            translate([edge_x - ledge_depth, jaw_y0, shelf_top_z])
                cube([plate_x1 - (edge_x - ledge_depth), jaw_y1 - jaw_y0, flange_thickness]);
            translate([wall_x0, jaw_y0, shelf_top_z])
                cube([wall_thickness, jaw_y1 - jaw_y0, lipped ? wall_top - shelf_top_z : flange_thickness + uphill_wall_height]);
            if (lipped)
                translate([edge_x - lip_overhang, jaw_y0, wall_top - lip_thickness])
                    cube([wall_x1 - (edge_x - lip_overhang), jaw_y1 - jaw_y0, lip_thickness]);
            translate([edge_x - ledge_depth, jaw_y0, shelf_top_z])
                cube([wall_x1 - (edge_x - ledge_depth), 3, flange_thickness + 5]);
        }
        for (y = screw_y)
            slot_y(screw_x, y, 2 * slide_travel, m3_hole, shelf_top_z - 1, flange_thickness + 2);
        if (camera_bar_notch > 0)
            translate([edge_x - ledge_depth - 1, lens_y - camera_bar_notch / 2, phone_back_z - camera_bar_depth])
                cube([ledge_depth + 1 + 0.4, camera_bar_notch, camera_bar_depth + 1]);
    }
}

module holder() {
    uphill_edge_x = 2 * centre_x - edge_x;
    jaw(true);
    mirror_to_uphill() jaw(false);
    for (y = [jaw_y0, lens_y + 52, jaw_y1 - 12])
        translate([uphill_edge_x - 1, y, shelf_top_z]) cube([edge_x - uphill_edge_x + 2, 12, flange_thickness]);
}

module tray() {
    uphill_edge_x = 2 * centre_x - edge_x;
    floor_y0 = jaw_y0;
    difference() {
        union() {
            jaw(true);
            mirror_to_uphill() jaw(false);
            translate([uphill_edge_x - 1, floor_y0, shelf_top_z]) cube([edge_x - uphill_edge_x + 2, jaw_y1 - floor_y0, flange_thickness]);
            translate([uphill_edge_x - 1, floor_y0, shelf_top_z]) cube([edge_x - uphill_edge_x + 2, 3, flange_thickness + 5]);
        }
        if (camera_bar_notch > 0)
            translate([uphill_edge_x - ledge_depth - 2, lens_y - camera_bar_notch / 2, shelf_top_z - 1])
                cube([edge_x - uphill_edge_x + 2 * ledge_depth + 4, camera_bar_notch, flange_thickness + 2]);
        translate([uphill_edge_x + 12, lens_y + camera_bar_notch / 2 + 12, shelf_top_z - 1])
            hull() for (x = [0, edge_x - uphill_edge_x - 24], y = [0, jaw_y1 - lens_y - camera_bar_notch / 2 - 36])
                translate([x, y, 0]) cylinder(r = 6, h = flange_thickness + 2);
    }
}

module mirror_to_uphill() {
    translate([centre_x, 0, 0]) mirror([1, 0, 0]) translate([-centre_x, 0, 0]) children();
}

module phone_box() {
    translate([centre_x - (phone_width) / 2, jaw_y0 + 3 + fit_clearance / 2, phone_back_z])
        cube([phone_width, phone_length, phone_thickness]);
}

module print_flat(z_floor) {
    translate([0, 0, -z_floor]) children();
}

if (part == "bracket_downhill") rotate([180, 0, 0]) translate([0, 0, -shelf_top_z]) bracket();
else if (part == "bracket_uphill") rotate([180, 0, 0]) translate([0, 0, -shelf_top_z]) mirror_to_uphill() bracket();
else if (part == "tray") print_flat(shelf_top_z) tray();
else if (part == "holder") print_flat(shelf_top_z) holder();
else if (part == "jaw_downhill") print_flat(shelf_top_z) jaw(true);
else if (part == "jaw_uphill") print_flat(shelf_top_z) mirror_to_uphill() jaw(false);
else {
    color("orange") bracket();
    color("orange") mirror_to_uphill() bracket();
    color("green") tray();
    %phone_box();
}

echo(str("phone back ", phone_back_z, " mm up the camera axis, bolt ", bolt_drop, " mm below the shelf"));
