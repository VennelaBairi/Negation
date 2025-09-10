import pandas as pd

# Load CSV
df = pd.read_csv("../Data/verbs_with_opp_wx.csv")

# 1. Number of neg rows
num_neg = (df['label'] == 'neg').sum()

# 2. Number of nonneg rows where last 3 cols are NOT empty
nonneg_rows = df[df['label'] == 'nonneg']
num_nonneg_filled = nonneg_rows[['opp_word', 'opp_suffix_utf', 'opp_suffix_wx']].notna().all(axis=1).sum()

print("Number of neg rows:", num_neg)
print("Number of nonneg rows with last 3 columns filled:", num_nonneg_filled)
