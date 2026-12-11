import pandas as pd
import os

# 파일 경로 설정
base_dir = "/Users/pete/Desktop/playground/hrdp-3d-qtl-prioritization/phase-h6/CP7_Scoring"
input_tsv = os.path.join(base_dir, "tier1_candidates.tsv")
output_xlsx = os.path.join(base_dir, "tier1_top_summary.xlsx")
output_csv = os.path.join(base_dir, "tier1_top_summary.csv")

print(f"Loading {input_tsv} ...")
df = pd.read_csv(input_tsv, sep='\t')

# 핵심 컬럼만 추출 및 재배치하여 보기 좋게 만듦
# (실제 컬럼 이름에 맞게 안전하게 가져오기)
columns_to_keep = [
    'Candidate_Gene', 'Ensembl_ID', 'Final_Score',
    'Ortholog_Support', 'Epigenomic_Overlap_Count',
    'Loop_ID', 'QTL_SNP', 'Trait', 'Distance_to_TSS'
]
# 파일에 존재하는 컬럼만 선택
existing_columns = [col for col in columns_to_keep if col in df.columns]

# 남은 추가 정보들(좌표 등)은 뒤로 빼기
other_columns = [col for col in df.columns if col not in existing_columns]
final_columns = existing_columns + other_columns

df_clean = df[final_columns]

# Score 기준으로 내림차순 정렬
if 'Final_Score' in df_clean.columns:
    df_clean = df_clean.sort_values(by='Final_Score', ascending=False)

# 상위 1,000개만 추출 (엑셀이 너무 무거워지지 않도록)
top_k = 1000
df_top = df_clean.head(top_k)

print(f"Total Tier 1 Candidates: {len(df):,}")
print(f"Exporting Top {top_k} to Excel and CSV ...")

try:
    df_top.to_excel(output_xlsx, index=False, engine='openpyxl')
    print(f"Successfully saved to {output_xlsx}")
except ImportError:
    print("openpyxl module not found. Skipping Excel export.")

df_top.to_csv(output_csv, index=False)
print(f"Successfully saved to {output_csv}")

print("Done! 🎉")
