# Phone cradle

## Landscape mount on two arms (current design)

![Landscape mount on the shroud](landscape_preview.png)

The phone lies **landscape across the sorter**, screen up, held by one jaw on each long edge. Each jaw sits on a
bracket bolted to one of **two MAULT Camera Mount arms**: the usual arm, and a second copy on the matching pair of
holes on the opposite side of the shroud. Defaults are for a **bare Pixel 7 Pro**; change the values at the top of
`landscape_mount.scad` for another phone.

| File | Print | Notes |
| --- | --- | --- |
| `landscape_bracket_downhill.stl` | 1 | Goes on the original arm (the shroud's high side) |
| `landscape_bracket_uphill.stl` | 1 | Mirror image, for the second arm |
| `landscape_tray_pixel_7_pro.stl` | 1 | **One-piece tray**: solid floor, closed top end, full-width camera bar slot (like the original portrait tray); slides on both shelves |
| `landscape_holder_pixel_7_pro.stl` | or 1 | **One-piece phone holder** (recommended): both jaws joined by 3 crossbars, slides on both shelves |
| `landscape_jaw_downhill.stl` + `landscape_jaw_uphill.stl` | 1 each | Same holder as two separate jaws, if you'd rather print smaller parts |
| MAULT Camera Mount arm | 2 | From MAULT's Plate 5 |

All four parts are already oriented to print without supports (PETG or PLA, 4 walls, 30% infill).

**Hardware**

- 4× M3×6 screws: 2 per arm into the shroud (the second arm uses the 2 holes opposite the first).
- 2× M5×16 bolts, 2× M5 nuts, 2× M5 washers: bolt from the arm's inner face, through its slot and the
  bracket, into the hex pocket on the bracket's outside. Sliding it in the slot gives about 28 mm of height.
- 4× M3×12 screws, 4× M3 washers, 4× M3 nuts: the nuts press into the pockets under each bracket shelf; the
  screws go down through the jaw's 30 mm slots. Loosen them to slide the phone ±15 mm left or right.

**Assembly**

1. Screw both arms to the shroud.
2. Bolt a bracket to each arm, shelf on top, at the same slot height on both sides.
3. Set the holder on both shelves, lipped side on the downhill bracket, and put in its 4 screws loosely.
4. Tuck the phone's edge under the downhill lip, lower the other edge onto the uphill jaw, and push it until its
   top edge touches the stops at the jaw ends. The camera bar drops into the notch in each ledge.
5. Open the camera in the app, slide the holder until the card is centred left to right, then tighten.

The main lens ends up about 20 mm off the shroud's centre toward the uphill side. The app finds the card
anywhere in the picture, so this doesn't matter.

Fit was checked against MAULT's `Card Sorter.step` and `Camera Mount.step` with the brackets at the bottom,
middle and top of the slot: only the brackets' flat faces touch the arms, and nothing touches the shroud or
the phone.

### Pixel 10 Pro XL

`pixel_10_pro_xl_tray.stl` (one-piece tray) or `pixel_10_pro_xl_holder.stl` (open frame), plus `pixel_10_pro_xl_bracket_downhill.stl` and
`pixel_10_pro_xl_bracket_uphill.stl` are the same mount (the `pixel_10_pro_xl_jaw_*` files are the two-piece option) sized for a **bare Pixel 10 Pro XL**
(162.8 × 76.6 × 8.5 mm, from Google's spec sheet). Its camera sits in a pill-shaped island, so the notch in each
ledge is 40 mm long and cut all the way through. Hardware and assembly are the same as above. The source is
`pixel_10_pro_xl_landscape.scad`.

### Original tray on the rails

`pixel_7_pro_rail_tray.stl` is the original portrait tray (`pixel_7_pro_cradle_tray.stl`), unchanged, with one tab
added on each long side. Each tab has two 30 mm M3 slots that line up with the nuts in the bracket shelves, so the
tray bolts on landscape across the sorter and slides ±15 mm. `pixel_10_pro_xl_rail_tray.stl` is the same for the
Pixel 10 Pro XL (tray source `pixel_10_pro_xl_cradle.scad`). Print it with the two landscape brackets and use the
same 4× M3×12 screws, washers and nuts. Source: `rail_tray.scad` (set `tray_file` to any tray made from
`phone_cradle.scad`).

![Original tray on the rails](rail_tray_preview.png)

## Older single-arm cradle (portrait)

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
| `phone_cradle_clamp.stl` | Arm clamp, print-ready (same clamp for every phone) |
| `pixel_7_pro_cradle.scad` | Pixel 7 Pro settings (uses `phone_cradle.scad`) |
| `pixel_7_pro_cradle_tray.stl` | Tray for a bare Pixel 7 Pro, with a full-width slot for its camera bar |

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

## Pixel 7 Pro

The Pixel's camera bar runs the full width of the back and sticks out about 2.6 mm, so a flat floor would rock
the phone. `pixel_7_pro_cradle_tray.stl` has a 34 mm slot across the floor that the bar drops into, so the
glass back lies flat. It's sized for the **bare phone** (162.9 × 76.6 × 8.9 mm): take the case off, or add
your case's thickness to the sizes in `pixel_7_pro_cradle.scad` and export again.

The main 50 MP lens is set at 26 mm from the top and 18 mm from the left edge (seen from the back, top edge
up), estimated from photos. Check it with calipers before printing; a few millimetres off only moves the card
slightly in the picture. Print it with the usual `phone_cradle_clamp.stl`.

