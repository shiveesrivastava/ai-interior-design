# Camera-Ready Implementation Plan (Minimal Changes)

**Paper:** "Structure-Preserving Room Redesign Using Depth Conditioned Diffusion Models with Adaptive Aesthetic Personalization" (Paper ID 1922, accepted)
**Status:** PLAN ONLY. Nothing has been implemented. Implementation waits for author approval.
**Companion files:** `experiment_specification.md`, `dataset_download_plan.md`, `paper_correction_plan.md`, `requirements_proposed.txt`, `config_proposed.yaml`. Background evidence is in `audit_report.md`.

---

## 1. Objective

Make the accepted paper camera-ready by:
1. answering the six specific points from Reviewer #3, plus the general ratings from Reviewers #1, #3 and #4 (title/abstract fit, IEEE template, terminology);
2. correcting demonstrable errors (the SAM "IoU" terminology, and the dataset description now that the canonical dataset has 29 images);
3. completing the mandatory camera-ready items (de-anonymization, IEEE compliance).

The methodology, architecture, personalization algorithm, evaluation framework and contributions stay as they are. No new datasets. The only experiments are **targeted reruns of existing notebook experiments on the canonical 29-image dataset**.

---

## 2. What the reviewers actually asked for

Source: `reference/Review changes.PDF`. Reviewers #1 and #4 gave ratings plus one generic sentence each. Reviewer #3 gave 7 specific comments.

| ID | Reviewer comment | Kind of request |
|---|---|---|
| R3-1 | SAM predicted IoU range reaches 1.0143, but IoU lies in [0, 1]; "verify and correct the reported segmentation results" | **Correction** |
| R3-2 | Depth correlation uses the same Depth Anything model for input and output; "discuss the limitations … clarify whether it independently establishes geometric preservation" | **Discussion / clarification** |
| R3-3 | Only 25 photographs, and the ablation uses five; "acknowledge the limitations … when discussing generalization" | **Acknowledgement** |
| R3-4 | 10 scripted users with two preference profiles; "further clarification … effectiveness and generalizability" of CLIP personalization | **Clarification** |
| R3-5 | 14 participants from the development team; "acknowledge the potential bias and limitations" | **Acknowledgement** |
| R3-6 | Latency based on few cache-hit and cache-miss requests; "additional clarification regarding reliability and reproducibility" | **Clarification** |
| R3-7 | "Minor improvements in technical presentation and consistency of terminology" | **Editorial** |
| R1/R3/R4 Q4 | Title and abstract "Moderately Correlated" with the content | Rating only (no explicit request) |
| R1 Q7 | IEEE template adherence "Partial" (R3 and R4 said "Yes") | Rating only |
| R1, R4 Q10 | "can be extended for larger datasets" | Suggestion |

**Key point:** no reviewer asked for new datasets, ground-truth depth, ground-truth segmentation masks, a new user study or new latency benchmarks. Every specific request can be satisfied with text changes plus a few **reruns of existing experiments**. The reruns are needed because (a) the canonical dataset is now 29 images and (b) R3-1 asks to "verify" the segmentation numbers.

---

## 3. Mandatory actions

Types: **T** = textual, **C** = correction of an error, **E** = targeted rerun of an existing experiment.

