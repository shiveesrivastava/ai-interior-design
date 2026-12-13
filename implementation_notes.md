# Implementation Notes and Checklist (camera-ready reruns)

Internal working notes. The paper, notebook, reviewer PDF and dataset are not modified.

## Checklist

| # | Step | Status |
|---|---|---|
| 1 | Read planning docs, reviewer PDF, paper | Done |
| 2 | Labels saved from author: `metadata/labels_size_lighting.csv` | Done |
| 3 | Validate 29 images + labels; write `outputs/manifest.csv` + `outputs/manifest_validation.json` (`src/validate_dataset.py`) | **PASS** |
| 4 | Inspect notebook cells 2, 3, 11, 49, 51, 55–58, 62–63 | Done (settings copied into `src/common.py`) |
| 5 | Confirm model revisions and disk space | Done (see below) |
| 6 | Download pinned weights (`src/download_models.py`) → `outputs/model_revisions.json` | Done 2026-12-12 15:08 (Xet transfer stalled; re-run with `HF_HUB_DISABLE_XET=1`) |
| 7a | EXP-1 pilot, 5 images (`src/exp1_sam.py --limit 5`) → `outputs/pilot_exp1_sam/` | Done: 20/20 masks, 13.3 s, peak 2.71 GiB; one score > 1 (1.0037) already observed. **Pilot only, not a result** |
| 7 | EXP-1 full (116 masks) | **Complete** (see `experiment_results_report.md`) |
| 9–11 (done) | EXP-2 full (116) and EXP-3 full (29) + summaries | **Complete**, 0 errors; thermal guard added (pause ≥ 90 °C), never triggered |
| 8 | EXP-2 pilot, 5 images × 4 styles (`src/exp_generate.py --exp exp2 --limit 5`) → `outputs/pilot_exp2_styles/` | Done: 20/20, 0 errors, 0 NSFW flags, 7.0–7.7 s per generation, 150.6 s total (≈7.5 s per row incl. scoring), model load 12 s, torch peak 3.59 GiB allocated / 3.77 GiB reserved, nvidia-smi peak 3,993 MiB, GPU max 88 °C. **Pilot only, not a result** |
| 9 | EXP-2 full, 116 generations | Pending |
| 10 | EXP-3 full, 29 generations + `src/summarize.py --exp exp3` | Pending |
| 11 | Summaries (`src/summarize.py`), original-25 and canonical-29 kept in separate files | Pending |
| 12 | EXP-4 (optional) | Not started; only after 7–11 and only if time remains |
| 13 | Paper edits | **Not started (not authorised yet)** |

## Model revisions (verified on the Hugging Face API, 2026-12-12)

| Model | Repo | Revision | Note |
|---|---|---|---|
| SD 1.5 | `stable-diffusion-v1-5/stable-diffusion-v1-5` | `451f4fe16113bff5a5d2269ed5ad43b0592e9a14` | Same commit as the snapshot in the Kaggle notebook output. `runwayml/stable-diffusion-v1-5` now resolves to this same commit, so **the original revision is preserved** and no substitution is made |
| ControlNet depth | `lllyasviel/sd-controlnet-depth` | `35e42a3ea49845b3c76f202f145f257b9fb1b7d4` | Notebook recorded no revision; repo last changed 2023-04-24, before the Kaggle runs |
| Depth Anything base | `LiheYoung/depth-anything-base-hf` | `fbce2ff06a429af8a3fdb9296c6a922a37e43482` | Notebook recorded no revision; repo last changed 2024-01-25 |
| SAM ViT-B | `dl.fbaipublicfiles.com/.../sam_vit_b_01ec64.pth` | MD5 checked against name prefix `01ec64` | Same URL as cell 11 |

Files: full-precision safetensors cast to fp16 at load, plus the safety checker, which is what `from_pretrained(..., torch_dtype=float16)` with no variant loaded in the notebook.

## Faithfulness to the notebook (and the only deliberate differences)

Same as the notebook: prompts verbatim (including the whitespace inside `test_prompt` produced by the backslash continuation), negative prompt, 20 steps, guidance 7.5, UniPC, fp16, `enable_model_cpu_offload` + `enable_attention_slicing`, safety checker on, `resize((512,512))` squash, conditioning = Depth Anything 8-bit `depth` image, Pearson over all pixels of the 8-bit depth maps.

