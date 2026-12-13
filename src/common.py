"""Shared settings and helpers for the RoomAI camera-ready reruns.

All values below are copied from reference/interior-ai-main.ipynb (cell numbers
are 0-based code-cell indices). Nothing here changes the published method.
"""
from __future__ import annotations

import csv
import hashlib
import json
import os
import platform
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = ROOT / "data" / "roomai-test-set"
LABELS_CSV = ROOT / "metadata" / "labels_size_lighting.csv"
MANIFEST_CSV = ROOT / "outputs" / "manifest.csv"
OUTPUTS = ROOT / "outputs"
LOGS = ROOT / "logs"

# Images added after the original runs (dark-room additions, confirmed by the author).
ADDED_IMAGES = {"living_room_10.jpg", "living_room_11.jpg", "living_room_12.jpg", "bedroom_10.jpg"}

# ---- Models (cells 2, 3, 11). Revisions are pinned in models.py after verification.
SD15_REPO = "stable-diffusion-v1-5/stable-diffusion-v1-5"   # archival copy of runwayml/stable-diffusion-v1-5
SD15_ORIGINAL_REPO = "runwayml/stable-diffusion-v1-5"
SD15_NOTEBOOK_SNAPSHOT = "451f4fe16113bff5a5d2269ed5ad43b0592e9a14"  # snapshot hash seen in the Kaggle notebook output
CONTROLNET_REPO = "lllyasviel/sd-controlnet-depth"
DEPTH_REPO = "LiheYoung/depth-anything-base-hf"
SAM_URL = "https://dl.fbaipublicfiles.com/segment_anything/sam_vit_b_01ec64.pth"
SAM_FILE = "sam_vit_b_01ec64.pth"

# ---- Generation settings (cells 2, 49, 55-58, 62-63)
STEPS = 20
GUIDANCE = 7.5
NEG = "ugly, blurry, cartoon, unrealistic"
SIZE = 512

# Cell 49 style prompts, verbatim
STYLES = {
    "scandinavian": "modern scandinavian living room, warm lighting, minimal, photorealistic",
    "industrial": "industrial loft, exposed brick, dark tones, photorealistic",
    "bohemian": "bohemian room, earth tones, plants, warm, photorealistic",
    "luxury": "luxury room, gold accents, velvet, photorealistic",
}
# Cells 55/57/62/63 test_prompt, verbatim INCLUDING the whitespace produced by the
# backslash line continuation inside the string literal in the notebook.
TEST_PROMPT = "a modern scandinavian living room, \
               warm lighting, photorealistic"
# Cell 58 generic prompt
GENERIC_PROMPT = "a beautiful room, photorealistic, interior design magazine"

# Cell 51 SAM clicks (x, y) on the 512x512 image
SAM_CLICKS = [(256, 256), (180, 300), (330, 300), (256, 350)]

STD_CONVENTION = "sample standard deviation (ddof=1); population std (ddof=0) also stored for comparison with notebook code"


def list_images() -> list[str]:
    """All canonical images, sorted by filename (the notebook used unsorted os.listdir)."""
    return sorted(f for f in os.listdir(DATA_DIR) if f.lower().endswith((".jpg", ".jpeg", ".png")))


def in_original_25(fname: str) -> bool:
    return fname not in ADDED_IMAGES


def room_type(fname: str) -> str:
    if fname.startswith("living_room"):
        return "living room"
    if fname.startswith("bedroom"):
        return "bedroom"
    if fname.startswith("dining_room"):
        return "dining room"
    return "other"


def load_room(fname: str):
    """Preprocessing exactly as in the notebook: RGB, squashed to 512x512 (default PIL resample)."""
    from PIL import Image
    return Image.open(DATA_DIR / fname).convert("RGB").resize((SIZE, SIZE))


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def read_manifest() -> list[dict]:
    with open(MANIFEST_CSV, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def check_manifest_current() -> str:
    """Re-hash the images and confirm they still match the manifest. Returns the manifest's own SHA-256."""
    rows = read_manifest()
    assert [r["filename"] for r in rows] == list_images(), "image set differs from manifest"
    for r in rows:
        assert sha256(DATA_DIR / r["filename"]) == r["sha256"], f"hash changed: {r['filename']}"
    return sha256(MANIFEST_CSV)


def env_info() -> dict:
    import importlib
    info = {"python": sys.version.split()[0], "platform": platform.platform()}
    for mod in ["torch", "diffusers", "transformers", "accelerate", "huggingface_hub", "numpy", "scipy",
                "PIL", "segment_anything", "safetensors"]:
        try:
            m = importlib.import_module(mod)
            info[mod] = getattr(m, "__version__", "installed (no __version__)")
        except Exception as e:  # noqa: BLE001
            info[mod] = f"not importable: {e}"
    try:
        import torch
        if torch.cuda.is_available():
            info["gpu"] = torch.cuda.get_device_name(0)
            info["cuda_runtime"] = torch.version.cuda
            info["gpu_total_mem_gib"] = round(torch.cuda.get_device_properties(0).total_memory / 2**30, 3)
    except Exception:  # noqa: BLE001
        pass
    return info


def write_json(path: Path, obj) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(obj, f, indent=2, default=str)


def stats(values) -> dict:
    import numpy as np
    v = np.asarray(values, dtype=float)
    out = {"n": int(v.size)}
    if v.size:
        out.update(mean=float(v.mean()), min=float(v.min()), max=float(v.max()),
                   std_pop_ddof0=float(v.std(ddof=0)))
        out["std_sample_ddof1"] = float(v.std(ddof=1)) if v.size > 1 else None
    return out


def now() -> str:
    return time.strftime("%Y-%m-%dT%H:%M:%S")
