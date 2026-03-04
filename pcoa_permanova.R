#!/usr/bin/env Rscript
#
# PCoA and PERMANOVA analysis for microbial community data
# 
# This script performs Principal Coordinate Analysis (PCoA) based on Bray-Curtis
# dissimilarity and Permutational Multivariate Analysis of Variance (PERMANOVA)
# to test for differences among groups. It generates a PCoA plot with confidence
# ellipses and marginal boxplots.
#
# Usage:
#   Rscript pcoa_permanova.R -a abundance_table.xlsx -g group_file.txt [-o output.pdf]
#
# Arguments:
#   -a, --abundance : Abundance table in Excel format (rows = samples, columns = OTUs/genes)
#   -g, --group     : Group assignment file (tab-separated, with sample names as row names)
#   -o, --output    : Output PDF file name (default: pcoa_plot.pdf)
#   -h, --help      : Show this help message
#
# Example:
#   Rscript pcoa_permanova.R -a otu_table.xlsx -g groups.txt -o result.pdf
#

# Load required libraries, install if missing
required_packages <- c("ggplot2", "vegan", "openxlsx", "ggExtra", "ggrepel")
for (pkg in required_packages) {
  if (!require(pkg, character.only = TRUE)) {
    install.packages(pkg, dependencies = TRUE)
    library(pkg, character.only = TRUE)
  }
}

# Parse command line arguments (if running as script)
args <- commandArgs(trailingOnly = TRUE)

