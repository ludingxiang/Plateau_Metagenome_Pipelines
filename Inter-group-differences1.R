#!/usr/bin/env Rscript
#
# Script: group_comparison_boxplot.R
# Description: Generate a boxplot comparing two groups with Mann-Whitney U test p-value and significance letters.
#              This script is designed for easy reuse and adaptation.
#
# Usage:
#   Rscript group_comparison_boxplot.R -d data.csv -g group_col -v value_col -c group1,group2 -o output.pdf
#
# Options:
#   -d, --data        Input CSV file (required).
#   -g, --group-col   Name of column containing group labels (default: "group").
#   -v, --value-col   Name of column containing values (default: "value").
#   -c, --compare     Comma-separated list of two groups to compare, e.g., "A,B". If not provided,
#                     all groups in the data will be used (must be exactly two).
#   -o, --output      Output PDF file name (default: "comparison_plot.pdf").
#   -h, --help        Show this help message.
#
# Dependencies:
#   The following R packages are required: ggplot2, dplyr.
#   Optional packages (ggsci, forcats) are used if available for nicer colors and factor handling.
#
# Example:
#   Rscript group_comparison_boxplot.R -d mydata.csv -g Treatment -v Response -c Control,Treated -o result.pdf
#

# ---------------------------- Initial Setup -----------------------------

# Load required libraries; install if missing
required_packages <- c("ggplot2", "dplyr")
for (pkg in required_packages) {
  if (!require(pkg, character.only = TRUE)) {
    install.packages(pkg, dependencies = TRUE)
    library(pkg, character.only = TRUE)
  }
}

# Optional packages (for enhanced appearance)
optional_packages <- c("ggsci", "forcats")
for (pkg in optional_packages) {
  if (!require(pkg, character.only = TRUE, quietly = TRUE)) {
    message(paste("Note: Optional package", pkg, "not installed. Using default colors/factors."))
  }
}

# ---------------------------- Function Definition ------------------------

#' Plot comparison of two groups with Mann-Whitney test
#'
#' @param data A data frame containing the data.
#' @param group_col Name of the column with group labels.
#' @param value_col Name of the column with numeric values.
#' @param groups A character vector of exactly two group names to compare.
#'               If NULL, all groups in `group_col` will be used (must be exactly two).
#' @param colors An optional named vector of colors for the groups (names = group names).
#'               If NULL, default colors will be used.
#' @param output_file Path to save the PDF plot. If NULL, returns the ggplot object.
#'
#' @return If output_file is NULL, returns a ggplot object; otherwise saves the plot and invisibly returns the object.
plot_two_group_comparison <- function(data, group_col, value_col, groups = NULL, colors = NULL, output_file = NULL) {
  
  # --- Input validation ---
  if (!group_col %in% colnames(data)) {
    stop("Column '", group_col, "' not found in data.")
  }
  if (!value_col %in% colnames(data)) {
    stop("Column '", value_col, "' not found in data.")
  }
  
  # Select groups if specified
  if (!is.null(groups)) {
    data <- data[data[[group_col]] %in% groups, ]
    if (nrow(data) == 0) stop("No data remaining after filtering groups.")
    data[[group_col]] <- factor(data[[group_col]], levels = groups)
  } else {
    # Use all groups present
    data[[group_col]] <- as.factor(data[[group_col]])
    groups <- levels(data[[group_col]])
  }
  
  if (length(unique(data[[group_col]])) != 2) {
    stop("Exactly two groups are required for Mann-Whitney test. Found: ",
         paste(unique(data[[group_col]]), collapse = ", "))
  }
  
  # --- Statistical test ---
  test_result <- wilcox.test(as.formula(paste(value_col, "~", group_col)), data = data)
  p_value <- test_result$p.value
  
  # Determine significance letters (two groups)
  if (p_value < 0.05) {
    sig_letters <- c("A", "B")
  } else {
    sig_letters <- c("A", "A")
  }
  
  # --- Prepare annotation data for letters ---
  group_summary <- data %>%
    group_by(!!sym(group_col)) %>%
    summarise(
      max_y = max(!!sym(value_col), na.rm = TRUE),
      .groups = 'drop'
    ) %>%
    mutate(
      label_y = max_y * 1.1,
      Letter = sig_letters
    )
  
  # --- Define colors if not provided ---
  if (is.null(colors)) {
    # Try to use ggsci if available, else fallback to RColorBrewer or default
    if ("ggsci" %in% loadedNamespaces()) {
      # Use ggsci palette (e.g., Lancet, NEJM) – requires user to have package
      colors <- setNames(ggsci::pal_lancet()(2), groups)
    } else {
      # Default color-blind friendly palette
      colors <- setNames(c("#DB5143", "#4BB2C6"), groups)  # Red and blue
    }
  } else {
    # Ensure colors vector matches group order
    colors <- colors[groups]
  }
  
  # --- Create the plot ---
  p <- ggplot(data, aes(x = !!sym(group_col), y = !!sym(value_col))) +
    geom_boxplot(aes(color = !!sym(group_col)),
                 fill = "white", alpha = 0.7,
                 outlier.shape = 16, outlier.size = 2,
                 size = 0.8, width = 0.4, fatten = 1.2) +
    geom_text(data = group_summary,
              aes(x = !!sym(group_col), y = label_y, label = Letter),
              size = 5, color = "black", fontface = "bold") +
    scale_color_manual(values = colors) +
    labs(x = "", y = value_col) +
    theme_bw() +
    theme(
      axis.text.x = element_text(size = 12, angle = 0, hjust = 0.5, face = "bold", color = "black"),
      axis.text.y = element_text(size = 11, color = "black"),
      axis.title.y = element_text(size = 13, face = "bold", color = "black"),
      panel.border = element_rect(color = "black", fill = NA, size = 1),
      panel.grid.major = element_blank(),
      panel.grid.minor = element_blank(),
      panel.background = element_rect(fill = "white"),
      plot.background = element_rect(fill = "white"),
      legend.position = "none",
      plot.margin = margin(70, 10, 10, 20)
    ) +
    scale_x_discrete(expand = expansion(mult = c(0.3, 0.3))) +
    scale_y_continuous(expand = expansion(mult = c(0.05, 0.1)))  # allow space for p-value label
  
  # Add p-value annotation
  y_max <- max(data[[value_col]], na.rm = TRUE)
  p_value_label <- if (p_value < 0.001) {
    "Mann-Whitney P < 0.001"
  } else if (p_value < 0.01) {
    "Mann-Whitney P < 0.01"
  } else if (p_value < 0.05) {
    "Mann-Whitney P < 0.05"
  } else {
    paste("Mann-Whitney P =", round(p_value, 4))
  }
  
  p <- p + annotate("text", x = 1.5, y = y_max * 1.35, label = p_value_label,
                    size = 4.2, fontface = "bold", hjust = 0.5, color = "black")
  
  # --- Save or return ---
  if (!is.null(output_file)) {
    pdf(output_file, width = 5, height = 6)
    print(p)
    dev.off()
    message("Plot saved to ", output_file)
    invisible(p)
  } else {
    return(p)
  }
}

