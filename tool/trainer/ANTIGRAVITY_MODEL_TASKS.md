# VITALX trainer — model & animation handoff (for the Antigravity agent)

> **This file supersedes all earlier versions of this brief.** Older notes mentioned 30 frames,
> 480×600 cells, a 6×5 grid and "no equipment rendered" — none of that is true any more.
> Everything below reflects the current workspace.

You are taking ownership of the **athlete model, exercise animation and rendered trainer assets**
for VITALX, a local-first Flutter fitness app at `C:\Flutter_Projects\vitalx`.

The app is otherwise finished and must keep working. The current trainer assets are
technically valid but the motion was authored through a crude forward-kinematics pose script,
and the result looks stiff, robotic and sometimes anatomically wrong. The owner wants
**reference-quality exercise demonstrations** — the kind a complete beginner can copy safely —
and is not satisfied with incremental tweaks. Treat this as a ground-up quality pass on the
model, the animation and the render presentation, while keeping the app contract intact.

There is **no git repository**. Back up before you overwrite anything (see "First 15 minutes").

---

## 1. What exists today

### Athlete / Blender
- `tool/trainer/trainer_base.blend` — rigged, dressed MakeHuman athlete (MPFB rig `Human.rig`,
  163 bones, 1.07 scale, charcoal crop-top + leggings with lime trim, ponytail, sneakers;
  textures packed). Created by `tool/trainer/polish_trainer.py` / `finalize_trainer.py`;
  `tool/trainer/probe_human.py` is a helper for inspecting the rig.
- Blender: `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe` (5.3.1). Use headless:
  `blender -b tool\trainer\trainer_base.blend --python <script> -- <args>`.
