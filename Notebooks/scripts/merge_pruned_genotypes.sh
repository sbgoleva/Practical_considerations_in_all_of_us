
#!/bin/bash
set -euo pipefail

in_dir=$(dirname "$INPUT_CHR1_BED")
out_base="${OUTPUT_BED%.bed}"

merge_lst=merge_input_beds.txt
: > "$merge_lst"
for i in $(seq 1 22); do
    f="${in_dir}/genotypes_chr${i}"
    [[ -f "${f}.bed" ]] || { echo "Missing ${f}.bed" >&2; exit 1; }
    echo "$f" >> "$merge_lst"
done

plink2 \
    --pmerge-list "$merge_lst" bfile \
    --indiv-sort none \
    --delete-pmerge-result \
    --make-bed \
    --out "$out_base"

cp "${out_base}.fam" "$OUTPUT_PED"
