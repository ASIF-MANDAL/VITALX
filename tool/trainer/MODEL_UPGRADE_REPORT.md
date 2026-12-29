# VITALX Trainer — Model & Animation Upgrade Report

**Date:** 2026-12-29  
**Workspace:** `C:\Flutter_Projects\vitalx`  
**Backup Location:** `C:\Users\Asif Mandal\AppData\Local\Temp\opencode\trainer_backup_20261229_173443`  
**Git History:** Local repository initialized (`git init`):
- Baseline commit: `chore: baseline before trainer animation overhaul`
- Upgrade commit: `feat(trainer): replace FK pipeline with Blender-native 2-bone IK & contact rig`

---

## 1. Root-Cause Diagnosis & Approach

The original trainer animation pipeline drove `Human.rig` using world-space FK unit direction vectors exported from Dart (`rig.dart` / `pose_sampler.dart`), with a single global vertical shift (`min_z_world()`) placing only the lowest vertex in the world on `z = 0.004`. This caused:
- **Floating feet on floor-push exercises** (`push-up`, `wide-push-up`, `close-grip-push-up`, `burpee` plank phase): hands were lower than toes, lifting the athlete's feet ~30 cm off the mat.
- **Unanchored props**: `barbellBack` hovered high behind the neck; `deadlift` lacked proper hip-hinge depth and vertical midfoot bar path; `kettlebell-swing` clipped awkwardly; `russian-twist` waved arms without ribcage rotation.
- **Stiff / robotic transitions** and flat/overexposed skin highlights.

### What Was Replaced
We replaced the FK bone-direction driver with a **Blender-native analytical 2-bone IK, multi-segment spine distribution, and contact-locked animation system**:
- `tool/trainer/ik_rig.py` — Exact rest-pose limb measurements from `Human.rig` (scale `1.07`), analytical 2-bone IK with explicit pole vectors, plant-locked flat-foot and ball-of-foot contact helpers (`ankle_for_flat_foot`, `ankle_for_ball_contact`), distributed lumbar/thoracic spine flexion & twist, clavicle/scapula rhythm, minimal-twist upper-arm aiming (eliminating shoulder-sleeve pinch on overhead arcs), upper-trap barbell anchor (`trap_bar_anchor`), and periodic smooth interpolation (`eval_periodic_series`).
- `tool/trainer/motion_lower.py` — 8 lower-body exercise motions.
- `tool/trainer/motion_upper.py` — 8 upper-body exercise motions.
- `tool/trainer/motion_core.py` — 7 core exercise motions.
- `tool/trainer/motion_full.py` — 5 full-body exercise motions.
- `tool/trainer/motions.py` — Unified registry dispatching all 28 demo IDs.
- `tool/trainer/render_trainer.py` — Rewritten to drive `AthleteRig` directly, run per-demo numerical contact & loop-seam auditing (`--audit`), render with refined balanced studio lighting (softer skin highlights, crisp lime rim separation, exposure `-0.32`), and preserve the exact app runtime contract (`400×500` cells, 48 frames, RGBA transparency, charcoal+lime mat, soft contact shadows).

**App contract preserved 100% unchanged:** same 28 IDs, same 3 camera names (`threeQuarter`, `front`, `side`), `8×6 = 48` frames, `3200×3000` RGBA WebP sheets, `cycleMs` synced to Dart `DemoAnimation` keyframe timelines, no coaching copy/UI/pubspec/test expectation changes.

---

## 2. Numerical Contact & Loop-Seam Audit (All 28 Demos)

All 28 demos audited numerically (`--audit` over 48 frames, `foot.L/R.head.z`, `wrist.L/R.tail.z`, `root` loop-seam delta):

