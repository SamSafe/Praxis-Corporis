# Parts pulled under the skin

Date: 2026-11-28. Assistant technical check, not anatomical review.

## Why

In the whole-body views, parts showed through the skin on all three bodies.

- **Female:** the CT-traced trapezius, parotid glands, deep back muscles and other
  traced parts, and the HRA v1.3 breast models.
  - The breast fat showed as a teardrop outline and the nipples sat about 1 cm in front
    of the skin.
- **Male:** the traced parotid glands, gluteus medius, pectoralis major, mandible and
  back muscles.
- **Complete male body:** BodyParts3D's own leg and neck muscles, nose cartilages, and
  leg and foot veins, by up to 9.4 mm.

The tracing review rule only counted how much of a part lay outside the skin (20% or
more meant it was left out), not how far it poked out. The left trapezius passed with
10% of its points outside, yet stuck 34 mm through the skin.

## Correction

`tools/skin_conform.py` runs on a finished body file. It needs the tracing venv,
`build/parotid-work/venv`, for numpy, scipy and trimesh.

1. **Find what pokes out.** It checks every vertex of every part, except the skin and
   the parts meant to be on the surface, against the skin's outer surface.
2. **Bend the space under each poke.** Under each poke, depth below the skin is
   compressed so that every poking vertex ends at least 1 mm inside.
   - The bend reaches twice the poke's size deep, and at least 3 mm.
   - It fades out sideways over 15 mm plus three times the poke's size.
   - The compression is smooth and keeps depth order, so layers stay in order. Points
     below the band do not move.
3. **Bend every part the same way.** Parts that touched before still touch rather than
   cross, even parts that did not poke out themselves.
4. **Repeat on what moved.** Where the skin curves, a sliver can stay out. Each later
   round re-checks only moved vertices and aims 1 mm deeper. Six rounds are allowed;
   the tool fails if anything is still outside after them.

**What changes in the file:**
- Only the POSITION values and their accessor bounds.
- The NORMAL (and TANGENT) of moved vertices, turned by the change in the surface
  around them.
- Node indices, catalogue IDs, materials and buffer layout stay the same.
- The GLB records the settings under `extras.skin_conform`, and the tool refuses a
  file that already has that record.

**How the inside test works:**
- **Closed skins (both HRA bodies):** inside or outside comes from the nearest skin
  feature's angle-weighted pseudonormal. Points more than 6 mm from the skin use a 2 mm
  voxel grid flood-filled from outside instead. The lips fold the HRA skin, which
  otherwise made the tongue read as outside. On 1,500 test points near the skin the
  test agreed with ray containment for every point.
- **Complete body's open shell:** the outer surface is the split piece enclosing the
  most volume. It is open at the eyes, nose, mouth and ear canals, so two more rules
  apply.
  - **Openings:** a point whose nearest skin is an opening's rim lies in the opening.
    It counts as inside and is never bent.
  - **Ray check:** a point that otherwise reads as outside gets a ray cast away from its
    nearest skin.
    - If the ray first meets the outer surface leaving the body, the point was inside.
      This happens where the skin folds in the right armpit, which made armpit vessels
      read as up to 64 mm outside.
    - If the ray enters another body part (the other leg) or meets nothing, the point
      was outside.
    - If it meets no outer surface but crosses the shell, it left through an opening
      from inside.
  - **Two rules that didn't work:**
    - "Any skin hit means inside" hid real pokes where two skin surfaces face each
      other: the great saphenous veins, the medial calf muscles and the gracilis, up to
      9.4 mm, whose rays hit the other leg.
    - Without the opening rule, the lens, iris and choroid, which show through the eye
      opening behind the lids, read as outside in every round and drifted 5 mm.
  - **Left alone:** the eye's contents, its straight muscles, the tear lake and its
    canals are treated as surface parts, together with the cornea, sclera, eyelid
    plates, eyebrow, lips, hair and outer ears.

The result is deterministic. Rerunning the final tool on the female and male bodies gave
the same file hashes as the earlier runs.

## Results

Full lists, with every moved part's largest shift: [female](skin-conform-female.json),
[male](skin-conform-male.json) and [complete body](skin-conform-complete-body.json).

