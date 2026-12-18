// Landscape mount for a bare Pixel 10 Pro XL. Uses landscape_mount.scad and only changes the phone values.
// Size from Google's spec sheet: 162.8 x 76.6 x 8.5 mm, 232 g.
// The camera sits in a pill-shaped island set in from both long edges. The ledge notch is cut
// all the way through the jaw so the island can never rest on a ledge.
// Lens position is estimated from photos (about +/-3 mm); the jaws' slots cover it.

include <landscape_mount.scad>

part = "assembly"; // [assembly, tray, holder, bracket_downhill, bracket_uphill, jaw_downhill, jaw_uphill]

phone_length = 162.8;
phone_width = 76.6;
phone_thickness = 8.5;
lens_from_top = 25;
camera_bar_notch = 40;
camera_bar_depth = 3.2;
