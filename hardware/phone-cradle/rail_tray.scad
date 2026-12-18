// The original portrait cradle tray, unchanged, plus one tab on each long side that bolts it
// landscape onto the two rails (bracket shelves) of landscape_mount.scad.
// Each tab has two 30 mm slots for M3 screws with washers, so the tray slides +/-15 mm.
// Coordinates are the tray's own print frame (x along the phone, y across it, z up from the floor).

/* [Tray to use] */
tray_file = "pixel_7_pro_cradle_tray.stl";

/* [Fit to the rails (from landscape_mount.scad, don't change)] */
tray_wall_y_min = -20.4;     // tray's outer side walls
tray_wall_y_max = 61.8;
rail_reach = 11.05;          // bracket shelf runs this far past each tray wall
slot_y_from_wall = 4.45;     // slot centre, measured out from the tray wall
slot_x = [-74.4, -104.4];    // slot centres along the tray, over the nuts in the shelves
slot_length = 30;
tab_x = [-126.4, -52.4];     // tab extent along the tray
tab_thickness = 3.2;
m3_hole = 3.4;

$fn = 48;

module slot(x, y) {
    hull() for (dx = [-slot_length / 2, slot_length / 2])
        translate([x + dx, y, -1]) cylinder(d = m3_hole, h = tab_thickness + 2);
}

module tab(y_wall, outward) {
    y0 = outward > 0 ? y_wall - 1 : y_wall - rail_reach;
    difference() {
        translate([tab_x[0], y0, 0]) cube([tab_x[1] - tab_x[0], rail_reach + 1, tab_thickness]);
        for (x = slot_x) slot(x, y_wall + outward * slot_y_from_wall);
    }
}

import(tray_file, convexity = 6);
tab(tray_wall_y_max, 1);
tab(tray_wall_y_min, -1);