Deliberate, documented differences:
1. **Seeds fixed** (`torch.Generator("cpu").manual_seed(0)`). The originals were unseeded, so exact numerical agreement with the published values is not expected for EXP-2/3.
2. **Sorted file order.** The notebook used unsorted `os.listdir`.
3. **Std reported as ddof=1 (sample)** with ddof=0 also stored. The notebook code used `np.std` (ddof=0), while the paper text says "sample std".
4. Depth estimator runs on CUDA in fp32 (the notebook passed no device). This is numerically equivalent up to float noise.
5. Correlations are stored unrounded (the notebook rounded to 4 dp before averaging); both are available for SAM.
6. Depth-pipeline normalisation in the installed transformers 5.20.2 is min-max to 0–255 (`(d-min)/(max-min)`). The notebook's transformers version is not recorded. Pearson is invariant to the affine part, so only 8-bit quantisation could differ.

## Size/lighting labels: discrepancy with the published Table III (for the author's decision when writing)

The new labels assign the **original 25** images differently from the groupings behind the published Table III:

| Grouping | Published (25 images, notebook indices) | New labels on the same 25 | New labels on 29 |
|---|---|---|---|
| Size S/M/L | 9 / 7 / 9 | 14 / 7 / 4 | 17 / 8 / 4 |
| Lighting Bright/Normal/Dim | 11 / 10 / 4 | 11 / 12 / 2 | 11 / 12 / 6 |

The published size/lighting rows therefore cannot be compared row-for-row with the reruns. They should be **replaced** by the 29-image results, with a note that the labels were re-assigned by filename. The original index-to-filename mapping cannot be recovered because `os.listdir` order was not recorded.

## User study: corrected description (record only; paper not edited)

> Three development-team members jointly evaluated seven redesign cases and seven add-furniture cases and jointly rated the outputs. There were three evaluators, not 14 participants; "14" refers to the 14 image-feature test cases.

Statistics in Section VI-H / Table VIII that **cannot be justified** from the available evidence (no raw rating sheet or SUS responses exist in the project):

| Statement in paper | Problem |
|---|---|
| "evaluated ... with 14 participants", Table VIII caption "N = 14", the Limitations text "14 participants who were also team members", and VI-F "separate from the 14 participants" | There were 3 evaluators. 14 is the number of test cases |
| Redesign column "n = 14" | There were 7 redesign cases |
| Add-furniture column "n = 4" and "The 4 Add-furniture raters are also among the 14" | There were 7 add-furniture cases and no separate raters |
| "Overall is the mean over 14 users of each user's own mean across the modes they rated" | This per-user averaging does not exist under joint rating |
| All "± std" values (e.g., 4.21 ± 1.48) described as across users | A std across participants cannot exist. A std across the 7 cases could only be recomputed from per-case ratings, which are not available |
| Means 4.21 / 3.29 / 3.21 (Redesign), 3.50 / 2.00 / 2.00 (Add furniture), 4.07 / 3.21 / 3.29 (Overall) | Unverifiable without the per-case sheet. Arithmetic check: these means match sums of 14 (Redesign) and 4 (Add furniture) whole-number ratings. With 7 cases, 4.21, 3.21 and 3.50 need half-point ratings (e.g., 29.5/7 = 4.214). So the table appears to come from a different counting scheme than 7 + 7 joint ratings. **The author must supply the per-case ratings, or the table must be reduced to what can be supported** |
| SUS 64.8 ± 21.6 / 45.0 ± 29.2 / 64.8 ± 21.6 | SUS is a per-respondent questionnaire, and no responses are available. A std across respondents is not possible with one joint rating. The note says "SUS was completed once for the whole app", which contradicts per-mode values, and Overall is identical to Redesign. **Not justifiable as reported** |

No participant-level data will be invented or recalculated.

## Other flags

- **Credential:** notebook cell 35 contains a hard-coded ngrok auth token. It has not been copied or printed anywhere. **Rotate it in the ngrok dashboard.** The notebook itself is left untouched, as instructed.
- The 20 manually rated SAM masks (cell 54) were the "first 20" of an unsorted listing. Which 5 photos they came from cannot be determined, so the manual ratings stay as historical values and are not re-linked to files.
