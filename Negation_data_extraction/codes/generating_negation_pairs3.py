#!/usr/bin/env python3
import csv
from pathlib import Path
from wx_unicode_convertion import convert_text   # import your API function
from tqdm import tqdm

def process_csv(in_csv: Path, out_csv: Path, lang="tel", src="wx", tgt="utf"):
    with in_csv.open("r", encoding="utf-8") as fin, \
         out_csv.open("w", newline="", encoding="utf-8") as fout:

        reader = csv.DictReader(fin)
        fieldnames = ["sent_id", "original", "original_unicode","negated", "negated_unicode" ]
        writer = csv.DictWriter(fout, fieldnames=fieldnames)
        writer.writeheader()

        for row in tqdm(reader, desc="Processing rows"):

            o1, o2 = row["o1"], row["o2"]

            # Convert o1
            res1 = convert_text(o1, src_encoding=src, tgt_encoding=tgt, lang=lang)
            o1_unicode = res1.get("output", o1) if "error" not in res1 else o1

            # Convert o2
            res2 = convert_text(o2, src_encoding=src, tgt_encoding=tgt, lang=lang)
            o2_unicode = res2.get("output", o2) if "error" not in res2 else o2

            writer.writerow({
                "sent_id": row["sent_id"],
                "original": o2,
                "original_unicode": o2_unicode,
                "negated": o1,
                "negated_unicode": o1_unicode,
            })

    print(f"Conversion done. Saved to {out_csv}")

if __name__ == "__main__":
    process_csv(Path("../Data/o1_o2.csv"), Path("negation_pairs.csv"))
