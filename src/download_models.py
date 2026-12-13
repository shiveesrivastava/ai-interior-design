"""Download the exact model revisions used by the mandatory reruns (EXP-1..3).

Revisions were verified on the Hugging Face API on 2026-12-12:
  - SD1.5: commit 451f4fe16113bff5a5d2269ed5ad43b0592e9a14 == the snapshot hash in the Kaggle notebook output.
    runwayml/stable-diffusion-v1-5 now resolves to the same commit as stable-diffusion-v1-5/stable-diffusion-v1-5.
  - ControlNet depth / Depth Anything base: the notebook did not record a revision; both repos have not
    changed since 2023-04-24 / 2024-01-25 (before the Kaggle runs), so the current main commit is the one used.
File selection mirrors what `from_pretrained(..., torch_dtype=torch.float16)` loads with no `variant`
(full-precision safetensors, cast to fp16 at load time), exactly as in notebook cells 2-3.
"""
from __future__ import annotations

import hashlib
import urllib.request
from pathlib import Path

from huggingface_hub import snapshot_download

from common import ROOT, SAM_FILE, SAM_URL, write_json, now

REVISIONS = {
    "stable-diffusion-v1-5/stable-diffusion-v1-5": "451f4fe16113bff5a5d2269ed5ad43b0592e9a14",
    "lllyasviel/sd-controlnet-depth": "35e42a3ea49845b3c76f202f145f257b9fb1b7d4",
    "LiheYoung/depth-anything-base-hf": "fbce2ff06a429af8a3fdb9296c6a922a37e43482",
}
PATTERNS = {
    "stable-diffusion-v1-5/stable-diffusion-v1-5": [
        "model_index.json", "scheduler/*", "tokenizer/*", "feature_extractor/*",
        "text_encoder/config.json", "text_encoder/model.safetensors",
        "unet/config.json", "unet/diffusion_pytorch_model.safetensors",
        "vae/config.json", "vae/diffusion_pytorch_model.safetensors",
        "safety_checker/config.json", "safety_checker/model.safetensors",
    ],
    "lllyasviel/sd-controlnet-depth": ["config.json", "diffusion_pytorch_model.safetensors"],
    "LiheYoung/depth-anything-base-hf": ["config.json", "preprocessor_config.json", "model.safetensors"],
}
SAM_DIR = ROOT / "models"
SAM_MD5_PREFIX = "01ec64"  # SAM checkpoints are named after the first 6 hex chars of their MD5


def main() -> None:
    record = {"started": now(), "hf": {}, "sam": {}}
    SAM_DIR.mkdir(exist_ok=True)
    dst = SAM_DIR / SAM_FILE
    if not dst.exists():
        tmp = dst.with_suffix(".part")
        urllib.request.urlretrieve(SAM_URL, tmp)
        tmp.rename(dst)
    md5 = hashlib.md5(dst.read_bytes()).hexdigest()
    sha = hashlib.sha256(dst.read_bytes()).hexdigest()
    assert md5.startswith(SAM_MD5_PREFIX), f"SAM checkpoint MD5 {md5} does not match name prefix {SAM_MD5_PREFIX}"
    record["sam"] = {"url": SAM_URL, "path": str(dst), "bytes": dst.stat().st_size, "md5": md5, "sha256": sha}
    print("OK SAM", dst, md5, flush=True)

    # smallest first, so EXP-1 / depth checks can start before SD1.5 finishes
    for repo in ["LiheYoung/depth-anything-base-hf", "lllyasviel/sd-controlnet-depth",
                 "stable-diffusion-v1-5/stable-diffusion-v1-5"]:
        rev = REVISIONS[repo]
        path = snapshot_download(repo, revision=rev, allow_patterns=PATTERNS[repo])
        record["hf"][repo] = {"revision": rev, "local_path": path}
        print("OK", repo, rev, path, flush=True)
    record["finished"] = now()
    write_json(ROOT / "outputs" / "model_revisions.json", record)


if __name__ == "__main__":
    main()
