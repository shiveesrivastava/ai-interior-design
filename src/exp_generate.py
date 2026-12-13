"""EXP-2 (styles, cell 49) and EXP-3 generations (size/lighting, cells 62-63) with Depth Anything scoring.

  exp2: 29 images x 4 style prompts (cell 49, verbatim), seed 0  -> 116 generations
  exp3: 29 images x test_prompt   (cells 62-63, verbatim), seed 0 -> 29 generations

Per generation (identical to the notebook except for the fixed seed):
  original  = open(file).convert("RGB").resize((512,512))
  cond      = depth_estimator(original)["depth"].resize((512,512))           # 8-bit, min-max normalised
  generated = pipe(prompt, negative_prompt=NEG, image=cond, num_inference_steps=20, guidance_scale=7.5,
                   generator=torch.Generator("cpu").manual_seed(seed)).images[0]
  score     = pearsonr(depth(original).flatten(), depth(generated).flatten())   # all 262,144 pixels
The script resumes: rows already in the CSV (filename, condition, seed) are skipped.
"""
from __future__ import annotations

import argparse
import csv
import time
import traceback

import numpy as np
import torch
from PIL import Image
from scipy.stats import pearsonr

from common import (GUIDANCE, NEG, OUTPUTS, STD_CONVENTION, STEPS, STYLES, TEST_PROMPT, check_manifest_current,
                    env_info, in_original_25, list_images, load_room, now, write_json)
from download_models import REVISIONS
from models import depth_array, load_controlnet_pipe, load_depth_estimator

FIELDS = ["filename", "in_original_25", "condition", "prompt", "seed", "corr_da", "nsfw_flag",
          "gen_seconds", "score_seconds", "gpu_temp_c_before", "image_path", "timestamp"]

# Thermal safeguard (does not affect outputs): pause at >= PAUSE_C until <= RESUME_C; abort after MAX_WAIT_S.
PAUSE_C, RESUME_C, MAX_WAIT_S = 90, 80, 900


class ThermalAbort(RuntimeError):
    pass


def gpu_temp() -> int | None:
    import subprocess
    try:
        out = subprocess.run(["nvidia-smi", "--query-gpu=temperature.gpu", "--format=csv,noheader,nounits"],
                             capture_output=True, text=True, timeout=10).stdout.strip()
        return int(out.splitlines()[0])
    except Exception:  # noqa: BLE001
        return None


def thermal_guard(info: dict) -> int | None:
    t = gpu_temp()
    if t is None or t < PAUSE_C:
        return t
    start = time.perf_counter()
    print(f"THERMAL PAUSE at {t} C", flush=True)
    info.setdefault("thermal_pauses", []).append({"at": now(), "temp_c": t})
    while t is not None and t > RESUME_C:
        if time.perf_counter() - start > MAX_WAIT_S:
            raise ThermalAbort(f"GPU stayed above {RESUME_C} C for {MAX_WAIT_S}s (last {t} C)")
        time.sleep(15)
        t = gpu_temp()
    info["thermal_pauses"][-1]["resumed_at"] = now()
    info["thermal_pauses"][-1]["paused_seconds"] = round(time.perf_counter() - start, 1)
    print(f"THERMAL RESUME at {t} C", flush=True)
    return t


