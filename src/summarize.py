"""Aggregate EXP-2 and EXP-3 per-image CSVs. Refuses to summarise incomplete runs unless --allow-incomplete.

Subgroup metric (EXP-3): each image contributes exactly one score (seed 0, test_prompt); a group's mean/std are
taken over the images carrying that label. Std is reported as sample std (ddof=1) and population std (ddof=0).
Canonical-29 and original-25 summaries are written to separate files.
"""
from __future__ import annotations

import argparse
import csv
import json

import pandas as pd

from common import LABELS_CSV, OUTPUTS, STD_CONVENTION, now, write_json

PAPER = {
    "exp2_overall_original25": {"mean": 0.9707, "std": 0.0237, "n": 100},
    "exp2_per_style_original25": {"scandinavian": 0.9758, "luxury": 0.9739, "bohemian": 0.9688, "industrial": 0.9642},
    "exp3_size_original_labels": {"Small": (0.9652, 9), "Medium": (0.9853, 7), "Large": (0.9637, 9)},
    "exp3_lighting_original_labels": {"Bright": (0.9755, 11), "Normal": (0.9811, 10), "Dim": (0.9658, 4)},
}


def agg(df: pd.DataFrame, by: str | None) -> pd.DataFrame:
    g = df.groupby(by)["corr_da"] if by else df.assign(_all="all").groupby("_all")["corr_da"]
    t = g.agg(n="count", mean="mean", std_ddof1=lambda s: s.std(ddof=1), std_ddof0=lambda s: s.std(ddof=0),
              min="min", max="max").reset_index()
    return t


def load(dirname: str, allow_incomplete: bool) -> pd.DataFrame:
    d = OUTPUTS / dirname
    info = json.load(open(d / "run_info.json", encoding="utf-8"))
    if not info["status"].startswith("complete") and not allow_incomplete:
        raise SystemExit(f"{dirname}: run status is {info['status']!r}; refusing to summarise")
    df = pd.read_csv(d / "depth_corr.csv")
    df["in_original_25"] = df["in_original_25"].astype(str) == "True"
    return df


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--exp", choices=["exp2", "exp3"], required=True)
    ap.add_argument("--dir", default=None)
    ap.add_argument("--allow-incomplete", action="store_true")
    args = ap.parse_args()
    dirname = args.dir or {"exp2": "exp2_styles", "exp3": "exp3_size_lighting"}[args.exp]
    df = load(dirname, args.allow_incomplete)
    out = OUTPUTS / dirname
    meta = {"created": now(), "std_convention": STD_CONVENTION, "source_csv": str(out / "depth_corr.csv"),
            "nsfw_flagged_rows": df.loc[df["nsfw_flag"].astype(str) == "True",
                                        ["filename", "condition"]].to_dict("records"),
            "paper_reported_for_reference": PAPER}

    for tag, sub in (("canonical29", df), ("original25", df[df["in_original_25"]])):
        if args.exp == "exp2":
            t = pd.concat([agg(sub, None).rename(columns={"_all": "group"}).assign(grouping="overall"),
                           agg(sub, "condition").rename(columns={"condition": "group"}).assign(grouping="style")])
        else:
            lab = pd.read_csv(LABELS_CSV)
            lab["size"] = lab["size"].str.strip().str.capitalize()
            lab["lighting"] = lab["lighting"].str.strip().str.capitalize()
            sub = sub.merge(lab, on="filename", how="left", validate="many_to_one")
            assert sub["size"].notna().all() and sub["lighting"].notna().all(), "missing labels"
            t = pd.concat([agg(sub, None).rename(columns={"_all": "group"}).assign(grouping="overall"),
                           agg(sub, "size").rename(columns={"size": "group"}).assign(grouping="size"),
                           agg(sub, "lighting").rename(columns={"lighting": "group"}).assign(grouping="lighting")])
            sub[["filename", "size", "lighting", "corr_da"]].to_csv(out / f"per_image_{tag}.csv", index=False)
        t = t[["grouping", "group", "n", "mean", "std_ddof1", "std_ddof0", "min", "max"]]
        t.to_csv(out / f"summary_{tag}.csv", index=False, quoting=csv.QUOTE_MINIMAL)
        print(f"\n== {dirname} {tag} ==")
        print(t.round(4).to_string(index=False))
    write_json(out / "summary_meta.json", meta)


if __name__ == "__main__":
    main()
