// Original portrait cradle tray sized for a bare Pixel 10 Pro XL (162.8 x 76.6 x 8.5 mm, Google spec sheet).
// Lens position is estimated from photos (about +/-3 mm).

include <phone_cradle.scad>

part = "tray"; // [tray, clamp, assembly]

phone_length = 162.8;
phone_width  = 76.6;
phone_thickness = 8.5;
fit_clearance = 0.8;
lens_from_top  = 25;
lens_from_left = 18;
lens_window_length = 34;
lens_window_width  = 34;
camera_bar_from_top = 9;
camera_bar_length   = 34;
