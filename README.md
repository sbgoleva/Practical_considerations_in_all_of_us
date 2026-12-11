# Practical Considerations for Phenomic and Genomic Analyses in the *All of Us* Research Program
This repository accompanies the manuscript *"Practical Considerations for Phenomic and Genomic Analyses in the All of Us Research Program"* and contains code examples demonstrating analytical workflows in the *All of Us* Researcher Workbench. A tagged release is archived on Zenodo: [version], DOI [DOI].

## Repository Structure
```
Practical_considerations_in_all_of_us/
├── Notebooks/
│   ├── 00.0_setup_workspace_env.py
│   ├── 00.1_run_summary.py
│   ├── *.ipynb
│   └── scripts/
└── External_files/
```
### Notebooks
Notebooks are numbered in the order their outputs first appear in the manuscript.
| Notebook | Environment | Description |
|---|---|---|
| `01_data_availability_query_v9.ipynb` | Standard | Generates **Figure 2A** ("Data Availability and Geographic Distribution of *All of Us* Participants" — panel A: data availability in *All of Us* over time) and associated summary numbers used in the manuscript, including the data availability counts shown in **Figure 1** ("Overview of Phenomic and Genomic Analyses Workflow in the *All of Us* Research Program"). |
| `02_geographic_distribution_and_wildfire_smoke_map_v9.ipynb` | Standard | Generates **Figure 2B** ("Data Availability and Geographic Distribution of *All of Us* Participants" — panel B: geographic distribution of participants and linking external wildfire smoke exposure data). |
| `03.1_data_explorer_phenotyping_hypothyroidism_v9.ipynb` | Standard | Data Explorer-generated case-control cohort phenotyping algorithm implementation for primary autoimmune hypothyroidism. Contributes to **Figure 3** ("Comparison of Data Explorer- and SQL-Based Phenotyping and GWAS Results for Primary Autoimmune Hypothyroidism"). |
| `03.2_sql_phenotyping_hypothyroidism_v9.ipynb` | Standard | User-written SQL case-control cohort phenotyping algorithm implementation for primary autoimmune hypothyroidism. Contributes to **Figure 3**. |
| `03.3_within_ancestry_pcs_v9.ipynb` | Standard | Calculates within-ancestry principal components (variant and sample QC, LD pruning, and FlashPCA2) used as GWAS covariates. The compute-intensive steps are submitted as `dsub` batch jobs from the Standard environment. Contributes to **Figure 3**. |
| `03.4_gwas_hypothyroidism_v9.ipynb` | Standard | Runs the GWAS for the hypothyroidism phenotype in both Data Explorer and SQL cohorts: ancestry-specific association testing with SAIGE, followed by meta-analysis across ancestries with METAL. Jobs are submitted as `dsub` batch jobs from the Standard environment. Contributes to **Figure 3**. |
| `03.4_plot_cohort_comparison_and_gwas_v7.ipynb` | Standard | Plots Data Explorer and SQL cohort comparisons and GWAS results (i.e., beta comparison scatter plot, Manhattan plots, identifying top peaks). Generates the plots used in **Figure 3**. |
| `04_srWGS_callset_query_v9.ipynb` | **Dataproc (Spark)** | Generates data used in **Table 2** ("*All of Us* Short-Read Whole Genome Sequencing (srWGS) Callset Comparison") and associated WGS data availability numbers. Also produces the genetic diversity comparison (global GWAS vs. *All of Us*) shown in **Figure 1** ("Overview of Phenomic and Genomic Analyses Workflow in the *All of Us* Research Program") and srWGS numbers referenced in the figure. |
| `05_pharmacogenomic_data_query_v9.ipynb` | Standard | Generates **Supplementary Table 5** ("Subset of Available *All of Us* Pharmacogenetic Data"). |
| `06.1_prs_height_calculation_v9.ipynb` | **Dataproc (Spark)** | Computes the height polygenic risk score (PRS) used in **Figure 5** ("Typical Workflow for Height PRS Calculation and Validation using Measured Height in *All of Us* Participants"). |
| `06.2_prs_height_plot_v9.ipynb` | Standard | Generates the PRS plots for **Figure 5**, using output from `06.1_prs_height_calculation_v9.ipynb` and `External_files/height_prs.tsv`. |
> **Note:** Notebooks `03.1`–`03.4` together produce **Figure 3**, comparing Data Explorer-based (formerly Cohort Builder) and user-written SQL-based approaches to phenotype hypothyroidism cases and controls and perform downstream GWAS for comparison between the two approaches. Run them in numerical order, because each notebook reads cohort or intermediate files that the earlier ones write to the workspace bucket.

The `scripts/` folder holds the shell scripts that `03.3_within_ancestry_pcs_v9.ipynb` submits to its `dsub` jobs (`run_variant_prep.sh`, `run_ld_prune.sh`, `merge_pruned_genotypes.sh`, `run_pca.sh`). The notebook writes these files itself (`%%writefile scripts/...`), so the copies here are for reference; `03.4_gwas_hypothyroidism_v9.ipynb` likewise writes its own scripts at run time.
### Running the notebooks
Each notebook starts and ends with a short shared script, kept in the same folder as the notebooks:

