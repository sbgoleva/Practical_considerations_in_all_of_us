
#!/bin/bash
set -euo pipefail

# Use all CPUs assigned to this job
nthread=$(nproc)
echo "Running FlashPCA2 with $nthread threads"


# Validate PLINK inputs
for path in "$INPUT_BED" "$INPUT_BIM" "$INPUT_FAM"; do
    [[ -s "$path" ]] || {
        echo "Missing or empty input: $path" >&2
        exit 1
    }
done

# Require six-column FAM input and unique participant IDs
awk '
    NF != 6 || seen[$2]++ {exit 1}
    END {if (NR == 0) exit 1}
' "$INPUT_FAM" || {
    echo "Invalid FAM file or duplicate participant IDs" >&2
    exit 1
}

echo "Starting FlashPCA2..."

flashpca \
    --bed "$INPUT_BED" \
    --bim "$INPUT_BIM" \
    --fam "$INPUT_FAM" \
    --ndim 30 \
    --numthreads "$nthread" \
    --seed 42 \
    --precision 12 \
    --outpc "$FLASHPCA_OUT" \
    --outval "$EIGENVALUES" \
    --outvec flashpca_eigenvectors_raw.txt \
    --outpve flashpca_pve.txt \
    > "$FLASHPCA_LOG" 2>&1

# FlashPCA2 PCs have:
# FID IID PC1 PC2 ... PC30
#
# Export the same downstream format used by the previous pipeline:
# person_id PC1 PC2 ... PC30
awk '
BEGIN {
    OFS = "\t"
}
NR == 1 {
    if (NF != 32 || $1 != "FID" || $2 != "IID")
        exit 1

    printf "person_id"
    for (i = 1; i <= 30; i++)
        printf "\tPC%d", i
    printf "\n"
    next
}
NF {
    if (NF != 32 || seen[$2]++)
        exit 1

    printf "%s", $2
    for (i = 3; i <= 32; i++)
        printf "\t%s", $i
    printf "\n"
}
' "$FLASHPCA_OUT" > "$EIGENVECTORS"


#Confirmation
expected=$(awk 'END {print NR}' "$INPUT_FAM")
observed=$(awk 'END {print NR-1}' "$EIGENVECTORS")
[[ "$expected" -eq "$observed" ]] || { echo "PCA sample-count mismatch: expected $expected, observed $observed" >&2; exit 1; }
[[ $(awk 'NF {n += NF} END {print n+0}' "$EIGENVALUES") -eq 30 ]] || { echo "Expected 30 eigenvalues" >&2; exit 1; }

echo "Exported 30 PCs for $observed participants" >> "$FLASHPCA_LOG"
