#!/usr/bin/env Rscript
# plot_figure6_case_studies.R
# Plots 3D interaction case studies (Figure 6)
# Outputs both PDF and PNG

suppressPackageStartupMessages({
  library(ggplot2)
  library(dplyr)
  library(tidyr)
})

# Paths
input_file <- "../phase-h6/CP7_Scoring/candidate_gene_scores.tsv"
out_dir <- "figures"
dir.create(out_dir, showWarnings = FALSE)

# Load data
df <- read.delim(input_file, stringsAsFactors=FALSE)

# Filter for a nice case study: Tier 2 with a Novel Distal target
novel_cases <- df %>% 
  filter(score_novel_distal == 1, tier == "Tier 2")

if(nrow(novel_cases) == 0) {
  stop("No novel targets found to plot.")
}

# Select top 3 unique QTLs for case studies
top_qtls <- unique(novel_cases$qtl_name)[1:min(3, length(unique(novel_cases$qtl_name)))]

plot_case_study <- function(qtl) {
  # Subset data
  sub_df <- df %>% filter(qtl_name == qtl)
  
  chrom <- unique(sub_df$anchor1_chrom)[1]
  
  # Determine plot limits
  min_pos <- min(c(sub_df$anchor1_start, sub_df$anchor2_start))
  max_pos <- max(c(sub_df$anchor1_end, sub_df$anchor2_end))
  
  margin <- (max_pos - min_pos) * 0.1
  xlims <- c(min_pos - margin, max_pos + margin)
  
  # Base plot
  p <- ggplot() +
    theme_minimal() +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major.y = element_blank(),
      axis.text.y = element_blank(),
      axis.ticks.y = element_blank(),
      axis.title.y = element_blank(),
      plot.title = element_text(face="bold", size=14)
    ) +
    scale_x_continuous(labels = scales::comma, name=paste("Chromosome", chrom, "Coordinate (bp)"))
  
  # Plot Loop Anchors as grey boxes at y=0
  anchors <- bind_rows(
    sub_df %>% select(start=anchor1_start, end=anchor1_end),
    sub_df %>% select(start=anchor2_start, end=anchor2_end)
  ) %>% distinct()
  
  p <- p + geom_rect(data=anchors, aes(xmin=start, xmax=end, ymin=-0.05, ymax=0.05), fill="grey70", alpha=0.5)
  
  # Plot Arcs (Loops)
  arcs <- sub_df %>%
    mutate(
      mid1 = (anchor1_start + anchor1_end)/2,
      mid2 = (anchor2_start + anchor2_end)/2,
      y_start = 0.05,
      y_end = 0.05
    )
  
  p <- p + geom_curve(data=arcs, aes(x=mid1, y=y_start, xend=mid2, yend=y_end), 
                      curvature=-0.5, color="steelblue", size=0.8, alpha=0.6)
  
  # Plot QTL Hits
  qtl_hits <- sub_df %>%
    mutate(q_start = ifelse(qtl_hit_anchor == "Anchor1", anchor1_start, anchor2_start),
           q_end = ifelse(qtl_hit_anchor == "Anchor1", anchor1_end, anchor2_end)) %>%
    select(q_start, q_end) %>% distinct()
    
  p <- p + geom_rect(data=qtl_hits, aes(xmin=q_start, xmax=q_end, ymin=-0.08, ymax=-0.02), fill="red")
  
  # Annotate QTL label
  p <- p + annotate("text", x=mean(c(qtl_hits$q_start[1], qtl_hits$q_end[1])), y=-0.12, 
                    label="QTL (Distal)", color="red", fontface="bold")
  
  # Plot Target Genes
  novel_genes <- sub_df %>% filter(score_novel_distal == 1) %>% select(target_gene, qtl_hit_anchor, anchor1_start, anchor1_end, anchor2_start, anchor2_end)
  
  # Find coordinates for the Target Gene (the opposite anchor)
  for(i in 1:nrow(novel_genes)) {
    g <- novel_genes$target_gene[i]
    if(novel_genes$qtl_hit_anchor[i] == "Anchor1") {
      g_start <- novel_genes$anchor2_start[i]
      g_end <- novel_genes$anchor2_end[i]
    } else {
      g_start <- novel_genes$anchor1_start[i]
      g_end <- novel_genes$anchor1_end[i]
    }
    
    # Triangle for gene
    g_mid <- (g_start + g_end) / 2
    p <- p + annotate("point", x=g_mid, y=-0.05, shape=17, size=4, color="darkgreen")
    p <- p + annotate("text", x=g_mid, y=-0.12, label=paste(g, "(Novel Target)"), color="darkgreen", fontface="bold")
  }
  
  # Title
  clean_qtl <- gsub("\\|.*", "", qtl)
  p <- p + ggtitle(paste("Figure 6: 3D Interaction Case Study -", clean_qtl)) +
       coord_cartesian(xlim=xlims, ylim=c(-0.2, 0.5))
       
  return(p)
}

for(q in top_qtls) {
  p <- plot_case_study(q)
  
  clean_name <- gsub("[^A-Za-z0-9]", "_", gsub("\\|.*", "", q))
  
  # Save PDF
  pdf_path <- file.path(out_dir, paste0("Fig6_CaseStudy_", clean_name, ".pdf"))
  ggsave(pdf_path, plot=p, width=10, height=5)
  cat(sprintf("Saved %s\n", pdf_path))
  
  # Save PNG (user requested both PDF and PNG)
  png_path <- file.path(out_dir, paste0("Fig6_CaseStudy_", clean_name, ".png"))
  ggsave(png_path, plot=p, width=10, height=5, dpi=300)
  cat(sprintf("Saved %s\n", png_path))
}

cat("Figure 6 plotting complete.\n")
