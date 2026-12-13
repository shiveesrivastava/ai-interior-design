# Paper Correction Plan (Section by Section)

Target: `reference/room_ai_final_paper__Copy_for_anon_.pdf` (6 pages, pdfTeX, US Letter). Edits must be made in the **LaTeX source**, which is not in this project (Q4). The structure is preserved; no sections are added, removed or reordered.

Legend: **[R#]** = reviewer comment, **[ERR]** = demonstrable error or inconsistency, **[CR]** = camera-ready requirement, **[OPT]** = optional. **⟨NUM⟩** = a number that must come from a verified rerun before the edit is made.

**Page budget:** the paper is at 6 pages. Each addition below is 1–3 sentences. To make room, trim the restatements in VII-A that repeat the per-section caveats (VI-B, VI-D, VI-E and VI-F already contain them).

---

## Title block
| Issue | Change | Tag |
|---|---|---|
| "[Anonymous Author/s]" | Insert authors, affiliations and emails per the IEEE template | [CR] |
| Title rated "moderately correlated" by all three reviewers; "Adaptive Aesthetic Personalization" is stronger than the prototype evidence | Only if conference policy allows title changes: e.g. "…with Preference-Based Aesthetic Personalization" or "…with Prototype Aesthetic Personalization". Otherwise keep the title and fix the abstract | [OPT] (Q4) |

## Abstract
| Current | Issue | Minimum change | Tag |
|---|---|---|---|
| "Across 25 test rooms … 0.971" | Dataset is now 29 | "Across 29 test rooms … ⟨NUM EXP-2 mean⟩" | [ERR]/[R3-3] |
| "five-image ablation … 0.973 … 0.679" | Unchanged if O1 is skipped; otherwise update | Keep "five-image" **or** "29-image ablation … ⟨NUM EXP-4⟩" | [R3-3] |
| "SAM's predicted IoU averaged 0.847 across 100 masks" | Not an IoU; dataset now 29 | "SAM's predicted mask-quality score (a model confidence, not a measured IoU) averaged ⟨NUM EXP-1⟩ across 116 masks" | [R3-1] |
| "CLIP preference learning matched the target style for 5 users after two interactions, compared with 3 at baseline" | Simulated users; ceiling by construction | Add "in a simulation with 10 scripted users (two preference sets)"; keep the numbers | [R3-4] |
| "estimated 8 s of GPU compute … 11.4 s … 0.28 s" | Fine; keep "estimated". Optionally add "(T4; indicative, N=3 misses)" | – | [R3-6] |
| – | Keep the abstract within the IEEE length; net change ≈ +10 words | | |

## Index Terms
No change.

## I. Introduction
| Issue | Change | Tag |
|---|---|---|
| "visualise" (British) alongside American spelling elsewhere | "visualize" | [R3-7] |
| "a CLIP-based module learns style preferences" | Optional: "a prototype CLIP-based module" (matches the abstract) | [R3-7] |

## II. Literature Review
No change required. [OPT] One or two sentences on related controllable-editing work would answer the "Moderate" coverage rating but are not requested; skip if the page budget is tight.

## Table I
| Issue | Change | Tag |
|---|---|---|
| RoomAI cell "0.9707 ± 0.0237" | Replace with ⟨NUM EXP-2 mean ± sample std⟩ and note "(29 rooms × 4 styles)" | [ERR] |
| Measured value next to "Not reported" could read as a head-to-head comparison | Add a table note: "Values for other platforms are not reported; no platform was benchmarked." (The text already says this; repeat it compactly in the note) | [R3-7] |
| "Yes(Prototype)" | "Yes (prototype)" | [R3-7] |

## III. System Architecture
| Issue | Change | Tag |
|---|---|---|
| III-B: the Kaggle GPU pipeline is served by a Flask app through ngrok (notebook cell 35); the paper mentions only FastAPI + ngrok | Optional: "…forwarded through ngrok to a Flask endpoint in the Kaggle GPU notebook" | [R3-7] |
| How like/dislike feedback reaches the profile | Describe accurately once Q1 is answered | [ERR] pending Q1 |

## IV. Methodology
| Section | Issue | Minimum change | Tag |
|---|---|---|---|
| IV-A | "Depth Anything predicts a dense monocular depth map" | Add: "This is an estimated relative depth (no metric scale), not measured geometry." | [R3-2] |
| IV-C | Prompt order stated as base → CLIP phrase → suffix; code (cell 26) builds base → suffix → CLIP phrase | Reorder the sentence to match the implementation | [ERR] |
| IV-D | "[15].Redesign" | "[15]. Redesign" | [R3-7] |
| IV-E Eq. (1) | `p = mean(e_liked) − 0.3 · mean(e_disliked)`: symbols undefined; normalization unstated | Define e as the CLIP ViT-B/32 image embedding of a liked/disliked generated image; state that embeddings are averaged **without L2 normalization** (as implemented); λ = 0.3 | [R3-4]/[ERR] |
| IV-E | Matching rule given only in prose | Add Eq. (2): `s* = argmax_k cos(p, t_k)`, where t_k are the CLIP text embeddings of the K = 7 style anchors (list them once here instead of in VI-F) | [R3-4] |
| IV-E | "adapts the generated style to individual users"; "updates the profile from user interactions" | Keep, if the backend keeps per-user profiles (Q1). Otherwise: "the prototype maintains a single preference profile…" | [ERR] pending Q1 |
| IV-F | "otherwise the base prompt is extended with the CLIP style modifier": in modify (add-furniture) mode the code discards the CLIP modifier, and without a furniture prompt uses "base prompt, with additional furniture" | "In modify mode the furniture prompt (or the base prompt with 'with additional furniture') is used without the CLIP modifier; in redesign mode the base prompt is extended with the CLIP style modifier." | [ERR] |
| IV-F | Inpaint operation (`operation="inpaint"`: single click, 20 steps, guidance 7.5, no blur) exists in code but is undescribed | [OPT] one clause; otherwise leave it out | [OPT] |

## V. Cloud Infrastructure
| Issue | Change | Tag |
|---|---|---|
| Table II note | Keep. Add: "Measured at the backend in a single session on the Kaggle T4 deployment; raw request logs ⟨available at …/not retained⟩." | [R3-6] (Q2) |
| V-C "0.28 s(Table II)" | "0.28 s (Table II)" | [R3-7] |

## VI. Experiments and Results

### VI-A Experimental Setup
| Current | Change | Tag |
|---|---|---|
| "The test set is 25 room photographs from Unsplash: 9 living rooms, 9 bedrooms and 7 dining rooms" | "The test set is 29 room photographs from Unsplash: 12 living rooms, 10 bedrooms and 7 dining rooms. It extends an initial set of 25 with four low-light rooms added because the initial set contained too few dim scenes for the lighting analysis." | [R3-3]/[ERR] |
| "resized to 512 × 512 pixels" | Add "(aspect ratio not preserved)" | [R3-7] |
| Size and lighting counts "(9 small, 7 medium, 9 large) … (11 bright, 10 normal, 4 dim)" | ⟨NUM from author labels, Q3⟩ | [ERR] |
| "giving 100 evaluations" | "giving 116 evaluations" | [ERR] |
| "…runs used no fixed random seed" | Rerun experiments: "used a fixed seed (one generation per room and condition)". Experiments not rerun (personalization, five-image ablation if kept) remain unseeded; state which | [ERR] |

### VI-B Generation Quality and Structure Preservation / Table III
| Issue | Change | Tag |
|---|---|---|
| "For 100 evaluations (25 rooms × 4 styles), the mean correlation was 0.9707 ± 0.0237"; per-style values | Replace with ⟨NUM EXP-2⟩ for 29 × 4; update the best/worst style sentence only if the ranking changes | [ERR]/[R3-3] |
| Limitation statement is brief | Expand to 2–3 sentences: the same model that produces the conditioning map also scores the output, which favours depth-conditioned generation; relative depth ignores scale and offset; the metric therefore measures consistency with the estimated structure and **does not independently establish geometric preservation**, which would require ground-truth depth. [OPT O2: one sentence with ⟨NUM EXP-2b⟩ MiDaS cross-check] | [R3-2] |
| Table III note | Update N; state that size and lighting groups come from one Scandinavian output per room, shared between the two groupings | [ERR] |

### VI-C Effect of Parameters (Tables IV, V)
| Issue | Change | Tag |
|---|---|---|
| Table V times: the note says they are linear scaling of 7 s | Keep; also state where the 7 s was measured (Q2) | [R3-6] |
| "Guidance Scale" header split oddly ("Prompt Adher-ence") | Layout fix in LaTeX | [R3-7] |

### VI-D Depth Estimation Accuracy
| Issue | Change | Tag |
|---|---|---|
| Section title suggests depth *accuracy* is measured, but the content is structure preservation by size and lighting | Retitle "Structure Preservation by Room Size and Lighting" (same content) | [R3-2]/[R3-7] |
| Group means (0.9811 / 0.9755 / 0.9658; 0.9853 / 0.9652 / 0.9637; ±0.0458) and "4 to 11 rooms per group" | ⟨NUM EXP-3⟩; keep "descriptive; no significance tests" | [ERR] |

### VI-E SAM Segmentation Results
| Current | Change | Tag |
|---|---|---|
| "Segmentation was evaluated on 25 test photos … producing 100 masks" | "…on 29 test photos … producing 116 masks" | [ERR] |
| "SAM's predicted IoU averaged 0.8470 ± 0.1484 (range: 0.3326–1.0143)" | "SAM's predicted mask-quality score averaged ⟨NUM⟩ ± ⟨NUM⟩ (range ⟨NUM⟩–⟨NUM⟩). This score is the output of SAM's IoU-prediction head, an unconstrained regression that estimates mask quality; it is not computed against ground truth and is not bounded to [0, 1], which is why values above 1 occur. It is therefore not reported as an IoU." | **[R3-1]** |
| Manual ratings paragraph | Keep the values (6/6/8; 0.6150 ± 0.2983). Add "from the original 25-image run (the first 20 masks, five photos)". Keep "not a ground-truth IoU" | [R3-1] |
| "the confidence score should not be interpreted as segmentation accuracy" | Keep; it supports the correction | – |

### VI-F Personalization Effectiveness / Table VI
| Issue | Change | Tag |
|---|---|---|
| "scripted users" could be read as people | First sentence: "Personalization was evaluated in simulation with 10 scripted (synthetic) users; no human preference data were used." | [R3-4] |
| Effectiveness and generalization | Add: "Because users with different targets share identical like/dislike sets, the protocol cannot distinguish them (maximum 5/10). The analytic chance level is 1/7 (14.3%); the n = 0 row is a single random draw per user. The result shows that the profile moves toward the liked styles but does not establish effectiveness for real users or generalization to other style sets." | [R3-4] |
| Table VI row "0 (random baseline)" | Rename "0 (single random draw)"; add the analytic chance (14.3%) in the note. Values unchanged | [R3-4] |
| Anchor list duplicated | Move to IV-E Eq. (2) if space is needed | [OPT] |

### VI-G Component Ablation / Table VII
| Option | Change | Tag |
|---|---|---|
| Mandatory minimum (O1 skipped) | Keep Table VII. Name the five photos (already done) and add one sentence: "Results on five photos are indicative and may not generalize." | [R3-3] |
| If O1 is run | Replace with ⟨NUM EXP-4⟩ over 29 photos (N = 29 per row) and remove "first five" | [R3-3] |
| "SD only(no controlnet)", "Generic prompt(no style phrase)", "ControlNet.The reference" | Spacing and capitalization: "SD only (no ControlNet)", etc. | [R3-7] |
| "Blank depth map" | "Uninformative (all-white) depth map" in the text; keep the row label short | [R3-7] |

### VI-H User Study / Table VIII
| Issue | Change | Tag |
|---|---|---|
| Bias only implied ("end users (team members)") | Add: "All participants were members of the development team, so familiarity with the system and demand effects may bias ratings upward; conditions were not blinded. With n = 14 (n = 4 for add-furniture), Table VIII is an internal pilot evaluation and not evidence of general user acceptance." | **[R3-5]** |
| Table VIII lists SUS per mode (64.8 / 45.0 / 64.8), but the note says "SUS was completed once for the whole app" | Clarify: the add-furniture column is the SUS of the 4 participants who used that mode, not a separate questionnaire. Confirm with the raw data (Q2) | [ERR] |
| If personalization was not active per user in the study (Q1) | Note that the "match to request" ratings do not measure the CLIP module | [ERR] pending Q1 |

### VI-I Latency Analysis / Table IX
| Issue | Change | Tag |
|---|---|---|
| Table IX "Average Latency" header vs "Estimated" title | Header "Estimated latency". Add in the text how the estimates were obtained (Q2) | [R3-6] |
| Reproducibility | Add: "Timings depend on the free-tier T4 session, the ngrok tunnel and network conditions, and were not repeated across sessions; they are indicative rather than reproducible benchmarks." [OPT O6: RTX 4060 local stage timings, clearly labelled] | **[R3-6]** |

## VII. Discussion
| Issue | Change | Tag |
|---|---|---|
| VII-A "Dim rooms scored slightly lower (0.9658, 4 rooms)… large rooms (±0.0458)" | ⟨NUM EXP-3⟩ | [ERR] |
| "The test set contains 25 photographs from one source, the ablation uses five images" | "29 photographs from one source (professional Unsplash photography; three room types)"; keep the five-image statement unless O1 is run | [R3-3] |
| "SAM ratings cover 20 masks …" | Keep | – |
| Remove duplicated caveats to make room | Trim | page budget |

## VIII. Conclusion and Future Work
| Issue | Change | Tag |
|---|---|---|
| "Across 100 evaluations (25 rooms × 4 styles) … 0.971" | ⟨NUM EXP-2⟩, "116 evaluations (29 rooms × 4 styles)" | [ERR] |
| "SAM's predicted IoU averaged 0.847 across 100 single-click masks" | "SAM's predicted mask-quality score averaged ⟨NUM⟩ across 116 single-click masks" | [R3-1] |
| "CLIP preference learning matched …" | Add "in simulation" | [R3-4] |
| VIII-B already mentions larger datasets and real-user studies | Keep; it answers R1/R4's "can be extended for larger datasets" | R1/R4 |
| VIII-C "Test images : Unsplash. https://bit.ly/…" | Fix "images :"; replace the bit.ly link with the full URL; state that it contains 29 images; add the code link if releasing | [CR] |

## References
| Issue | Change | Tag |
|---|---|---|
| [14] archival SD v1.5 | Keep; if the rerun uses a different mirror, cite the actual source used | [ERR] if changed |
| Capitalization and URL format | Check against IEEE style ("Hugging Face", consistent "[Online]. Available:") | [CR] |

## Figures
| Issue | Change | Tag |
|---|---|---|
| Figs. 3 and 4 likely generated from the demo image downloaded in notebook cell 5, which is not one of the 29 test images (inference; Q6) | If confirmed, add "(example image, not from the test set)" to the captions. No regeneration needed | [ERR] pending Q6 |
| Figures not inspected visually (no renderer) | Check resolution and font size at column width | [CR] |

## Terminology glossary (apply throughout) [R3-7]
| Use | Instead of |
|---|---|
| preference learning (CLIP preference module) | taste learning, taste profile, personalization module (mixed) |
| redesign mode (whole-room / object-level) | full room mode, object mode, redesign (mixed) |
| modify mode (add or replace furniture) | add furniture, inpaint, modify (mixed) |
| predicted mask-quality score | predicted IoU, confidence score, SAM IoU |
| depth correlation (structure preservation) | depth corr., structure score |
| scripted (simulated) users | scripted users, users |
| Consistent precision: 4 decimals in tables, 3 in the abstract and conclusion | 0.971 / 0.9707 mixed |

## IEEE camera-ready checklist [CR] (R1 rated template adherence "Partial")
- IEEEtran conference class, unmodified margins and fonts; no page numbers, headers or footers.
- IEEE copyright notice on page 1 (string provided by the conference).
- All fonts embedded; pass IEEE PDF eXpress.
- Within the page limit (currently 6 pages; limit TBD, Q4).
- Table captions above tables, figure captions below; small-caps table titles (present).
- References in IEEE format; no shortened URLs.

## Numbers that must be verified before editing (⟨NUM⟩ sources)
| Location(s) | Source |
|---|---|
| Abstract, Table I, VI-A, VI-B, Table III style rows, VIII-A | EXP-2 |
| Table III size/lighting rows, VI-A counts, VI-D, VII-A | EXP-3 (+ author labels, Q3) |
| Abstract, VI-E, VIII-A (SAM score) | EXP-1 |
| Abstract, VI-G, Table VII (only if O1) | EXP-4 |
| VI-B optional sentence | EXP-2b (O2) |
| Table VIII SUS clarification | Raw study data (Q2) |
| IV-E/III-B personalization description | Author confirmation (Q1) |