| Body | Parts outside before | Parts moved | Largest shift | Outside after |
| --- | --- | --- | --- | --- |
| Female | 37 | 49 | 34.6 mm (left trapezius) | 0 |
| Male | 10 | 17 | 14.8 mm (left parotid gland) | 0 |
| Complete male | 53 | 176 | 10.4 mm (right great saphenous vein) | 0 |

### Female

| Part | Outside before (mm) | Largest shift (mm) | Vertices moved |
| --- | --- | --- | --- |
| Left / right trapezius | 33.6 / 20.6 | 34.6 / 28.1 | 14% / 13% |
| Right / left parotid gland | 14.4 / 8.2 | 15.4 / 9.2 | 100% / 75% |
| Breast fat, left / right | 13.3 / 12.5 | 14.3 / 13.5 | 42% / 60% |
| Nipples, areolas, areolar tubercles | 10.8–11.4 | 11.8–12.4 | 100% |
| Lactiferous ducts and sinuses | 8.2–10.5 | 10.8–11.8 | 81–100% |
| Suspensory ligaments of the breasts | 7.0–7.7 | 10.4–10.8 | 64–65% |
| Thoracic vertebrae 8–12, lumbar vertebra 1 | 0 | 1.4–11.3 | 2–10% |
| Deep back muscles, left / right | 8.6 / 7.7 | 9.6 / 9.5 | 11% |
| Right / left masseter | 6.2 / 0.8 | 9.4 / 2.5 | 44% / 12% |
| Right / left humerus | 8.0 / 1.5 | 9.0 / 2.5 | 12% / 7% |
| Mammary lobes | 2.2–2.3 | 6.6–6.8 | 28–31% |
| Lumbar vertebrae 2–4 | 2.1–5.1 | 3.1–6.1 | 4–6% |
| Right levator scapulae | 5.2 | 6.2 | 25% |
| Right / left latissimus dorsi | 5.0 / 1.6 | 6.0 / 4.1 | 6% / 5% |
| Submandibular glands | 2.4 | 3.4–5.6 | 28–54% |
| Mandible | 0.3 | 5.6 | 10% |
| Pectoralis major, left / right | 0 | 4.8 / 2.5 | 4% / 2% |
| Right internal jugular vein | 0 | 4.7 | 20% |
| Right fibula, right fibular collateral ligament | 2.2 / 1.6 | 3.2 / 3.0 | 3% / 24% |
| Right medial pterygoid | 0 | 1.8 | 7% |

Two moved parts are from United v1.1 itself, the right fibula and its collateral
ligament; both poked out on their own. Every other moved part is a supplement: a traced
part, an HRA v1.2 vertebra or an HRA v1.3 breast part.

- **Vertebrae:** the thoracic vertebrae moved because their spinous processes lie
  under the deep back muscles that poked out.
- **Nipples and areolas:** they now sit just under the United skin, which has no
  nipple of its own.

### Male

| Part | Outside before (mm) | Largest shift (mm) | Vertices moved |
| --- | --- | --- | --- |
| Left / right parotid gland | 13.8 / 13.1 | 14.8 / 14.1 | 82% / 84% |
| Left / right gluteus medius | 9.3 / 1.6 | 10.3 / 2.5 | 11% / 3% |
| Left / right masseter | 0 | 7.3 / 5.5 | 25% / 23% |
| Mandible | 5.2 | 6.2 | 14% |
| Right pectoralis major | 5.1 | 6.1 | 10% |
| Left deep back muscles | 4.6 | 5.6 | 5% |
| Right / left latissimus dorsi | 3.7 / 0 | 4.7 / 2.0 | 1% |
| Left / right sternocleidomastoid | 0 / 1.3 | 3.9 / 3.0 | 9% / 15% |
| Right internal jugular vein | 0 | 2.1 | 12% |
| Right medial pterygoid | 0 | 1.3 | 5% |
| Right trapezius | 0.2 | 1.2 | 2% |

No United v1.1 part moved on the male body.

### Complete male body