- `ffmpeg` / `ffprobe` and `flutter` are on `PATH`. Shell is Windows PowerShell. System Python has
  no PIL/numpy — put throwaway scripts in `C:\Users\Asif Mandal\AppData\Local\Temp\opencode\`.
- Existing renderer: `tool/trainer/render_trainer.py` (≈36 KB). It reads
  `tool/trainer/cache/<demo>.json`, drives the rig from world-space bone directions, builds
  primitive props (dumbbells, barbell, back-squat bar, kettlebell, bench, mat), places soft blob
  shadows, sizes/fits the camera around the action, and renders 48 transparent PNG frames per
  demo/camera with EEVEE. A copy of the previous renderer is kept at
  `tool/trainer/render_trainer_v1_backup.py`.
- Batch script: `tool/trainer/render_all.ps1` — renders 28 demos × 3 cameras and writes the WebP
  sheets into `assets/trainer/`. It accepts `-Ids <list>`, `-StartIndex`, `-Count`, `-Tag`
  (parallel chunks), `-SkipRender`. Temp frames go to
  `C:\Users\Asif Mandal\AppData\Local\Temp\opencode\blender\frames_<Tag>` and are deleted after
  tiling. `tool/trainer/qc_sheet.ps1` exists for quick QC.

### Offline animation pipeline (Dart → cache → Blender → WebP)
- Demo content and animation keyframes live in
  `lib/data/demo/demos/{lower_body,upper_body,core,full_body}_demos.dart`
  (`Pose` / `ArmPose` / `LegPose` from `lib/data/demo/pose.dart`).
- `lib/features/exercise_demo/engine/rig.dart` + `pose_sampler.dart` are **offline tooling only**
  (nothing in the app UI imports them): they turn keyframes into a skeleton, enforce floor
  grounding via `GroundContact`, and sample any time `t`.
- `flutter test test/tools/export_animation_data_test.dart` bakes all 28 demos to
  `tool/trainer/cache/<demo-id>.json` + `manifest.json`:
  - 48 frames per demo, sampled at `t = cycleMs * i / 48`, `i = 0..47` (frame 0 = loop start;
    frame 48 is never stored because it equals frame 0).
  - Per frame: `root`, `rot` (9), `air`, and world-space unit directions for `spine`, `head`,
    `armL/R`, `foreL/R`, `thighL/R`, `shinL/R`, `footL/R`, already converted to Blender space.
  - Manifest/cache entries also carry `id`, `title`, `frameCount`, `cycleMs`, `props`,
    `defaultCamera`.
  - Note: `mp(v) = [-x, -z, y]`; Blender −Y is the character's forward, Z is up.

### App runtime contract (cannot break)
- `lib/features/exercise_demo/widgets/trainer_stage.dart` loads
  `assets/trainer/<demo-id>_<camera>.webp` and assumes **8 columns × 6 rows = 48 frames**,
  cell **400×500** (sheet **3200×3000** RGBA WebP, transparent outside mat/shadows). It paints
  cell `floor(elapsed / cycleMs * 48) % 48` on a dark charcoal stage with a soft lime glow.
  `cycleMs` comes from the same Dart `DemoAnimation` keyframes, so **visual motion must stay in
  sync with the keyframe timeline**.
- `lib/data/demo/demo_timeline.dart` (used by the demo screen and active workout) shows a phase
  pill + TTS cue per keyframe using `label`, `cue`, `moveMs`, `holdMs` and `cycleMs`. Labels and
  cue text are part of the coaching content — do not rename or drop them.
- Cameras: `DemoCamera.threeQuarter` (default yaw 36°), `front` (0°), `side` (90°), all
  slightly elevated (current 10.5°), orthographic. Asset file names use exactly these strings:
  `threeQuarter`, `front`, `side`.

### The 28 demos (id | category | default camera | props | cycle today)
| # | id | Cat | Default cam | Props | cycle ms |
|---|----|-----|-------------|-------|----------|
| 1 | barbell-back-squat | Lower | threeQuarter | barbellBack | 4200 |
| 2 | bodyweight-squat | Lower | threeQuarter | — | 2950 |
| 3 | jump-squat | Lower | threeQuarter | mat | 2440 |
| 4 | dumbbell-lunge | Lower | threeQuarter | dumbbells | 4900 |
| 5 | reverse-lunge | Lower | threeQuarter | dumbbells | 5180 |
| 6 | bulgarian-split-squat | Lower | side | bench, dumbbells | 3100 |
| 7 | glute-bridge | Lower | side | mat | 3150 |
| 8 | calf-raise | Lower | side | — | 2830 |
| 9 | push-up | Upper | threeQuarter | mat | 2750 |
| 10 | wide-push-up | Upper | front | mat | 2840 |
| 11 | close-grip-push-up | Upper | threeQuarter | mat | 2840 |
| 12 | dumbbell-shoulder-press | Upper | threeQuarter | dumbbells | 2550 |
| 13 | dumbbell-curl | Upper | threeQuarter | dumbbells | 2520 |
| 14 | overhead-tricep-extension | Upper | threeQuarter | dumbbells | 2600 |
| 15 | lateral-raise | Upper | front | dumbbells | 2650 |
| 16 | bent-over-dumbbell-row | Upper | side | dumbbells | 2500 |
| 17 | plank | Core | threeQuarter | mat | 3750 |
| 18 | side-plank | Core | front | mat | 3850 |
| 19 | crunch | Core | side | mat | 2670 |
| 20 | bicycle-crunch | Core | side | mat | 1900 |
| 21 | leg-raise | Core | side | mat | 3000 |
| 22 | russian-twist | Core | front | mat | 2520 |
| 23 | mountain-climber | Core | side | mat | 1800 |
| 24 | burpee | Full | side | mat | 3450 |
| 25 | jumping-jack | Full | front | — | 1670 |
| 26 | high-knees | Full | threeQuarter | — | 960 |
| 27 | deadlift | Full | side | barbell | 3500 |
| 28 | kettlebell-swing | Full | side | kettlebell | 1570 |

`props` are declared per demo in the Dart files (`DemoProp.mat / dumbbells / barbell /
barbellBack / kettlebell / bench`) and copied into the cache JSON. `manifest.json` lists all
28 in registry order.

### Visual language (keep it)
- App palette: background `#08090D`, charcoal surfaces, lime `#C6FF4D` accent, Sora/Manrope
  typography. No stock photos, no emoji, offline assets only.
- Trainer look: dark charcoal athletic wear with lime trim, dark studio mat with lime trim and
  soft layered contact shadows, dark matte dumbbells/barbell plates/kettlebell/bench, slightly
  elevated orthographic three-quarter/front/side views. Everything rests on the mat — the
  athlete must never look like she is floating.

---

## 2. Your scope

### You own
- Everything under `tool/trainer/` (Blender base file, rig helpers, motion authoring scripts,
  renderer, batch scripts, caches, backups, report).