| Demo ID | Foot L z (m) | Foot R z (m) | Hand L z (m) | Seam Δ (m) | Key Fix / Notes |
|---|---|---|---|---|---|
| barbell-back-squat | 0.065–0.082 | 0.065–0.082 | 0.961–1.405 | 0.0011 | Bar locked to upper traps (3 mm variance `0.069–0.072 m`), below-parallel depth |
| bodyweight-squat | 0.065–0.080 | 0.065–0.080 | 0.861–1.001 | 0.0006 | Grounded standing height `0.812 m`, counterbalance arm reach |
| jump-squat | 0.065–0.378 | 0.065–0.378 | 0.601–1.572 | 0.0000 | Controlled load squat → explosive vertical jump → soft landing |
| dumbbell-lunge | 0.064–0.179 | 0.064–0.179 | 0.549–0.835 | 0.0000 | Alternating L/R step with ball-of-foot rear heel lift |
| reverse-lunge | 0.065–0.179 | 0.065–0.179 | 0.547–0.835 | 0.0000 | Alternating reverse step, planted front foot |
| bulgarian-split-squat | 0.437–0.437 | 0.065–0.103 | 0.505–0.829 | 0.0000 | Rear foot locked on bench cushion (`0.437 m`) |
| glute-bridge | 0.069–0.077 | 0.069–0.077 | 0.063–0.086 | 0.0000 | Supine shoulders anchored, straight knee–hip–shoulder bridge |
| calf-raise | 0.070–0.168 | 0.070–0.168 | 0.830–0.926 | 0.0000 | Smooth heel roll around planted ball of foot |
| push-up | 0.192–0.193 | 0.192–0.193 | 0.067–0.067 | 0.0000 | Eliminated floating feet; both toes & hands planted with 0–1 mm drift |
| wide-push-up | 0.192–0.193 | 0.192–0.193 | 0.067–0.067 | 0.0000 | Wide hand stance, grounded straight-leg plank line |
| close-grip-push-up | 0.192–0.193 | 0.192–0.193 | 0.067–0.067 | 0.0000 | Narrow hand stance, elbows tracking back |
| dumbbell-shoulder-press | 0.070–0.076 | 0.070–0.076 | 1.387–1.781 | 0.0004 | Grounded stance, smooth clavicle elevation overhead |
| dumbbell-curl | 0.072–0.072 | 0.072–0.072 | 0.835–1.238 | 0.0000 | 0.0 mm foot drift, elbows pinned cleanly at sides |
| overhead-tricep-extension | 0.073–0.073 | 0.073–0.073 | 1.412–1.805 | 0.0000 | 0.0 mm foot drift, vertical upper arms |
| lateral-raise | 0.072–0.072 | 0.072–0.072 | 0.857–1.305 | 0.0000 | 0.0 mm foot drift, scapular-plane arm sweep |
| bent-over-dumbbell-row | 0.065–0.065 | 0.065–0.065 | 0.689–0.941 | 0.0000 | 0.0 mm foot drift, flat 45° hinge, elbows past ribs |
| plank | 0.184–0.184 | 0.184–0.184 | 0.063–0.063 | 0.0011 | 0.0 mm foot & forearm drift, subtle breathing brace |
| side-plank | 0.179–0.180 | 0.091–0.091 | 0.924–0.939 | 0.0011 | Stacked feet, grounded right elbow/forearm |
| crunch | 0.071–0.090 | 0.071–0.090 | 0.130–0.362 | 0.0000 | Thoracic spine curl, lumbar glued to mat |
| bicycle-crunch | 0.231–0.324 | 0.231–0.324 | 0.317–0.375 | 0.0000 | Alternating leg extension & opposite ribcage rotation |
| leg-raise | 0.214–0.881 | 0.214–0.881 | 0.055–0.056 | 0.0000 | Supine flat hands, controlled vertical leg arc |
| russian-twist | 0.143–0.143 | 0.143–0.143 | 0.304–0.352 | 0.0000 | Genuine ±48° ribcage twist with head/shoulder follow-through |
| mountain-climber | 0.192–0.263 | 0.192–0.263 | 0.067–0.067 | 0.0021 | 0.0 mm hand drift, alternating knee drive |
| burpee | 0.065–0.417 | 0.065–0.417 | 0.110–1.998 | 0.0000 | Grounded plank phase, explosive jump, soft landing |
| jumping-jack | 0.065–0.154 | 0.065–0.154 | 0.856–1.785 | 0.0000 | Overhead arm sweep, smooth sleeves (twist fix), soft knees |
| high-knees | 0.110–0.562 | 0.110–0.562 | 0.920–1.247 | 0.0032 | Hip-height alternating knees + opposite arm pump |
| deadlift | 0.065–0.073 | 0.065–0.073 | 0.409–0.831 | 0.0004 | Flat hinge, vertical midfoot bar path, grounded lockout |
| kettlebell-swing | 0.065–0.079 | 0.065–0.079 | 0.543–1.201 | 0.0000 | Explosive hip hinge (minimal knee bend), clean bell arc |