def conditions_for(exp: str) -> dict[str, str]:
    if exp == "exp2":
        return dict(STYLES)
    if exp == "exp3":
        return {"test_prompt": TEST_PROMPT}
    raise ValueError(exp)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--exp", choices=["exp2", "exp3"], required=True)
    ap.add_argument("--limit", type=int, default=None, help="pilot: first N images of a fixed pilot order")
    ap.add_argument("--seeds", type=int, nargs="+", default=[0])
    ap.add_argument("--out", default=None)
    args = ap.parse_args()

    all_files = list_images()
    if args.limit:
        # Pilot: spread over room types and include dark additions (fixed, documented choice)
        pilot = ["bedroom_01.jpg", "dining_room_01.jpg", "living_room_01.jpg", "living_room_11.jpg", "bedroom_10.jpg"]
        files = pilot[: args.limit]
    else:
        files = all_files
    default_dir = {"exp2": "exp2_styles", "exp3": "exp3_size_lighting"}[args.exp]
    out = OUTPUTS / (args.out or (f"pilot_{default_dir}" if args.limit else default_dir))
    (out / "images").mkdir(parents=True, exist_ok=True)
    (out / "depth_inputs").mkdir(exist_ok=True)
    (out / "depth_outputs").mkdir(exist_ok=True)
    csv_path = out / "depth_corr.csv"
    done = set()
    if csv_path.exists():
        with open(csv_path, newline="", encoding="utf-8") as f:
            for r in csv.DictReader(f):
                done.add((r["filename"], r["condition"], int(r["seed"])))
    conds = conditions_for(args.exp)

    info = {"experiment": {"exp2": "EXP-2 structure preservation by style",
                           "exp3": "EXP-3 generations for room size / lighting"}[args.exp],
            "started": now(), "status": "running", "pilot": bool(args.limit),
            "notebook_cells": {"exp2": "2,3 (models), 49 (protocol)", "exp3": "2,3 (models), 62-63 (protocol)"}[args.exp],
            "model_revisions": REVISIONS, "conditions": conds, "negative_prompt": NEG, "steps": STEPS,
            "guidance_scale": GUIDANCE, "controlnet_conditioning_scale": 1.0, "scheduler": "UniPCMultistepScheduler",
            "dtype": "float16 (weights cast from full-precision safetensors at load)",
            "memory_options": ["enable_model_cpu_offload", "enable_attention_slicing"], "safety_checker": "enabled",
            "seeds": args.seeds, "seed_mechanism": "torch.Generator('cpu').manual_seed(seed) per generation",
            "preprocessing": "PIL open -> RGB -> resize((512,512)) default resample (aspect ratio not preserved)",
            "depth_scoring": "transformers depth-estimation pipeline (Depth Anything base, fp32, CUDA) 'depth' output: "
                             "8-bit min-max normalised; Pearson over all 512x512 pixels; same model for conditioning and scoring",
            "std_convention": STD_CONVENTION, "files": files, "manifest_sha256": check_manifest_current(),
            "env": env_info(), "errors": [], "resumed_rows_skipped": len(done)}
    write_json(out / "run_info.json", info)

    t_load = time.perf_counter()
    depth_estimator = load_depth_estimator()
    pipe = load_controlnet_pipe()
    info["model_load_seconds"] = time.perf_counter() - t_load
    torch.cuda.reset_peak_memory_stats()

    new_file = not csv_path.exists()
    fcsv = open(csv_path, "a", newline="", encoding="utf-8")
    w = csv.DictWriter(fcsv, fieldnames=FIELDS)
    if new_file:
        w.writeheader()
    t_run = time.perf_counter()
    n_new = 0
    aborted = None
    for fn in files:
        if aborted:
            break
        original = load_room(fn)
        orig_depth = None
        for cname, prompt in conds.items():
            for seed in args.seeds:
                if (fn, cname, seed) in done or aborted:
                    continue
                try:
                    temp_before = thermal_guard(info)
                except ThermalAbort as e:
                    aborted = str(e)
                    info["errors"].append({"thermal_abort": aborted, "at_file": fn})
                    print("THERMAL ABORT:", aborted, flush=True)
                    break
                try:
                    t0 = time.perf_counter()
                    if orig_depth is None:
                        orig_depth = depth_array(depth_estimator, original)
                        Image.fromarray(orig_depth).save(out / "depth_inputs" / f"{fn[:-4]}.png")
                    cond = Image.fromarray(orig_depth)  # identical to depth_estimator(original)["depth"].resize(512)
                    torch.cuda.synchronize()
                    t1 = time.perf_counter()
                    res = pipe(prompt=prompt, negative_prompt=NEG, image=cond, num_inference_steps=STEPS,
                               guidance_scale=GUIDANCE, generator=torch.Generator("cpu").manual_seed(seed))
                    torch.cuda.synchronize()
                    t2 = time.perf_counter()
                    gen = res.images[0]
                    nsfw = bool(res.nsfw_content_detected[0]) if res.nsfw_content_detected is not None else None
                    img_path = out / "images" / f"{fn[:-4]}_{cname}_s{seed}.png"
                    gen.save(img_path)
                    gen_depth = depth_array(depth_estimator, gen)
                    Image.fromarray(gen_depth).save(out / "depth_outputs" / f"{fn[:-4]}_{cname}_s{seed}.png")
                    corr = float(pearsonr(orig_depth.flatten(), gen_depth.flatten())[0])
                    if not np.isfinite(corr):
                        raise ValueError(f"non-finite correlation {corr}")
                    t3 = time.perf_counter()
                    w.writerow({"filename": fn, "in_original_25": in_original_25(fn), "condition": cname,
                                "prompt": prompt, "seed": seed, "corr_da": corr, "nsfw_flag": nsfw,
                                "gen_seconds": round(t2 - t1, 3),
                                "score_seconds": round((t1 - t0) + (t3 - t2), 3),
                                "gpu_temp_c_before": temp_before,
                                "image_path": str(img_path.relative_to(OUTPUTS.parent)), "timestamp": now()})
                    fcsv.flush()
                    n_new += 1
                    print(f"{fn} | {cname} | s{seed} | corr {corr:.4f} | gen {t2 - t1:.1f}s | nsfw {nsfw}", flush=True)
                except Exception:  # noqa: BLE001
                    info["errors"].append({"filename": fn, "condition": cname, "seed": seed,
                                           "traceback": traceback.format_exc()})
                    print("ERROR", fn, cname, seed, flush=True)
    fcsv.close()
    info["run_seconds"] = time.perf_counter() - t_run
    info["new_rows"] = n_new
    info["peak_cuda_mem_allocated_gib"] = torch.cuda.max_memory_allocated() / 2**30
    info["peak_cuda_mem_reserved_gib"] = torch.cuda.max_memory_reserved() / 2**30

    with open(csv_path, newline="", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    expected = len(files) * len(conds) * len(args.seeds)
    complete = len(rows) == expected and not info["errors"]
    info["rows_total"] = len(rows)
    info["expected_rows"] = expected
    info["status"] = ("complete" if complete else "INCOMPLETE") + (" (pilot, not final)" if args.limit else "")
    info["finished"] = now()
    write_json(out / "run_info.json", info)
    print(f"{info['status']}: {len(rows)}/{expected} rows; new {n_new} in {info['run_seconds']:.1f}s; "
          f"peak alloc {info['peak_cuda_mem_allocated_gib']:.2f} GiB, reserved {info['peak_cuda_mem_reserved_gib']:.2f} GiB")


if __name__ == "__main__":
    main()
