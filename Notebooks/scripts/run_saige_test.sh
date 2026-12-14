
#!/bin/bash
set -euo pipefail

for path in \
    "$INPUT_BED" \
    "$INPUT_BIM" \
    "$INPUT_FAM" \
    "$INPUT_NULL_RDA" \
    "$INPUT_NULL_VARRAT"
do
    [[ -s "$path" ]] || {
        echo "Missing or empty input: $path" >&2
        exit 1
    }
done

step2_SPAtests.R \
    --bedFile="$INPUT_BED" \
    --bimFile="$INPUT_BIM" \
    --famFile="$INPUT_FAM" \
    --AlleleOrder=alt-first \
    --chrom="$CHR" \
    --is_imputed_data=FALSE \
    --GMMATmodelFile="$INPUT_NULL_RDA" \
    --varianceRatioFile="$INPUT_NULL_VARRAT" \
    --is_Firth_beta="$BINARY_TRAIT" \
    --pCutoffforFirth=0.05 \
    --minMAF=0 \
    --minMAC="$MIN_MAC" \
    --maxMissing="$MAX_MISSING" \
    --is_output_moreDetails="$BINARY_TRAIT" \
    --SAIGEOutputFile="$OUTPUT_FILE" \
    --is_overwrite_output=TRUE \
    --LOCO=TRUE 2>&1 | tee "$OUTPUT_LOG"

[[ -s "$OUTPUT_FILE" ]] || {
    echo "SAIGE result is missing or empty" >&2
    exit 1
}

[[ -f "${OUTPUT_FILE}.index" ]] || {
    echo "SAIGE progress index is missing" >&2
    exit 1
}

if [[ "${OUTPUT_FILE}.index" != "$OUTPUT_FILE_INDEX" ]]; then
    cp "${OUTPUT_FILE}.index" "$OUTPUT_FILE_INDEX"
fi

[[ -f "$OUTPUT_FILE_INDEX" ]] || {
    echo "Declared progress-index output is missing" >&2
    exit 1
}

[[ -s "$OUTPUT_LOG" ]] || {
    echo "SAIGE log is missing or empty" >&2
    exit 1
}

printf 'complete\n' > "$OUTPUT_DONE"

