# Preliminary medical content review, 12 December 2026

**Scope.** This is an assistant review of `body-study-32-draft` for private study.
All 278 cards, 282 conditions and the circulation route remain drafts. The data
checks cover references and structure mappings. The new source comparison targeted
the 44 records citing at least one of the 42 sources missing from the November
assistant log, the circulation sequence, and selected high-risk or absolute claims.
I checked relevant passages, without independently rechecking every sentence against
all 491 references. The historical 442-source log in the JSON and the frozen
a151ca2 reviewer packet retain their original dates and scope.

Reviewed file `content/study_content.json` (UTF-8, LF) has SHA-256
`2cc97ae91861e0f40efaa5d22bb988def770c993ed3f51ed07733fbad8c7d361`.
This report links all 49 sources outside the historical log, including seven
new references. Edits to text or mappings require another review of the affected records.

## Changes to 17 records

| Draft record | Finding and action |
| --- | --- |
| Foot muscles | The original total mixed groups and individual muscles and omitted part of layer three and all of layer four. Described the four layers without an ambiguous total. [Foot anatomy](https://teachmeanatomy.info/lower-limb/muscles/foot/) |
| Hand muscles | Qualified the median nerve supply of the thenar group to account for the deep head of flexor pollicis brevis. [Hand anatomy](https://teachmeanatomy.info/upper-limb/muscles/hand/) |
| Posterior forearm | Replaced a single-exception rule with examples of elbow and forearm actions. [Posterior compartment](https://teachmeanatomy.info/upper-limb/muscles/posterior-forearm/) |
| Leg veins | Located the great saphenous vein more precisely at the medial knee. [Venous drainage](https://teachmeanatomy.info/lower-limb/vessels/venous-drainage/) |
| Lung hilum | Distinguished the region from the structures traversing it. [NCBI Bookshelf](https://www.ncbi.nlm.nih.gov/sites/books/NBK470197/) |
| Fallopian tubes | Removed the 24–48 hour fertility claim and separated egg survival from the usual site of fertilization. [MedlinePlus](https://medlineplus.gov/ency/article/007015.htm) |
| Levator palpebrae and ptosis | Aligned the card and condition with the role of the superior tarsal muscle. [NCBI Bookshelf](https://www.ncbi.nlm.nih.gov/sites/books/NBK540964/) |
| Aortic stenosis | Clarified that a bicuspid valve can develop stenosis. [NHLBI](https://www.nhlbi.nih.gov/health/heart-valve-diseases/types) |
| Exocrine pancreatic cancer | The original stage III summary omitted nodal disease. Used the AJCC eighth-edition T4, N2 and M0 criteria in the [NCI staging table](https://www.cancer.gov/types/pancreatic/hp/pancreatic-treatment-pdq). The patient illustration includes the portal vein, whose involvement alone does not define T4 in that table. |
| Gallbladder cancer | Clarified which portal vessel is meant and added the regional node and distant spread limits for stage IVA. [NCI staging table](https://www.cancer.gov/types/gallbladder/hp/gallbladder-treatment-pdq) |
| Huntington's disease | Distinguished inheritance of an expanded copy from certainty of symptoms. [MedlinePlus Genetics](https://medlineplus.gov/genetics/condition/huntingtons-disease/) |
| Raynaud's phenomenon | Made possible colour changes conditional. [NIAMS](https://www.niams.nih.gov/health-topics/raynauds-phenomenon) |
| Knee collateral ligament injury | Removed an unsupported frequency ranking and clarified injury mechanisms. [MedlinePlus](https://medlineplus.gov/ency/patientinstructions/000671.htm) |
| Adrenal insufficiency | Limited the Addison's disease label to the primary form. [NIDDK](https://www.niddk.nih.gov/health-information/endocrine-diseases/adrenal-insufficiency-addisons-disease/definition-facts) |
| Renal artery stenosis | Removed a title that equated arterial narrowing with the high blood pressure it can cause. [NIDDK](https://www.niddk.nih.gov/health-information/kidney-disease/renal-artery-stenosis) |
| Testicular torsion | Stressed immediate emergency evaluation and removed phrasing that could suggest a safe waiting period. [MedlinePlus](https://medlineplus.gov/ency/article/000517.htm) |

I also updated the arm-vein and gallbladder staging links after the earlier
addresses failed to load. The circulation sequence agrees with the general
order described by [NHLBI](https://www.nhlbi.nih.gov/health/heart/blood-flow),
including [gas exchange](https://www.nhlbi.nih.gov/health/lungs/breathing-benefits)
and the [pulmonary branches](https://pubmed.ncbi.nlm.nih.gov/30521233/).
The model's systemic return is a conceptual gap.

## Source follow-up for the 44 records

The table identifies the previously unlogged citations examined for relevant
claims. A row links a source to the records that cite it. Other citations may
support different parts of the same record.

| Source | Affected records |
| --- | --- |
| [mlp-cmt](https://medlineplus.gov/charcotmarietoothdisease.html) | `condition.charcot-marie-tooth` |
| [mlp-neck](https://medlineplus.gov/neckinjuriesanddisorders.html) | `condition.neck-strain` |
| [mlp-taste-smell](https://medlineplus.gov/tasteandsmelldisorders.html) | `condition.smell-disorders` |
| [mlp-tongue](https://medlineplus.gov/tonguedisorders.html) | `condition.tongue-disorders` |
| [nci-child-cns-embryonal](https://www.cancer.gov/types/brain/patient/child-cns-embryonal-treatment-pdq) | `condition.pineoblastoma` |
| [nci-gallbladder-stages](https://www.cancer.gov/types/gallbladder/hp/gallbladder-treatment-pdq) | `condition.gallbladder-cancer` |
| [nci-kidney-treatment](https://www.cancer.gov/types/kidney/patient/kidney-treatment-pdq) | `condition.kidney-cancer` |
| [nci-liver-treatment](https://www.cancer.gov/types/liver/patient/adult-liver-treatment-pdq) | `condition.liver-cancer` |
| [nci-nsclc-treatment](https://www.cancer.gov/types/lung/patient/non-small-cell-lung-treatment-pdq) | `condition.lung-cancer` |
| [nci-ovarian-treatment](https://www.cancer.gov/types/ovarian/patient/ovarian-epithelial-treatment-pdq) | `condition.ovarian-cancer` |
| [nci-pancreatic-stages](https://www.cancer.gov/types/pancreatic/stages) | `condition.pancreatic-cancer` |
| [nhlbi-varicose-veins](https://www.nhlbi.nih.gov/health/varicose-veins) | `condition.varicose-veins` |
| [nhlbi-vasculitis](https://www.nhlbi.nih.gov/health/vasculitis) | `condition.vasculitis` |
| [nhlbi-vte](https://www.nhlbi.nih.gov/health/venous-thromboembolism) | `condition.dvt` |
| [niams-raynauds](https://www.niams.nih.gov/health-topics/raynauds-phenomenon) | `condition.raynauds` |
| [nichd-fibroids-other-treatments](https://www.nichd.nih.gov/health/topics/uterine/conditioninfo/treatments/other-treatments) | `condition.fibroids` |
| [niddk-cirrhosis-facts](https://www.niddk.nih.gov/health-information/liver-disease/cirrhosis/definition-facts) | `condition.portal-hypertension` |
| [niddk-fecal-incontinence](https://www.niddk.nih.gov/health-information/digestive-diseases/bowel-control-problems-fecal-incontinence) | `condition.fecal-incontinence` |
| [niddk-fecal-incontinence-causes](https://www.niddk.nih.gov/health-information/digestive-diseases/bowel-control-problems-fecal-incontinence/symptoms-causes) | `condition.fecal-incontinence` |
| [tma-anterior-forearm](https://teachmeanatomy.info/upper-limb/muscles/anterior-forearm/) | `anatomy.forearm-flexors` |
| [tma-anterior-leg](https://teachmeanatomy.info/lower-limb/muscles/leg/anterior-compartment/) | `condition.charcot-marie-tooth`, `anatomy.anterior-leg-muscles` |
| [tma-carpal-tunnel](https://teachmeanatomy.info/upper-limb/areas/carpal-tunnel/) | `anatomy.flexor-retinaculum`, `condition.carpal-tunnel` |
| [tma-external-nose](https://teachmeanatomy.info/head/organs/the-nose/external-nose/) | `anatomy.nasal-cartilages` |
| [tma-foot-muscles](https://teachmeanatomy.info/lower-limb/muscles/foot/) | `anatomy.foot-muscles` |
| [tma-hand-muscles](https://teachmeanatomy.info/upper-limb/muscles/hand/) | `anatomy.hand-muscles` |
| [tma-intermediate-back](https://teachmeanatomy.info/back/muscles/intermediate/) | `anatomy.serratus-posterior` |
| [tma-lateral-leg](https://teachmeanatomy.info/lower-limb/muscles/leg/lateral-compartment/) | `anatomy.fibularis-muscles`, `condition.charcot-marie-tooth` |
| [tma-lower-limb-arteries](https://teachmeanatomy.info/lower-limb/vessels/arterial-supply/) | `anatomy.iliac-arteries`, `anatomy.leg-arteries` |
| [tma-lower-limb-veins](https://teachmeanatomy.info/lower-limb/vessels/venous-drainage/) | `anatomy.leg-veins`, `condition.dvt`, `condition.varicose-veins` |
| [tma-medial-thigh](https://teachmeanatomy.info/lower-limb/muscles/thigh/medial-compartment/) | `anatomy.hip-adductors` |
| [tma-oculomotor](https://teachmeanatomy.info/head/cranial-nerves/oculomotor/) | `anatomy.orbital-nerves` |
| [tma-ophthalmic-nerve](https://teachmeanatomy.info/head/nerves/ophthalmic-nerve/) | `anatomy.orbital-nerves` |
| [tma-pelvic-floor](https://teachmeanatomy.info/pelvis/muscles/pelvic-floor/) | `anatomy.pelvic-floor`, `condition.fecal-incontinence` |
| [tma-pharynx](https://teachmeanatomy.info/neck/viscera/pharynx/) | `anatomy.pharynx-muscles` |
| [tma-posterior-forearm](https://teachmeanatomy.info/upper-limb/muscles/posterior-forearm/) | `anatomy.forearm-extensors` |
| [tma-posterior-leg](https://teachmeanatomy.info/lower-limb/muscles/leg/posterior-compartment/) | `anatomy.deep-calf-muscles`, `condition.charcot-marie-tooth`, `anatomy.calf-muscles`, `anatomy.plantaris` |
| [tma-shoulder-intrinsic](https://teachmeanatomy.info/upper-limb/muscles/shoulder/intrinsic/) | `anatomy.rotator-cuff`, `anatomy.teres-major` |
| [tma-suboccipital](https://teachmeanatomy.info/neck/muscles/suboccipital/) | `anatomy.suboccipital-muscles` |
| [tma-tongue-muscles](https://teachmeanatomy.info/head/muscles/tongue/) | `condition.tongue-disorders`, `anatomy.tongue-muscles` |
| [tma-trochlear](https://teachmeanatomy.info/head/cranial-nerves/trochlear-nerve/) | `anatomy.orbital-nerves` |
| [tma-upper-arm](https://teachmeanatomy.info/upper-limb/muscles/upper-arm/) | `anatomy.anterior-arm-muscles` |
| [tma-upper-limb-veins](https://teachmeanatomy.info/upper-limb/vessels/veins/) | `anatomy.arm-veins` |

## Remaining review

A qualified reviewer still needs to check the precise claims, possible ambiguity
among quiz options, body-specific geometry, laterality and labels. Atlas questions
use unique catalogue names and explicit mesh identifiers. Neither property
establishes that the imported anatomical label is medically correct. No clinical
approval, diagnostic use or publication clearance is implied.
