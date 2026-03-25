#!/usr/bin/env Rscript

# microOrdination Visualization Tool - Galaxy Tool
# Creates customizable ordination plots from coordinate data

# Load required libraries
suppressPackageStartupMessages({
  library(ggplot2)
  library(optparse)
})

# Parse command line arguments
option_list <- list(
  make_option(c("--coords"), type="character", help="Coordinates file"),
  make_option(c("--metadata"), type="character", help="Metadata file"),
  make_option(c("--axis_x"), type="character", default="Axis1", help="X-axis column"),
  make_option(c("--axis_y"), type="character", default="Axis2", help="Y-axis column"),
  make_option(c("--color_by"), type="character", default=NULL, help="Color by column"),
  make_option(c("--shape_by"), type="character", default=NULL, help="Shape by column"),
  make_option(c("--ellipse"), type="logical", default=TRUE, help="Draw ellipses"),
  make_option(c("--point_size"), type="integer", default=4, help="Point size"),
  make_option(c("--point_alpha"), type="double", default=0.7, help="Point transparency"),
  make_option(c("--theme"), type="character", default="bw", help="Plot theme"),
  make_option(c("--width"), type="integer", default=10, help="Plot width"),
  make_option(c("--height"), type="integer", default=7, help="Plot height"),
  make_option(c("--title"), type="character", default=NULL, help="Plot title"),
  make_option(c("--xlabel"), type="character", default=NULL, help="X-axis label"),
  make_option(c("--ylabel"), type="character", default=NULL, help="Y-axis label"),
  make_option(c("--output_plot"), type="character", help="Output plot file")
)

opt <- parse_args(OptionParser(option_list=option_list))

# Read data
cat("Reading input files...\n")
coords <- read.table(opt$coords, header = TRUE, row.names = 1, sep = "\t", check.names = FALSE)
metadata <- read.table(opt$metadata, header = TRUE, row.names = 1, sep = "\t", check.names = FALSE)

cat(sprintf("Coordinates: %d samples x %d dimensions\n", nrow(coords), ncol(coords)))
cat(sprintf("Metadata: %d samples x %d variables\n", nrow(metadata), ncol(metadata)))

# Check if specified axes exist
if (!(opt$axis_x %in% colnames(coords))) {
  stop(sprintf("Column '%s' not found in coordinates file. Available columns: %s", 
               opt$axis_x, paste(colnames(coords), collapse=", ")))
}
if (!(opt$axis_y %in% colnames(coords))) {
  stop(sprintf("Column '%s' not found in coordinates file. Available columns: %s", 
               opt$axis_y, paste(colnames(coords), collapse=", ")))
}

# Prepare plot data
plot_data <- coords
plot_data$Sample <- rownames(plot_data)

# Merge with metadata
metadata$Sample <- rownames(metadata)
plot_data <- merge(plot_data, metadata, by = "Sample", all.x = TRUE)

cat(sprintf("Merged data: %d samples\n", nrow(plot_data)))

# Create axis labels
if (is.null(opt$xlabel)) {
  x_lab <- opt$axis_x
} else {
  x_lab <- opt$xlabel
}

if (is.null(opt$ylabel)) {
  y_lab <- opt$axis_y
} else {
  y_lab <- opt$ylabel
}

# Create plot title
if (is.null(opt$title)) {
  plot_title <- "Ordination Plot"
} else {
  plot_title <- opt$title
}

# Initialize plot
cat("Creating plot...\n")
p <- ggplot(plot_data, aes_string(x = opt$axis_x, y = opt$axis_y))

# Add ellipses if color_by is specified and ellipse is TRUE
if (!is.null(opt$color_by) && opt$ellipse) {
  if (opt$color_by %in% colnames(plot_data)) {
    cat("Adding confidence ellipses...\n")
    p <- p + stat_ellipse(aes_string(color = opt$color_by), level = 0.95, linetype = 2)
  } else {
    warning(sprintf("Column '%s' not found in metadata. Skipping ellipses.", opt$color_by))
  }
}

# Add points with appropriate aesthetics
if (!is.null(opt$color_by) && !is.null(opt$shape_by)) {
  # Both color and shape
  if (opt$color_by %in% colnames(plot_data) && opt$shape_by %in% colnames(plot_data)) {
    p <- p + geom_point(aes_string(color = opt$color_by, shape = opt$shape_by), 
                        size = opt$point_size, alpha = opt$point_alpha)
  } else {
    warning("Color or shape column not found. Using default aesthetics.")
    p <- p + geom_point(size = opt$point_size, alpha = opt$point_alpha)
  }
} else if (!is.null(opt$color_by)) {
  # Only color
  if (opt$color_by %in% colnames(plot_data)) {
    p <- p + geom_point(aes_string(color = opt$color_by), 
                        size = opt$point_size, alpha = opt$point_alpha)
  } else {
    warning(sprintf("Column '%s' not found in metadata. Using default colors.", opt$color_by))
    p <- p + geom_point(size = opt$point_size, alpha = opt$point_alpha)
  }
} else if (!is.null(opt$shape_by)) {
  # Only shape
  if (opt$shape_by %in% colnames(plot_data)) {
    p <- p + geom_point(aes_string(shape = opt$shape_by), 
                        size = opt$point_size, alpha = opt$point_alpha)
  } else {
    warning(sprintf("Column '%s' not found in metadata. Using default shapes.", opt$shape_by))
    p <- p + geom_point(size = opt$point_size, alpha = opt$point_alpha)
  }
} else {
  # Default points
  p <- p + geom_point(size = opt$point_size, alpha = opt$point_alpha)
}

# Apply theme
cat(sprintf("Applying theme: %s\n", opt$theme))
if (opt$theme == "bw") {
  p <- p + theme_bw()
} else if (opt$theme == "classic") {
  p <- p + theme_classic()
} else if (opt$theme == "minimal") {
  p <- p + theme_minimal()
} else if (opt$theme == "gray") {
  p <- p + theme_gray()
} else if (opt$theme == "light") {
  p <- p + theme_light()
} else if (opt$theme == "dark") {
  p <- p + theme_dark()
} else {
  p <- p + theme_bw()
}

# Add labels
p <- p + labs(title = plot_title, x = x_lab, y = y_lab)

# Remove grid
p <- p + theme(panel.grid = element_blank())

# Add color scale if using colors
if (!is.null(opt$color_by) && opt$color_by %in% colnames(plot_data)) {
  p <- p + scale_color_brewer(palette = "Set1")
}

# Save plot
cat(sprintf("Saving plot to: %s\n", opt$output_plot))
cat(sprintf("Dimensions: %d x %d inches\n", opt$width, opt$height))

ggsave(opt$output_plot, p, width = opt$width, height = opt$height)

cat("\nVisualization complete!\n")
cat("\nPlot settings:\n")
cat(sprintf("  Axes: %s vs %s\n", opt$axis_x, opt$axis_y))
if (!is.null(opt$color_by)) {
  cat(sprintf("  Color by: %s\n", opt$color_by))
}
if (!is.null(opt$shape_by)) {
  cat(sprintf("  Shape by: %s\n", opt$shape_by))
}
cat(sprintf("  Point size: %d\n", opt$point_size))
cat(sprintf("  Point alpha: %.2f\n", opt$point_alpha))
cat(sprintf("  Theme: %s\n", opt$theme))
cat(sprintf("  Ellipses: %s\n", ifelse(opt$ellipse && !is.null(opt$color_by), "Yes", "No")))
