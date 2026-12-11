import os
import glob
import pandas as pd
import numpy as np

H4_DIR = "/Users/pete/Library/CloudStorage/Dropbox-UTHSCGGI/K P/Gateway_to_Hao/hic2/phase-h4"
H5_DIR = "/Users/pete/Library/CloudStorage/Dropbox-UTHSCGGI/K P/Gateway_to_Hao/hic2/phase-h5"
SAMPLES = ["607", "DA21A", "DBA9A", "DA68A", "D765A", "592BB", "DA08A", "A2DB", "74AA", "DE8BA"]

print("=== Phase H4 (Compartment) Summary ===")
h4_summary = []
for sample in SAMPLES:
    vecs_file = os.path.join(H4_DIR, f"{sample}_compartment.cis.vecs.tsv")
    saddle_npz = os.path.join(H4_DIR, f"{sample}_saddle.saddledump.npz")
    
    if not os.path.exists(vecs_file) or not os.path.exists(saddle_npz):
        continue
        
    # Compartment A/B ratio
    df_vecs = pd.read_csv(vecs_file, sep="\t")
    total_bins = df_vecs["E1"].notna().sum()
    comp_a = (df_vecs["E1"] > 0).sum()
    comp_b = (df_vecs["E1"] < 0).sum()
    
    # Saddle strength (A-A / B-B vs A-B)
    data = np.load(saddle_npz)
    S = data["saddledata"]
    # Usually 50 bins. A-A is bottom right, B-B is top left (or vice versa depending on E1 sorting, usually top-left is B-B, bottom-right is A-A)
    # Just a simple corner sum proxy for strength
    n = min(S.shape)
    if n >= 10:
        c = n // 5
        BB = np.nanmean(S[1:c+1, 1:c+1])
        AA = np.nanmean(S[-c-1:-1, -c-1:-1])
        AB = np.nanmean(S[1:c+1, -c-1:-1])
        BA = np.nanmean(S[-c-1:-1, 1:c+1])
        strength = (AA + BB) / (AB + BA + 1e-9)
    else:
        strength = np.nan

    h4_summary.append({
        "Sample": sample,
        "Total_Valid_Bins": total_bins,
        "Comp_A_%": round(comp_a / total_bins * 100, 1) if total_bins else 0,
        "Comp_B_%": round(comp_b / total_bins * 100, 1) if total_bins else 0,
        "Saddle_Strength": round(strength, 2)
    })

df_h4 = pd.DataFrame(h4_summary)
print(df_h4.to_markdown(index=False))

print("\n=== Phase H5 (Insulation/TAD) Summary ===")
h5_summary = []
for sample in SAMPLES:
    ins_100k = os.path.join(H5_DIR, f"{sample}_insulation_100kb.tsv")
    ins_250k = os.path.join(H5_DIR, f"{sample}_insulation_250kb.tsv")
    
    res = {"Sample": sample}
    
    if os.path.exists(ins_100k):
        df = pd.read_csv(ins_100k, sep="\t")
        boundary_cols = [c for c in df.columns if "is_boundary" in c]
        for col in boundary_cols:
            res[f"100kb_{col.replace('is_boundary_','w')}"] = df[col].sum()
            
    if os.path.exists(ins_250k):
        df = pd.read_csv(ins_250k, sep="\t")
        boundary_cols = [c for c in df.columns if "is_boundary" in c]
        for col in boundary_cols:
            res[f"250kb_{col.replace('is_boundary_','w')}"] = df[col].sum()
            
    h5_summary.append(res)

df_h5 = pd.DataFrame(h5_summary)
print(df_h5.to_markdown(index=False))

