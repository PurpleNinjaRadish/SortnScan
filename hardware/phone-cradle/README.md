# Phone cradle

Holds the phone flat, screen up, so its back camera looks straight down into the sorter's camera shroud
(about 150 mm to the card). It bolts to MAULT's printed **Camera Mount** arm with the same 1/4"-20 screw a
webcam would use. Fit was checked against MAULT's `Card Sorter.step`: the clamp only touches the arm's
faces and nothing collides with the arm or shroud.

![Cradle on the sorter](preview.png)

## Files

| File | What it is |
| --- | --- |
| `phone_cradle.scad` | OpenSCAD source; set your phone's size at the top |
| `phone_cradle_tray.stl` | Tray, print-ready (default phone size) |
| `phone_cradle_clamp.stl` | Arm clamp, print-ready |

The STLs are sized for a generic large phone: **165 × 77 × 9.5 mm with case**, main camera **22 mm from the top
and 22 mm from the left** (seen from the back, top edge up). For your phone, edit those values in the
`.scad` file and export each part (`part = "tray"` or `part = "clamp"`).

## Printing

- PLA or PETG, 0.2 mm layers, 3 to 4 walls, 20% infill.
- No supports needed: the tray prints floor-down, the clamp on its side (both already oriented).
- Print the clamp first and test-fit it on the arm.

## Hardware

- 2× M3×16 screws and 2× M3 nuts (nuts slide into the clamp's side slots) join tray and clamp.
- 1× 1/4"-20 × 1" screw and 1× 1/4"-20 hex nut (nut sits in the clamp's hex pocket) bolt the clamp to the arm.

## Assembly

1. Bolt the clamp to the Camera Mount arm so its two side ribs straddle the arm. The arm's slot gives about
   16 mm of height adjustment.
2. Screw the tray onto the clamp.
3. Slide the phone in from the open end, camera end first. It rests against the closed end.
4. Plug in a right-angle USB-C cable so the cable doesn't push the phone.
