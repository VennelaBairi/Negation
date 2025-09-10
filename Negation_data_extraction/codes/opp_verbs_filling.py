import pandas as pd

# Load your CSV
df = pd.read_csv("../Data/verbs_with_opp_wx.csv")

# Clean a word string (remove *, split by '/')
def clean_and_split(word):
    if pd.isna(word):
        return []
    return [w.replace("*", "") for w in str(word).split("/")]

# Iterate over neg rows
for _, neg in df[df['label'] == 'neg'].iterrows():
    if pd.isna(neg['opp_word']):
        continue
    
    # Candidate words from neg row
    candidates = clean_and_split(neg['opp_word'])
    
    # Check in nonneg rows
    for idx, nonneg in df[df['label'] == 'nonneg'].iterrows():
        nonneg_tokens = clean_and_split(nonneg['word'])
        
        # If any candidate matches exactly with any token in nonneg word
        if any(cand == token for cand in candidates for token in nonneg_tokens):
            df.at[idx, 'opp_word'] = neg['word']
            df.at[idx, 'opp_suffix_utf'] = neg['suffix_utf']
            df.at[idx, 'opp_suffix_wx'] = neg['suffix_wx']

# Save updated CSV
df.to_csv("../Data/verbs_with_opp_wx.csv", index=False, encoding="utf-8-sig")