| Part | Outside before (mm) | Largest shift (mm) | Vertices moved |
| --- | --- | --- | --- |
| Great saphenous veins, right / left | 9.4 / 8.0 | 10.4 / 9.0 | 30% / 25% |
| Medial heads of gastrocnemius, right / left | 8.8 / 7.5 | 9.8 / 8.6 | 15% / 12% |
| Iliotibial tracts, left / right | 5.8 / 4.6 | 6.8 / 5.6 | 33% / 23% |
| Nasal cartilages (major alar, lateral, septal) | 3.8–4.9 | 5.4–5.9 | 38–68% |
| Sartorius, right / left | 4.2 / 3.2 | 5.2 / 4.2 | 12% / 9% |
| Gracilis, right / left | 3.5 / 2.3 | 5.2 / 4.1 | 23% / 16% |
| Platysma, right / left | 4.0 / 3.9 | 5.0 / 4.9 | 22% / 19% |
| Plantar digital veins | 3.9–4.0 | 4.9–5.0 | 57% |
| Sternocleidomastoids | 2.1 | 4.3 | 8% |
| Left vastus lateralis | 1.8 | 3.8 | 19% |
| Testicular arteries and veins | 1.8–2.5 | 3.2–3.5 | 6–7% |
| Digital veins and arteries of the index fingers and toes | 1.6–1.9 | 2.6–2.9 | 34–36% |

97 parts moved by 1 mm or more and 56 by less than 0.5 mm. The deeper calf, foot and
thigh muscles under the pokes moved by up to 4.8 mm without poking out themselves:
plantaris, soleus, the long and short toe flexors and semimembranosus. 47 surface parts
were left as they are; the report lists them.


## Checks

- **Independent ray test (both HRA bodies):** for every part, the vertices closest to
  the skin were re-tested with trimesh ray containment, 1,627 female and 1,467 male
  vertices. None is outside. The parts closest to the skin sit 0.1–1 mm inside it.
- **Renders:** the app's whole-body views from four sides, and closer head-and-shoulder
  (on the complete body, hip-level) views, show nothing through the skin on all three
  bodies. Only the parts meant to be on the surface show. With the skin hidden, the bent parts look
  continuous, with no tears or spikes; the breasts follow the skin's shape.
- **Python checks:** all 102 pass.

## What it changes for users

The three bodies have new file hashes.
- Prepared caches are rebuilt by `tools/prepare_assets.gd`.
- Views saved against the old files are reported as changed, as with any geometry
  change.
- Catalogue IDs, cards and conditions are unchanged.

The correction is a display fix, not anatomy. Superficial parts are compressed against
the skin, by up to 3.5 cm for the left trapezius. Where they poked out, their outer
surface now follows the skin rather than the CT trace or the source model.

## Reproducing

The female and male bodies:

```
python tools/build_hra_supplements.py
```

Then lift the chest-wall muscles over the ribs on each body, as in
[the muscle audit](MUSCLE_OVER_BONE.md), before the skin correction:

```
build\parotid-work\venv\Scripts\python.exe -I tools\skin_conform.py assets\hra\female-supplemented.glb --skin VH_F_skin --report docs\audit\skin-conform-female.json
build\parotid-work\venv\Scripts\python.exe -I tools\skin_conform.py assets\hra\male-supplemented.glb --skin VH_M_skin --report docs\audit\skin-conform-male.json
```

The complete body takes about 15 minutes, because the open shell needs ray checks:

```
python tools/build_full_body.py assets\bodyparts3d\raw
build\parotid-work\venv\Scripts\python.exe -I tools\skin_conform.py assets\bodyparts3d\complete-body.glb --skin FJ2810 --report docs\audit\skin-conform-complete-body.json --exclude "external ear|hair|eyebrow|^lip$|cornea|sclera|eyeball|tarsal plate|^(left|right) (choroid|iris|lens|vitreous body|corona ciliaris|lacrimal lake|lacrimal canaliculus)$|retina$|ligament of (left|right) lens|(lateral|medial|superior|inferior) rectus$|check ligament of"
```

Then record each new hash and size:
- `content/source_manifest.json` (`supplemented_sha256`, `supplemented_bytes`);
- `content/bodyparts3d_complete_body.json`;
- `content/reference_frames.json`.

Then run `tools/build_sample_pack.py` and `tools/prepare_assets.gd`.