- `assets/trainer/*.webp` (the 84 shipped sheets) and any staging/output folders you add.
- The **motion** data: animations/timing/poses for the 28 demos, including the pose/animation
  values in `lib/data/demo/demos/*.dart`, `lib/features/exercise_demo/engine/**`, the cache JSON,
  default camera ordering in the demo files, and `test/tools/export_animation_data_test.dart`
  only as far as the offline bake format requires.
- Rebuilding the release APK when done (`dist/VITALX-release.apk`).

### Do not change
- App UI/screens/router/theme/state, active-workout logic, TTS, Hive persistence, seeds.
- Demo registry IDs, titles, summaries, instructions, breathing, tempo, easier/harder, coach
  cues, mistakes, muscles, equipment, setup, voice lines (in `exercise_demo.dart` records).
  You may adjust `cycleMs`, keyframe `moveMs`/`holdMs`, poses and camera ordering, but keep the
  keyframe **labels and cue texts** and keep the number/order of phases meaningful.
- `pubspec.yaml`, Android configuration, or anything that would make assets online.
- The 84-asset naming scheme, grid, cell size or camera names. If you believe a different
  contract is genuinely required, stop and write the proposal in your report instead of
  silently changing the app.

### Tests you must keep green (`flutter analyze` + `flutter test`)
`test/demo_registry_test.dart` enforces: 28 unique demos across 4 categories; every demo has
complete coaching content, ≥3 mistakes, valid muscles; **no two demos share the same animation
signature**; every demo loops (`loop == true`), ≥3 keyframes, `cycleMs ≥ 900`, first keyframe
`moveMs == 0` and `holdMs > 0`, every later keyframe `moveMs > 0`, `cycleMs == sum(holdMs +
moveMs)`, **last keyframe pose equals first keyframe pose** (`sameAs`), all three cameras
present and unique with `defaultCamera` among them; every `assets/trainer/<id>_<cam>.webp`
exists as RIFF/WEBP > 20 KB. `test/demo_widget_test.dart` drives the real screens with the
sprite player and fake TTS — it preloads sheets through `TrainerSprites.load`, so sheets must
decode. `test/tools/export_animation_data_test.dart` asserts nothing beyond exporting 28 demos
and expects 48 frames. `test/logic_test.dart` and `test/widget_test.dart` cover the rest of the
app.

---

## 3. Quality bar (definition of "done")

Every one of the 28 demos, from every one of its 3 cameras, must pass all of these:

1. **Biomechanically correct & instructive.** A beginner can copy the clip and perform the
   exercise safely. Correct joint positions and ranges for the actual movement:
   e.g. squat depth to at least parallel with neutral spine and knees tracking over toes;
   deadlift with bar over midfoot, vertical bar path, hips/shoulders rising together, locked-out
   hips at the top; push-up with straight body line, chest to floor, elbows tracking back;
   row with flat back and elbow driving past the ribs; curl with elbows pinned and no swing;
   plank/side-plank with neutral pelvis; crunch with spine flexion (not a sit-up); bicycle crunch
   with clear opposite elbow-to-knee; leg raise with controlled descent and no low-back arch;
   Russian twist with rotation from the ribcage; burpee with chest to floor, jump, full hip
   extension; jumping jack with arms overhead and feet wide; high knees at hip height; kettlebell
   swing as a hinge (not a squat) with arms relaxed to chest height, etc.
2. **Contact integrity.** Feet, hands, bar, dumbbells, kettlebell and bench touch the floor/body
   exactly where they should in every frame. No sliding feet during lunges/squats, no floating
   bar or plates, no hand slipping off a handle, no body sinking through the mat or bench, no
   prop passing through the body or head. **Audit prop contact numerically where possible**
   (e.g. print prop/bar world z per frame) instead of eyeballing.
3. **Natural, human motion.** No robotic linear gliding or pose-to-pose snapping. Use proper
   anticipation, weight shift, follower motion (hips → ribcage → shoulders → head), heel/toe
   roll, breathing and a brief settle at the top/bottom holds. Joint arcs must stay plausible
   across all 48 frames (no knee/elbow hyperextension, no candy-wrapper wrists, no 180° pops).
   The loop seam must be invisible in position **and** velocity.
