import os
import csv
import re

# -----------------------
# CONFIG
# -----------------------
CSV_FILE = "../Data/verbs_with_opp_wx.csv"
INPUT_DIR = "../Data/converted_sentences"
OUTPUT_DIR = "negated_files"
os.makedirs(OUTPUT_DIR, exist_ok=True)

# -----------------------
# LOAD CSV INTO DICT
# -----------------------
# key: 4th column, value: last column (opposite)
csv_dict = {}
with open(CSV_FILE, newline='', encoding='utf-8') as f:
    reader = csv.reader(f)
    for row in reader:
        if len(row) >= 4:
            key = row[3].strip()
            value = row[-1].strip()
            csv_dict[key] = value
print(len(csv_dict))

# -----------------------
# GET FILE LIST (natural sort)
# -----------------------
files = [f for f in os.listdir(INPUT_DIR) if f.startswith("sentence_") and f.endswith(".txt")]
# files.sort(key=lambda x: int(re.findall(r'\d+', x)[0]))  # natural numeric sort

total_files = len(files)
updated_count = 0

# -----------------------
# PROCESS FILES
# -----------------------
for idx, filename in enumerate(files, 1):
    input_path = os.path.join(INPUT_DIR, filename)
    output_path = os.path.join(OUTPUT_DIR, filename.replace(".txt", "_negated.txt"))

    vm_updated = False
    skip_file = False
    output_lines = []

    with open(input_path, encoding='utf-8') as f:
        for line in f:
            if "\tVM\t" in line:
                # Extract af field
                match = re.search(r"<fs af='([^']+)'", line)
                if not match:
                    output_lines.append(line)
                    print("no VM")
                    continue

                af_field = match.group(1)
                last_elem = af_field.split(",")[-1].strip()

                opp = csv_dict.get(last_elem)
                if not opp:
                    print(f"No opposite found for '{last_elem}' in {filename}. Skipping file.")
                    skip_file = True
                    break

                # Replace last two fields with the opposite
                af_parts = af_field.split(",")
                af_parts[-2] = opp
                af_parts[-1] = opp
                new_af = ",".join(af_parts)

                # Replace in the line
                new_line = re.sub(r"<fs af='[^']+'", f"<fs af='{new_af}'", line)
                output_lines.append(new_line)
                vm_updated = True
            else:
                output_lines.append(line)

    if not skip_file and vm_updated:
        with open(output_path, "w", encoding='utf-8') as out_f:
            out_f.writelines(output_lines)
        updated_count += 1

    print(f"Processing file {idx} of {total_files}: {filename}")

# -----------------------
# SUMMARY
# -----------------------
print("-" * 40)
print("Processing complete!")
print(f"Total files processed: {total_files}")
print(f"Files successfully updated and saved: {updated_count}")
print(f"Updated files are in the folder: {OUTPUT_DIR}")
