# Chest-wall muscles lifted over the ribs

Date: 2026-11-28. Assistant technical check, not anatomical review.

## Why

With the skin hidden, the female body's upper ribs and costal cartilages showed through
the pectoralis major as pale patches, and lower ribs showed through the left obliques.
The ribs and these muscles are all traced from the Visible Human CT. In places a muscle
was traced a few millimetres to 2 cm too deep, so the rib under it crosses it. This was
already in the traced files; [the skin correction](SKIN_CONFORM.md) did not cause it.

A scan of both HRA bodies for parts cutting into bone found other overlaps. Most are
2–5 mm where parts touch or attach. A few are larger: on the female body, the left
scapula runs 18.5 mm into the humeral head, and the superior vena cava, aortic arch and
left carotid run 6–10 mm into the inner ends of the clavicles. Close-up renders show
those stay hidden inside the bones, so this correction leaves them alone. It only
targets bone showing in front of a muscle that should cover it.

## Correction

`tools/muscle_over_bone.py` runs on a freshly built supplemented body, before
`tools/skin_conform.py`. It needs the tracing venv, `build/parotid-work/venv`.

1. **Find bone showing in front.** For every vertex of the listed bones, it takes the
   body's outward direction at the nearest skin point. If an inward ray from the vertex
   meets a listed muscle within 40 mm, the bone lies in front of that muscle.
2. **Lift the muscle.** The muscle moves outward there until its outer surface is at
   least 1 mm in front of the bone. The lift is a local translation along the outward
   direction, so the muscle keeps its thickness and shape. It fades out sideways over
   15 mm plus three times the lift.
3. **Repeat.** Each later round re-checks the moved muscle and aims 1 mm further. Six
   rounds are allowed; the tool fails if bone still shows after them.

Only the muscles move. Bones and every other part stay where they are. The skin
correction then pulls anything lifted past the skin back under it. On these bodies it
moved the same 49 female and 17 male parts as before.

**What changes in the file:**
- Only the POSITION values and their accessor bounds.
- The NORMAL of moved vertices, turned by the change in the surface around them.
- The GLB records the settings under `extras.muscle_over_bone`. The tool refuses a file
  that already has that record or a skin correction.

Settings used on both bodies:

- Muscles: `^(left|right) (pectoralis major|external oblique|internal oblique|rectus abdominis)$`
- Bones: `rib$|^costal cartilages$|^sternum$`

The serratus anterior is left out on purpose: it lies on the ribs but under the
scapula, so lifting it would push it into the scapula.

## Results

Full lists: [female](muscle-over-bone-female.json) and [male](muscle-over-bone-male.json).

| Body | Muscle | Bone vertices in front | Furthest in front (mm) | Largest lift (mm) | Vertices moved |
| --- | --- | --- | --- | --- | --- |
| Female | Left internal oblique | 68 | 20.6 | 22.8 | 51% |
| Female | Left external oblique | 840 | 18.3 | 20.7 | 54% |
| Female | Left pectoralis major | 317 | 15.6 | 17.9 | 28% |
| Female | Right pectoralis major | 105 | 14.4 | 16.8 | 21% |
| Female | Right internal oblique, left rectus abdominis, right external oblique, right rectus abdominis | 1–26 | 0.2–1.4 | 1.2–2.3 | 5–12% |
| Male | Right internal oblique, right rectus abdominis, right external oblique | 1–6 | 0.1–1.2 | 1.1–2.1 | 6–8% |

The male body's chest wall was already almost clean. On the female body, the left
obliques lie up to 2 cm too deep over the lower ribs at the side.

The result is deterministic: a trial run and the final run gave the same female file.

## Checks

- **Renders:** the app's views with the skin hidden, front and three-quarter, show the
  pectoralis continuous over the ribs, with no pale patches. The only pale areas left
  above it are ribs over the lungs, where there is no muscle. The left flank shows the
  lifted obliques smooth, with no tears or spikes.
- **Tests:** all 102 Python checks and 68 Godot smoke tests pass.

## What it changes for users

The two HRA bodies have new file hashes, as with any geometry change. Catalogue IDs,
cards and conditions are unchanged. This is a display fix, not anatomy: where they were
lifted, the muscles' depth comes from the ribs rather than the CT trace.

## Reproducing

```
python tools/build_hra_supplements.py
build\parotid-work\venv\Scripts\python.exe -I tools\muscle_over_bone.py assets\hra\female-supplemented.glb --skin VH_F_skin --muscles "^(left|right) (pectoralis major|external oblique|internal oblique|rectus abdominis)$" --bones "rib$|^costal cartilages$|^sternum$" --report docs\audit\muscle-over-bone-female.json
build\parotid-work\venv\Scripts\python.exe -I tools\muscle_over_bone.py assets\hra\male-supplemented.glb --skin VH_M_skin --muscles "^(left|right) (pectoralis major|external oblique|internal oblique|rectus abdominis)$" --bones "rib$|^costal cartilages$|^sternum$" --report docs\audit\muscle-over-bone-male.json
```

Then run the skin correction on each body, as in [its audit](SKIN_CONFORM.md#reproducing).