4. **Readable staging.** Strong silhouette on the dark app stage; the gross movement obvious
   within one loop from the default camera; default camera chosen to show the key joint action
   (e.g. side for hinges, deadlift, swing, rows, crunches; front for lateral raise, jumping jack,
   twist; 3/4 for squats, press, curls where depth + arm path matter). Tight framing with a
   small margin, nothing cropped (head, hands, plates, bar ends, bench, mat corners). Mat sized
   to the action footprint; soft contact shadows that follow the actual contact points.
5. **Model polish.** Fix visible defects at full resolution (400×500 cells): hands should hold
   props convincingly (grip curl, wrists aligned), no mesh intersections/clipping (hair, arms
   through torso, bar through neck), stable feet/shoes, clean silhouette, consistent materials
   and lighting. Improving the rig/textures/body proportions or adding IK controllers in
   `trainer_base.blend` is allowed and encouraged — keep the on-brand look and the file
   self-contained (packed textures).
6. **No regressions in the app contract.** Same demo IDs/cameras, 8×6=48 frames, 400×500 cells,
   cycle timing synced with phase labels/cues, alpha outside the mat/shadows, analyzer clean,
   all tests green, APK rebuilt.

### How to author motion — your call
You are not tied to the old FK pose script. Recommended path for the biggest jump in quality:
build a proper animation setup in Blender (IK targets for feet/hands, pole targets, spine/hip
controls, constraints, keyframed actions per demo on `Human.rig`, or a control rig driving it),
author each exercise with real joint keyframes and interpolation, and render from that. You may
keep the Dart pose pipeline if you prefer, but if you do, expect to rewrite `rig.dart` and the
pose data substantially — the current pose vocabulary is the root cause of the stiffness.
Whatever you choose:
- The per-demo `cycleMs` used by the app must equal the duration of the rendered clip, and the
  motion must visibly reach the phases named in the keyframes (`label`/`cue` in Dart) at those
  times. If you change keyframe timings, update them in the Dart demo files so the phase pill
  and TTS stay in sync, and re-run the export.
- Keep `tool/trainer/cache/manifest.json` accurate (`id`, `frameCount: 48`, `cycleMs`, `props`,
  `defaultCamera`) if anything consumes it; the batch renderer reads ids from it when run
  without `-Ids`.
- Prefer real skeletal poses over rigid limb transforms; add in-betweens/easing curves rather
  than relying on linear interpolation of 48 samples. 48 frames at 8–24 fps equivalent per cycle
  is the playback budget (currently cycles are 1–5 s, so effective 10–48 fps) — keep motions
  smooth enough that the 48-frame sampling never strobes.

---

## 4. Pipeline & commands

```powershell
# 0. ALWAYS back up before overwriting
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$bk = "C:\Users\Asif Mandal\AppData\Local\Temp\opencode\trainer_backup_$stamp"
New-Item -ItemType Directory -Force "$bk\trainer","$bk\assets_trainer","$bk\demos" | Out-Null
Copy-Item -Recurse -Force tool\trainer\* "$bk\trainer\"
Copy-Item -Force assets\trainer\*.webp "$bk\assets_trainer\"
Copy-Item -Force lib\data\demo\demos\*.dart "$bk\demos\"

# 1. (Only if you keep the Dart pose pipeline) export cache JSON
flutter test test/tools/export_animation_data_test.dart      # writes tool/trainer/cache/*.json

# 2. Preview one demo/camera (fast iterate: --only frames or --preview-only)
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" -b tool\trainer\trainer_base.blend `
  --python tool\trainer\render_trainer.py -- --demo deadlift --cam side `
  --out "C:\Users\Asif Mandal\AppData\Local\Temp\opencode\qc\deadlift_side" --only "1,7,13,19,25,31,37,43" --elev 10.5

# 3. Batch render all 84 sheets (overwrites assets/trainer/<id>_<cam>.webp; ~200-460 KB each today)
powershell -ExecutionPolicy Bypass -File tool\trainer\render_all.ps1
#    or in parallel chunks with distinct tags:
powershell -ExecutionPolicy Bypass -File tool\trainer\render_all.ps1 -StartIndex 0 -Count 7 -Tag c1

# 4. Verify
flutter analyze
flutter test
flutter build apk --release
Copy-Item -Force build\app\outputs\flutter-apk\app-release.apk dist\VITALX-release.apk
```

