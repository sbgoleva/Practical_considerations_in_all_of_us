# Practical Considerations for Phenomic and Genomic Analyses in the *All of Us* Research Program
This repository accompanies the manuscript *"Practical Considerations for Phenomic and Genomic Analyses in the All of Us Research Program"* and contains code examples demonstrating analytical workflows in the *All of Us* Researcher Workbench. 

## Repository Structure
```
Practical_considerations_in_all_of_us/
├── Notebooks/
│   ├── 00.0_setup_workspace_env.py
│   ├── 00.1_run_summary.py
│   ├── *.ipynb
│   └── scripts/
└── External_files/
    ├── height_prs.tsv
    ├── high-LD-regions-hg38-GRCh38.bed
    ├── zip3_population_density_2014_2023.csv
    └── zip3_year_light_med_heavy_2014_2025.csv
```
### Notebooks
Notebooks are numbered in the order their outputs first appear in the manuscript.
| Notebook | Environment | Description |
|---|---|---|
| `01_data_availability_query_v9.ipynb` | Standard | Generates **Figure 2A** ("Data Availability and Geographic Distribution of *All of Us* Participants" — panel A: data availability in *All of Us* over time) and associated summary numbers used in the manuscript, including the data availability counts shown in **Figure 1** ("Overview of Phenomic and Genomic Analyses Workflow in the *All of Us* Research Program"). |
| `02_geographic_distribution_and_wildfire_smoke_map_v9.ipynb` | Standard | Generates **Figure 2B** ("Data Availability and Geographic Distribution of *All of Us* Participants" — panel B: geographic distribution of participants and linking external wildfire smoke exposure data). |
| `03.1_data_explorer_phenotyping_hypothyroidism_v9.ipynb` | Standard | Data Explorer-generated case-control cohort phenotyping algorithm implementation for primary autoimmune hypothyroidism. Contributes to **Figure 3A** ("Comparison of Data Explorer- and SQL-Based Phenotyping and GWAS Results for Primary Autoimmune Hypothyroidism"). |
| `03.2_sql_phenotyping_hypothyroidism_v9.ipynb` | Standard | User-written SQL case-control cohort phenotyping algorithm implementation for primary autoimmune hypothyroidism. Contributes to **Figure 3A**. |
| `03.3_within_genetic_similarity_group_pcs_v9.ipynb` | Standard | Calculates principal components within each genetic similarity group (variant and sample QC, LD pruning, and FlashPCA2) used as GWAS covariates. The compute-intensive steps are submitted as `dsub` batch jobs from the Standard environment. Contributes to **Figure 3B/C**, **Supplementary Table 4**, and **Supplementary Table 7**. |
| `03.4_gwas_hypothyroidism_v9.ipynb` | Standard | Runs the GWAS for the hypothyroidism phenotype in both Data Explorer and SQL cohorts: association testing within each genetic similarity group with SAIGE, followed by meta-analysis across groups with METAL, and a post hoc Hardy-Weinberg equilibrium (HWE) assessment. Jobs are submitted as `dsub` batch jobs from the Standard environment. Contributes to **Figure 3B/C** and **Supplementary Table 4**. |
| `03.5_plot_cohort_comparison_and_gwas_v9.ipynb` | Standard | Plots Data Explorer and SQL cohort comparisons and GWAS results (i.e., beta comparison scatter plot, Miami plots, identifying top peaks) using gwaslab, and annotates lead SNPs that show HWE deviations. Generates the plots used in **Figure 3B/C** and contributes to **Supplementary Table 4**. |
| `04_srWGS_callset_query_v9.ipynb` | **Dataproc (Spark)** | Generates data used in **Table 2** ("*All of Us* Short-Read Whole Genome Sequencing (srWGS) Callset Comparison") and associated WGS data availability numbers. Also produces the genetic diversity comparison (global GWAS vs. *All of Us*) shown in **Figure 1** ("Overview of Phenomic and Genomic Analyses Workflow in the *All of Us* Research Program") and srWGS numbers referenced in the figure. The *All of Us* percentage in the diversity comparison is the share of srWGS participants not assigned to the EUR-like group in `ancestry_pred_other`, so it includes "remaining individuals". The global GWAS percentage (non-European, GWAS Diversity Monitor) uses different categories, so the two are not directly comparable. |
| `05_pharmacogenomic_data_query_v9.ipynb` | Standard | Generates **Supplementary Table 6** ("Subset of Available *All of Us* Pharmacogenetic Data"). |
| `06.1_prs_height_calculation_v9.ipynb` | **Dataproc (Spark)** | Computes the height polygenic risk score (PRS) with AoUPRS, using the PRS weights in `External_files/height_prs.tsv`, for **Figure 5B** ("Typical Workflow for Height PRS Calculation and Validation using Measured Height in *All of Us* Participants"). |
| `06.2_prs_height_plot_v9.ipynb` | Standard | Generates the PRS plots and regression results for **Figure 5B** and **Supplementary Table 7** (variance in measured height explained by the PRS), using the scores from `06.1_prs_height_calculation_v9.ipynb` and the within-group PCs from `03.3_within_genetic_similarity_group_pcs_v9.ipynb`, so run `03.3` and `06.1` first. |
> **Note:** Notebooks `03.1`–`03.5` together produce **Figure 3**, comparing Data Explorer-based (formerly Cohort Builder) and user-written SQL-based approaches to phenotype hypothyroidism cases and controls and perform downstream GWAS for comparison between the two approaches. Run them in numerical order, because each notebook reads cohort or intermediate files that the earlier ones write to the workspace bucket. The hand-offs between them are:
>
> 1. `03.1` writes the final Data Explorer cohort, including `age_at_last_ehr`, to `<bucket>/hypothyroid_gwas/cohorts/data_explorer.tsv`. `03.2` (cohort overlap) and `03.4` (GWAS) read this file directly. 
> 2. `03.2` writes the SQL cohort to `<bucket>/hypothyroid_gwas/cohorts/manual_sql.tsv`.
> 3. `03.3` uses all CDR participants with srWGS data (excluding flagged and related samples), so it does not depend on the output of `03.1` or `03.2`. It writes within-group PCs to `<bucket>/pca/within_similarity_group_pcs_full_cohort.tsv`.
> 4. `03.4` is run **twice**, once per cohort. As provided, `cohort_file` points to `manual_sql.tsv` and `run_id` is `manual_sql_gwas`. For the second run, change `cohort_file` to `data_explorer.tsv` and set `run_id = "data_explorer_gwas"`. Results are written to `<bucket>/hypothyroid_gwas/<run_id>/`.
> 5. `03.5` reads the two meta-analysis result folders (`manual_sql_gwas` and `data_explorer_gwas`) and plots them. It also reads the per-chromosome HWE results (`<run_id>/hwe/`) from both runs.

