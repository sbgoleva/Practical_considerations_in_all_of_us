#!/bin/bash
set -euo pipefail
in_base="${INPUT_BED%.bed}"
out_base="${OUTPUT_NULL_RDA%.rda}"

step1_fitNULLGLMM.R \
    --plinkFile="${in_base}" \
    --phenoFile="${INPUT_METADATA}" \
    --phenoCol="${TRAIT}" \
    --covarColList="${COVARIATES}" \
    --qCovarColList="${COVARIATES_DISCRETE}" \
    --sampleIDColinphenoFile=person_id \
    --traitType="${TRAIT_TYPE}" \
    --invNormalize="${INV_NORMALIZE}" \
    --nThreads="${THREADS}" \
    --IsOverwriteVarianceRatioFile=TRUE \
    --skipVarianceRatioEstimation=FALSE \
    --outputPrefix="${out_base}" \
    --useSparseGRMtoFitNULL=FALSE \
    --LOCO=TRUE; 
