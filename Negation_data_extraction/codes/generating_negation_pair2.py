#!/usr/bin/env python3
"""
Process converted_sentences for IDs in o1.csv and add results as o2 column.
"""

import argparse
import csv
import subprocess
from pathlib import Path
import re
from typing import List, Tuple

PUNCTUATION_TOKENS = {".", "?", "!", ";", ":", ",", "…"}

CHUNKED_RE = re.compile(r"^(\d+\.\d+)\t([^\t]+)\t([A-Z]+)\t")
FLAT_RE    = re.compile(r"^(\d+)\t([^\t]+)\t([A-Z]+)\t")

def run_tel_gen(input_file: Path, perl_script: Path, cwd: Path | None = None, timeout: int = 180) -> str:
    if cwd is None:
        cwd = perl_script.parent
    cmd = ["perl", str(perl_script), "--path=./", "-i", str(input_file)]
    res = subprocess.run(
        cmd,
        cwd=str(cwd),
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        check=False,
        timeout=timeout,
    )
    if res.returncode != 0:
        err = res.stderr.decode("utf-8", errors="ignore")
        raise RuntimeError(
            f"tel_gen.pl failed for {input_file} (exit {res.returncode}).\n"
            f"stderr (truncated):\n{err[:500]}"
        )
    return res.stdout.decode("utf-8", errors="ignore")

def tokens_from_output(tool_out: str) -> List[Tuple[str, str]]:
    chunked: List[Tuple[str, str]] = []
    flat: List[Tuple[str, str]] = []
    for raw in tool_out.splitlines():
        line = raw.strip()
        if not line:
            continue
        if line == "))" or line.startswith("))"):
            continue
        if re.match(r"^\d+\t\(\(", line):
            continue
        m = CHUNKED_RE.match(line)
        if m:
            tok, pos = m.group(2), m.group(3)
            chunked.append((tok, pos))
            continue
        m = FLAT_RE.match(line)
        if m:
            tok, pos = m.group(2), m.group(3)
            flat.append((tok, pos))
            continue
    return chunked if chunked else flat

def realize_o1(tokens: List[Tuple[str, str]]) -> str:
    out: List[str] = []
    for tok, pos in tokens:
        if tok in PUNCTUATION_TOKENS:
            if out:
                out[-1] = out[-1] + tok
            else:
                out.append(tok)
            continue
        if pos == "PSP" and out:
            out[-1] = out[-1] + tok
            continue
        out.append(tok)
    return " ".join(out)

def process_o2(o1_csv: Path, converted_dir: Path, perl_script: Path, out_csv: Path, cwd: Path | None = None, verbose: bool = True) -> None:
    with o1_csv.open("r", encoding="utf-8") as fh:
        reader = csv.DictReader(fh)
        rows = list(reader)

    for row in rows:
        sid = row["sent_id"]
        in_file = converted_dir / f"sentence_{sid}.txt"
        if not in_file.exists():
            if verbose:
                print(f"[skip] sentence_{sid}.txt not found in {converted_dir}")
            row["o2"] = ""
            continue

        if verbose:
            print(f"Processing sentence {sid} -> {in_file.name}")
            print(f"  Running Perl on: {in_file}")

        try:
            tool_out = run_tel_gen(in_file, perl_script, cwd=cwd)
            # if verbose:
            #     print(f"  Raw Perl output (first 200 chars): {tool_out[:200]!r}")
            toks = tokens_from_output(tool_out)
            # if verbose:
                # print(f"  Tokens extracted: {toks[:10]}{'...' if len(toks) > 10 else ''}")
            o2 = realize_o1(toks) if toks else ""
            # if verbose:
                # print(f"  Realized o2: {o2}")
        except Exception as e:
            # if verbose:
            #     print(f"  ERROR: {e}")
            o2 = ""

        row["o2"] = o2

    # write new CSV
    if verbose:
        print(f"Writing results to {out_csv}")
    with out_csv.open("w", newline="", encoding="utf-8") as fh:
        fieldnames = ["sent_id", "o1", "o2"]
        writer = csv.DictWriter(fh, fieldnames=fieldnames)
        writer.writeheader()
        for row in rows:
            if verbose:
                print(f"Row: {row}")
            writer.writerow(row)

    if verbose:
        print(f"Finished writing updated CSV to {out_csv}")


def main():
    ap = argparse.ArgumentParser(description="Add o2 column from converted_sentences to o1.csv")
    ap.add_argument("--o1-csv", type=Path, required=True, help="Input o1.csv")
    ap.add_argument("--converted-dir", type=Path, required=True, help="Path to converted_sentences folder")
    ap.add_argument("--perl", type=Path, required=True, help="Path to tel_gen.pl")
    ap.add_argument("--cwd", type=Path, default=None, help="Working directory for Perl script")
    ap.add_argument("--out", type=Path, required=False, help="Output CSV path (default: o1_o2.csv in same folder)")
    ap.add_argument("--no-verbose", dest="verbose", action="store_false")
    args = ap.parse_args()

    out_csv = args.out or args.o1_csv.parent / "o1_o2.csv"
    process_o2(args.o1_csv, args.converted_dir, args.perl, out_csv, cwd=args.cwd, verbose=args.verbose)

if __name__ == "__main__":
    main()
