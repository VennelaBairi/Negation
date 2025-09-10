#!/usr/bin/env python3
"""
Batch runner for tel_gen.pl that builds an o1 string per file and writes a CSV.
Now writes rows to CSV on the fly instead of at the end.
"""
from __future__ import annotations

import argparse
import csv
import re
import subprocess
from pathlib import Path
from typing import List, Tuple

PUNCTUATION_TOKENS = {".", "?", "!", ";", ":", ",", "…"}

CHUNKED_RE = re.compile(r"^(\d+\.\d+)\t([^\t]+)\t([A-Z]+)\t")
FLAT_RE    = re.compile(r"^(\d+)\t([^\t]+)\t([A-Z]+)\t")
ID_FROM_NAME = re.compile(r"sentence_(\d+)_negated\.txt$")

def extract_sent_id(path: Path) -> str | None:
    m = ID_FROM_NAME.search(path.name)
    return m.group(1) if m else None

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
            f"tel_gen.pl failed for {input_file} (exit {res.returncode}).\n" \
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

def process_directory(negated_dir: Path, perl_script: Path, out_csv: Path, cwd: Path | None = None, verbose: bool = True) -> None:
    files = sorted(negated_dir.glob("sentence_*_negated.txt"))
    if verbose:
        print(f"Found {len(files)} files in {negated_dir}")

    out_csv.parent.mkdir(parents=True, exist_ok=True)
    with out_csv.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(["sent_id", "o1"])

        for i, f in enumerate(files, start=1):
            sent_id = extract_sent_id(f)
            if not sent_id:
                if verbose:
                    print(f"[skip] {f.name}: could not extract sent_id")
                continue

            if verbose:
                print(f"[{i}/{len(files)}] Processing sentence {sent_id} -> {f.name}")

            try:
                tool_out = run_tel_gen(f, perl_script, cwd=cwd)
            except Exception as e:
                if verbose:
                    print(f"  ERROR: {e}")
                continue

            toks = tokens_from_output(tool_out)
            o1 = realize_o1(toks) if toks else ""
            print(o1)

            writer.writerow([sent_id, o1])

    if verbose:
        print(f"Finished writing CSV to {out_csv}")

def main():
    ap = argparse.ArgumentParser(description="Run tel_gen.pl over a directory and build o1 CSV")
    ap.add_argument("--negated-dir", type=Path, required=False,
                    default=Path("/home/vennela/Desktop/Research/Experiments/Negation_data_extraction/Data/negated_files"))
    ap.add_argument("--perl", type=Path, required=True, help="Path to tel_gen.pl")
    ap.add_argument("--cwd", type=Path, default=None, help="Working directory for the Perl script")
    ap.add_argument("--out", type=Path, default=None, help="Output CSV path")
    ap.add_argument("--verbose", dest="verbose", action="store_false")
    args = ap.parse_args()

    out_csv = args.out or args.negated_dir.parent / "o1.csv"
    process_directory(args.negated_dir, args.perl, out_csv, cwd=args.cwd, verbose=args.verbose)

if __name__ == "__main__":
    main()