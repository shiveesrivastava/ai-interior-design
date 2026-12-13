# Camera-Ready Reruns: Results Report (EXP-1, EXP-2, EXP-3)

Run date: 2026-12-12. Machine: RTX 4060 Laptop GPU (8 GB), Windows 11, Python 3.10.11, torch 2.14.1+cu132, diffusers 0.41.0, transformers 5.20.2, segment-anything 1.0.
Dataset: 29 images in `data/roomai-test-set/`, validated against `outputs/manifest.csv` (manifest hashes re-checked at the start of every run). Labels: `metadata/labels_size_lighting.csv`.
"Original 25" = the 29 images minus `living_room_10/11/12.jpg` and `bedroom_10.jpg`.
All three runs have status **complete**, with 0 errors, 0 skipped, 0 NaN, 0 safety-filter (NSFW) flags and 0 thermal pauses. Pilot outputs (`outputs/pilot_*`) are not used in any result.

Std convention: **sample std (ddof=1)** is reported below; population std (ddof=0) is also in every summary file.

---

## EXP-1: SAM ViT-B predicted mask-quality score (notebook cell 51)

Protocol: 512×512 squash resize, 4 fixed single positive clicks (256,256), (180,300), (330,300), (256,350), `multimask_output=False`. The value is SAM's **predicted IoU** (its own quality estimate from an MLP head with no sigmoid). It is **not** IoU against ground truth. SAM inference is deterministic, so no seed is used.

| Set | n masks | Mean | Std (ddof=1) | Min | Max | Scores > 1 |
|---|---|---|---|---|---|---|
| **Canonical 29** | 116 | **0.8523** | **0.1417** | 0.3327 | 1.0142 | **6** |
| Original 25 | 100 | 0.8470 | 0.1484 | 0.3327 | 1.0142 | 5 |
| Added 4 (dark rooms) | 16 | 0.8858 | 0.0851 | 0.6495 | 1.0115 | 1 |
| *Paper (original 25)* | *100* | *0.8470* | *0.1484* | *0.3326* | *1.0143* | – |

**Verification:** the original-25 rerun reproduces the published mean and std exactly. Min and max differ by 0.0001, which is consistent with floating-point and library-version differences. The published std equals the **sample** std (the ddof=0 value is 0.1477), which confirms that the paper's "sample std" wording is correct.

Distribution (canonical 29, n = 116): <0.5: 5 · 0.5–0.6: 5 · 0.6–0.7: 5 · 0.7–0.8: 12 · 0.8–0.9: 34 · 0.9–1.0: 49 · ≥1.0: 6. Quartiles 0.8051 / 0.8931 (median) / 0.9422. Mean by click: (256,256) 0.8320, (180,300) 0.8659, (330,300) 0.8830, (256,350) 0.8284.

Scores above 1:

| File | Click | Score | Mask area (fraction of image) |
|---|---|---|---|
| dining_room_04 | (180,300) | 1.0142 | 0.0011 |
| living_room_04 | (330,300) | 1.0140 | 0.5526 |
| living_room_11 | (256,350) | 1.0115 | 0.1022 |
| dining_room_01 | (330,300) | 1.0056 | 0.0035 |
| bedroom_03 | (256,350) | 1.0037 | 0.1985 |
| living_room_04 | (180,300) | 1.0001 | 0.5469 |

Two of the highest-scoring masks cover only 0.1–0.4 % of the image. This illustrates directly that the predicted score is a confidence estimate, not segmentation accuracy.

---

## EXP-2: Structure preservation by style (notebook cell 49)

Protocol: SD1.5 + ControlNet depth, Depth Anything conditioning, 20 steps UniPC, guidance 7.5, the 4 cell-49 prompts verbatim, seed 0 for every generation. Score = Pearson correlation between the 8-bit Depth Anything maps of input and output (same estimator for conditioning and scoring).

| Style | Canonical 29: n | Mean | Std | Original 25: n | Mean | Std | *Paper (25)* |
|---|---|---|---|---|---|---|---|
| Scandinavian | 29 | 0.9758 | 0.0210 | 25 | 0.9768 | 0.0203 | *0.9758* |
| Luxury | 29 | 0.9644 | 0.0338 | 25 | 0.9698 | 0.0194 | *0.9739* |
| Industrial | 29 | 0.9615 | 0.0330 | 25 | 0.9674 | 0.0249 | *0.9642* |
| Bohemian | 29 | 0.9613 | 0.0343 | 25 | 0.9651 | 0.0305 | *0.9688* |
| **Overall** | **116** | **0.9657** | **0.0312** | 100 | 0.9698 | 0.0242 | *0.9707 ± 0.0237* |

