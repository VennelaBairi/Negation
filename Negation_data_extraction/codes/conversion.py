import pandas as pd
import os

excel_file = "../Data/10000_sentences.xlsx"
output_dir = "../Data/converted_sentences"
os.makedirs(output_dir, exist_ok=True)

df = pd.read_excel(excel_file, header=None)
df = df.iloc[:, :-1] # dropping the last column


current_sentence_id = None
output_lines = []

for row in df.itertuples(index=False):
    row_values = [str(v).strip() if pd.notna(v) else "" for v in row]

    if row_values[0].startswith("Sentence:"):
        if current_sentence_id is not None:
            filename = os.path.join(output_dir, f"sentence_{current_sentence_id}.txt")
            with open(filename, "w", encoding="utf-8") as f:
                f.write("\n".join(output_lines))
            output_lines = []
        continue

    if row_values[0].startswith("<Sentence id="):
        current_sentence_id = row_values[0].split('"')[1]
        output_lines.append(row_values[0])
        continue

    if row_values[0].startswith("</Sentence>"):
        output_lines.append(row_values[0])
        filename = os.path.join(output_dir, f"sentence_{current_sentence_id}.txt")
        with open(filename, "w", encoding="utf-8") as f:
            f.write("\n".join(output_lines))
        output_lines = []
        current_sentence_id = None
        

    if current_sentence_id is not None:
        token_num, token_text, pos_tag, fs1= row_values[:4]
        output_lines.append(f"{token_num}\t{token_text}\t{pos_tag}\t{fs1}")

print(f"✅ Done. Files saved in: {os.path.abspath(output_dir)}")
