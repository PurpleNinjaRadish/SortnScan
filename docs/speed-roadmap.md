# Scan speed: what's done and what's next

The scan screen shows milliseconds per frame. Time per card when sorting is roughly:
settle time + (frames needed × time per frame) + route/feed time.

## Done (December 2026)

| Change | Where | Expected gain |
| --- | --- | --- |
| ONNX graph optimizations on, and XNNPACK (ONNX Runtime's ARM engine) when the phone supports it, with a start-up self-check against the old unoptimized setup | `vision/CardRecognizer.kt` | Usually the biggest single win; often 1.5–3× faster model time. Settings shows the engine in use. |
| Catalog search split across up to 4 cores, inner loop unrolled | `catalog/Catalog.kt` | Search time cut to about a quarter; matters most when the upside-down pass runs too |
| One reused frame buffer instead of a new one per frame | `MainViewModel.processFrame` | Less garbage collection, steadier frame times |
| Preview crop image rebuilt only when the match changes (or every 4 frames) | `MainViewModel.processFrame` | Saves a 448×448 bitmap per frame |
| Sorting accepts a very sure match (score ≥ 90%) after 2 matching frames instead of 3 | `MainViewModel.awaitCard` | About one frame less per card |
| Add + chime before route/feed | `MainViewModel.runSort` | Same speed; the next card is only loaded after the current one is scanned |

## Next, in rough order of value for effort

1. **Skip the camera-frame rotation.** Each frame is turned into a `Bitmap` and rotated with a matrix before
   recognition. Feed the unrotated frame and rotate the four corner points instead (the warp already takes any
   four corners), or crop with the rotation built into the warp. Saves a full-frame copy per frame.
2. **Lower the analysis resolution.** Frames are 1280×960 but the corner model only sees 384×384. Try 960×720
   and compare recognition on a test stack.
3. **Corner tracking.** When the card hasn't moved (corners within a few pixels), reuse the last corners and skip
   the corner model on alternate frames.
4. **Batch the upside-down pass.** When the upright score is under 80%, run both rotations in one embedder call
   (batch of 2) and score both queries in the same pass over the catalog.
5. **Learn the sorter's orientation.** The feeder always presents cards the same way up. After the first few
   cards, skip the upside-down pass while sorting unless a score drops.
6. **Set filter.** Let the user pick the sets in a stack (or "recent sets only") and search only those rows:
   faster and fewer wrong printings.
7. **Faster catalog index.** A two-stage search: a 32-number summary of each card for a quick shortlist of a few
   hundred, then the full 128-number check on the shortlist. Roughly 4–8× less work per search.
8. **Quantized models (int8).** Re-export Cornelius and Milo with int8 weights: smaller download and often 2×
   faster on phones. Needs an accuracy check against the full models on a labelled set of scans.
9. **GPU / NNAPI.** Try ONNX Runtime's NNAPI provider on Pixels; keep it only if the self-check passes and
   frame times improve.
10. **Overlap feeding and reading.** If the firmware can report "card in view" as soon as the feeder stops, start
    reading then instead of after a fixed settle time; a shorter `SETTLE_MS` for feeders that stop cleanly.
