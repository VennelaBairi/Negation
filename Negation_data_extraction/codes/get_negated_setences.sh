#!/bin/bash

# Path to your folder with text files
INPUT_DIR="/home/vennela/Desktop/Research/Experiments/Negation_data_extraction/telugu-generator/negated_files"

# Path to your Perl tool
TOOL="/home/vennela/Desktop/Research/Experiments/Negation_data_extraction/telugu-generator/tel_gen.pl"

# Path argument for tel_gen.pl (folder containing API/shakti_tree_api.pl)
TOOL_PATH_ARG="/home/vennela/Desktop/Research/Experiments/Negation_data_extraction/telugu-generator"

# Loop over all matching text files
for file in "$INPUT_DIR"/sentence_*_negated.txt; do
    # Get just the filename without path
    fname=$(basename "$file")
    
    echo "Processing $fname ..."
    
    # Run the Perl tool and let it print directly to terminal
    perl "$TOOL" --path="$TOOL_PATH_ARG" -i "$file"
done

echo "All files processed."
