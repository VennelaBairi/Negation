#!/usr/bin/env python3
"""
Build CSV from tel_gen.pl outputs for negated/converted sentence files.

CSV columns:
c1: sentence_number
c2: o1 (negated tokens joined as a sentence)
c3: o2 (converted tokens joined as a sentence)
"""

import argparse
import csv
import re
import subprocess
from pathlib import Path

NEGATED_DEFAULT = "/home/vennela/Desktop/Research/Experiments/Negation_data_extraction/Data/negated_files"       # e.g., files: sentence_negated_123.txt
CONVERTED_DEFAULT = "/home/vennela/Desktop/Research/Experiments/Negation_data_extraction/Data/converted_sentences"   # e.g., files: sentence_123.txt
OUTPUT_DEFAULT = "/home/vennela/Desktop/Research/Experiments/Negation_data_extraction/Data/tel_tokens.csv"

# Filename patterns (adjust if your names differ)
NEGATED_REGEX = re.compile(r"^sentence_(\d+)_negated\.txt$")
CONVERTED_REGEX = re.compile(r"^sentence_(\d+)\.txt$")

def parse_args():
    ap = argparse.ArgumentParser(description="Extract token sequences from tel_gen.pl outputs into a CSV.")
    ap.add_argument("--negated-dir", default=NEGATED_DEFAULT, help="Folder containing negated sentence files.")
    ap.add_argument("--converted-dir", default=CONVERTED_DEFAULT, help="Folder containing converted sentence files.")
    ap.add_argument("--perl-script", default="/home/vennela/Desktop/Research/Experiments/Negation_data_extraction/telugu-generator/tel_gen.pl", help="Path to tel_gen.pl")
    ap.add_argument("--tool-path-arg", default="/home/vennela/Desktop/Research/Experiments/Negation_data_extraction/telugu-generator/", help="Value for --path passed to tel_gen.pl (resources dir).")
    ap.add_argument("-o", "--out-csv", default=OUTPUT_DEFAULT, help="Output CSV path.")
    ap.add_argument("--perl-bin", default="perl", help="Perl binary (if not on PATH).")
    ap.add_argument("--quiet", action="store_true", help="Less console output.")
    return ap.parse_args()

def list_numbered_files(folder: Path, pattern: re.Pattern):
    """Return dict: {sentence_number:int -> Path} for files in folder matching pattern."""
    mapping = {}
    if not folder.exists():
        return mapping
    for p in folder.iterdir():
        if not p.is_file():
            continue
        m = pattern.match(p.name)
        if m:
            num = int(m.group(1))
            mapping[num] = p
    return mapping

def run_tel_gen(perl_bin: str, tel_gen_path: str, tool_path_arg: str, input_path: Path) -> str:
    """
    Run: perl tel_gen.pl --path=<tool_path_arg> -i <input_path>
    Return stdout (decoded as UTF-8, errors replaced).
    """
    cmd = [perl_bin, tel_gen_path, f"--path={tool_path_arg}", "-i", str(input_path)]
    cp = subprocess.run(cmd, capture_output=True, check=False)
    out = cp.stdout.decode("utf-8", errors="replace")
    err = cp.stderr.decode("utf-8", errors="replace")
    if cp.returncode != 0:
        raise RuntimeError(f"tel_gen.pl failed (rc={cp.returncode}) for {input_path}\nSTDERR:\n{err}\nSTDOUT:\n{out}")
    return out

def tokens_from_tool_output(tool_output: str):
    """
    Extract the token (2nd column) from each non-empty line of tel_gen.pl output.
    Lines look like:
        1\tvAdi\tPRP\t<fs ...>
    We take 'vAdi'. If the first field isn't a number, fall back to the first field.
    """
    toks = []
    for raw in tool_output.splitlines():
        line = raw.strip()
        if not line:
            continue
        parts = line.split()
        if len(parts) == 0:
            continue
        if parts[0].isdigit() and len(parts) >= 2:
            toks.append(parts[1])
        else:
            # safety fallback
            toks.append(parts[0])
    return toks

def main():
    args = parse_args()
    neg_dir = Path(args.negated_dir)
    conv_dir = Path(args.converted_dir)

    neg_map = list_numbered_files(neg_dir, NEGATED_REGEX)
    conv_map = list_numbered_files(conv_dir, CONVERTED_REGEX)

    all_nums = sorted(set(neg_map.keys()) | set(conv_map.keys()))
    if not args.quiet:
        print(f"Found {len(neg_map)} negated files, {len(conv_map)} converted files.")
        print(f"Total unique sentence numbers to process: {len(all_nums)}")

    rows = []
    errors = []
    processed = 0

    for i, num in enumerate(all_nums, 1):
        neg_file = neg_map.get(num)
        conv_file = conv_map.get(num)

        o1 = ""  # negated tokens sentence
        o2 = ""  # converted tokens sentence

        # Negated
        if neg_file:
            try:
                out = run_tel_gen(args.perl_bin, args.perl_script, args.tool_path_arg, neg_file)
                toks = tokens_from_tool_output(out)
                o1 = " ".join(toks)
            except Exception as e:
                errors.append(f"[negated #{num}] {e}")

        # Converted
        if conv_file:
            try:
                out = run_tel_gen(args.perl_bin, args.perl_script, args.tool_path_arg, conv_file)
                toks = tokens_from_tool_output(out)
                o2 = " ".join(toks)
            except Exception as e:
                errors.append(f"[converted #{num}] {e}")

        rows.append((num, o1, o2))
        processed += 1
        if not args.quiet and (i % 100 == 0 or i == len(all_nums)):
            print(f"Processed {i}/{len(all_nums)}")

    # Write CSV
    out_path = Path(args.out_csv)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    with out_path.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["sentence_number", "negated", "converted"])
        for num, o1, o2 in rows:
            w.writerow([num, o1, o2])

    if not args.quiet:
        print("--------------------------------------------------")
        print(f"Done. CSV: {out_path.resolve()}")
        print(f"Rows written: {len(rows)}")
        print(f"Files missing (negated only or converted only): {sum(1 for n in all_nums if (n not in neg_map) or (n not in conv_map))}")
        if errors:
            print(f"\nEncountered {len(errors)} errors. First few:")
            for msg in errors[:10]:
                print(" -", msg)

if __name__ == "__main__":
    main()
