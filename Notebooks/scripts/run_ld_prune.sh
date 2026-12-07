
#!/bin/bash
set -euo pipefail

in_base=${INPUT_PGEN%.pgen}
out_base=${OUTPUT_BED%.bed}

nthread=$(python -c 'import os; print(len(os.sched_getaffinity(0)))')
echo "Running with $nthread threads"

memory=$MEMORY
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT
prune_prefix="$workdir/prune_output"

echo "Starting LD pruning..."

plink2 \
    --pfile "$in_base" \
    --exclude bed0 "$EXCLUDE_BED" \
    --indep-pairwise "$WINDOW" "$STEP" "$R2" \
    --memory "$memory" \
    --threads "$nthread" \
    --out "$prune_prefix"

cp "${prune_prefix}.log" "$OUTPUT_PRUNE_LOG"
cp "${prune_prefix}.prune.in" "$OUTPUT_PRUNE_IN"
cp "${prune_prefix}.prune.out" "$OUTPUT_PRUNE_OUT"

echo "Writing LD-pruned BED files..."

plink2 \
    --pfile "$in_base" \
    --exclude bed0 "$EXCLUDE_BED" \
    --extract "${prune_prefix}.prune.in" \
    --make-bed \
    --memory "$memory" \
    --threads "$nthread" \
    --out "$out_base"

echo "Finished LD pruning and writing ${out_base}.bed"
