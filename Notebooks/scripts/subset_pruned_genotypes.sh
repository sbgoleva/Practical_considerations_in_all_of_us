
#!/bin/bash
set -euo pipefail

out_base="${OUTPUT_BED%.bed}"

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
    --indiv-sort none \
    --memory "$MEMORY" \
    --threads "$nthread" \
    --make-bed \
    --out "$out_base"

echo "Finished writing cohort-specific pruned genotypes to ${out_base}.bed"