**Hardy-Weinberg equilibrium assessment.** To flag associations that could be driven by technical artifacts, `03.4` runs exact HWE tests (PLINK 2 `--hardy`) on the GWAS test genotypes, separately for each genetic similarity group and chromosome, using controls only for binary traits. `03.5` then annotates any lead SNP with HWE *P* < 1 × 10⁻¹⁵ in any group or cohort in `gwas_comparison.csv`. Variants are flagged for review, not removed.

The `scripts/` folder holds the shell scripts that the GWAS notebooks submit to their `dsub` jobs. The notebooks write these files themselves (`%%writefile scripts/...`), so the copies here are for reference:

- `03.3_within_genetic_similarity_group_pcs_v9.ipynb`: `run_variant_prep.sh`, `run_ld_prune.sh`, `merge_pruned_genotypes.sh`, and `run_pca.sh`.
- `03.4_gwas_hypothyroidism_v9.ipynb`: `subset_pruned_genotypes.sh`, `prepare_saige_test_genotypes.sh`, `run_saige_null_model.sh`, `run_saige_test.sh`, `run_metal.sh`, and `calculate_hwe.sh`.
  
### Running the notebooks
**Getting the code into your workspace.** Add this repository to your *All of Us* workspace in the **Apps** tab (**+ Add repository** in the **Git repositories** box) so that it is cloned automatically into your apps and you can manage the source code there (see [Git integrations with cloud apps](https://support.workbench.verily.com/docs/guides/cloud_apps/git_integrations/)). The repository is cloned to `~/repos/` in any app created after it has been added. Run all notebooks from the `Notebooks/` folder of the clone: `~/repos/[specified_repo_name]/Notebooks/`.

**Extra packages.** `06.1` installs `AoUPRS` itself. `03.5` imports `gwaslab` but does not install it, so run `pip install gwaslab` first if it is not already in your environment. Package versions actually used are printed by `00.1_run_summary.py` and reported in Supplementary Table 9.

Each notebook starts and ends with a short shared script, kept in the same folder as the notebooks:

- `00.0_setup_workspace_env.py` — run in the first cell with `%run -i ./00.0_setup_workspace_env.py`. It finds the workspace's Google project, bucket, and CDR automatically (setting `GOOGLE_CLOUD_PROJECT`, `WORKSPACE_BUCKET`, `WORKSPACE_CDR`, and `WORKSPACE_DIR`), sets `ARTIFACT_REGISTRY_DOCKER_REPO` (the *All of Us* Google Artifact Registry remote repository from which the GWAS notebooks pull Docker images; see [Using Docker Images on the Workbench](https://support.researchallofus.org/hc/en-us/articles/21179878475028-Using-Docker-Images-on-the-Workbench)), starts a runtime timer, and prints the CDR release, environment type, Python version, and machine resources. Project and bucket names are not printed. In the Standard environment it also upgrades `google-api-core`, `grpcio`, and `protobuf` if they are too old for the preinstalled Google packages; if it asks you to restart the kernel, restart and run the notebook again. These upgrades are skipped on Dataproc, whose image is pinned differently.
- `00.1_run_summary.py` — run in the last cell with `%run -i ./00.1_run_summary.py`. It prints the CDR release, the Python version, the version of every third-party package the notebook imported, and the total wall-clock runtime.

The values printed by these two scripts (CDR release, environment type, Python version, machine resources, package versions, and runtime) are reported in **Supplementary Table 9** of the manuscript. That table also maps each notebook to the figures and tables it generates and gives its machine configuration, the package versions used, and the estimated cost of running it in an *All of Us* workspace. **Figure 4** is a schematic and has no notebook.

### Computational environment
**CDR version.** All notebooks, including the hypothyroidism notebooks (`03.1`–`03.4`), target **Curated Data Repository (CDR) v9** (C2025Q4R6) and can be run together in a single v9 workspace. Each notebook resolves its dataset from the `WORKSPACE_CDR` environment variable, which the setup script sets from the CDR attached to your workspace. The workspace therefore determines the CDR version, and no dataset or bucket paths need to be edited.

**Cloud environments.** Two kinds of cloud environment are used, as indicated in the **Environment** column above:

- **Standard** — a regular Jupyter cloud environment (single virtual machine). Notebooks that query BigQuery, run Python analyses, or plot results use this, as do the GWAS notebooks (`03.3` and `03.4`), which launch their compute-intensive steps as separate `dsub` batch jobs rather than running them on the notebook machine.
- **Dataproc (Spark)** — a Dataproc cluster is **required** only for the two notebooks that use [Hail](https://hail.is/) to read the srWGS Hail MatrixTable/VariantDataset: `04_srWGS_callset_query_v9.ipynb` and `06.1_prs_height_calculation_v9.ipynb`. Hail cannot run in the standard environment. When you create the Dataproc environment, select Hail under the software to install. We used Spark 3.5.3 and Hail 0.2.135.

The remaining notebooks do not need a Dataproc cluster and were run in the Standard environment, which is typically less expensive and consistent with *All of Us* guidance to use Dataproc only when a Spark-based tool such as Hail is needed. We therefore recommend creating a Dataproc cluster only for the two Hail-based notebooks.

**Region for batch jobs.** The GWAS notebooks (`03.3` and `03.4`) launch their `dsub` jobs through the [Google Batch API](https://cloud.google.com/batch) in the `us-central1` region as recommended by *All of Us* because the CDR bucket and workspace buckets are located in `us-central1`; jobs launched in other regions incur network egress charges. See [Workflows in the All of Us Researcher Workbench: Nextflow and Cromwell](https://support.researchallofus.org/hc/en-us/articles/4811899197076-Workflows-in-the-All-of-Us-Researcher-Workbench-Nextflow-and-Cromwell).

**Paths and outputs.** The persistent disk is mounted at a different location in each environment type: local paths beginning with `/home/jupyter/workspace/` are those of the Standard environment, and paths beginning with `/home/dataproc/workspace/` are those of Dataproc (for example `/home/jupyter/workspace/<bucket>` and `/home/dataproc/workspace/<bucket>`). Apart from this prefix, the paths are identical. The setup script detects the current environment and sets `WORKSPACE_DIR` accordingly, so paths do not need to be edited when you switch environments; if you do hard-code a path, change only the prefix. Notebooks write their outputs (figures and intermediate files) to `WORKSPACE_DIR/data` in your workspace bucket, not to this repository.

**Data policy.** Do not download or commit participant-level data, or outputs containing participant counts of 1–20, in line with the *All of Us* Data and Statistics Dissemination Policy. Notebook 05 masks counts of 20 or fewer as `≤20`; other notebooks do not mask counts, so check their outputs before sharing them. The intermediate file `dataset_zip3.prop_percent.csv` written by notebook 02 may contain small ZIP3-level counts and should stay in your workspace bucket.

### External_files
Contains supporting files required to run certain notebooks. Each file's generation is documented within the notebook that uses it. Notebook 02 reads its two ZIP3 files from `External_files/` (or from the notebook's own folder if you upload them next to it).
| File | Used by | Description |
|---|---|---|
| `height_prs.tsv` | `06.1_prs_height_calculation_v9.ipynb` | Height PRS variant weights (about 40 MB; see below). `06.1` reads it from `External_files/` (or from the notebook's own folder if you upload it next to it) and converts it to the weight table AoUPRS reads |
| `high-LD-regions-hg38-GRCh38.bed` | `03.3_within_genetic_similarity_group_pcs_v9.ipynb` | High-LD regions (GRCh38) excluded before LD pruning and PCA |
| `zip3_population_density_2014_2023.csv` | `02_geographic_distribution_and_wildfire_smoke_map_v9.ipynb` | Population density by 3-digit ZIP code |
| `zip3_year_light_med_heavy_2014_2025.csv` | `02_geographic_distribution_and_wildfire_smoke_map_v9.ipynb` | Wildfire smoke exposure data by 3-digit ZIP code and year |

#### Height PRS weights (`height_prs.tsv`)
- **Source GWAS:** height GWAS summary statistics from Yengo, L. et al. A saturated map of common genetic variants associated with human height. *Nature* **610**, 704–712 (2022), https://doi.org/10.1038/s41586-022-05275-y (n = 2,200,007 individuals from multiple genetic similarity groups; 1,374,455 variants).
- **Derivation method:** SBayesRC (Zheng, Z. et al. *Nat. Genet.* **56**, 767–777 (2024), https://doi.org/10.1038/s41588-024-01704-y), run with the UK Biobank HapMap3 European LD reference panel and baseline 2.2 functional annotations.
- **Genome build:** GRCh38.
- **Format:** tab-separated, with columns `chr`, `bp`, `effect_allele`, `noneffect_allele`, and `weight`.
- **Variants:** the file has 1,154,522 rows with SBayesRC weights. Of these, 1,047,905 have a chromosome and position and are passed to AoUPRS; `06.1` drops the remaining 106,617.

## Maintenance and versioning
The notebooks in this repository were run against CDR v9 (C2025Q4R6), and the tagged release cited in the manuscript is archived on Zenodo. When new CDR versions are released, required changes to the notebooks will be tracked through [GitHub Issues](https://github.com/sbgoleva/Practical_considerations_in_all_of_us/issues). If a notebook fails or gives different results on a newer CDR, please open an issue and include the CDR version and environment type.

### Terminology: genetic similarity groups
In the manuscript and in the notebook comments, we refer to participants' genetic groupings as **genetic similarity groups**, following the National Academies of Sciences, Engineering, and Medicine (NASEM) recommendations on population descriptors in genetics research. These groups describe a participant's genetic similarity to reference samples. They are not race, ethnicity, geographic origin, or discrete biological groups, and self-identified race and ethnicity (survey-reported social categories) are a separate descriptor that is not used for the genetic analyses in this repository.

*All of Us* documentation and data files use the term "genetic ancestry" for the same thing (for example, the "ancestry prediction" auxiliary file, "genetic ancestry groups," and the `ancestry_preds.tsv` file). Some variable, field, and file names in the notebooks therefore keep this nomenclature (for example, `ancestry_pred`, `ancestry_pred_other`, `ancestry_preds.tsv`, and variables such as `ancestry_path` and `run_ancestry_filter`) so that they match the *All of Us* data. In this repository, "ancestry" in a field or variable name and "genetic similarity group" in a comment or description refer to the same grouping.

**How the groups are defined.** Within the "ancestry prediction" auxiliary file, *All of Us* provides the output of a random forest classifier trained on the first 16 principal components of Human Genome Diversity Project (HGDP) and 1000 Genomes reference samples (n = 3,942). The classifier yields a probability of similarity to each of six reference groups: AFR-like (African), AMR-like (Americas), EAS-like (East Asian), EUR-like (European), MID-like (Middle Eastern), and SAS-like (South Asian). The notebooks abbreviate these as AFR, AMR, EAS, EUR, MID, and SAS (or EUR-like, AFR-like, and so on in the manuscript text).

- `ancestry_pred` assigns every participant to the most similar of the six groups. **Ancestry_pred is the field used in our genetic analyses to determine genetic similarity groups**, because it retains all participants. The groups still include admixed individuals and individuals with intermediate similarity.
- `ancestry_pred_other` additionally labels participants as "remaining individuals" when no group's probability exceeds 0.75 (7.5% of srWGS participants in CDR v9).

For the full description, see the "Population substructure" section of the manuscript and the Supplementary Note.

## License
GPL-3.0