| # | Addresses | Action | Paper location | Type | Minimum work | Blockers |
|---|---|---|---|---|---|---|
| M1 | R3-1 | Rename "SAM predicted IoU" to **"SAM predicted mask-quality score"** (SAM's confidence estimate). Explain that SAM's IoU-prediction head is an unbounded regression output, so values above 1 are possible and the score is not a measured IoU. Remove any wording that treats it as IoU or accuracy | Abstract; IV-D; VI-E; VII-A; VIII-A | C | Text edit | None |
| M2 | R3-1 + 29-image dataset | **Verify** the score statistics by rerunning the existing SAM cell (cell 51) on all 29 images with the same 4 fixed clicks (116 masks). Also report the 25-image subset to check against the published 0.8470 / 0.1484 / 0.3326–1.0143 | VI-E; Abstract; VIII-A | E (EXP-1) | ~1 GPU-minute; no generation | SAM ViT-B checkpoint download |
| M3 | R3-1 | Keep the manual ratings (20 masks, 5 photos, one rater, mean 0.6150 ± 0.2983) as originally reported, and state clearly that they come from the original run and are **not** ground-truth IoU. Do not extend or re-rate them | VI-E | T | Text edit | None |
| M4 | R3-2 | Add a limitation paragraph: Depth Anything gives *estimated relative* depth, not ground truth. Using the same model to condition and to score favours depth-conditioned outputs. Pearson correlation ignores scale and offset. The metric therefore shows consistency with the conditioning structure, **not independently established geometry** | VI-B; VII-A | T | Text edit | None |
| M5 | R3-3 + 29-image dataset | Rerun the existing structure-preservation evaluation (cell 49 logic: 4 style prompts, Depth Anything Pearson) on **all 29 images**, one fixed-seed generation per room and style (116 outputs). Update the Table III style rows, the Table I cell, the abstract and the conclusion | Table III; Table I; Abstract; VI-B; VIII-A | E (EXP-2) | ~116 generations | Model downloads; SD1.5 repo availability |
| M6 | R3-3 + dataset expansion | Rerun the existing size and lighting analysis (cells 62–63 logic) on all 29 images using **filename-based labels**. Explain that 4 low-light images were added because the original set had only 4 dim rooms | Table III size/lighting rows; VI-A; VI-D; VII-A | E (EXP-3) + T | 29 generations (shared with M7's full-pipeline row) | **Author must provide size and lighting labels for all 29 files by filename** (see Q3) |
| M7 | R3-3 | Update the dataset description: 29 Unsplash photographs = **12 living rooms, 10 bedrooms, 7 dining rooms** (verified from filenames); expanded from the original 25 with 4 low-light images. Restate the generalization limitations | VI-A; VII-A | C + T | Text edit | M5/M6 results |
| M8 | R3-4 | Clarify the personalization evaluation without changing the algorithm. It is a **simulation with scripted users** (not people). The 10 users share only 2 like/dislike sets, so the protocol cannot tell apart users who share a set (ceiling 5/10). Analytic chance is 1/7 (14.3%) and the n=0 row is a single random draw. The result does not establish effectiveness or generalization to real users | IV-E; VI-F; Table VI note; VII-A; Abstract | T | Text edit | None |
| M9 | R3-4 / accuracy | Make Eq. (1) precise as implemented: define the symbols, state that the CLIP image embeddings are averaged **without L2 normalization**, and add the existing matching rule (argmax cosine similarity to 7 CLIP text anchors) as Eq. (2). The algorithm itself is unchanged | IV-E | C | Text edit | None |
| M10 | R3-4 / accuracy | Describe the deployed personalization accurately (how likes and dislikes reach the profile, and whether profiles are per user) | IV-E; III-B | C | Text edit | **Author must confirm the backend behaviour** (Q1) |
| M11 | R3-5 | Add an explicit bias statement for the user study: participants were development-team members (familiarity, demand characteristics, no blinding), n=14 (4 rated add-furniture), so the results are an internal pilot. Clarify the Table VIII SUS columns ("SUS completed once" vs. per-mode SUS values) | VI-H; Table VIII; VII-A | T + C | Text edit | Raw SUS data to resolve the Table VIII inconsistency (Q2) |
| M12 | R3-6 | Clarify latency provenance. Table II = backend request timing, N=3 misses / 8 hits, possible cache contamination, single session, T4 + ngrok. Table IX = **estimated** stage times. Table V times = **linear extrapolation** from one 7 s measurement. State that these are indicative and why | V-B; Table II note; VI-C; Table V; VI-I; Table IX; VII-A | T | Text edit | Source of the 7 s figure and of the Table II logs (Q2) |
| M13 | R3-7 | Terminology and typography pass (glossary in `paper_correction_plan.md`) | Throughout | T | Text edit | LaTeX source (Q4) |
| M14 | Camera-ready | De-anonymize ("[Anonymous Author/s]" → names and affiliations); replace the bit.ly link with the full URL; IEEE compliance (copyright notice, PDF eXpress, embedded fonts, no page numbers, page limit) | Title block; VIII-C; whole PDF | C | Edit + check | LaTeX source, conference instructions, page limit (Q4) |
| M15 | Accuracy | Small code-versus-text discrepancies: prompt order; CLIP modifier not applied in modify mode; std convention; Fig. 3/4 source image | IV-C; IV-F; VI-A; figure captions | C | Text edit | Q6 (figure source) |

---

## 4. Optional actions (not required by reviewers)

Actions marked **⚠ EXPANDS** would add results that were not in the accepted paper.

| # | Action | Why optional | Cost |
|---|---|---|---|
| O1 | Rerun the 4-condition ablation (cells 55–58: full, SD only, blank map, generic prompt) on all 29 images instead of 5 (EXP-4) | R3-3 asks only to *acknowledge* the 5-image ablation, which VII-A already does. But a 29-image ablation removes the limitation directly and reuses the existing method. **Strongly recommended**: 87 extra generations, because the full-pipeline outputs are shared with M6 | Low |
| O2 | Independent-estimator cross-check: score the EXP-2 outputs with MiDaS DPT-large, which is already implemented in notebook cells 37–38 (EXP-2b) | Directly informs R3-2's question "does it independently establish…", but text (M4) is enough. ⚠ EXPANDS slightly (a new column or sentence) | Low; 1.37 GB model |
| O3 | Bootstrap 95% CIs over rooms for EXP-2/3/4, using the existing `boot_ci` from cell 36 | No extra GPU work; quantifies the small-sample uncertainty that R3-3 mentions | None |
| O4 | Additional seeds (1–4) for EXP-2/4 | Original protocol was one generation per room and condition | 4× generation cost |
| O5 | Seeded rerun of the personalization simulation (cell 59) so Table VI becomes reproducible; same protocol, same 10 users | Not requested; would change the 3/10 baseline value | Low |
| O6 | Local GPU stage timing on the RTX 4060 (cell 45 logic) to replace the "estimated" Table IX | ⚠ EXPANDS; different hardware from the paper's T4; must be labelled as such | Low |
| O7 | Different-room depth-correlation floor (cell 52 logic) to give the 0.97 a reference point | ⚠ EXPANDS slightly; helpful context for R3-2 | Low (depth only) |
| O8 | Title adjustment to tone down "Adaptive Aesthetic Personalization" | Rating only; many conferences restrict title changes after acceptance. Check the policy first | – |
| ✗ | NYU Depth V2 ground-truth geometry, ADE20K ground-truth SAM IoU, new personalization simulation (cell 44), external user study, backend re-benchmark | **Not recommended for camera-ready.** These go beyond the reviewers' requests and would expand the research | – |

---

## 5. Inventory of reported numbers

| Paper number(s) | Category | Action |
|---|---|---|
| Depth correlation 0.9707 ± 0.0237 (100 evals), style rows (Table III), Table I cell, abstract 0.971 | Reported in paper; no local evidence (cell 49 never executed; the saved code would give only 20 evals). Computed on **25** images | **Requires rerun** (M5) on 29 images; replace with the rerun values |
| Size and lighting rows (Table III; VI-D; VII-A) | No local evidence; 25 images; labels tied to an unrecoverable file order | **Requires rerun** (M6) with filename labels |
| Ablation, Table VII (0.9726 / 0.6793 / 0.2988 / 0.9710; abstract 0.973 / 0.679) | No local evidence; 5 images | **Keep with its 5-image label (mandatory minimum)**, or replace via O1 |
| SAM score 0.8470 ± 0.1484, range 0.3326–1.0143, 100 masks | No local evidence; 25 images | **Rename (M1) + verify/rerun (M2)** |
| Manual ratings 0.6150 ± 0.2983 (6 good / 6 partial / 8 poor) | **In the notebook**: the hard-coded list in cell 54 gives mean 0.615 and sample std 0.2983 (checked arithmetically). The ratings themselves cannot be re-verified | **Retain**; clarify (M3) |
| Personalization: 3/10 → 5/10; cosines 0.7996 / 0.8723 / 0.8409; target mix 3/3/2/2 | User definitions are **in the notebook** (cell 59; mix confirmed). Outcomes have no local evidence; the n=0 baseline is an unseeded random draw | **Retain** with clarification (M8); O5 optional |
| Weight sweep "identical" (0.1–0.5) | No local evidence (cell 60 not executed) | Retain; already explained |
| Latency 11,448.7 ± 1,163.3 ms (N=3); 275.5 ± 191.5 ms (N=8); 41.6×, 97.6% | No local evidence (backend logs not in project) | **Retain** with clarification (M12) |
| Table IX (0.8 / 7.0 / 0.4 / 0.2 / 0.1 s; 8.1 / 8.5 s); "86%" | The paper itself labels these "estimated"; no measurement code was executed | Retain as **estimates**; O6 optional |
| Table V times (3.5 / 7 / 10.5 / 17.5 s) | Extrapolated (paper admits) | Retain; keep the label |
| Tables IV and V quality ratings | Qualitative, one room (paper admits) | Retain |
| Table VIII user study | No local evidence | Retain; fix the SUS description (M11) |
| Settings (20 steps, guidance 7.5, UniPC, 0.3 weight, blur radius 3 / 8–12, ±30 px clicks, 30 steps / guidance 9.0 for modify) | **In notebook code** (cells 2, 18, 26) | Retain |

**Verified from saved local outputs:** none of the paper's numbers. The only executed quantitative outputs (notebook cell 40: 25 rooms × 2 seeds, Depth Anything and MiDaS, with CIs) are **not** in the paper, use 25 images, and their CSV is not available locally. They are not proposed for inclusion.

---

## 6. Dependencies and blockers

| ID | Question / blocker | Blocks |
|---|---|---|
| Q1 | Does the FastAPI backend keep per-user like/dislike profiles? The notebook's GPU server (cell 35) has no like/dislike route, ignores `user_id`, and uses one global profile (every request in cells 27/28/34 received "scandinavian minimalist interior") | M10, M8 wording, user-study description |
| Q2 | Are the Table II request logs, the user-study raw data (SUS per mode), and the source of the "measured 7 s" available? | M11, M12 wording |
| Q3 | Size (small/medium/large) and lighting (bright/normal/dim) labels for **all 29 files, by filename**. The original labels exist only as indices into an unsorted Kaggle file listing and cannot be mapped back. Brightness statistics support the 4 additions being low-light, but lighting labels must come from the author | M6 / EXP-3 |
| Q4 | LaTeX source, conference camera-ready instructions, page limit (the paper is currently 6 pages), and title-change policy | M13, M14, O8 |
| Q5 | Are the Kaggle outputs (`/kaggle/working/results/*`) still retrievable? Not required; useful only for provenance | – |
| Q6 | Were Fig. 3 and Fig. 4 generated from the demo Unsplash image downloaded in notebook cell 5 (not part of the test set)? | Caption accuracy (M15) |
| B1 | `runwayml/stable-diffusion-v1-5` was removed from Hugging Face (paper ref. [14] already cites an archival copy). The original Kaggle snapshot was `451f4fe16113bff5a5d2269ed5ad43b0592e9a14`. If the ID no longer resolves, use an archival mirror of the **same** v1.5 weights and record the revision; this changes the download source, not the method | M2 (no), M5, M6, O1 |
| B2 | Model weights not yet downloaded (see `dataset_download_plan.md`) | All E items |

---

## 7. Execution order (after approval)

1. **Answer Q1–Q4**, especially Q3 (labels) and Q4 (LaTeX source and page limit).
2. **Text-only corrections that don't depend on new numbers:** M1, M3, M4, M8, M9, M11, M12, M13, M14, M15, plus M10 once Q1 is answered.
3. **Set up:** create `src/` scripts that copy the notebook logic (cells 49, 51, 55–58, 62–63) with sorted file order, fixed seeds, sample std, and CSV outputs. Fetch the model weights.
4. **EXP-1** (SAM score verification): cheap, deterministic, validates the setup against the published 25-image numbers.
5. **EXP-2** (styles, 29 × 4), then **EXP-3/EXP-4** (shared Scandinavian full-pipeline outputs + optional ablation conditions).
6. **Optional** O2/O3 on the saved outputs (no new generation).
7. **Number update pass:** M5, M6, M7 (+ O1) in the tables, abstract and conclusion, using `paper_correction_plan.md` §"numbers to verify".
8. **Page-limit check, IEEE PDF eXpress check, final proofread.**

## Strict deadline and research scope

The camera-ready submission must be completed within two days.

Do not conduct or propose a new human-user study, recruit participants, generate synthetic user-study results, or invent missing survey data.

The existing research contains two separate evaluations:
1. A personalization simulation involving 10 scripted users and two preference sets.
2. A software evaluation involving members of the development team.

Preserve the existing personalization simulation and its reported results, with the limitations clearly explained.

For the software evaluation, use only the participant count, ratings and information explicitly supported by the accepted paper. The author has clarified that three people rated the software. Investigate the discrepancy with the planning document's reference to 14 participants before editing. Do not assume either number is correct without checking the original paper.

No new user study, personalization simulation, backend benchmark, external dataset evaluation or unrelated experiment is authorized.

Prioritize only:
- EXP-1: SAM score verification.
- EXP-2: Existing four-style evaluation on all 29 images.
- EXP-3: Existing size and lighting evaluation on all 29 images, after receiving author-provided labels.

EXP-4 is optional and should be skipped unless all mandatory work is completed with sufficient time remaining.

Do not spend time on experiments that do not directly address reviewer comments. Do not modify the accepted research methodology. Preserve all original files and never replace paper numbers without verified results.

If an experiment cannot be completed within the deadline, report the blocker and retain the existing result with an accurate limitation rather than inventing a result.