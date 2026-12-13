# Dataset and Download Plan

**Nothing has been downloaded.** This plan lists what the planned camera-ready work would need.

## 1. Datasets

**No additional dataset is necessary.**

| Dataset | Status | Decision | Reason |
|---|---|---|---|
| `data/roomai-test-set/` (29 JPEGs, 63 MB) | Present locally | **Canonical dataset for all reruns** | Contents verified: 12 living rooms (`living_room_01–12`), 10 bedrooms (`bedroom_01–10`), 7 dining rooms (`dining_room_01–07`); no exact duplicates (MD5); no EXIF metadata |
| NYU Depth V2 (`data/nyu_depth_v2/`, empty) | Not downloaded | **Not needed** | R3-2 asks for a *discussion* of the limitation of same-model depth scoring and whether it independently establishes geometry. A text clarification answers that (the answer is "no, it is consistency with the estimated structure"). A ground-truth depth benchmark would be new research |
| ADE20K (`data/ADEChallengeData2016/`, empty) | Not downloaded | **Not needed** | R3-1 asks to verify and correct the >1 "IoU". The cause is terminology (SAM's unbounded predicted-quality score), fixed by renaming and by verifying the statistics on the existing images (EXP-1). Ground-truth IoU would be a new experiment |

The empty `data/nyu_depth_v2/` and `data/ADEChallengeData2016/` folders can stay empty. Deleting them is not needed and is not part of this plan.

Dataset metadata that is **missing and must not be invented**: Unsplash photo URLs or IDs and photographer names per file. If the camera-ready data statement needs them, they must come from the authors' records.

## 2. Model weights (required for the targeted reruns)

None are cached locally (the HF cache holds only an unrelated sentence-transformers model). Sizes marked "(log)" come from the Kaggle download logs in the notebook; others are approximate **[A]**.

| Model | Notebook source | Needed by | Mandatory? | Approx. size |
|---|---|---|---|---|
| Stable Diffusion v1.5 | `runwayml/stable-diffusion-v1-5` (Kaggle snapshot `451f4fe16113bff5a5d2269ed5ad43b0592e9a14`) | EXP-2, EXP-3, EXP-4 | **Yes** | ~2–4 GB fp16 / full [A] |
| ControlNet depth | `lllyasviel/sd-controlnet-depth` | EXP-2, EXP-3, EXP-4 | **Yes** | 1.45 GB (log) |
| Depth Anything base | `LiheYoung/depth-anything-base-hf` | EXP-2, EXP-3, EXP-4 | **Yes** | 390 MB (log) |
| SAM ViT-B | `sam_vit_b_01ec64.pth` (dl.fbaipublicfiles.com) | EXP-1 | **Yes** | ~375 MB [A] |
| MiDaS DPT-large | `Intel/dpt-large` | EXP-2b (O2) | Optional | 1.37 GB (log) |
| CLIP ViT-B/32 | OpenAI `clip` package | EXP-5 (O5) | Optional | 338 MB (log) |
| SD inpainting, ControlNet canny | cells 24, 38 | none | **Not needed** | – |

**Total, mandatory:** ~4–6 GB [A]. **With options:** ~6–8 GB [A]. Disk space is not a constraint (D: 568 GB free, C: 175 GB free; verified).

### Repository availability issue (SD 1.5)

The `runwayml/stable-diffusion-v1-5` repository was removed from Hugging Face. The paper's reference [14] already cites an archival copy. Plan:
1. Try the original ID. If it doesn't resolve,
2. use an archival mirror of the **same** SD v1.5 weights (candidates to verify: `stable-diffusion-v1-5/stable-diffusion-v1-5` or the Comfy-Org archive cited in [14]). Prefer the safetensors variant, record the exact repo and revision in `run_info.json`, and note it in the paper only if the source differs from [14].

This changes **where the weights come from, not the method**. Check that the checkpoint is the v1.5 EMA-pruned release before running.

### Download location

Default HF cache (`~/.cache/huggingface`) or a project-local `models/` directory. Note that `.gitignore` does not currently exclude `models/`.
