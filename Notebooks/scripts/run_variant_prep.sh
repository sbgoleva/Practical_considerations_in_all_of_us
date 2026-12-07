
#!/bin/bash
set -euo pipefail

out_base=${OUTPUT_PGEN%.pgen}

# Use all CPUs assigned to this job
nthread=$(python -c 'import os; print(len(os.sched_getaffinity(0)))')
echo "Running with $nthread threads"

# Input is a PGEN
in_base=${GENOTYPES_PGEN%.pgen}

echo "Starting participant and variant filtering..."

plink2 \
    --pfile "$in_base" \
    --keep "$SAMPLE_FILE" \
    --min-alleles 2 \
    --max-alleles 2 \
    --snps-only \
    --maf "$MAF" minor \
    --geno "$GENO" \
    --hwe "$HWE" 0 \
    --set-all-var-ids '@_#_$r_$a' \
    --make-pgen \
    --threads "$nthread" \
    --memory 100000 \
    --out "$out_base"

echo "Finished filtering variants and writing ${out_base}.pgen"
