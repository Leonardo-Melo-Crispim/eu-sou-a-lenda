VAMPIRE MANOR — ASSET PACK 0.7.0
HappyHustle

6 PixelLab Pro characters, 8 standing directions each (48 static sprites).
32 original furniture and prop designs, 16 construction tiles, 3 furnished rooms.
Native tiles: 32x32. Prop cells: 64x64, foot anchor 32,58.
Original character canvases: 48x48; read per-direction pivots in turnaround.json.
Aligned turnaround atlases: 64x64 cells, pivot 32,56. No scaling of character pixels.

All six characters have eight standing views and four-direction idle/walk animations. The pack includes 48 animation clips and 328 timed frames.
PNG character artwork is editable, flattened RGBA. No body-part character layers.
source/ contains two layered Aseprite environment documents, one layer per asset.
The tile kit is small and does not supply a full Wang/autotile set.
Furnished room layouts are examples; collision/navigation are not implemented.

Use nearest-neighbor filtering. See manifest.json for names, layouts and pivots.
Review page: ../index.html (separate from this customer archive).

COUNT ANIMATION EXPANSION
VAMPIRE COUNT — PIXELLAB IDLE & WALK 0.1.2

Pro character design, PixMiniMax idle and skeleton-guided V3 walk.
Four directions: south, east, north, west. 8 clips / 68 timeline frames.
Idle: 9 timed frames, 2160 ms loop. Read animation.json for per-frame timing.
Walk: 8 frames at 100 ms each, 800 ms loop. No root motion.
Aligned cells: 80x80; fixed foot pivot (40,70). Use nearest-neighbor filtering.

FRAME-BY-FRAME CLEANUP
Targeted, deterministic edits were applied using PixelLab pixelart_workbench.
Planted idle boot pixels were restored from reviewed reference frames; pale
rear-hand flashes were removed at the cape edges; idle endpoints now match
exactly; the first north-walk hair contour was repaired. Closed-eye holds
were shortened to 80–100 ms per frame while preserving each idle cycle.
The metadata records the PixelLab result IDs and changed pixels per frame.
31 of the 32 walk frames retain their previous pixels exactly. The final
idle reference hold replaces the generated endpoint, so timeline counts
include repeated poses. The original generation is retained in working files.

The rear cape obscures much of the leg motion. Mild generated face/arm
variation remains. Suggested entry indices and a 120 ms settling hold are
metadata guidance, not generated transition clips. The hall route is a staged
visual review, without collision, navigation or physical interaction.

COUNTESS ANIMATION EXPANSION
VAMPIRE COUNTESS — PIXELLAB IDLE & WALK 0.1.1

Pro character design; PixelLab PixMiniMax idle and skeleton-guided V3 walk.
Four directions: south, east, north, west. 8 clips / 68 timeline frames.
Idle: 9 timed frames, 2160 ms cycle. Walk: 8 frames, 100 ms each, 800 ms cycle.
The timed idle includes a repeated reference pose to close the loop exactly.
Read animation.json for per-frame timings and PixelLab cleanup provenance.
All aligned cells: 80x80; fixed foot pivot (40,70). No root motion.
Use nearest-neighbor filtering. Original generated frames were registered
with whole-pixel translation, then targeted PixelLab pixelart_workbench edits
stabilized the idle skirt/boots and side expressions and corrected spurious
exposed knee pixels. Walking limb poses were retained. Skirt folds still
vary modestly during movement.

Entry-frame indices and a 120 ms settling hold are suggested in metadata;
these are not separate generated transition clips. The furnished hall route
is a staged visual test without collision, navigation or furniture actions.

SECOND PIXELLAB CLEANUP
Head and hair details now remain consistent through the cycle, with the
original vertical motion retained. The south blink uses matched eyelids;
side blinks were simplified. Rear-wrist ghost pixels and the false skirt
opening were removed. The natural outer hem and all walking boot pixels
are preserved. Refinement provenance is recorded per frame.

HUNTER ANIMATION EXPANSION
VAMPIRE HUNTER — PIXELLAB IDLE & WALK 0.1.0

PixelLab Pro character design; skeleton-guided V3 breathing idle and walk.
Four animated directions: south, east, north, west. 8 clips / 48 timed frames.
Idle: 4 timed frames at 540 ms, 2160 ms cycle; the last repeats the first rest pose.
Walk: 8 frames at 100 ms, 800 ms cycle. No root motion.
Aligned cells: 80x80, shared foot pivot (40,70). Use nearest-neighbor filtering.
The source character has a 48x48 canvas. Transparent padding retains native pixels.

