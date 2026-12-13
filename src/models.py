"""Model loaders reproducing notebook cells 2, 3 and 11, with pinned revisions."""
from __future__ import annotations

import numpy as np
import torch

from common import CONTROLNET_REPO, DEPTH_REPO, ROOT, SAM_FILE, SD15_REPO, SIZE
from download_models import REVISIONS


def load_depth_estimator(device: str = "cuda"):
    """Cell 3: transformers depth-estimation pipeline with Depth Anything base (fp32).
    The notebook did not pass a device; we run it on CUDA in fp32 (numerically equivalent up to float noise)."""
    from transformers import pipeline as hf_pipeline
    return hf_pipeline("depth-estimation", model=DEPTH_REPO, revision=REVISIONS[DEPTH_REPO], device=device)


def load_controlnet_pipe():
    """Cell 2: ControlNet depth + SD1.5, fp16, UniPC, model CPU offload, attention slicing."""
    from diffusers import ControlNetModel, StableDiffusionControlNetPipeline, UniPCMultistepScheduler
    controlnet = ControlNetModel.from_pretrained(CONTROLNET_REPO, revision=REVISIONS[CONTROLNET_REPO],
                                                 torch_dtype=torch.float16)
    pipe = StableDiffusionControlNetPipeline.from_pretrained(SD15_REPO, revision=REVISIONS[SD15_REPO],
                                                             controlnet=controlnet, torch_dtype=torch.float16)
    pipe.scheduler = UniPCMultistepScheduler.from_config(pipe.scheduler.config)
    # The notebook called .to("cuda") and then enable_model_cpu_offload(); offload governs placement.
    pipe.enable_model_cpu_offload()
    pipe.enable_attention_slicing()
    pipe.set_progress_bar_config(disable=True)
    return pipe


def load_sam(device: str = "cuda"):
    """Cell 11: SAM ViT-B predictor."""
    from segment_anything import SamPredictor, sam_model_registry
    sam = sam_model_registry["vit_b"](checkpoint=str(ROOT / "models" / SAM_FILE))
    sam.to(device)
    return SamPredictor(sam)


def depth_array(depth_estimator, img) -> np.ndarray:
    """Cell 49 get_depth_map: 8-bit min-max normalised depth image, resized to 512x512."""
    return np.array(depth_estimator(img)["depth"].resize((SIZE, SIZE)))


def depth_pil(depth_estimator, img):
    """Conditioning map as in cell 49: depth_estimator(original)["depth"].resize((512, 512))."""
    return depth_estimator(img)["depth"].resize((SIZE, SIZE))
