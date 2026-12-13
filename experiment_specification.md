# Experiment Specification (Targeted Reruns Only)

All experiments below **reuse existing notebook logic** (`reference/interior-ai-main.ipynb`) on the canonical **29-image** dataset `data/roomai-test-set/`. No new methods, models or datasets are introduced. Settings come from `config_proposed.yaml`.

## Common rules (all experiments)

| Rule | Reason |
|---|---|
| Image list = all 29 `*.jpg` in `data/roomai-test-set/`, **sorted by filename** | The notebook used unsorted `os.listdir`, so the order was not reproducible |
| Write a manifest `outputs/manifest.csv` (filename, room type from filename, SHA-256, width, height) before any run | Provenance; do not invent sources or photographers |
| Preprocessing exactly as in the notebook: `Image.open(p).convert("RGB").resize((512, 512))` | Preserves the published protocol (aspect ratio is squashed, as in the original; state it in the paper) |
| Every CSV row stores `filename` and an `in_original_25` flag (True for living_room_01–09, bedroom_01–09, dining_room_01–07) | Allows a like-for-like 25-image comparison with the published numbers; **the 29-image values are the canonical ones** |
| Fixed seeds through a CPU generator, `torch.Generator("cpu").manual_seed(seed)` (convention from cell 36) | The paper's original runs were unseeded |
| Std = **sample std (ddof=1)** | The paper states sample std; the notebook code used population std |
| Save every generated image (`outputs/<exp>/images/<file>_<cond>_s<seed>.png`) | Lets the results be audited and the figures regenerated |
| Record environment: GPU name, torch/diffusers/transformers versions, model repo IDs + revisions → `outputs/<exp>/run_info.json` | Different hardware and versions from the original Kaggle T4 |
| Log `nsfw_content_detected` per generation (safety checker stays enabled, as in the original) | A blacked-out image would corrupt the correlation. Report the count; flagged images are kept and listed, not silently dropped |
| Reject any NaN correlation (assert) | `pearsonr` on a constant image gives NaN |

**Labels:** the 4 images added after the original runs are `living_room_10.jpg`, `living_room_11.jpg`, `living_room_12.jpg` and `bedroom_10.jpg` (inferred from file timestamps; please confirm). A pixel-brightness check (inspection only) places 3 of them as the darkest images in the set (mean luminance 0.14–0.23) and `living_room_12` sixth darkest (0.29). Lighting and size **labels must still come from the author** (Q3).

---

## EXP-1: SAM predicted mask-quality score verification (MANDATORY)

| Item | Specification |
|---|---|
| Reviewer comment | R3-1: "verify and correct the reported segmentation results" |
| Existing experiment reused | Notebook cell 51 (SAM ViT-B, 4 fixed single clicks, `multimask_output=False`) |
| Dataset | 29 images (sorted) → 29 × 4 = **116 masks** |
| Clicks | (256,256), (180,300), (330,300), (256,350): exactly as in cell 51 and paper VI-E |
| Inputs | 512×512 RGB; checkpoint `sam_vit_b_01ec64.pth` |
| Outputs | `outputs/exp1_sam/sam_scores.csv` (filename, in_original_25, click_x, click_y, predicted_score); `summary.json`; `run_info.json` |
| Metrics | Mean, sample std, min, max, and count of scores > 1, for (a) all 29 images (canonical) and (b) the original 25 (verification) |
| Runs | 1 (SAM inference is deterministic; no seed needed) |
| Validation | (b) should match the paper's 0.8470 / 0.1484 / 0.3326 / 1.0143 to within the rounding and library-version tolerance. Mean, min and max do not depend on file order, so a mismatch means a different preprocessing or model version and must be investigated before reporting. Confirm `score > 1` occurs, and document that SAM's `iou_prediction_head` is an MLP with no output sigmoid (installed `segment_anything/modeling/mask_decoder.py`) |
| Not done | No ground-truth IoU, no new manual ratings, no masks resaved for re-rating |
| GPU | SAM ViT-B < 1 GB VRAM; about 1 minute |

---

## EXP-2: Structure preservation by style (MANDATORY)