---

## 3. Verification Results

- **Sprite sheets rendered:** `84/84` (`28 demos × 3 cameras`), `BAD_COUNT=0`, all verified `3200×3000` RGBA WebP (`203–444 KB` each).
- **Visual QC:** Inspected dark-composited (`#14161C`) strips/sheets across baseline, pilot (`deadlift`, `barbell-back-squat`, `push-up`), risky spot-checks (`kettlebell-swing`, `russian-twist`, `burpee`, `side-plank`, `bulgarian-split-squat`, `crunch`, `jumping-jack`, `bent-over-dumbbell-row`), and final shipped sheets (`dumbbell-lunge`, `glute-bridge`, `dumbbell-shoulder-press`, `bicycle-crunch`). Fixed inverted pitch sign, standing pelvis height (`0.812 m`), straight-plank foot distance (`ball_y = 0.80 m`), and upper-arm sleeve twist pinch during QC before running the final batch.
- **`flutter analyze`:** `No issues found!`
- **`flutter test`:** `00:04 +42: All tests passed!`
- **Release APK:** Built and copied to `dist\VITALX-release.apk`
  - **Size:** `87.63 MB`
  - **SHA-256:** `265E1974639D4EAE8B905034B083619602B4697EF92C7711B8A2880F79CAEA31`
  - **Bundled trainer WebPs inside APK:** `84` (`assets/flutter_assets/assets/trainer/*.webp`).

---

## 4. Honest Remaining Limitations / Polish Opportunities

1. **Flat-palm wrist angle on floor presses (`push-up`, `wide-push-up`, `close-grip-push-up`, `burpee` plank):** Palms touch the mat cleanly with zero floating feet, though fingers angle slightly upward in a slight wrist cup rather than pressing 100% flat across the knuckles.
2. **Bulgarian split squat bench footprint:** The rear foot rests solidly on the bench top, and the bench extends slightly beyond the rear edge of the studio mat.
3. **Alternate-camera full-res review:** All 84 sheets were rendered, dimension-checked, and decoded; deep manual frame-by-frame inspection focused on default cameras and high-occlusion demos rather than all 84 × 48 = 4,032 individual cells.
4. **Future upgrade path:** Adding Blender-baked cloth/hair secondary motion (subtle ponytail sway on jumps/swings) and fine finger-to-handle wrap constraints on dumbbell grips would push polish even higher.

---

## 5. Exact Regeneration Commands

```powershell
# Audit all 28 demos numerically (fast, no render)
$blender = "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe"
$manifest = Get-Content "tool\trainer\cache\manifest.json" -Raw | ConvertFrom-Json
foreach ($d in $manifest) {
  & $blender -b tool\trainer\trainer_base.blend --python tool\trainer\render_trainer.py -- --demo $d.id --cam side --audit
}

# Regenerate all 84 WebP sprite sheets (single command)
powershell -ExecutionPolicy Bypass -File tool\trainer\render_all.ps1

# Or in 4 parallel chunks (faster, ~10 min total on this machine)
powershell -ExecutionPolicy Bypass -File tool\trainer\render_all.ps1 -StartIndex 0 -Count 7 -Tag c1
powershell -ExecutionPolicy Bypass -File tool\trainer\render_all.ps1 -StartIndex 7 -Count 7 -Tag c2
powershell -ExecutionPolicy Bypass -File tool\trainer\render_all.ps1 -StartIndex 14 -Count 7 -Tag c3
powershell -ExecutionPolicy Bypass -File tool\trainer\render_all.ps1 -StartIndex 21 -Count 7 -Tag c4

# Verify & rebuild APK
flutter analyze
flutter test
flutter build apk --release
Copy-Item -Force build\app\outputs\flutter-apk\app-release.apk dist\VITALX-release.apk
```