- `00.0_setup_workspace_env.py` — run in the first cell with `%run -i ./00.0_setup_workspace_env.py`. It finds the workspace's Google project, bucket, and CDR automatically (setting `GOOGLE_CLOUD_PROJECT`, `WORKSPACE_BUCKET`, `WORKSPACE_CDR`, and `WORKSPACE_DIR`), sets `ARTIFACT_REGISTRY_DOCKER_REPO` (the *All of Us* Google Artifact Registry remote repository from which the GWAS notebooks pull Docker images; see [Using Docker Images on the Workbench](https://support.researchallofus.org/hc/en-us/articles/21179878475028-Using-Docker-Images-on-the-Workbench)), starts a runtime timer, and prints the CDR release, environment type, Python version, and machine resources. Project and bucket names are not printed. In the Standard environment it also upgrades `google-api-core`, `grpcio`, and `protobuf` if they are too old for the preinstalled Google packages; if it asks you to restart the kernel, restart and run the notebook again. These upgrades are skipped on Dataproc, whose image is pinned differently.
- `00.1_run_summary.py` — run in the last cell with `%run -i ./00.1_run_summary.py`. It prints the CDR release, the Python version, the version of every third-party package the notebook imported, and the total wall-clock runtime.

The values printed by these two scripts (CDR release, environment type, Python version, machine resources, package versions, and runtime) are the ones reported in **Supplementary Table 8** of the manuscript. That table also maps each notebook to the figures and tables it generates and gives its machine configuration, the package versions used, and the estimated cost of running it in an *All of Us* workspace. **Figure 4** is a schematic and has no notebook.

### Computational environment
**CDR version.** All notebooks, including the hypothyroidism notebooks (`03.1`–`03.4`), target **Curated Data Repository (CDR) v9** and can be run together in a single v9 workspace. Each notebook resolves its dataset from the `WORKSPACE_CDR` environment variable, which the setup script sets from the CDR attached to your workspace. The workspace therefore determines the CDR version, and no dataset or bucket paths need to be edited.

**Cloud environments.** Two kinds of cloud environment are used, as indicated in the **Environment** column above:

- **Standard** — a regular Jupyter cloud environment (single virtual machine). Notebooks that query BigQuery, run Python analyses, or plot results use this, as do the GWAS notebooks (`03.3` and `03.4`), which launch their compute-intensive steps as separate `dsub` batch jobs rather than running them on the notebook machine.
- **Dataproc (Spark)** — a Dataproc cluster is **required** only for the two notebooks that use [Hail](https://hail.is/) to read the srWGS Hail MatrixTable/VariantDataset: `04_srWGS_callset_query_v9.ipynb` and `06.1_prs_height_calculation_v9.ipynb`. Hail cannot run in the standard environment. When you create the Dataproc environment, select Hail under the software to install. We used the default configuration except for a larger master node: master n2-standard-4 (500 GB), two primary n2-standard-4 workers (500 GB each), no secondary workers, Spark 3.5.3, and Hail 0.2.135.

The remaining notebooks do not need a Dataproc cluster and were run in the Standard environment, which is typically less expensive and consistent with *All of Us* guidance to use Dataproc only when a Spark-based tool such as Hail is needed. We therefore recommend creating a Dataproc cluster only for the two Hail-based notebooks.

**Region for batch jobs.** The GWAS notebooks (`03.3` and `03.4`) launch their `dsub` jobs through the [Google Batch API](https://cloud.google.com/batch) in the `us-central1` region. We suggest using `us-central1` when launching Google Batch API jobs because the *All of Us* CDR bucket and workspace buckets are located in `us-central1`; jobs launched in other regions incur network egress charges. See [Workflows in the All of Us Researcher Workbench: Nextflow and Cromwell](https://support.researchallofus.org/hc/en-us/articles/4811899197076-Workflows-in-the-All-of-Us-Researcher-Workbench-Nextflow-and-Cromwell).

**Paths and outputs.** The persistent disk is mounted at a different location in each environment type: local paths beginning with `/home/jupyter/workspace/` are those of the Standard environment, and paths beginning with `/home/dataproc/workspace/` are those of Dataproc (for example `/home/jupyter/workspace/<bucket>` and `/home/dataproc/workspace/<bucket>`). Apart from this prefix, the paths are identical. The setup script detects the current environment and sets `WORKSPACE_DIR` accordingly, so paths do not need to be edited when you switch environments; if you do hard-code a path, change only the prefix. Notebooks write their outputs (figures and intermediate files) to `WORKSPACE_DIR/data` in your workspace bucket, not to this repository.

**Data policy.** Do not download or commit participant-level data, or outputs containing participant counts of 1–20, in line with the *All of Us* Data and Statistics Dissemination Policy. Notebook 05 masks counts of 20 or fewer as `≤20`, and the intermediate file `dataset_zip3.prop_percent.csv` written by notebook 02 may contain small ZIP3-level counts and should stay in your workspace bucket.

### External_files
Contains supporting files required to run certain notebooks. Each file's generation is documented within the notebook that uses it. Notebook 02 reads its two ZIP3 files from `External_files/` (or from the notebook's own folder if you upload them next to it).
| File | Used by | Description |
|---|---|---|
| `height_prs.tsv` | `06.2_prs_height_plot_v9.ipynb` | Height PRS scores used for the PRS plotting script |
| `zip3_population_density_2014_2023.csv` | `02_geographic_distribution_and_wildfire_smoke_map_v9.ipynb` | Population density by 3-digit ZIP code |
| `zip3_year_light_med_heavy_2014_2025.csv` | `02_geographic_distribution_and_wildfire_smoke_map_v9.ipynb` | Wildfire smoke exposure data by 3-digit ZIP code and year |

## Maintenance and versioning
The notebooks in this repository were run against CDR v9, and the tagged release cited in the manuscript is archived on Zenodo (see the top of this page for the DOI). When new CDR versions are released, required changes to the notebooks will be tracked through [GitHub Issues](https://github.com/sbgoleva/Practical_considerations_in_all_of_us/issues). If a notebook fails or gives different results on a newer CDR, please open an issue and include the CDR version and environment type.

## License
GPL-3.0