# ---------------------------- Command Line Interface ---------------------

# Parse command line arguments
args <- commandArgs(trailingOnly = TRUE)

if ("-h" %in% args | "--help" %in% args | length(args) == 0) {
  cat("
Usage: Rscript group_comparison_boxplot.R -d data.csv -g group_col -v value_col -c group1,group2 -o output.pdf

Options:
  -d, --data        Input CSV file (required).
  -g, --group-col   Name of column containing group labels (default: \"group\").
  -v, --value-col   Name of column containing values (default: \"value\").
  -c, --compare     Comma-separated list of two groups to compare, e.g., \"A,B\". If not provided,
                    all groups in the data will be used (must be exactly two).
  -o, --output      Output PDF file name (default: \"comparison_plot.pdf\").
  -h, --help        Show this help message.

Example:
  Rscript group_comparison_boxplot.R -d mydata.csv -g Treatment -v Response -c Control,Treated -o result.pdf
")
  quit(save = "no", status = 0)
}

# Default values
input_file <- NULL
group_col <- "group"
value_col <- "value"
compare <- NULL
output_file <- "comparison_plot.pdf"

# Parse arguments
i <- 1
while (i <= length(args)) {
  if (args[i] == "-d" || args[i] == "--data") {
    input_file <- args[i + 1]
    i <- i + 2
  } else if (args[i] == "-g" || args[i] == "--group-col") {
    group_col <- args[i + 1]
    i <- i + 2
  } else if (args[i] == "-v" || args[i] == "--value-col") {
    value_col <- args[i + 1]
    i <- i + 2
  } else if (args[i] == "-c" || args[i] == "--compare") {
    compare <- unlist(strsplit(args[i + 1], ","))
    i <- i + 2
  } else if (args[i] == "-o" || args[i] == "--output") {
    output_file <- args[i + 1]
    i <- i + 2
  } else {
    stop("Unknown argument: ", args[i])
  }
}

if (is.null(input_file)) {
  stop("Input file must be specified with -d.")
}

# Read data
dat <- read.csv(input_file, header = TRUE)

# Call the plotting function
plot_two_group_comparison(dat, group_col, value_col, groups = compare, output_file = output_file)