Additional breakdowns (canonical 29):
- Added 4 dark rooms only: n = 16, mean 0.9403, std 0.0528. Min over all 116 = 0.8195 (bedroom_10, luxury).
- By room type: living 0.9688 (n = 48), bedroom 0.9667 (n = 40), dining 0.9591 (n = 28).

Comparison notes:
- The original-25 overall (0.9698 ± 0.0242) is within 0.001 of the published 0.9707 ± 0.0237. The original runs were unseeded, so exact agreement is not expected.
- Scandinavian remains the highest style. The order of the other three differs from the paper; their differences (≤ 0.005 on 25 images) are far smaller than the std.
- Adding the 4 dim rooms lowers the overall mean by 0.004 and raises the std, mainly through the luxury and bohemian prompts.

---

## EXP-3: Room size and lighting (notebook cells 62–63)

Protocol: one generation per image with the cell-62/63 `test_prompt` ("a modern scandinavian living room, warm lighting, photorealistic", verbatim including the notebook's embedded whitespace), seed 0, the same pipeline and score as EXP-2. **Each image contributes exactly one score; a subgroup's mean and std are taken over the images carrying that label in `metadata/labels_size_lighting.csv`.** Size and lighting groupings use the same 29 outputs. The results are descriptive only, and no significance tests were run.

| Grouping | Group | Canonical 29: n | Mean | Std | Original 25: n | Mean | Std |
|---|---|---|---|---|---|---|---|
| Size | Small | 17 | 0.9749 | 0.0242 | 14 | 0.9767 | 0.0239 |
| Size | Medium | 8 | 0.9636 | 0.0347 | 7 | 0.9602 | 0.0360 |
| Size | Large | 4 | 0.9760 | 0.0151 | 4 | 0.9760 | 0.0151 |
| Lighting | Bright | 11 | 0.9646 | 0.0307 | 11 | 0.9646 | 0.0307 |
| Lighting | Normal | 12 | 0.9818 | 0.0129 | 12 | 0.9818 | 0.0129 |
| Lighting | Dim | 6 | 0.9657 | 0.0346 | 2 | 0.9536 | 0.0598 |
| **Overall** | all | **29** | **0.9719** | **0.0262** | 25 | 0.9720 | 0.0268 |

Notes:
- **Not comparable row-for-row with the published Table III.** The paper's groups used different, index-based labels: size 9/7/9 and lighting 11/10/4 on 25 images. The new labels give 14/7/4 and 11/12/2 on the same 25. The published size and lighting rows should be replaced, not compared.
- Bright, Normal and Large are identical across the two sets because all 4 added images are Dim (3 Small, 1 Medium).
- Group sizes are small (Large n = 4, Dim n = 6), and group differences (≤ 0.018) are within one std.
- Lowest scores: living_room_04 (Medium/Bright) 0.8832, dining_room_06 (Small/Dim) 0.9114, living_room_11 (Small/Dim) 0.9339.
- The EXP-3 overall (0.9719) uses a different prompt from EXP-2's Scandinavian style (0.9758), as in the notebook, so the two are not expected to match.

---

## Reproducibility check

The 20 pilot generations (5 images × 4 styles, seed 0) were regenerated inside the full EXP-2 run. All 20 image pairs are **pixel-identical**, and the correlations differ by 0.0. Generation is deterministic on this machine with the fixed CPU generator.

## Failed, skipped or incomplete evaluations

None. EXP-1: 116/116. EXP-2: 116/116. EXP-3: 29/29. Errors 0, NSFW-blacked images 0, NaN correlations 0, duplicate rows 0, thermal pauses 0. EXP-4 was not started.

## Model configuration and exact revisions

| Component | Source | Revision / checksum |
|---|---|---|
| Stable Diffusion 1.5 | `stable-diffusion-v1-5/stable-diffusion-v1-5` (`runwayml/...` resolves to the same commit) | `451f4fe16113bff5a5d2269ed5ad43b0592e9a14`, the same snapshot as the Kaggle notebook |
| ControlNet depth | `lllyasviel/sd-controlnet-depth` | `35e42a3ea49845b3c76f202f145f257b9fb1b7d4` |
| Depth Anything base | `LiheYoung/depth-anything-base-hf` | `fbce2ff06a429af8a3fdb9296c6a922a37e43482` |
| SAM ViT-B | `dl.fbaipublicfiles.com/segment_anything/sam_vit_b_01ec64.pth` | MD5 `01ec64d29a2fca3f0661936605ae66f8`, SHA-256 `ec2df627…c912` |

Generation settings: fp16 (full-precision safetensors cast at load), UniPC, 20 steps, guidance 7.5, ControlNet scale 1.0, negative prompt "ugly, blurry, cartoon, unrealistic", `enable_model_cpu_offload` + `enable_attention_slicing` (as in the notebook), safety checker enabled, seed 0 via `torch.Generator("cpu")`. Depth Anything is run in fp32 on CUDA through the transformers depth-estimation pipeline (min-max 8-bit `depth` output).

## Runtime and GPU memory (measured on this machine)

| Run | Wall time | Per item | Peak torch allocated / reserved | Peak nvidia-smi |
|---|---|---|---|---|
| EXP-1 | 21.5 s (incl. model load) | 116 masks | 2.71 / 3.03 GiB | – |
| EXP-2 | 1,379 s (23.0 min) + 14.7 s load | generation mean 11.3 s, median 13.6 s, max 16.9 s | 3.59 / 3.77 GiB | 3,993 MiB |
| EXP-3 | 486 s (8.1 min) + 24.3 s load | generation mean 14.9 s | 3.59 / 3.77 GiB | 3,993 MiB |

GPU temperature: maximum 88 °C, with 24.6 % of the 5-second samples at or above 85 °C. The 90 °C pause threshold was never reached, and the machine was on AC power. Generation time varied between about 7 s and 17 s because the laptop GPU lowered its clock speed. Speed does not affect the outputs (see the reproducibility check). **These timings are for this RTX 4060 laptop and are not comparable with the paper's Kaggle T4 or deployment latencies.**

## Output files

| Path | Content |
|---|---|
| `outputs/manifest.csv`, `outputs/manifest_validation.json` | Dataset manifest (SHA-256, dimensions, labels) and validation result |
| `outputs/model_revisions.json` | Downloaded model revisions and SAM checksums |
| `outputs/exp1_sam/sam_scores.csv` | 116 rows: file, click, predicted score (raw and 4 dp), mask area |
| `outputs/exp1_sam/summary.json` | Canonical-29, original-25 and added-4 statistics, count > 1, per-image means, paper values |
| `outputs/exp1_sam/run_info.json` | Config, environment, runtime, memory, errors |
| `outputs/exp1_sam/masks/` | 116 mask PNGs |
| `outputs/exp2_styles/depth_corr.csv` | 116 rows: file, style, prompt, seed, correlation, NSFW flag, timings, temperature, image path |
| `outputs/exp2_styles/summary_canonical29.csv`, `summary_original25.csv`, `summary_meta.json` | Aggregates (kept separate) |
| `outputs/exp2_styles/run_info.json` | Config, revisions, seeds, environment, runtime, memory |
| `outputs/exp2_styles/images/`, `depth_inputs/`, `depth_outputs/` | 116 generated images, 29 input depth maps, 116 output depth maps |
| `outputs/exp3_size_lighting/depth_corr.csv` | 29 rows |
| `outputs/exp3_size_lighting/per_image_canonical29.csv`, `per_image_original25.csv` | Per-image score with size and lighting label |
| `outputs/exp3_size_lighting/summary_canonical29.csv`, `summary_original25.csv`, `summary_meta.json`, `run_info.json` | Aggregates and metadata |
| `outputs/exp3_size_lighting/images/`, `depth_inputs/`, `depth_outputs/` | 29 generated images and depth maps |
| `logs/exp1_sam.log`, `logs/exp2_styles.log`, `logs/exp3_size_lighting.log`, `logs/exp2_exp3_nvsmi.csv` | Run logs and GPU telemetry (5 s interval) |
| `outputs/pilot_exp1_sam/`, `outputs/pilot_exp2_styles/`, `logs/pilot_*` | Pilot runs only, not results |

## Open items for the paper-revision stage (not acted on)

- User study (Section VI-H / Table VIII): the unsupported statistics are listed in `implementation_notes.md`. No user-study numbers were modified or created.
- ngrok credential in notebook cell 35: this must be **rotated by the account owner** in the ngrok dashboard (revoke the old authtoken and issue a new one). It has not been reproduced anywhere.