if ("-h" %in% args | "--help" %in% args | length(args) == 0) {
  cat("
Usage: Rscript pcoa_permanova.R -a abundance_table.xlsx -g group_file.txt [-o output.pdf]

Options:
  -a, --abundance : Abundance table in Excel format (rows = samples, columns = OTUs/genes)
  -g, --group     : Group assignment file (tab-separated, with sample names as row names)
  -o, --output    : Output PDF file name (default: pcoa_plot.pdf)
  -h, --help      : Show this help message

Example:
  Rscript pcoa_permanova.R -a otu_table.xlsx -g groups.txt -o result.pdf
")
  quit(save = "no", status = 0)
}

# Default output file
output_pdf <- "pcoa_plot.pdf"

# Parse arguments
for (i in seq(1, length(args), by = 2)) {
  if (args[i] == "-a" || args[i] == "--abundance") {
    abundance_file <- args[i + 1]
  } else if (args[i] == "-g" || args[i] == "--group") {
    group_file <- args[i + 1]
  } else if (args[i] == "-o" || args[i] == "--output") {
    output_pdf <- args[i + 1]
  }
}

# Check required arguments
if (!exists("abundance_file") || !exists("group_file")) {
  stop("Both abundance table and group file must be provided. Use -h for help.")
}

# ------------------------------------------------------------------------------
# Define the main analysis function
# ------------------------------------------------------------------------------
perform_pcoa <- function(abundance_file, group_file, colors = NULL, title = "Bray PCoA") {
  #' Perform PCoA and PERMANOVA, generate plot with marginal boxplots
  #'
  #' @param abundance_file Path to Excel file with abundance data (rows = samples, columns = features)
  #' @param group_file Path to tab-separated file with group assignments (row names = sample names)
  #' @param colors Optional vector of colors for groups (will be recycled if needed)
  #' @param title Title for the plot
  #' @return A list containing: pcoa_plot (ggplot object), adonis_results (data.frame), and pcoa_points (data.frame)
  
  # Read data
  message("Reading abundance data...")
  spe <- read.xlsx(abundance_file, rowNames = TRUE)
  
  message("Reading group data...")
  group_data <- read.table(group_file, sep = "\t", header = TRUE, row.names = 1, check.names = FALSE)
  
  # Check that sample names match
  common_samples <- intersect(rownames(spe), rownames(group_data))
  if (length(common_samples) == 0) {
    stop("No matching sample names between abundance table and group file.")
  }
  if (length(common_samples) < nrow(spe)) {
    warning("Some samples in abundance table are missing group information. They will be excluded.")
    spe <- spe[common_samples, , drop = FALSE]
    group_data <- group_data[common_samples, , drop = FALSE]
  }
  
  # Calculate Bray-Curtis dissimilarity
  message("Calculating Bray-Curtis dissimilarity...")
  dist_mat <- vegdist(spe, method = "bray", diag = TRUE, upper = TRUE)
  dist_mat <- as.matrix(dist_mat)
  
  # Perform PCoA
  message("Performing PCoA...")
  pcoa <- cmdscale(dist_mat, eig = TRUE)
  
  # Variance explained
  eig_summary <- summary(eigenvals(pcoa))
  pco1_var <- round(eig_summary[2, 1] * 100, 2)  # PC1 percentage
  pco2_var <- round(eig_summary[2, 2] * 100, 2)  # PC2 percentage
  
  # Extract coordinates
  pcoa_points <- as.data.frame(pcoa$points)
  colnames(pcoa_points) <- c("PC1", "PC2")
  pcoa_points$Group <- group_data[rownames(pcoa_points), 1]
  
  # PERMANOVA
  message("Performing PERMANOVA...")
  adonis_result <- adonis2(dist_mat ~ pcoa_points$Group, permutations = 999)
  adonis_text <- paste0("adonis R²: ", round(adonis_result$R2[1], 3),
                        "; p-value: ", adonis_result$`Pr(>F)`[1])
  
  # Set colors if not provided
  if (is.null(colors)) {
    # Default color palette (color-blind friendly)
    default_colors <- c('#E41A1C','#377EB8','#4DAF4A','#984EA3',
                        '#FF7F00','#FFFF33','#A65628','#F781BF',
                        '#999999','#66C2A5','#FC8D62','#8DA0CB')
    n_groups <- length(unique(pcoa_points$Group))
    if (n_groups <= length(default_colors)) {
      colors <- default_colors[1:n_groups]
    } else {
      # If more groups than default colors, generate a palette
      colors <- rainbow(n_groups)
    }
  }
  
  # Create plot
  p <- ggplot(pcoa_points, aes(PC1, PC2, fill = Group, color = Group)) +
    geom_point(size = 4, shape = 21) +
    stat_ellipse(level = 0.95, linewidth = 0.8) +
    scale_fill_manual(values = colors) +
    scale_color_manual(values = colors) +
    labs(x = paste0("PCo1 (", pco1_var, "%)"),
         y = paste0("PCo2 (", pco2_var, "%)"),
         title = title,
         subtitle = adonis_text) +
    geom_hline(yintercept = 0, linetype = 2) +
    geom_vline(xintercept = 0, linetype = 2) +
    theme_bw() +
    theme(axis.title.x = element_text(size = 14),
          axis.title.y = element_text(size = 14),
          axis.text = element_text(size = 10),
          panel.grid = element_blank(),
          panel.border = element_rect(linewidth = 1),
          legend.position = c(0.95, 0.2),
          plot.margin = unit(c(0.2, 0.2, 0.2, 0.2), "inches"))
  
  # Return results
  return(list(plot = p, adonis = adonis_result, points = pcoa_points))
}

# ------------------------------------------------------------------------------
# Run analysis if script is executed directly (not sourced)
# ------------------------------------------------------------------------------
if (interactive()) {
  # If running interactively (e.g., in RStudio), you can set parameters here
  message("Running in interactive mode. Set abundance_file and group_file manually.")
} else {
  # Run with command line arguments
  result <- perform_pcoa(abundance_file, group_file)
  
  # Save plot with marginal boxplots
  pdf(output_pdf, width = 15, height = 12)
  ggMarginal(
    result$plot,
    type = "boxplot",
    margins = "both",
    size = 3.5,
    groupColour = TRUE,
    groupFill = TRUE
  )
  dev.off()
  
  message("Plot saved to ", output_pdf)
  
  # Print PERMANOVA result to console
  cat("\nPERMANOVA results:\n")
  print(result$adonis)
}