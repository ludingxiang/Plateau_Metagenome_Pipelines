A comprehensive atlas of resistome, mobilome and microbiome in aquatic ecosystems on the Tibetan Plateau

[[DOI](https://zenodo.org/badge/DOI/10.xxxx/xxxxx.svg)](https://doi.org/10.xxxx/xxxxx)

This repository contains the custom scripts used in the study “A comprehensive atlas of resistome, mobilome and microbiome in aquatic ecosystems on the Tibetan Plateau”. The code is organized to facilitate reproducibility of the metagenomic analyses, including resistome profiling, mobilome characterization, and genome-resolved metagenomics.

Description

We performed metagenomic sequencing of 142 water samples from diverse ecosystems on the Tibetan Plateau. The recovered metagenome-assembled genomes (MAGs) were used to investigate antibiotic resistance genes (ARGs), virulence factors (VFs), mobile genetic elements (MGEs), and their hosts. Additionally, 16 carbapenem-resistant Acinetobacter baumannii isolates were sequenced and analyzed. This repository provides all custom scripts required to replicate the analyses described in the paper.

Dependencies

The analyses were performed using a combination of command-line tools and R scripts. We recommend installing each tool manually following their official documentation. Below is the list of main software and their versions (where known):

| Software       | Version       | Purpose                                      |
|----------------|---------------|----------------------------------------------|
| MEGAHIT        | 1.1.3         | Metagenome assembly                          |
| MetaWRAP       | 1.3.2         | Binning and bin refinement                    |
| CheckM         | 1.2.2         | MAG quality assessment                        |
| dRep           | 3.4.2         | MAG dereplication                             |
| GTDB-Tk        | 2.3.2         | Taxonomic classification of MAGs              |
| Prodigal       | 2.6.3         | Gene prediction                               |
| CD-HIT         | 4.8.1         | Gene clustering                               |
| DIAMOND        | 2.1.6         | Sequence alignment (ARGs, VFs, NR)            |
| ARGs-OAP       | 3.0           | ARG identification and quantification         |
| Salmon         | 0.13.1        | Gene abundance estimation                      |
| PathoFact      | 1.0           | Identification of toxin genes and MGE association |
| PlasFlow       | 1.1           | Plasmid sequence prediction                    |
| PLASMe         | 1.1           | Plasmid sequence prediction                    |
| Kraken2        | 2.0.8-beta    | Taxonomic classification of isolates           |
| snippy         | 4.6.0         | Core genome SNP analysis                       |
| mlst           | 2.23.0        | Multi-locus sequence typing                    |
| FastTree       | 2.1.11        | Phylogenetic tree construction                 |
| R              | 4.3.1         | Statistical analysis and visualization         |
| Infernal       | 1.1.3         | (Optional) ncRNA annotation with Rfam          |

Note: Some scripts may rely on additional tools (e.g., `seqkit`, `snakemake`). Please refer to the script content for details.*

 Repository structure

├── README.md
├── scripts/
│ ├── 01_arg_analysis/
│ │ └── args-oap.sh # ARG quantification with ARGs-OAP
│ ├── 02_assembly_binning/
│ │ ├── metawrap.sh # Assembly with MEGAHIT via MetaWRAP
│ │ ├── binning.sh # Binning with MetaWRAP (MetaBAT2, MaxBin2, CONCOCT)
│ │ ├── refinement.sh # Bin refinement with MetaWRAP
│ │ ├── checkm.sh # MAG quality assessment with CheckM
│ │ ├── drep.sh # Dereplication with dRep
│ │ └── ncRNA.sh # (Optional) ncRNA annotation with Infernal/Rfam
│ ├── 03_taxonomy/
│ │ └── gtdbtk.sh # GTDB-Tk classification
│ ├── 04_gene_annotation/
│ │ ├── prodigal.sh # ORF prediction
│ │ ├── cdhit.sh # Gene clustering
│ │ ├── diamond_arg.sh # ARG annotation with DIAMOND + SARG
│ │ ├── diamond_vfdb.sh # VF annotation with DIAMOND + VFDB
│ │ ├── diamond_nr.sh # MGE annotation via NR
│ │ └── salmon.sh # Gene abundance estimation
│ ├── 05_mobilome/
│ │ ├── pathofact.sh # PathoFact (toxin-MGE co-localization)
│ │ ├── plasflow.sh # PlasFlow plasmid prediction
│ │ └── plasme.sh # PLASMe plasmid prediction
│ ├── 06_isolates/
│ │ ├── kraken2.sh # Kraken2 taxonomic classification
│ │ ├── snippy.sh # SNP calling and phylogeny (snippy + FastTree)
│ │ ├── mlst.sh # MLST typing
│ │ └── (ncRNA.sh # (Optional))
│ ├── 08_yangtze/ # (Placeholder for Yangtze River data analysis scripts)
│ └── 09_statistics/
│ ├── pcoa_permanova.R # PCoA and PERMANOVA
│ ├── Inter-group-differences1.R # Two-group comparison (Mann-Whitney)
│ └── Inter-group-differences2.R # Multi-group comparison (Kruskal-Wallis + Dunn)
└── data/ # Small example files (optional)
└── sample_metadata.tsv
text
 Data availability

- Raw metagenomic sequencing data have been deposited in the Genome Sequence Archive (GSA) under accession number XXX (BioProject: PRJCAXXXXXX).
- Whole-genome sequencing data of the 16 Acinetobacter baumannii isolates are available under the same BioProject.
- MAGs and non-redundant gene catalog are available via Zenodo (DOI: 10.xxxx/xxxxx).
- Public datasets:
  - Yangtze River water metagenomes: NCBI BioProject PRJNA559231
  - A. baumannii genomes: NCBI 
  - Reference databases: GTDB (R214), GEM, TG2G, TARA Oceans, TPMC (links provided in the paper)

 How to run the analysis

Each script is a self-contained Bash or R script. **Before running, edit the script to set the correct `INPUT_DIR` and `OUTPUT_DIR` variables** according to your data paths. The scripts are designed as templates; you may also modify parameters (e.g., number of threads, thresholds) directly.

We recommend executing the scripts in the order below.

1. ARG profiling from reads
bash
cd scripts/01_arg_analysis
# Edit args-oap.sh to set INPUT_DIR (raw reads) and OUTPUT_DIR, then run
bash args-oap.sh
2. Assembly and binning
bash
cd ../02_assembly_binning
# Assembly (adjust metawrap.sh for input FASTQ files)
bash metawrap.sh
# Binning (edit binning.sh for assembly files)
bash binning.sh
# Refinement (edit refinement.sh for bin sets)
bash refinement.sh
# Quality assessment (edit checkm.sh for refined bins)
bash checkm.sh
# Dereplication (edit drep.sh for high-quality MAGs)
bash drep.sh
# Optional: ncRNA annotation (edit ncRNA.sh for dereplicated MAGs)
bash ncRNA.sh
3. Taxonomic annotation
bash
cd ../03_taxonomy
# Edit gtdbtk.sh for dereplicated MAGs
bash gtdbtk.sh
4. Gene prediction and functional annotation
bash
cd ../04_gene_annotation
# Predict ORFs (edit prodigal.sh for MAGs)
bash prodigal.sh
# Cluster genes (edit cdhit.sh for predicted proteins)
bash cdhit.sh
# Annotate ARGs (edit diamond_arg.sh for the non-redundant gene catalog)
bash diamond_arg.sh
# Annotate VFs (edit diamond_vfdb.sh)
bash diamond_vfdb.sh
# Annotate MGEs via NR (edit diamond_nr.sh)
bash diamond_nr.sh
# Quantify gene abundance (edit salmon.sh for clean reads and gene catalog)
bash salmon.sh
5. Mobilome analysis
bash
cd ../05_mobilome
# PathoFact (edit pathofact.sh for MAGs; requires Snakefile and conda environment)
bash pathofact.sh
# Plasmid prediction (edit plasflow.sh and plasme.sh for assembled contigs)
bash plasflow.sh
bash plasme.sh
6. Isolate analysis
bash
cd ../06_isolates
# Taxonomic classification (edit kraken2.sh for isolate reads)
bash kraken2.sh
# SNP calling and phylogeny (edit snippy.sh for isolate assemblies)
bash snippy.sh
# MLST typing (edit mlst.sh for assemblies)
bash mlst.sh
7. Yangtze River comparative analysis
Repeat steps 1–5 for the Yangtze River metagenomes (BioProject PRJNA559231) using the scripts in 08_yangtze/ (you may copy and adapt the scripts from above folders).
8. Statistical analysis and visualization
bash
cd ../09_statistics
# Edit the R scripts to set input file paths, then run
Rscript pcoa_permanova.R
Rscript Inter-group-differences1.R
Rscript Inter-group-differences2.R
 Citation
If you use these scripts in your research, please cite our paper:
[Authors], [Year]. A comprehensive atlas of resistome, mobilome and microbiome in aquatic ecosystems on the Tibetan Plateau. [Journal]. DOI: [doi]
Additionally, you can cite this repository directly:
[Name] (2026). Code for: A comprehensive atlas of resistome, mobilome and microbiome in aquatic ecosystems on the Tibetan Plateau. Zenodo. DOI: 10.xxxx/xxxxx
 License
This project is licensed under the MIT License - see the LICENSE file for details.
 Contact
For questions or issues, please contact the corresponding author: dingxiang9920@163.com

