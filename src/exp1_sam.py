"""EXP-1: SAM ViT-B predicted mask-quality score (notebook cell 51), 29 images x 4 clicks = 116 masks.

The value recorded is SAM's *predicted IoU* output (`scores` from SamPredictor.predict), i.e. the model's own
estimate of mask quality from its unbounded MLP head. It is NOT an IoU against ground truth.
"""
from __future__ import annotations

import argparse
import csv
import time
import traceback

import numpy as np
import torch
from PIL import Image

from common import (OUTPUTS, SAM_CLICKS, STD_CONVENTION, check_manifest_current, env_info, in_original_25,
                    list_images, load_room, now, stats, write_json)
from models import load_sam

PAPER_25 = {"mean": 0.8470, "std": 0.1484, "min": 0.3326, "max": 1.0143, "n": 100}


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=None, help="pilot: first N sorted images only")
    ap.add_argument("--out", default=None)
    args = ap.parse_args()

    files = list_images()[: args.limit] if args.limit else list_images()
    out = OUTPUTS / (args.out or ("pilot_exp1_sam" if args.limit else "exp1_sam"))
    (out / "masks").mkdir(parents=True, exist_ok=True)
    manifest_sha = check_manifest_current()

    info = {"experiment": "EXP-1 SAM predicted mask-quality score", "started": now(), "status": "running",
            "notebook_cells": "11 (load), 51 (protocol)", "model": "SAM ViT-B sam_vit_b_01ec64.pth",
            "clicks_xy_512": SAM_CLICKS, "point_labels": [1], "multimask_output": False,
            "preprocessing": "PIL open -> RGB -> resize((512,512)) default resample", "seed": None,
            "seed_note": "SAM inference is deterministic; no seed is used", "files": files,
            "manifest_sha256": manifest_sha, "std_convention": STD_CONVENTION, "env": env_info(),
            "metric_note": "SamPredictor.predict 'scores' = predicted IoU from iou_prediction_head (MLP, no sigmoid). "
                           "Model self-estimate, unbounded, not ground-truth IoU.", "errors": []}

    t0 = time.perf_counter()
    torch.cuda.reset_peak_memory_stats()
    predictor = load_sam()
    rows = []
    for fn in files:
        try:
            image_np = np.array(load_room(fn))
            predictor.set_image(image_np)
            for ci, (x, y) in enumerate(SAM_CLICKS):
                masks, scores, _ = predictor.predict(point_coords=np.array([[x, y]]), point_labels=np.array([1]),
                                                     multimask_output=False)
                s = float(scores[0])
                Image.fromarray((masks[0] * 255).astype(np.uint8)).save(out / "masks" / f"{fn[:-4]}_click{ci}.png")
                rows.append({"filename": fn, "in_original_25": in_original_25(fn), "click_index": ci,
                             "click_x": x, "click_y": y, "predicted_score": s,
                             "predicted_score_round4": round(s, 4),
                             "mask_area_fraction": float(masks[0].mean())})
        except Exception:  # noqa: BLE001
            info["errors"].append({"filename": fn, "traceback": traceback.format_exc()})
    info["runtime_s_total"] = time.perf_counter() - t0
    info["peak_cuda_mem_allocated_gib"] = torch.cuda.max_memory_allocated() / 2**30
    info["peak_cuda_mem_reserved_gib"] = torch.cuda.max_memory_reserved() / 2**30

    with open(out / "sam_scores.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)

    def summ(sub):
        v = [r["predicted_score"] for r in sub]
        v4 = [r["predicted_score_round4"] for r in sub]
        d = stats(v)
        d["stats_on_round4_values"] = stats(v4)  # the notebook rounded to 4 dp before aggregating
        d["count_gt_1"] = sum(x > 1 for x in v)
        return d

    summary = {"canonical_29": summ(rows),
               "original_25_subset": summ([r for r in rows if r["in_original_25"]]),
               "added_4_only": summ([r for r in rows if not r["in_original_25"]]),
               "paper_reported_original_25": PAPER_25,
               "per_image_mean": {fn: float(np.mean([r["predicted_score"] for r in rows if r["filename"] == fn]))
                                  for fn in files}}
    write_json(out / "summary.json", summary)

    expected = len(files) * len(SAM_CLICKS)
    complete = len(rows) == expected and not info["errors"]
    info["n_masks"] = len(rows)
    info["expected_masks"] = expected
    info["status"] = ("complete" if complete else "INCOMPLETE") + (" (pilot, not final)" if args.limit else "")
    info["finished"] = now()
    write_json(out / "run_info.json", info)
    print(f"{info['status']}: {len(rows)}/{expected} masks, {info['runtime_s_total']:.1f}s, "
          f"peak alloc {info['peak_cuda_mem_allocated_gib']:.2f} GiB")
    for k in ("canonical_29", "original_25_subset"):
        s = summary[k]
        if s["n"]:
            print(k, {kk: (round(vv, 4) if isinstance(vv, float) else vv) for kk, vv in s.items()
                      if kk not in ("stats_on_round4_values",)})


if __name__ == "__main__":
    main()
