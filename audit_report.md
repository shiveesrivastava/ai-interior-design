# RoomAI Camera-Ready Audit Report

**Audit date:** 2026-12-11
**Scope:** Audit only. No project files were modified, no datasets or model weights were downloaded, no packages were installed, no inference was run, and no backend services were started.

**Evidence tags used throughout**

| Tag | Meaning |
|---|---|
| **[V]** | Verified directly: read in a file, observed in saved notebook output, or checked in the local environment |
| **[I]** | Inferred from indirect evidence (reasoning shown); not directly confirmed |
| **[R]** | Recommendation |
| **[A]** | Assumption or estimate that must be confirmed before relying on it |

**Naming note [V]:** The actual reference files are `reference/Review changes.PDF` and `reference/room_ai_final_paper__Copy_for_anon_.pdf`, not the names given in the task brief. `data/roomai-test-sets/` does **not exist** locally; only `data/roomai-test-set/` is present.

---

## 1. Executive summary

1. **Most numbers in the paper are not backed by saved notebook output [V].** All 64 notebook cells are code cells (there are no markdown cells). Cells 0–40 have saved outputs. Cells 41–63 have **no outputs**: cells 43–63 were queued but never started (no `execute_input` timestamp), and cell 42 is marked `execution_failed` with no error saved. The cells that would produce the paper's Tables III, VI and VII, the SAM statistics and the manual ratings (cells 49–63) are all in the unexecuted block. No CSV, JSON or figure files from Kaggle exist locally (`outputs/` is empty).
2. **The only executed quantitative experiment is not in the paper [V].** Cells 36–40 ran a 25-room × 2-seed ablation with bootstrap confidence intervals and an independent MiDaS scorer. Its results (full pipeline 0.9687 [0.9543, 0.9799] Depth Anything correlation; 0.9526 [0.9406, 0.9631] MiDaS correlation) disagree with the paper's Table VII (SD-only 0.6793 vs 0.5800 executed; blank map 0.2988 vs 0.5551 executed).
3. **The saved code cannot regenerate the paper's numbers [V].** Cell 49 loops over `image_files[:5]` (20 evaluations), but the paper reports 100 evaluations (Table III). The code computes population std (`np.std`), but the paper states sample std. For example, the paper's manual-rating std of 0.2983 is the sample std, while cell 54 would print 0.2907. File order comes from unsorted `os.listdir`, so "the first five photos" and the index-based size and lighting labels (cells 62–63) are not tied to fixed filenames. No paper run used a seed (the paper says so in VI-A).
4. **The reviewer's SAM IoU > 1 point is still unresolved [V].** The paper still reports a range of 0.3326–1.0143 (VI-E). Cause (verified in the installed `segment_anything` source): SAM's `iou_prediction_head` is an MLP with no sigmoid, so the "predicted IoU" is an unbounded confidence score, not an IoU. The real ground-truth IoU experiment (cell 42, ADE20K) failed, and `data/ADEChallengeData2016/` is empty.
5. **The personalization evaluation and the deployed personalization are both weak [V].** The 10-user protocol (cell 59) cannot identify each user's target style: users with different targets share identical likes and dislikes, so 5/10 is the maximum possible score. The replacement simulation (cell 44, never executed) is circular: images are generated from the same anchor text they are later matched against. The deployed Flask server (cell 35) has **no like/dislike endpoint**, ignores `user_id`, and uses one global `liked_images` list seeded by the demo in cell 20. Every redesign served by that notebook therefore received the suffix "scandinavian minimalist interior" (visible in the outputs of cells 27, 28 and 34).
6. **The latency tables are not supported by executed measurement code [V].** Table IX is labelled "estimated", Table V's times are linear extrapolations (as the paper admits), and Table II comes from backend logs that are not in this project. The instrumented timing cells (45, 46) never ran. The only measured throughput is 8.7 s per image on a T4 in cell 39, which includes depth scoring.
7. **Dataset mismatch [V/I].** The local folder holds **29** images (12 living, 10 bedroom, 7 dining). Kaggle saw **25** (cell 36 output), and the paper describes 9 / 9 / 7. File timestamps [I] strongly suggest the original 25 are living_room_01–09, bedroom_01–09 and dining_room_01–07. living_room_10–12 and bedroom_10 were copied about 2.5 h later. No manifest, hashes or Unsplash source IDs exist.
8. **Exposed credential [V].** Cell 35 contains a hard-coded ngrok authtoken that looks real: 49 characters, mixed-case alphanumeric. Its value is not reproduced here. Cell 46 contains a 21-character placeholder. The cell 35 output also prints a public ngrok URL. **Rotate the ngrok token.**
9. **Environment [V].** The GPU is detected (RTX 4060 Laptop, 8 GiB, compute capability 8.9, bf16 and SDPA available). `diffusers`, `transformers`, `accelerate`, `segment_anything`, `opencv`, `scipy` and `pandas` are installed. Missing: OpenAI `clip`, `ftfy`, `h5py`, `flask`, `pyngrok`. None of the required model weights are cached locally. `requirements.txt` and `config.yaml` are both **0 bytes**.

**Overall:** The reviewers' explicit requests are mostly about **acknowledging limitations and correcting the IoU reporting**. The paper text already covers several acknowledgements (PARTIAL). The stronger experiments in the task brief (independent ground-truth geometry, true SAM IoU, CIs and seeds, a non-circular personalization test) are **not yet run**. All except the user study and backend latency can run on the local RTX 4060, some with memory care.

---

## 2. Notebook cell-by-cell audit (`reference/interior-ai-main.ipynb`)

**Notebook facts [V]:** nbformat 4.4; Kaggle kernel; Python 3.12.12; T4 accelerator; 64 code cells, 0 markdown cells; 15 embedded image outputs. Execution counts run 4–41 then 44–46: counts 1–3 and 42–43 are missing, meaning those executions are not preserved. All executed cells ran on 2026-12-09 between 10:39 and 11:47 UTC.

**Gap analysis [I]:** Cell 37 ended at 10:46:30 and cell 38 started at 11:12:10, a 25.7-minute gap during which execution counts 42–43 happened in cells no longer present. Cell 39 printed "240 images to generate … saved 415 rows", so 175 rows already existed in `ablation_25rooms.csv`. 175 rows × ~8.7 s ≈ 25 min, which matches the gap. Therefore **60 of the 300 rows used in cell 40 came from an earlier, unpreserved code version.**

