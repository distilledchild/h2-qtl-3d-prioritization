# HRDP Frontal Cortex Hi-C: 3D QTL-to-Gene Prioritization

## Overview
This repository contains the workflows, pipelines, and intermediate outputs for the HRDP Frontal Cortex Hi-C project. The primary goal of this research is to leverage 3D chromatin contacts from 10 Hybrid Rat Diversity Panel (HRDP) strains to refine and prioritize the target genes of disease-model QTLs, moving beyond conventional 1D positional annotations.

By incorporating high-confidence promoter-enhancer (PE) loops, public epigenomic datasets (ATAC-seq, H3K27ac), and rigorous matched null-model permutations, this framework establishes biologically plausible disease-candidate genes for translational research.

## Pipeline Architecture
The analysis is structured into multiple robust phases, managed via `cooltools` and `Juicer` processing steps:

- **Phase H1:** Metadata curation and raw input auditing.
- **Phase H2:** Hi-C Quality Control (QC) and PE-Loop calling using HiCCUPS across multiple resolutions (5k, 10k, 25k).
- **Phase H3:** Multi-resolution `.mcool` matrix generation with ICE balancing. Built with custom local SSD caching to handle massive I/O operations smoothly over cloud-storage directories.
- **Phase H4:** A/B Compartment analysis (`cooltools eigs-cis`) at 1Mb resolution, phased by GC content to assess genome-wide architecture context.
- **Phase H5:** TAD and Insulation analysis (`cooltools insulation`) at 100kb and 250kb resolutions.
- **Phase H6 (Core Workflow):** The central QTL-to-Gene assignment framework. This includes Aggregate Peak Analysis (APA) validation of loops, anchoring QTL intervals to 3D contacts, and establishing a statistically rigorous matched null model to validate trait-domain enrichments.

## Repository Structure
- `HICCUPS/`: HiCCUPS loop calling outputs (`merged_loops.bedpe`) for each of the 10 HRDP strains.
- `QC_with_sb_options/`: Juicer quality control and pipeline metrics (e.g., `inter_30.txt`).
- `phase-h3/`: Contains `run_matrix_gen.py` for `.mcool` generation.
- `phase-h4/`: Contains `run_compartment_analysis.py` for A/B compartment calculations.
- `phase-h5/`: Contains `run_insulation_analysis.py` for TAD boundary calling.
- `phase-h6/`: Core QTL-to-Gene execution scripts:
  - `run_01_cp1_manifest.py`: Imports Paper1 final PE-loops (15,085), generates manifest and QC summary.
  - `run_02_cp1_anchor_bed.py`: Extracts loop anchors into BED formats (all, midpoints, 5kb windows).
  - `run_03_cp1_apa_validation.py`: Performs 25kb global APA pileup via cooltools.
  - `run_03b_apa_resolution_matched.py`: Resolution-matched APA pileup for loop verification.
  - `run_04_cp2_qtl_fetch.py`: Downloads Rat QTL database bypassing SSL certificate issues. (Source URL: `https://download.rgd.mcw.edu/pub/data_release/QTLS_RAT.txt`)
  - `run_05_cp2_qtl_harmonize.py`: Extracts rn7 coordinates and splits QTLs into Primary (<10Mb) and Secondary (>=10Mb) BEDs.
  - `run_06_cp2_trait_mapping.py`: Maps QTL traits to predefined disease/phenotype domains (e.g., cardiovascular, metabolic).
  - `run_07_cp3_fetch_genes.py`: Downloads Ensembl rn7 GTF and creates Gene/TSS BEDs.
  - `run_08_cp3_nearest_tss.py`: Maps QTLs to their nearest TSS based on 1D distance.
  - `run_09_cp3_interval_genes.py`: Maps all genes within QTL intervals, plus distance-weighted extensions (±1Mb).
  - `run_10_cp4_qtl_loop_intersect.py`: Maps QTLs to target genes via 3D chromatin PE-loops.
  - `run_11_cp4_compare_baselines.py`: Compares 3D targets against 1D positional baselines to identify novel distal targets.
  - `run_12_cp5_generate_nulls_matched.py`: Generates 1,000 empirical null intervals per QTL, perfectly matched by chromosome length, interval size, and gene density (TSS count +/- 20%).
  - `run_13_cp5_permutation_test.py`: Intersects 263,000 null intervals against PE loops to calculate empirical p-values and enrichment for 3D topology.
  - `run_14_cp6_fetch_epigenomics.py`: Lifts over ATAC-seq peak data (rn6 to rn7) and intersects with target promoters to validate open chromatin status.
  - `run_15_cp6_fetch_conservation.py`: Script to query remote phastCons bigWig tracks for target conservation (Note: phastCons support for rn7 is currently limited).
  - `run_16_cp6_fetch_gwas_ortholog.py`: Maps Rat target genes to Human orthologs (MGI) for downstream Human GWAS validation.

## Key Considerations
- Replicates are not available; thus, all comparative and differential architecture claims are conservatively framed using "candidate" language.
- The pipeline utilizes `mRatBN7.2 (rn7)` as the core reference genome assembly.
- The primary claim of this research focuses on **QTL-to-gene prioritization**, not merely strain-specific architectural differences.
