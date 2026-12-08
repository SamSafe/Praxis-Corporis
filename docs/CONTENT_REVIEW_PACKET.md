# Current private candidate: content-review packet

Prepared 2026-12-06. Review is pending. This packet identifies the exact draft
study material in one private build and supplies a
[results template](reviews/F658430_TEMPLATE.md) for a human source checker or
qualified medical reviewer. A completed review applies only to its recorded items,
reference mappings and exact versions. The broader release scope in
[SCOPE.md](SCOPE.md) still includes unresolved content and capabilities.

The previous packet, for build `c86cfba` and its 15 chest cards, is kept at
[reviews/C86CFBA_PACKET.md](reviews/C86CFBA_PACKET.md).

## Exact material

- Application source: `f6584306aee2b10b3c4744c327a415b924b54cd2`.
- Private build ID: `daf62285a1fb462e99d5b32ba9eecfd4`.
- Application version: `0.1.0`.
- Source snapshot SHA-256: `86cc6a1bff3968bea00d3faaa99ddc0b32840c4c2894b32a996f753f5c375df4`.
- Engine: `4.7.2.stable.official.ed1daf0bf`.
- Study-content revision: `body-study-25-draft`.
- Frozen study JSON SHA-256: `ad7dc903e24710fe1afc8c170b789e36ff52dd6edf720bfe2c4b8deeb23440b7`.

| Artifact | SHA-256 |
| --- | --- |
| PraxisCorporis-Windows-x64-private.zip | `484dd87f4243da365dc9bcb61b37111341d871526ede9407d27146cbaab3a622` |

The app's Sources dialog and START_HERE file show the build ID; check that it
matches before reviewing. Use [native setup](NATIVE_BUILDS.md) and the
[backup procedure](PRIVATE_UPDATE_TRIAL.md) for an isolated private trial.

## What to review

- **[Reviewer text](reviews/f658430-reviewer-text.md):** every item in readable
  form, grouped by body system, with the 3D part names shown in each body and
  every source link. Start here.
- **[Frozen JSON](reviews/f658430-study-content.json):** the authoritative copy of
  the same material.
- **[Results template](reviews/F658430_TEMPLATE.md):** one row per item.

The build contains **278 cards, 274 condition summaries and
1 route**, all marked draft with human source review
and expert review pending. The female body offers 247 conditions,
the male body 233 and the complete male body
206; the rest need anatomy a body does not have.
The recorded assistant cross-check (dated 2026-11-30) lists
442 of the 469 sources; the reviewer text marks the
30 items that cite a source outside it. Check those first.

For each card, check every statement against its cited source, the related-anatomy
links, and that the named 3D parts are the structures the card describes. For each
condition, check the summary, the reference-location text, the focus part, the
parts it is listed on, and that the "not depicted" statement is accurate: the app
locates healthy reference anatomy only and shows no disease geometry. For the
route, check every node, transition, branch and stated gap.

Paired or split parts (both eyes, both knees, separate atlas pieces of one brain
region) share one card; any listed part shows it. Some source parts had no name
in the model files, and the app derives one from the source node name (for
example "Thalamus, left"); those names are part of the label review below.

## Reference, label and mapping review

Approving authored text does not establish that imported labels, grouping,
geometry or placement are anatomically correct. Record the exact reference and
catalogue IDs inspected, any omitted regions and unresolved source metadata.
Counts include grouping records and do not establish completeness.

| Reference ID | Catalogue records | Shipped geometry SHA-256 |
| --- | ---: | --- |
| `female` | 1197 | `c3daf1d2248cdff5820d359b93676628f41a28a2ce204121a1d54e168416b0d4` |
| `male` | 1160 | `254a70d242c0ae4f9a9cdf78137d2f2c8408450b6e674de36f36dce727ce3ff6` |
| `bodyparts-male-bones-study` | 205 | `30f8982452c0b4091652d14b523d7063a59aa0443e5ae766e79eb95112514c27` |
| `bodyparts-male-complete` | 3476 | `fb93490f234d330d594caa14b004992402cdd828d12564e49c0dad218c60e194` |
| `hra-v1-2-female-cord-study` | 30 | `d9bfc840783a415068e34b8a1a9343fff40ad03d0025fafabf74f9d8664887f8` |
| `hra-v1-2-female-vertebrae-study` | 26 | `bdbea49a40e9e64cac1c8f0d67b6483686a3cc9617f7cae645e58159e4b02984` |
| `hra-v1-2-male-cord-study` | 31 | `a7858d88c2237aa7d559c4c1d638923d213d2a9f46c575dea03d6ba67a9975c0` |
| `hra-v1-2-male-vertebrae-study` | 25 | `981041904438bd74c14d671af8f87b3f407b675294bbf297af673c8df7144451` |

Review the HRA bodies separately. The bone and spinal studies keep separate
coordinates and pending registration/metadata questions. Catalogue paths are
`content/sample_pack.json`, `content/bodyparts3d_bone_study.json` and
`content/spinal_studies.json`. Obtain the exact file with, for example:

```sh
git show f6584306aee2b10b3c4744c327a415b924b54cd2:content/sample_pack.json
```

## Record findings and review boundaries

Copy the results template to a dated review record. Enter the reviewer's identity,
relevant qualifications or role, date, the actual archive inspected, reviewed IDs
and supporting evidence. A user usability trial and an assistant cross-check are
separate from human source checking and qualified medical review, as specified in
[the data model](DATA_MODEL.md#review-evidence).

List unreviewed material explicitly. Give findings with exact wording or catalogue
IDs, reproduction steps, source addresses and the required correction. Any later
change to a claim, mapping or geometry invalidates the affected approval and needs
another version-specific review. Repository content stays draft until applicable
human evidence is recorded and the change is reviewed.

Asset/application rights, device usability, accessibility and release distribution
have separate gates in [the production checkpoint](PRODUCTION_READINESS.md).
