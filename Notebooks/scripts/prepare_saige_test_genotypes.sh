#!/bin/bash
set -euo pipefail

out_base="${OUTPUT_BED%.bed}"
run_log="prepare_saige_test_genotypes.log"
nthread=$(python -c 'import os; print(len(os.sched_getaffinity(0)))')

for path in "$INPUT_PGEN" "$INPUT_PVAR" "$INPUT_PSAM" "$KEEP_SAMPLES"; do
    [[ -s "$path" ]] || {
        echo "Missing or empty input: $path" >&2
        exit 1
    }
done

plink2 \
    --pgen "$INPUT_PGEN" \
    --pvar "$INPUT_PVAR" \
    --psam "$INPUT_PSAM" \
    --keep "$KEEP_SAMPLES" \
    --var-filter \
    --min-alleles 2 \
    --max-alleles 2 \
    --snps-only just-acgt \
    --geno "$MAX_MISSING" \
    --mac "$MIN_MAC" \
    --nonfounders \
    --indiv-sort none \
    --make-bed \
    --memory "$MEMORY" \
    --threads "$nthread" \
    --out "$out_base" 2>&1 | tee "$run_log"

for path in "${out_base}.bed" "${out_base}.bim" "${out_base}.fam"; do
    [[ -s "$path" ]] || {
        echo "Missing or empty PLINK output: $path" >&2
        exit 1
    }
done

awk '
NF != 6 || seen[$2]++ {exit 1}
END {if (NR == 0) exit 1}
' "${out_base}.fam" || {
    echo "Invalid FAM file or duplicate IID" >&2
    exit 1
}

if [[ "${out_base}.bim" != "$OUTPUT_BIM" ]]; then
    cp "${out_base}.bim" "$OUTPUT_BIM"
fi

if [[ "${out_base}.fam" != "$OUTPUT_FAM" ]]; then
    cp "${out_base}.fam" "$OUTPUT_FAM"
fi

for path in "$OUTPUT_BED" "$OUTPUT_BIM" "$OUTPUT_FAM"; do
    [[ -s "$path" ]] || {
        echo "Missing or empty declared output: $path" >&2
        exit 1
    }
done

echo "Prepared $(wc -l < "$OUTPUT_FAM") samples and $(wc -l < "$OUTPUT_BIM") variants" | tee -a "$run_log"

if [[ "$run_log" != "$OUTPUT_LOG" ]]; then
    cp "$run_log" "$OUTPUT_LOG"
fi
