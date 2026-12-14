#!/bin/bash
set -euo pipefail

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

config_file="$workdir/metal_config.txt"
metal_prefix="$workdir/metal_"
run_log="$workdir/metal.log"

mapfile -t study_vars < <(compgen -A variable STUDY_ | sort)

if (( ${#study_vars[@]} < 2 )); then
    echo "At least two ancestry-specific input files are required" >&2
    exit 1
fi

{
    printf 'SCHEME STDERR\n'
    printf 'SEPARATOR TAB\n'
    printf 'GENOMICCONTROL OFF\n'
    printf 'AVERAGEFREQ ON\n'
    printf 'MINMAXFREQ ON\n\n'
    printf 'MARKER MarkerID\n'
    printf 'ALLELE Allele2 Allele1\n'
    printf 'FREQ AF_Allele2\n'
    printf 'EFFECT BETA\n'
    printf 'STDERR SE\n'
    printf 'PVAL p.value\n\n'

    for var in "${study_vars[@]}"; do
        path="${!var}"

        if [[ ! -s "$path" ]]; then
            echo "Missing or empty input for $var: $path" >&2
            exit 1
        fi

        printf 'PROCESS %s\n' "$path"
    done

    printf '\nOUTFILE %s .tbl\n' "$metal_prefix"
    printf 'ANALYZE HETEROGENEITY\n'
    printf 'QUIT\n'
} > "$config_file"

metal "$config_file" 2>&1 | tee "$run_log"

if grep -Eq '## ERROR:|Completed meta-analysis for 0 markers' "$run_log"; then
    cp "$config_file" "$OUTPUT_CONFIG"
    cp "$run_log" "$OUTPUT_LOG"
    echo "METAL reported an analysis error" >&2
    exit 1
fi

result_file="${metal_prefix}1.tbl"
info_file="${result_file}.info"

if [[ ! -s "$result_file" ]]; then
    echo "METAL result is missing or empty: $result_file" >&2
    exit 1
fi

if (( $(wc -l < "$result_file") <= 1 )); then
    echo "METAL result contains no variants" >&2
    exit 1
fi

if [[ ! -s "$info_file" ]]; then
    echo "METAL info file is missing or empty: $info_file" >&2
    exit 1
fi

cp "$result_file" "$OUTPUT_FILE"
cp "$info_file" "$OUTPUT_INFO"
cp "$config_file" "$OUTPUT_CONFIG"
cp "$run_log" "$OUTPUT_LOG"

for path in "$OUTPUT_FILE" "$OUTPUT_INFO" "$OUTPUT_CONFIG" "$OUTPUT_LOG"; do
    if [[ ! -s "$path" ]]; then
        echo "Missing or empty declared output: $path" >&2
        exit 1
    fi
done

printf 'complete\n' > "$OUTPUT_DONE"

printf 'METAL completed using %s ancestry files and produced %s variants\n' \
    "${#study_vars[@]}" \
    "$(( $(wc -l < "$OUTPUT_FILE") - 1 ))" | tee -a "$OUTPUT_LOG"