| Cell | Exec # | Purpose | Depends on | Saved output | Issues |
|---|---|---|---|---|---|
| 0 | 4 | `!pip install` diffusers, transformers, accelerate, controlnet-aux, CLIP from git, segment-anything | – | pip log (diffusers 0.36.0, transformers 5.0.0, torch 2.10.0+cu128, CLIP commit d05afc4) | Shell in Python cell; unpinned; controlnet-aux never used |
| 1 | 5 | Imports | 0 | "All imports done!" | – |
| 2 | 6 | Load ControlNet-depth + SD1.5 (`runwayml/stable-diffusion-v1-5`), UniPC, `.to("cuda")` then `enable_model_cpu_offload()` | 1 | Loaded; SD snapshot `451f4fe1…` | Calling `.to("cuda")` and then CPU offload is contradictory. The `runwayml` repo was removed from HF (paper ref [14] cites the Comfy-Org archive instead), so code and paper disagree. Safety checker is enabled |
| 3 | 7 | Depth Anything base pipeline | 1 | Loaded | Not explicitly pinned to GPU (`device` not set) |
| 4 | 8 | `!pip install` again + xformers 0.0.36 | – | pip log | Redundant; xformers installed but never enabled |
| 5 | 9 | Download a demo image from an Unsplash URL, resize to 512² | 1 | Image | Network dependency; demo image is **not** in the test set; aspect ratio distorted |
| 6 | 10 | Depth map of demo image | 3, 5 | Depth image | – |
| 7 | 11 | One ControlNet generation | 2, 6 | Image | Unseeded |
| 8 | 12 | Four style generations | 2, 6 | Log | Unseeded |
| 9 | 13 | 2×2 style figure → `style_comparison.png` | 8 | Figure | Probable source of Fig. 3 **[I]**; PNG saved on Kaggle only |
| 10 | 14 | Print objects | 2, 5, 6 | Pipeline config (diffusers 0.36.0) | – |
| 11 | 15 | `!pip`, `!wget` SAM ViT-B checkpoint, load SAM | – | "SAM loaded!" | Shell commands; no checksum; relative path |
| 12 | 16 | SAM with 3 clicks (256,250/300/350) | 5, 11 | "Confidence: 0.946" | Hard-coded coordinates (demo) |
| 13 | 17 | Mask overlay figure | 12 | Figure | – |
| 14 | 18 | Object redesign: ControlNet generation composited through blurred SAM mask | 2, 3, 12 | Image | Probable source of Fig. 4b **[I]**; unseeded |
| 15 | 19 | 3-panel figure `object_redesign.png` | 14 | Figure | – |
| 16 | 20 | `!pip install` CLIP; load ViT-B/32 | – | "CLIP loaded on cuda!" | Shell command; git HEAD |
| 17 | 21 | `encode_image_style` (unnormalized CLIP image embedding) | 16, 14 | shape [1,512] | Embeddings not L2-normalized before averaging (affects Eq. 1) |
| 18 | 22 | Global `liked_images` / `disliked_images`; `profile = mean(liked) − 0.3·mean(disliked)` | 17 | – | **Global state shared by all users**; Eq. 1 implemented without normalization |
| 19 | 23 | Generate 4 style images | 2, 6 | Log | Unseeded |
| 20 | 24 | Demo: like Scandinavian + Bohemian, dislike Industrial + Luxury | 18, 19 | Log | Populates the global profile that every later `full_pipeline` call uses |
| 21 | 25 | Repeats 19's generation, then matches profile to 7 text anchors | 16, 20 | Match "scandinavian…"; similarities 0.209–0.275 | Duplicates 19 with new random images; top-2 margin is only 0.0049 (0.2746 vs 0.2698) |
| 22 | 26 | Personalized generation | 21 | Image | – |
| 23 | 27 | Figure `taste_learning_demo.png` | 19, 22 | Figure | The "generic" panel is just the Luxury image (cherry-picked contrast) |
| 24 | 28 | Load SD inpainting (`runwayml/stable-diffusion-inpainting`) | 1 | Loaded; **"Defaulting to unsafe serialization"** | Loads pickle `.bin` weights (no safetensors); `.to("cuda")` + offload contradiction; repo removed from HF **[A: mirror needed]** |
| 25 | 29 | `inpaint_region` helper | 24 | – | Never used |
| 26 | 30 | `full_pipeline` (redesign / inpaint / add_furniture) | 2, 3, 11, 16, 18, 24 | "full_pipeline ready" | `user_id` only printed, so **no per-user profiles**. In `add_furniture` the CLIP modifier is computed then overwritten, contradicting paper IV-F ("otherwise extended with CLIP modifier"). No-click mask is fixed `[340:, :]` (bottom third). Add mode uses 5 points at ±40 px; redesign mode uses 3 points at ±30 px; inpaint mode uses 1 point (20 steps, no blur). The paper does not describe inpaint mode separately |
| 27 | 31 | Add-furniture demo | 26 | Prompt includes "scandinavian minimalist interior" | Confirms the global profile is applied |
| 28 | 32 | Full-room and object-only demos | 26 | Same suffix applied | – |
| 29 | 33 | Figure `final_pipeline_demo.png` | 28 | Figure | – |
| 30 | 34 | Guidance sweep 5 / 7.5 / 10 / 12 | 2, 14 (depth_map) | Log | One image, unseeded, no metric: Table IV is qualitative (paper admits) |
| 31 | 35 | Steps sweep 10 / 20 / 30 / 50 | 2, 14 | Log | **No timing recorded**: Table V times are not measured |
| 32 | 36 | Guidance figure | 30 | Figure | – |
| 33 | 37 | Steps figure | 31 | Figure | – |
| 34 | 38 | Inpaint-mode demo | 26 | Image | – |
| 35 | 39 | `!pip install flask pyngrok`; **hard-coded ngrok authtoken**; Flask `/generate`; ngrok tunnel; server thread | 26 | Public ngrok URL printed | **Credential exposure.** No authentication on a public endpoint. Exceptions returned to the client. No like/dislike route. The server stayed running in the background during cells 36–40 (Flask log appears in cell 36 output), so external requests could have shared the GPU during timing **[I]** |
| 36 | 40 | New evaluation harness: seeds, prompts, `boot_ci`, room loader | – | "25 rooms in /kaggle/input/datasets/anaghamr22/roomai-test-set/roomai-test-set" | Hard-coded `/kaggle/...` paths; `SEEDS=[0..4]` declared but cell 39 uses only `[0,1]`. Rooms are **sorted** here (good), unlike cells 48–63. CPU `torch.Generator` (good) |
| 37 | 41 | Load Depth Anything (GPU), MiDaS DPT-large (independent scorer), ControlNet pipe | 36 | Load times {DA 1.2 s, MiDaS 9.8 s, CN 6.5 s}; DPT "MISSING" fusion weights | The MISSING `residual_layer1` weights in fusion layer 0 are **unused** in transformers' DPT forward pass, so the warning is benign **[V: checked local transformers source]**. Earlier models (pipe, inpaint, SAM, CLIP) remain loaded, so memory accumulates |
| 38 | 44 | `rel_depth` (float `predicted_depth`), `corr`, generation wrappers, 7 conditions | 37 | – | `blank_map` (all-white) is a **wrong** condition, not "no conditioning"; `COND_SCALE` exists but a 0-scale condition is never used. `sd_txt2img` ignores the input, so it is a chance floor rather than a competing baseline |
| 39 | 45 | Run 25 rooms × seeds [0,1] × 6 conditions; append to CSV | 36–38 | 240 generated, 415 rows saved, ~8.7 s/image | Reused 60 rows from an unpreserved earlier run **[I]**. Example images saved only for the first 3 rooms. CSV exists only on Kaggle. No NSFW/black-image check: `np.corrcoef` of a constant image gives NaN, which pandas means skip silently |
| 40 | 46 | Summary: room-level means, bootstrap 95% CI, paired deltas, within-room seed std | 39 | **Table below** | Only 2 seeds; CI is over 25 rooms (appropriate clustering) |
| 41 | – | NYU Depth V2 ground-truth geometry: `!wget` labeled `.mat`, scale/shift-aligned AbsRel and δ1 via MiDaS | 36–38 | **None** | Never executed. N=60 random from all 1449 (not the standard 654 test split). No Eigen border crop. Uses filled `depths` rather than `rawDepths`. 640×480 → 512² aspect distortion. Needs `h5py` (not installed locally). Shell `wget` |
| 42 | – | SAM true IoU on ADE20K validation (1-point and 3-point clicks at the object's deepest interior point) | 36 | **None; `execution_failed` 12:17:37** | Third-party Kaggle mirror path. **Possible failure cause [A]:** if `objectInfo150.txt` separates synonyms with `;` instead of `,`, `first()` never equals "floor", every image is skipped, and `d.groupby("mode")` fails on an empty frame. Verify against the actual file. ADEChallenge annotations are **semantic**, so connected components merge touching same-class objects (biased GT). Deepest-point clicks favour SAM |
| 43 | – | CLIP + 7 anchors (re-load) | 36 | None | Overwrites the global `clip_model` |
| 44 | – | Style bank (8 rooms × 7 anchors × 2 seeds) + 100 simulated users × 5 reps × noise × weights | 38, 43 | None | **Circular:** bank images are generated from the anchor text itself, then classified against that same text. 100 users share only 7 targets. Noise applied only to likes |
| 45 | – | Stage timing (n=30) + steps timing (n=10) → `stage_timing.json` | 37, 42, 43 | None | Never run, so Tables V/IX have no measured basis. Uses `predictor` from cell 42 (which failed) |
| 46 | – | Flask v2 with `X-Compute-Ms` headers; ngrok placeholder token | 26 | None | Port 5000 already taken by cell 35's server; second tunnel |
| 47 | – | Add-furniture test | **48** | None | **NameError if run in order**: `image_dir` and `image_files` are defined in cell 48 |
| 48 | – | Dataset log from `/kaggle/input/datasets/anaghamr22/roomai-test-sets/roomai-test-set` | – | None | Different Kaggle dataset (`roomai-test-sets`) from cell 36 (`roomai-test-set`). Unsorted `os.listdir` |
| 49 | – | Structure preservation: 4 styles, 8-bit Depth Anything maps, Pearson | 2, 3, 48 | None | **Loops `image_files[:5]` (20 evals), not 25×4=100.** `np.std` (population). Unseeded. Same Depth Anything model for condition and score (reviewer point) |
| 50 | – | Per-style table | 49 | None | Population std |
| 51 | – | SAM predicted IoU at 4 fixed points | 11, 48 | None | `image_files[:29]`. Fixed coordinates do not target objects. "Predicted IoU" is not IoU. Overwrites global `image` |
| 52 | – | Predicted IoU of first 20 masks + **different-room depth-correlation baseline** | 51 | None | Useful chance floor; never run |
| 53 | – | Re-display 20 masks for manual rating | 51 | None | Calls **undefined** `show_mask_for_annotation`, so NameError |
| 54 | – | **Hard-coded** manual ratings (20 values) | – | None | Labelled "Manual ground truth IoU", which is a mislabel. Prints population std 0.2907, while the paper reports 0.2983 (sample) |
| 55 | – | Ablation A: SD only (5 images) | 3, 48 | None | Loads a second SD fully on GPU. `image_files[:5]` comes from unsorted order |
| 56 | – | Ablation B: blank white map | 2, 55 | None | See cell 38 note |
| 57 | – | Ablation C: "No SAM" (identical to full pipeline) | 55 | None | Not an ablation of SAM (the paper admits this) |
| 58 | – | Ablation D: generic prompt | 55 | None | Not an ablation of CLIP (the paper admits this) |
| 59 | – | 10 scripted users, 0/2/4/6/8 interactions | 17, 26, 48 | None | Baseline uses unseeded `random.choice`. Style embeddings come from **one room, one image per style**. Targets are not identifiable from likes. Population std |
| 60 | – | Dislike-weight sweep 0.1–0.5 | 59 | None | Cannot separate weights (paper admits) |
| 61 | – | 5×5 grid for manual labelling | 48 | None | Labels are tied to unsorted indices |
| 62 | – | Room-size robustness, **index-based labels** | 55 | None | Indices into unsorted `os.listdir`: the file-to-label mapping is not recoverable. Unseeded. Labels from one author |
| 63 | – | Lighting robustness, index-based | 55 | None | Same as 62 |

**Executed results of cell 40 [V]** (25 rooms, seeds 0–1, mean of room means, 95% bootstrap CI):

| Condition | corr (Depth Anything) | Δ vs ref | corr (MiDaS DPT-large) | Δ vs ref | Mean within-room seed std (Depth Anything) |
|---|---|---|---|---|---|
| ref_depth (full) | 0.9687 [0.9543, 0.9799] | – | 0.9526 [0.9406, 0.9631] | – | 0.0179 |
| generic_prompt | 0.9719 [0.9639, 0.9793] | +0.0032 [−0.0045, 0.0131] | 0.9402 [0.9278, 0.9512] | −0.0123 [−0.0205, −0.005] | 0.0105 |
| canny_cn | 0.9524 [0.9347, 0.9673] | −0.0164 [−0.0278, −0.0048] | 0.9274 [0.9031, 0.9471] | −0.0252 [−0.0423, −0.0105] | 0.0263 |
| img2img_0.75 | 0.7826 [0.7445, 0.8219] | −0.1862 [−0.2219, −0.1504] | 0.7774 [0.7348, 0.8206] | −0.1751 [−0.2139, −0.1374] | 0.0766 |
| sd_txt2img | 0.5800 [0.5231, 0.6348] | −0.3888 [−0.4485, −0.3315] | 0.5646 [0.5043, 0.6222] | −0.3880 [−0.4457, −0.3331] | 0.1022 |
| blank_map | 0.5551 [0.5107, 0.5957] | −0.4136 [−0.4597, −0.3699] | 0.5599 [0.5217, 0.5953] | −0.3927 [−0.4273, −0.3597] | 0.2202 |

Note [V]: unconditioned SD already scores about 0.58. The Pearson depth correlation therefore has a high floor, and 0.97 should be read against that floor rather than against 0.

**Hard-coded paths [V]:** `/kaggle/input/datasets/anaghamr22/roomai-test-sets/roomai-test-set` (cells 48, 49, 51), `/kaggle/input/**/living_room_01.jpg` glob (cell 36), `/kaggle/working/results` (cell 36), `/kaggle/working/nyu_depth_v2_labeled.mat` (cell 41), `/kaggle/input/datasets/nhatloidinh/adechallengedata2016/...` (cell 42), relative `sam_vit_b_01ec64.pth` and `*.png` paths.
**Shell commands in Python cells [V]:** cells 0, 4, 11, 16, 35, 36 (`!pip`); cells 11, 41, 42 (`!wget`). `wget` is generally not available on Windows.
**Environment assumptions [V]:** Kaggle filesystem, internet access, a T4 (16 GB), Linux, and a background thread running Flask.

---

## 3. Reviewer requirement checklist

Status refers to the **current paper PDF and the saved notebook evidence**.

### 3a. Explicit reviewer requirements

| ID | Reviewer comment (paraphrased) | Paper location | Notebook | Status | What is still needed |
|---|---|---|---|---|---|
| R3-1 | SAM predicted IoU up to 1.0143 exceeds [0,1]; verify and correct | Abstract; VI-E; VIII-A | 51, 52, 54, 42 | **MISSING** (partial caveat only) | Paper still prints 1.0143. Must state that SAM's predicted IoU is an **unbounded regression output** (MLP with no sigmoid, verified in local `segment_anything/modeling/mask_decoder.py`), stop calling it IoU, and report **measured IoU against ground-truth masks** (cell 42 failed) |
| R3-2 | Depth correlation uses the same Depth Anything model for input and output; discuss limits and whether it independently establishes geometry | VI-B; Table III; Table I | 49, 37–41 | **PARTIAL** | VI-B acknowledges the bias. The independent MiDaS scorer was executed (cell 40) but is not in the paper. Ground-truth geometry (NYU, cell 41) was not run. Discussion should state that a monocular-estimator score is not ground truth, and that `sd-controlnet-depth` was trained on MiDaS-style depth **[A: verify on model card]**, so MiDaS is not fully independent either |
| R3-3 | Only 25 photos; ablation on 5; acknowledge generalization limits | VI-A; VI-G; VII-A | 39–40, 55–58 | **PARTIAL → near PASS for acknowledgement** | VII-A acknowledges it. Table VII still uses the 5-image run; the executed 25-room run should replace it. The dataset is unchanged |
| R3-4 | Personalization: 10 scripted users, 2 profiles; clarify effectiveness and generalizability | IV-E; VI-F; Table VI; VII-A | 59, 60, 44 | **PARTIAL** | Text admits the limits. Effectiveness remains undemonstrated. Proposed simulation (cell 44) is circular and unexecuted. Deployed code has no per-user profile (Section 9) |
| R3-5 | User study with 14 development-team members; acknowledge bias | VI-H; VII-A; Table VIII | none | **PARTIAL** | VII-A notes they were team members and calls the results "indicative". Bias is not named explicitly (familiarity, demand characteristics, no blinding). Raw data not available to verify Table VIII |
| R3-6 | Latency based on few cache hits/misses; clarify reliability and reproducibility | V-B; Table II; VI-I; Table IX | 45, 46 (not run) | **PARTIAL** | Table II note admits N=3/8 and contamination. No new measurements. Tables V and IX are estimated or extrapolated |
| R3-7 | Minor improvements in technical presentation and consistency of terminology | Whole paper | – | **PARTIAL** | See the terminology list below |
| R1/R3/R4-Q4 | Title and abstract only "moderately correlated" with content | Title; Abstract | – | **MISSING** | Title still claims "Adaptive Aesthetic Personalization" although the paper calls it a prototype with preliminary evidence |
| R1-Q7 | IEEE template adherence: "Partial" (R3, R4: "Yes") | Whole PDF | – | **NOT VERIFIABLE** | Text extraction is consistent with IEEEtran (pdfTeX, US Letter, 6 pages, Roman-numeral sections, small-caps table titles). No LaTeX source and no PDF renderer were available to check margins, fonts or figures |
| R1/R4-10 | "Can be extended for larger datasets" | VIII-B | – | **MISSING** (suggestion) | Future-work sentence only |
| All-Q2 | Coverage "Moderate" | II | – | **PARTIAL** | Literature review is one paragraph with 6 academic references |

**Terminology and presentation issues found [V]:** "taste learning" / "preference learning" / "personalization" / "CLIP Taste Learning Module" used interchangeably; "Modify" / "add furniture" / "inpaint" / "object mode"; British "visualise" next to American "personalization"; missing spaces ("[15].Redesign", "ControlNet.The reference", "0.28 s(Table II)", "SD only(no controlnet)", "Generic prompt(no style phrase)", "Yes(Prototype)"); mixed precision (0.971 vs 0.9707); Table VIII reports SUS per mode although "SUS was completed once for the whole app"; Code & Data Availability uses a bit.ly short link and offers no code.

### 3b. Additional items from the task brief (not raised explicitly by reviewers)

| ID | Item | Status | Evidence / gap |
|---|---|---|---|
| B-1 | Related work and baseline comparison | **PARTIAL** | Table I compares feature lists from public descriptions only ("none was benchmarked") and places RoomAI's 0.9707 next to "Not reported". Real method baselines (img2img, Canny-ControlNet, txt2img) were executed in cell 40 but are absent from the paper. No academic interior-redesign works are cited. Candidates to verify and consider: SDEdit, InstructPix2Pix, T2I-Adapter, IP-Adapter, Depth Anything V2, Marigold, SAM 2, Text2Room, ControlRoom3D |
| B-2 | CLIP personalization algorithm and equations | **PARTIAL** | Eq. 1 exists, but the symbols are not defined, it does not say whether embeddings are L2-normalized (the code does not normalize), the anchor-matching rule (argmax cosine against text embeddings) has no equation, and the image–text modality gap is not discussed (similarities 0.21–0.27, margin 0.005 in cell 21) |
| B-3 | Pearson metric and geometry preservation | **PARTIAL** | Defined in prose only. Old cells use 8-bit maps; new cells use float maps. Needs an equation, the floor (different-room or txt2img correlation), and scale-invariant alternatives |
| B-4 | Depth evaluation with independent ground truth | **MISSING** | Cell 41 not executed; NYU not downloaded |
| B-5 | SAM actual IoU | **MISSING** | Cell 42 failed; ADE20K not downloaded |
| B-6 | Ablations with confidence intervals | **PARTIAL** | CIs exist only in cell 40 output (2 seeds). The paper reports none. SAM and CLIP "ablations" do not test those components |
| B-7 | Seeds | **MISSING** in paper | Paper: "no fixed random seed". Cell 36 adds seeds, but only 2 of the 5 declared were run |
| B-8 | Personalization vs chance | **PARTIAL** | Paper states 14% chance, but the reported baseline is one random draw (3/10). A majority-class baseline (always "Scandinavian") would also score 3/10 on this population |
| B-9 | Latency and backend benchmarking | **MISSING** | See R3-6 |
| B-10 | Dataset size and representativeness | **PARTIAL** | 25 Unsplash photos, one source, 3 room types; no manifest or provenance |
| B-11 | User study requirements | **PARTIAL** | Acknowledged only |
| B-12 | References and IEEE formatting | **PARTIAL / NOT VERIFIABLE** | Web references ([7]–[12], [14]) dominate; [14] is an archival mirror while the code uses `runwayml`; bit.ly link |

---

## 4. Existing experiment inventory

| Paper result | Value in paper | Producing cell(s) | Executed with saved output? | Reproducible from saved code? |
|---|---|---|---|---|
| Table I (feature comparison) | qualitative | none | n/a | Not an experiment |
| Table II latency (miss 11,448.7 ± 1,163.3 ms N=3; hit 275.5 ± 191.5 ms N=8) | | backend (not in project) | **No** | **No**: backend logs and code unavailable |
| Table III style rows (0.9707 ± 0.0237, N=100) | | 49–50 | **No** | **No**: code loops 5 images and uses population std |
| Table III size and lighting rows | | 62–63 | **No** | **No**: index labels on unsorted listing; unseeded |
| Table IV guidance | qualitative | 30, 32 | Yes (images only) | Qualitative, one image, unseeded |
| Table V steps and time | 3.5 / 7 / 10.5 / 17.5 s | 31, 33 | Images only, **no timing** | Times extrapolated (paper admits) |
| SAM predicted IoU 0.8470 ± 0.1484 (0.3326–1.0143), 100 masks | | 51 | **No** | Approximately reproducible (deterministic SAM) if the exact 25 files and order are known, but the order was `os.listdir` |
| Manual mask ratings 0.6150 ± 0.2983 | | 54 (hard-coded) | **No** | Values are typed in; mean matches; std matches only with ddof=1, which the code does not use |
| Table VI personalization (3/10, 5/10; cosines) | | 59 | **No** | **No**: unseeded baseline; style images unseeded |
| CLIP weight sweep "identical" | | 60 | **No** | No (depends on 59) |
| Table VII ablation, 5 images | 0.9726 / 0.6793 / 0.2988 / 0.9710 | 55–58 | **No** | **No**: unseeded, unsorted "first five" |
| Table VIII user study | | none | **No** | **Not verifiable**: no raw data |
| Table IX stage latency | 0.8 / 7.0 / 0.4 / 0.2 / 0.1 s | 45 (not run) | **No** | Labelled "estimated"; no measurement code executed |
| *(not in paper)* 25-room × 2-seed ablation, Depth Anything + MiDaS, CIs | Section 2 table | 36–40 | **Yes** | Partially: seeded, sorted files; but 60/300 rows from an unpreserved run and the CSV is not available locally |
| *(not in paper)* NYU geometry | – | 41 | No | – |
| *(not in paper)* SAM vs ADE20K GT | – | 42 | **Failed** | – |
| *(not in paper)* Personalization simulation | – | 43–44 | No | – |
| *(not in paper)* Stage timing | – | 45 | No | – |

---

## 5. Missing experiments and exact implementation requirements [R]

Sample sizes below are **the values the existing code or paper declares, or larger**. Any reduction must be an explicit, documented decision. Generation counts are exact; wall-clock times are **[A]** extrapolated from the only measured rate (≈8.7 s per generation plus scoring on a T4 with CPU offload, cell 39). The RTX 4060 rate must be measured with a pilot.

### E1. Structure-preservation ablation and baselines (replaces Tables III and VII)
- **Data:** the frozen 25-image set (manifest with SHA-256; see Section 6), sorted by filename.
- **Conditions:** full depth ControlNet (scale 1.0); ControlNet scale sweep {0.0, 0.25, 0.5, 0.75}, where 0.0 is the *correct* "no depth" ablation; uninformative (all-white) map, renamed accordingly; generic prompt; SD txt2img (chance floor); img2img strength 0.5 and 0.75; Canny-ControlNet.
- **Styles:** 4 (Scandinavian, Luxury, Bohemian, Industrial) for the main table.
- **Seeds:** 5 (0–4), CPU `torch.Generator`.
- **Scorers:** Depth Anything (circular reference), MiDaS DPT-large, plus one architecturally different estimator (e.g., a diffusion-based or metric-depth model) **[R; choose and verify license]**.
- **Metrics:** Pearson on float relative depth; also scale-and-shift-aligned AbsRel and δ<1.25 between input and output depth; different-room correlation floor (cell 52 logic over all 300 pairs).
- **Statistics:** room-clustered bootstrap 95% CI (10,000 resamples); paired differences against the full pipeline with Wilcoxon signed-rank and Holm correction; within-room seed std.
- **Quality checks:** record `nsfw_content_detected` or disable the safety checker consistently; assert no NaN correlations; save every output image and per-row CSV.
- **Counts:** main style table 25 × 4 × 5 = **500** generations; ablation (Scandinavian prompt, 11 conditions) 25 × 11 × 5 = **1,375** generations (≈4.5 h at the T4 rate [A]).
- **Feasibility:** **B** (8 GB; load pipelines sequentially or share components).

### E2. Ground-truth geometry on NYU Depth V2 (cell 41, corrected)
- **Data:** `nyu_depth_v2_labeled.mat` plus the official `splits.mat`; use the **654-image test split** (not 60 random images), or justify any subset in writing.
- **Protocol:** Eigen-style border crop; keep the 4:3 aspect ratio (pad or centre-crop rather than squash); depth GT from `depths`, with valid-pixel analysis repeated on `rawDepths`; generate with each E1 condition; score the generated image with MiDaS (and the third estimator) aligned by least squares in disparity; also score the **input image** ("estimator floor").
- **Metrics:** AbsRel, δ1, RMSE.
- **Seeds:** 5 to match E1, or state the number used.
- **Counts:** 654 × 5 conditions × 5 seeds = **16,350** generations (≈40 h at the T4 rate [A]). With 1 seed: 3,270 (≈8 h [A]). This is the user's decision; do not reduce silently.
- **Feasibility:** **B** (h5py needed; the .mat file is HDF5, roughly 2.8 GB [A]).

### E3. True SAM IoU (fixes R3-1)
- **Option 1 (recommended):** NYU Depth V2 labeled `instances` plus `labels` (same file as E2), indoor furniture classes, true instance masks.
- **Option 2:** ADE20K (cell 42). Fix the delimiter handling in `objectInfo150.txt`, document that semantic connected components are only an instance proxy, and use the official MIT source rather than a third-party Kaggle mirror.
- **Option 3:** manually annotate objects in the 25 RoomAI images (most representative; **D**).
- **Clicks:** 1-point and 3-point (±30 px, matching the app); plus a **random interior point** and an object-centroid click, not only the deepest point.
- **Metrics:** measured IoU (mean, median, share < 0.5), the predicted score reported separately as "SAM confidence (unbounded)", and Pearson/Spearman between confidence and IoU.
- **Statistics:** image-clustered bootstrap.
- **Size:** at least cell 42's 400 objects, all from a deterministic list.
- **Feasibility:** **A**.

### E4. Personalization (fixes R3-4)
- Generate the style bank with prompts **different from** the anchor text, or use human-labelled real interior photos by style (dataset license to be verified).
- Evaluate with a held-out encoder (e.g., a different CLIP backbone) or human style labels, so the same text never both generates and judges an image.
- Users whose likes actually identify their target style. Report analytic chance (1/7), majority baseline, exact binomial test against chance, and McNemar for n=2 vs n=4.
- Document embedding normalization and sweep the dislike weight {0, 0.1, 0.3, 0.5, 1.0}.
- Seeds and users as in cell 44 (100 users × 5 repetitions) or more.
- Real-user preference testing is **D**.
- **Feasibility:** **B** for bank generation (7 anchors × rooms × seeds; cell 44 = 112 images); **A** for the simulation.

### E5. GPU stage latency
Warm-up excluded and the first call reported separately; n ≥ 30 per stage (cell 45); report median, p95, mean and std. Hardware must be stated: an RTX 4060 laptop result **cannot** substitute for the paper's T4 claim. Disable CPU offload for latency runs or report both. Log GPU clock, temperature and power mode.
- **Feasibility:** **A** locally; T4 replication needs Kaggle (**C**).

### E6. End-to-end backend latency (Table II)
Needs the FastAPI + Redis + Supabase + ngrok stack (not in this project): cache-miss requests with unique keys (n ≥ 30), cache-hit requests (n ≥ 30), separate timestamps for cold start, tunnel and upload, and logs exported with the paper. **C**.

### E7. User study (Table VIII)
Participants outside the development team, informed consent and ethics approval as required by the institution, blinded and counterbalanced conditions, a pre-registered analysis, and CIs. Otherwise relabel the existing study as an internal pilot. **D**.

### E8. Robustness by size and lighting
Labels attached to **filenames** (not indices) and assigned by at least 2 raters with agreement reported (Cohen's κ or Krippendorff's α); reuse E1 outputs instead of separate unseeded runs. **A** for compute (reuse E1), **D** for labelling.

### E9. Guidance and steps (Tables IV and V)
Either keep them as explicitly qualitative, or score them with E1 metrics plus measured time across all 25 rooms and 5 seeds. **B**.

---

## 6. Dataset availability and download requirements

| Dataset | Local status [V] | Needed for | Exact requirement | Necessity |
|---|---|---|---|---|
| `data/roomai-test-set/` | **Present**: 29 JPEGs, 63 MB, 2000–9504 px, no EXIF, no exact duplicates (MD5) | E1, E3 option 3, E4, E5, E8 | Freeze the **25-file** manifest + SHA-256 + Unsplash source URL and photographer per file | **Required** |
| `data/roomai-test-sets/` | **Does not exist** locally | – | The notebook referenced two Kaggle datasets: `anaghamr22/roomai-test-sets` (cells 48–63, which produced the paper's numbers) and `anaghamr22/roomai-test-set` (cell 36, 25 files). Whether these held identical files is **not verifiable** | Obtain the Kaggle file list or confirm the 25-file subset |
| `data/ADEChallengeData2016/` | **Empty** | E3 option 2 | `ADEChallengeData2016` (MIT Scene Parsing): `images/validation/*.jpg` (2,000), `annotations/validation/*.png`, `objectInfo150.txt` | **Optional** if NYU instances are used |
| `data/nyu_depth_v2/` | **Empty** | E2, E3 option 1 | `nyu_depth_v2_labeled.mat` (1,449 RGB-D frames, 640×480, with `images`, `depths`, `rawDepths`, `labels`, `instances`) + `splits.mat` (795 train / 654 test) [A: verify fields after download]. The raw multi-hundred-GB NYU dataset is **not** needed | **Required for independent GT geometry** (beyond the reviewer's minimum, which is a discussion) |

**The 29 vs 25 question [V/I].** Local counts: living 12, bedroom 10, dining 7. Paper: 9 / 9 / 7. File modification times split cleanly: 25 files at 11:39–11:47 on 2026-10-10 (living_room_01–09, bedroom_01–09, dining_room_01–07) and 4 files at 14:13–14:14 (living_room_10, living_room_12, living_room_11, bedroom_10). The 25 must be confirmed against the Kaggle dataset before any rerun. All 5 photos named in the paper's ablation (living 07, dining 05, bedroom 05, bedroom 01, bedroom 08) are inside the inferred 25.

**Representativeness [V].** Single source (Unsplash, professionally composed photography), 3 room types, aspect ratios from 0.56 (bedroom_06, portrait 4500×8000) to 1.80 (living_room_04, 3840×2160), all squashed to 512² by the code. **[R]** Preserve aspect ratio, add amateur phone photos and more room types if claiming generality, and check the Unsplash license terms for redistributing the set.

**Model weights (none cached locally [V];** the HF cache holds only `all-MiniLM-L6-v2`). Sizes from notebook download logs where shown:

| Model | Repo used in notebook | Size |
|---|---|---|
| ControlNet depth | `lllyasviel/sd-controlnet-depth` | 1.45 GB (log) |
| ControlNet canny | `lllyasviel/sd-controlnet-canny` | not logged |
| SD 1.5 | `runwayml/stable-diffusion-v1-5` (snapshot `451f4fe16113bff5a5d2269ed5ad43b0592e9a14`) | not logged; **repo removed from HF; needs a mirror [A]** |
| SD inpainting | `runwayml/stable-diffusion-inpainting` (snapshot `8a4288a76071f7280aedbdb3253bdb9e9d5d84bb`) | not logged; same issue; pickle weights |
| Depth Anything base | `LiheYoung/depth-anything-base-hf` | 390 MB (log) |
| MiDaS DPT-large | `Intel/dpt-large` | 1.37 GB (log) |
| SAM ViT-B | `sam_vit_b_01ec64.pth` | not logged |
| CLIP ViT-B/32 | OpenAI | 338 MB (log) |

---

## 7. GPU feasibility and memory considerations (RTX 4060 Laptop, 8 GiB)

**Verified local facts [V]:** torch 2.14.1+cu132, CUDA available, 7.996 GiB total, compute capability 8.9, bf16 supported, `scaled_dot_product_attention` available, driver 610.91, 15.7 GB system RAM, plenty of free disk (D: 568 GB, C: 175 GB).

| Workload | Class | Notes |
|---|---|---|
| SD1.5 + one ControlNet, fp16, 512², batch 1 | **A** | Weights a few GB in fp16 [A]; SDPA replaces xformers |
| + Depth Anything + MiDaS scorers resident at the same time | **B** | Run scorers in fp16, or move them to the GPU only while scoring |
| Several pipelines (depth CN, canny CN, txt2img, img2img, inpaint) | **B** | Do **not** load independent copies (cells 37–38 and 55 did). Share UNet, VAE and text encoder through component reuse (`from_pipe` or passing components) **[A: confirm API in diffusers 0.41]** |
| SAM ViT-B evaluation | **A** | Small |
| CLIP ViT-B/32 | **A** | Small |
| Latency benchmarking | **A (with caveats)** | Laptop GPU: results depend on thermals and power mode. Windows WDDM "sysmem fallback" can silently spill VRAM to system RAM and slow runs down instead of raising OOM; disable it or monitor it during timing [A: check NVIDIA Control Panel setting] |

**Risks found in the notebook code [V]:** `.to("cuda")` followed by `enable_model_cpu_offload()` (cells 2, 24); a second SD loaded fully on GPU while others stay resident (cell 55); models from cells 2–24 never freed before cell 37; Flask thread sharing the GPU.

**[R] Memory guidance:** fp16 weights; SDPA (default); `enable_vae_slicing` only if needed; one pipeline family resident at a time; `torch.cuda.empty_cache()` plus `del` between phases; record `torch.cuda.max_memory_allocated()` per experiment; keep CPU offload **off** when measuring latency, and say so.

---

## 8. Python dependency and compatibility assessment

| Package | Kaggle (from cell outputs) [V] | Local `.venv` [V] | Needed for | Install when |
|---|---|---|---|---|
| Python | 3.12.12 | 3.10.11 | – | – |
| torch / torchvision | 2.10.0+cu128 / 0.25.0 | 2.14.1+cu132 / 0.29.1 | all | installed |
| diffusers | 0.36.0 | 0.41.0 | generation | installed; pipeline classes import OK |
| transformers | 5.0.0 | 5.20.2 | Depth Anything, DPT, (CLIP alternative) | installed |
| accelerate | 1.12.0 | 1.15.0 | offload | installed |
| huggingface_hub | 1.4.1 | 1.33.0 | downloads | installed |
| numpy | 2.0.2 | 2.2.6 | all | installed |
| segment-anything | 1.0 | 1.0 | SAM | installed |
| OpenAI `clip` (git d05afc4) + `ftfy` | installed | **missing** | E4 | When E4 starts. Alternative: transformers `CLIPModel` (`openai/clip-vit-base-patch32`); embeddings may differ slightly from the OpenAI package, so re-validate |
| h5py | installed in cell 36 | **missing** | NYU (E2, E3 option 1) | When E2 starts |
| opencv | headless 4.13 | 5.1.0 | Canny | installed |
| scipy / pandas / scikit-learn | yes | 1.15.3 / 2.3.3 / 1.7.2 | statistics | installed |
| xformers | 0.0.36 (unused) | missing | – | **Not needed** (SDPA) |
| controlnet-aux | 0.0.10 (unused) | missing | – | **Not needed** (code uses cv2 Canny) |
| flask / pyngrok | yes | missing | backend only | Only for backend work (C) |
| statsmodels / pingouin | – | missing | optional statistics | Optional; scipy covers Wilcoxon, binomial and bootstrap |

**Compatibility notes:** Results will **not** be bit-identical to Kaggle (different GPU, CUDA, diffusers and scheduler versions); CPU-seeded generators make the initial noise portable, nothing more. `requirements.txt` and `config.yaml` are empty, so **[R]** pin the exact local versions above plus model repo revisions (commit hashes) once chosen.

---

## 9. Backend-only and human-participant requirements

**Backend / external (C):**
- Table II end-to-end cache-hit/miss latency (FastAPI, Upstash Redis, Supabase, ngrok). **Backend source code is not in this project, so nothing about it could be inspected.**
- Any T4-specific claim (abstract, V-B, VI-A, VI-I, VII-A) needs a Kaggle T4 rerun.
- Commercial platforms in Table I (Reimagine Home, IKEA Kreativ, Houzz) cannot be benchmarked locally. RoomGPT's open-source release relies on a hosted API **[A]**.
- **Per-user personalization in the app:** the notebook server (cell 35) accepts no like/dislike signals and ignores `user_id`. Whether the FastAPI backend implements per-user profiles is **NOT VERIFIABLE**. If it does not, the user study's "taste match" ratings were collected with a fixed "scandinavian minimalist interior" suffix **[I]**. The authors must confirm this.

**Human participants (D):** the new user study (E7); real-user personalization (E4); mask annotation (E3 option 3); room size and lighting labels from at least 2 raters (E8); any perceptual quality rating.

---

## 10. Reproducibility and methodological concerns

1. **Unexecuted or unsaved code behind published numbers** (Section 4). The paper values were computed by code versions that are not preserved. Evidence: 5 vs 25 images in cell 49, population vs sample std in cells 49/54/55/59, missing execution counts 1–3 and 42–43.
2. **Hard-coded values:** manual ratings (cell 54); fixed click coordinates (cell 51; the paper admits this); index-based labels (cells 62–63); Table IX estimates; Table V extrapolation. The manual ratings are not fabricated as such (they are typed-in human judgements), but they are labelled "ground truth IoU" in code, which is wrong.
3. **Ordering non-determinism:** `os.listdir` without sorting (cells 48–63) controls "first five", "first 20 masks" and the size/lighting labels.
4. **Circular evaluation:** Depth Anything both conditions and scores (cell 49). MiDaS is only partly independent [A]. Cell 44 generates images from anchor text and then classifies them with that same text.
5. **Metric issues:** the SAM confidence is not IoU and is unbounded. Pearson depth correlation has a high floor (≈0.56–0.58 for unconditioned generations) and is dominated by large planes, so it should be complemented with scale-invariant error metrics and floors. Correlation is computed on squashed 512² images.
6. **Mis-specified ablations:** all-white map ≠ no conditioning; "No SAM" = full pipeline; "No CLIP" = a prompt change.
7. **Unfair comparisons:** Table I juxtaposes a measured RoomAI value with "Not reported"; txt2img is a floor, not a competing method.
8. **Seeds and CIs:** none in the paper. The executed run uses 2 of the 5 declared seeds.
9. **Evaluation contamination:** cell 39 mixed 60 rows from an unpreserved run; the Flask server ran concurrently; Table II hit timestamps possibly from earlier runs (the paper admits this).
10. **Personalization design:** target not identifiable (ceiling 5/10); single random-draw baseline; one room and one image per style; global profile in the deployed code.
11. **Safety checker** enabled with no check of the NSFW flag; a blacked-out image would give NaN correlation, which pandas means skip silently.
12. **Provenance:** no dataset manifest; HF repos removed, so weights must be pinned by revision; inpainting loaded from pickle files.
13. **Security and privacy:** live-looking ngrok token in cell 35; public unauthenticated `/generate` endpoint; ngrok URL and Kaggle username in outputs. The reference notebook is not excluded by `.gitignore`.

---

## 11. Prioritized implementation roadmap [R]

| Priority | Action | Class | Addresses |
|---|---|---|---|
| **P0** | Rotate/revoke the ngrok authtoken; keep the original notebook out of any public repository (or share only a redacted copy, made by you) | – | Security |
| **P0** | Confirm the 25-file list against Kaggle; write a manifest (filename, SHA-256, Unsplash URL, photographer, room type); retrieve `/kaggle/working/results/*` if still available | – | Reproducibility |
| **P0** | Populate `requirements.txt` and `config.yaml` (seeds, prompts, steps, guidance, model repo + revision); choose SD1.5 and inpainting mirrors and verify their hashes | – | Reproducibility |
| **P1** | E3: true SAM IoU plus the unbounded-confidence explanation; remove "IoU 1.0143" wording | A | **R3-1** |
| **P1** | E1: 25 rooms × 5 seeds, full condition set, 3 scorers, CIs, paired tests; replace Tables III and VII | B | **R3-2, R3-3**, B-1, B-3, B-6, B-7 |
| **P1** | E2: NYU GT geometry (654 test images; seed count decided explicitly) | B | **R3-2**, B-4 |
| **P2** | E4: non-circular personalization with chance and majority baselines; clarify Eq. 1; state what the deployed app actually does | B/A (+D) | **R3-4**, B-2, B-8 |
| **P2** | E5: local GPU stage timing (labelled RTX 4060); replace "estimated" Table IX or keep it clearly labelled | A | **R3-6** |
| **P3** | E6: backend latency with n ≥ 30 per path | C | **R3-6** |
| **P3** | E7: external-participant user study, or relabel as an internal pilot with an explicit bias paragraph | D | **R3-5** |
| **P3** | E8/E9: filename-based multi-rater labels; reuse E1 outputs | A/D | Table III, IV, V |
| **P4** | Paper revisions: title and abstract aligned with evidence; terminology glossary; equations (Pearson, Eq. 1 normalization, anchor matching); expanded related work; Table I caveat; Table VIII SUS clarification; fix spacing typos; replace bit.ly; check IEEE formatting against the LaTeX source | – | R3-7, Q4, R1-Q7, Q2 |

---

## 12. Files actually inspected

**Inspected:**
- `reference/interior-ai-main.ipynb`: all 64 cells (source, outputs as text, execution metadata). Analysed through a redacting dump in the session scratchpad; the original file was not modified.
- `reference/Review changes.PDF`: full text (Reviewers #1, #3, #4).
- `reference/room_ai_final_paper__Copy_for_anon_.pdf`: full text (layout and raw reading order), page count (6), page size, producer (pdfTeX).
- `data/roomai-test-set/*.jpg`: all 29 files (dimensions, mode, size, EXIF presence, MD5, modification times). **Pixel content was not viewed.**
- `data/ADEChallengeData2016/`, `data/nyu_depth_v2/`, `src/`, `outputs/`, `logs/`: listed (all empty).
- `requirements.txt`, `config.yaml` (both 0 bytes), `.gitignore`.
- `.venv`: Python version, `pip list`, import checks, torch CUDA query, `nvidia-smi`.
- Installed sources: `segment_anything/modeling/mask_decoder.py` (IoU head), `transformers/models/dpt/modeling_dpt.py` (residual layer use).
- `~/.cache/huggingface/hub` listing.

**Could not inspect:**
- Paper figures and visual layout (no PDF renderer installed), and therefore IEEE template compliance.
- The 15 embedded notebook images (not rendered), and the pixel content of the test images.
- LaTeX source, backend (FastAPI/Redis/Supabase) code, Flutter app, user-study raw data, backend latency logs.
- Kaggle outputs (`/kaggle/working/results/*.csv`, `*.json`, saved PNGs) and the contents of the Kaggle datasets `roomai-test-sets` / `roomai-test-set`.
- `objectInfo150.txt` (needed to confirm the suspected cause of the cell 42 failure).
- Hugging Face availability of the `runwayml/*` repositories (no network requests were made).