| Item | Specification |
|---|---|
| Reviewer comments | R3-3 (dataset size; must use the canonical 29-image set); supports R3-2's discussion |
| Existing experiment reused | Notebook cell 49 (+ pipeline from cells 2–3): ControlNet depth + SD1.5, UniPC, 20 steps, guidance 7.5, negative prompt `"ugly, blurry, cartoon, unrealistic"`, conditioning = Depth Anything `["depth"]` map resized to 512 |
| Prompts | The 4 style prompts from cell 49, verbatim (see config) |
| Dataset | 29 images × 4 styles = **116 generations** |
| Seeds | `[0]` (one output per room and style, matching the original protocol). Optional: `[0..4]` (O4) |
| Metric | Pearson correlation between `np.array(depth_estimator(img)["depth"].resize((512,512)))` of input and output, over all pixels: identical to cell 49 / paper VI-B |
| Outputs | `outputs/exp2_styles/depth_corr.csv` (filename, in_original_25, style, seed, corr_da [, corr_midas]); `summary.csv` per style and overall (mean, sample std, N) for the 29-image set and the 25-image subset |
| Optional EXP-2b (O2) | Also score input and output with MiDaS DPT-large (`Intel/dpt-large`), using the float `predicted_depth` map as in cell 38. Same Pearson. Report as a cross-check only |
| Optional (O3) | Bootstrap 95% CI over rooms (`boot_ci`, cell 36: 10,000 resamples, seed 0), with room means across styles |
| Validation | No NaN; 116 rows; N = 29 per style. 25-subset mean compared with the published 0.9707 (no exact match expected: the original was unseeded; report the difference rather than tuning toward it) |
| GPU | SD1.5 + ControlNet fp16 ≈ 3–4 GB weights [A]; fits in 8 GB. `enable_model_cpu_offload()` (original) is optional and does not change outputs materially. About 116 × (generation + 2 depth passes); T4 reference ≈ 8.7 s per image including scoring (cell 39) → under 20 min [A]. Measure the 4060 rate on the first 5 images |

---

## EXP-3: Room size and lighting (MANDATORY, blocked on labels)

| Item | Specification |
|---|---|
| Reviewer comment | R3-3 (generalization limits); purpose of the dataset expansion (more dim rooms) |
| Existing experiment reused | Notebook cells 62–63: one Scandinavian generation per room with `test_prompt = "a modern scandinavian living room, warm lighting, photorealistic"`, Depth Anything Pearson |
| Dataset | 29 images; **labels from `labels_size_lighting.csv` supplied by the author** (filename, size, lighting) |
| Generations | **29**, shared with EXP-4's "full" condition (same prompt, same pipeline) |
| Seeds | `[0]` (optional `[0..4]`) |
| Change versus original | The original size and lighting groupings came from two separate unseeded runs; here both groupings use the same 29 outputs. Mention this in the Table III note |
| Outputs | `outputs/exp3_size_lighting/scores.csv`; `summary.csv` with N, mean and sample std per group (+ optional CI); also the 25-subset values for transparency |
| Validation | Every file has exactly one size and one lighting label; group Ns sum to 29; no NaN |
| Statistics | Descriptive only (as in the paper: "no significance tests"). With small groups, keep that sentence |

---

## EXP-4: Component ablation on 29 images (OPTIONAL, strongly recommended: O1)

| Item | Specification |
|---|---|
| Reviewer comment | R3-3 ("the ablation study considers five images") |
| Existing experiment reused | Notebook cells 55–58: (A) SD only (`StableDiffusionPipeline`, no ControlNet); (B) all-white 512×512 conditioning map; (C) full pipeline (= the "No SAM" row, which the paper already explains); (D) generic prompt `"a beautiful room, photorealistic, interior design magazine"` |
| Dataset | 29 images × 4 conditions; the full condition is shared with EXP-3 → **+87 generations** |
| Seeds | `[0]` (optional `[0..4]`) |
| Metric | Same Depth Anything Pearson as EXP-2 |
| Outputs | `outputs/exp4_ablation/ablation.csv`, `summary.csv` (mean, sample std, Δ vs full), plus the 5 original photos listed in VII-G as a subset for comparison |
| Validation | 116 rows (29 × 4); paired by filename and seed |
| GPU | Load the SD-only pipeline **after** releasing the ControlNet pipeline, or share components; avoid two full SD copies on 8 GB (cell 55 loaded a second SD fully on GPU) |
| Naming | Keep the paper's row labels; describe the all-white map as an "uninformative (all-white) depth map" (wording only) |

---

## Optional, low priority

| ID | Experiment | Reuses | Note |
|---|---|---|---|
| EXP-5 (O5) | Seeded personalization simulation | Cell 59 unchanged, except `random.seed(0)`, sorted files and ddof=1 | Same 10 users. ⚠ would replace the 3/10 baseline draw. Needs `clip` + `ftfy` |
| EXP-6 (O6) | GPU stage timing on RTX 4060 | Cell 45 logic (warm-up excluded, n=30 per stage) | ⚠ EXPANDS. Label "RTX 4060 Laptop, local, not the deployment T4". Disable CPU offload during timing and note that in the paper. Log clocks and temperature |
| EXP-7 (O7) | Different-room correlation floor | Cell 52 logic (all 406 pairs of the 29 depth maps) | ⚠ EXPANDS slightly; no generation |

## Explicitly excluded

NYU Depth V2 evaluation (cell 41), ADE20K SAM ground-truth IoU (cell 42), the new personalization simulation (cells 43–44), Canny/img2img baselines (cell 38), new user study, backend latency re-benchmark. Reason: not requested by reviewers; they would expand the accepted research.
