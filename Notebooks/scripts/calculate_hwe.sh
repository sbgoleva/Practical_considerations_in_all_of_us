#!/bin/bash
set -euo pipefail

out_base="${OUTPUT_HWE%.hardy}"

nthread=$(python -c 'import os; print(len(os.sched_getaffinity(0)))')
echo "Running with $nthread threads"

for path in "$INPUT_BED" "$INPUT_BIM" "$INPUT_FAM" "$KEEP_SAMPLES"; do
    [[ -s "$path" ]] || {
        echo "Missing or empty input: $path" >&2
        exit 1
    }
done

plink2 \
    --bed "$INPUT_BED" \
    --bim "$INPUT_BIM" \
    --fam "$INPUT_FAM" \
    --keep "$KEEP_SAMPLES" \
    --hardy cols=chrom,pos,ax,gcounts,hetfreq,p \
    --memory "$MEMORY" \
    --threads "$nthread" \
    --out "$out_base"

[[ -s "$OUTPUT_HWE" ]] || {
    echo "Missing or empty HWE output: $OUTPUT_HWE" >&2
    exit 1
}

echo "Finished writing HWE results to ${out_base}.hardy"
