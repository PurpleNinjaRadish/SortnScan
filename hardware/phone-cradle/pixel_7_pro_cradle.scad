// Pixel 7 Pro version of the phone cradle. Uses phone_cradle.scad and only changes the phone values.
// Values are for the bare phone (no case): 162.9 x 76.6 x 8.9 mm, 11.5 mm thick at the camera bar.
// The camera bar runs the full width of the back, so the tray floor has a full-width slot for it.
// Check with calipers before printing: lens_from_top and lens_from_left are measured off photos (about +/-3 mm).

include <phone_cradle.scad>

part = "tray"; // [tray, clamp, assembly]

phone_length = 162.9;
phone_width  = 76.6;
phone_thickness = 8.9;
fit_clearance = 0.8;

// Seen from the BACK, top edge up: the 50 MP main camera is the big lens at the left end of the pill.
lens_from_top  = 26;
lens_from_left = 18;
lens_window_length = 34;
lens_window_width  = 34;

camera_bar_from_top = 10; // generous: the bar's top edge sits about 13 mm down
camera_bar_length   = 34; // the bar is about 26 mm tall; extra room covers measuring error