Useful facts / gotchas learned the hard way:
- **Alpha previews lie.** Raw RGBA frames / WebPs shown in simple previewers ignore alpha and
  display the "fill RGB under transparent pixels", which looks like horizontal streaks. Before
  judging, composite over a dark colour:
  `ffmpeg -f lavfi -i "color=c=0x14161C:s=3200x3000" -i sheet.webp -filter_complex "[0][1]overlay" ...`.
  The RGB under alpha=0 is junk; keep alpha=0 there (or make it clean if your encoder allows).
- **Camera / coordinate conventions:** character faces Blender −Y; camera yaw front 0°, 3/4 36°,
  side 90°, elevation 10.5° (slightly elevated so the mat reads and nothing floats). Ortho fit
  must include athlete, props, shadows and mat corners. `SCALE = 1.07`.
- **Lighting is hot:** horizontal surfaces render ~6× brighter than albedo; the mat/prop
  albedos in `render_trainer.py` are tuned for this. If you change lighting, re-tune all mats so
  the charcoal stays charcoal and the lime stays lime on the dark stage.
- **WebP encoding today:** `ffmpeg -i sheet.png -c:v libwebp -lossless 0 -quality 80
  -compression_level 6 -pix_fmt yuva420p` → 3200×3000 ≈ 200–460 KB. Keep alpha; do not
  bake the app's background into the image.
- `qc_row.ps1` in the temp folder renders selected frames into one strip; the 8×6 sheet itself is
  tiled by `render_all.ps1` from `frame_001.png … frame_048.png` with `tile=8x6`.
- Blender renders take roughly ~1–3 minutes per demo/camera at 48 frames; 4 parallel chunks
  with different `-Tag`s work fine on this machine (4 parallel Blender jobs saturate it; don't
  start more).
- Widget tests: never `pumpAndSettle` while `TrainerStage` is ticking; they already handle
  preloading and disposal. Don't add golden/image tests unless you keep them cheap.
- If you replace the animation source (e.g. Blender actions), make sure a single reproducible
  command regenerates all 84 sheets from the base blend + your sources, and document it at the
  top of `render_all.ps1` / in your report.

---

## 5. Working method (suggested order)

1. **Backup** (above). Inspect the current state yourself: render a few demos at full resolution
   from each camera, including `deadlift` (side), `barbell-back-squat` (3/4), `dumbbell-curl`
   (3/4), `push-up` (3/4), `russian-twist` (front), `burpee` (side), `kettlebell-swing` (side),
   `jumping-jack` (front). Look at single frames at 100%, not just tiny strips.
2. **Decide the authoring approach** (Blender IK/action rig vs. rewritten pose engine). Write
   two or three sentences in `tool/trainer/MODEL_UPGRADE_REPORT.md` about the approach and the
   per-demo phase timings you will respect.
3. **Fix the model/rig first** if anything about the mesh, hands, hair, shoes or materials is
   below bar, then build the animation setup. Test on 2–3 representative demos end-to-end
   (one hinge: deadlift; one squat: barbell-back-squat; one floor core: push-up or crunch)
   before scaling to all 28.
4. **Author all 28 demos** one by one against their existing coaching content (the keyframe
   labels/cues in the Dart files tell you what the phase should show). Pick the best default
   camera per demo; update the `cameras:`/`defaultCamera` ordering in Dart only if needed, and
   keep it mirrored in the cache manifest/export.
5. **Render & visually QC every sheet** at readable size — at minimum 8 evenly spaced frames of
   all 28 default cameras plus each alternate camera for anything with an occlusion risk
   (twist, push-up, row, swing, deadlift, bench, lunge). Iterate on any clip that is not
   obviously correct on first glance to a non-expert.
6. **Regenerate everything**, run `flutter analyze` + `flutter test`, build the release APK and
   copy it to `dist\VITALX-release.apk`. Verify the APK contains 84 trainer WebPs (8×6 sheets).
7. **Write `tool/trainer/MODEL_UPGRADE_REPORT.md`** with: approach, per-demo summary of what
   changed (camera, cycleMs, key issues fixed), known limitations/risks, exact regeneration
   commands, backup location, and APK size/hash.

Report honestly — if a clip is still imperfect, list it rather than claiming perfection. Do not
delete the backups or the old renderer backup.