PNG sheets, individual frames, pivots and timing are included. animation.json
records PixelLab cleanup provenance. Head details were stabilized, idle boots
were held planted, and loose boot/background pixels were removed. The first
south-walk frame was registered to its actual sole after removing teal fringe.
Walking leg poses remain intact. Minor coat, braid and fold variation remains.

Suggested walk-entry indices and a 120 ms settling hold are playback guidance,
not separate generated transition clips. The grand-hall route is a staged local
visual review without collision or navigation. It is not included in this ZIP.

BUTLER ANIMATION EXPANSION
THRALL BUTLER — PIXELLAB IDLE & WALK 0.1.0

PixelLab Pro character design; skeleton-guided V3 breathing idle and walk.
Four animated directions: south, east, north, west. 8 clips / 48 timed frames.
Idle: 4 timed frames, 2160 ms cycle. Walk: 8 frames, 800 ms cycle.
Read animation.json for exact timings, pivots and cleanup provenance.
Aligned cells: 80x80, shared foot pivot (40,70). No root motion.
The source character has a 48x48 canvas; native pixels retain their size.
Use nearest-neighbor filtering. PNG sheets and individual frames are included.

Suggested walk-entry indices and a 120 ms settling hold are playback guidance,
not separate generated transition clips. The grand-hall route is a staged local
visual review without collision or navigation. It is not included in this ZIP.

FRAME REVIEW
Targeted edits in PixelLab stabilized grey hair, ears and facial details,
matched idle expressions to the reviewed walk poses, and held idle shoes
steady. Each idle closes with a repeated rest pose. Generated vertical head
motion and all walking leg and boot pixels are preserved. Minor glove,
coat-tail and cloth-shading variation remains during motion.


ALCHEMIST ANIMATION EXPANSION
BLOOD ALCHEMIST — PIXELLAB IDLE & WALK 0.1.0

PixelLab Pro character design; skeleton-guided V3 breathing idle and walk.
Four animated directions: south, east, north, west. 8 clips / 48 timed frames.
Idle: 4 timed frames, 2160 ms cycle. Walk: 8 frames, 800 ms cycle.
Read animation.json for exact timings, pivots and cleanup provenance.
Aligned cells: 80x80, shared foot pivot (40,70). No root motion.
The source character has a 48x48 canvas; native pixels retain their size.
Use nearest-neighbor filtering. PNG sheets and individual frames are included.

Suggested walk-entry indices and a 120 ms settling hold are playback guidance,
not separate generated transition clips. The laboratory route is a staged local
visual review without collision or navigation. It is not included in this ZIP.

FRAME REVIEW
Exact edits in PixelLab stabilized the glasses, face and hair details,
held idle shoes steady and repeated the first rest pose at each idle seam.
The generated vertical head motion and walking arm, apron and leg poses
are retained. All walking pixels from row 45 down remain unchanged.
Minor cuff, hand and apron-shape variation remains during movement.


GRAVEKEEPER ANIMATION EXPANSION
GRAVEKEEPER — PIXELLAB IDLE & WALK 0.1.0

PixelLab Pro character design; skeleton-guided V3 breathing idle and walk.
Four animated directions: south, east, north, west. 8 clips / 48 timed frames.
Idle: 4 timed frames, 2160 ms cycle. Walk: 8 frames, 800 ms cycle.
Read animation.json for exact timings, pivots and cleanup provenance.
Aligned cells: 80x80, shared foot pivot (40,70). No root motion.
The source character has a 48x48 canvas; native pixels retain their size.
Use nearest-neighbor filtering. PNG sheets and individual frames are included.

Suggested walk-entry indices and a 120 ms settling hold are playback guidance,
not separate generated transition clips. The crypt route is a staged local
visual review without collision or navigation. It is not included in this ZIP.

FRAME REVIEW
Exact edits in PixelLab stabilized the hat brim, eyes, beard and scarf,
held idle boots planted and repeated the first rest pose at each idle seam.
Original vertical head movement and walking arm and leg poses are retained.
Every walking pixel from row 45 down remains unchanged. Minor jacket-edge,
sleeve and belt-detail variation remains during movement.

