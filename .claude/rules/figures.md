---
paths:
  - "**/*.R"
  - "**/*.Rmd"
  - "**/*.qmd"
  - "**/*.py"
  - "**/*.ipynb"
---

# Figures: PDF matched to the manuscript text

Every figure is a PDF whose text uses the same font family and size as the current
Overleaf manuscript, saved at the width it is shown at in LaTeX so the text is not
rescaled. The manuscript settings change over a project's life, so they are recorded
in Markdown now and turned into shared code only when the project is wrapped up.

## Current manuscript settings (Markdown, not code)

Record the settings in `asset/paper-style.md` (project-specific). Suggested content:

```markdown
# Paper style (update when the Overleaf preamble changes)
- Source: <Overleaf project / main .tex>, checked <date>
- Document class and size: article, 11pt
- Font setup: none (Computer Modern)  ->  system font: Latin Modern Roman
- \textwidth: 469.75499pt = 6.5in
```

How to read each value from the manuscript:

- **Font size**: the `\documentclass` option (10pt when none is given).
- **Text width**: add `\typeout{TEXTWIDTH=\the\textwidth}` after `\begin{document}`,
  compile, read the pt value from the log; inches = pt / 72.27.
- **Font family**: the system font matching the LaTeX font setup:

| LaTeX setup | System font family for `cairo_pdf` |
|---|---|
| no font package, `lmodern` | Latin Modern Roman |
| `newtx`, `mathptmx`, `times` | TeX Gyre Termes |
| `newpx`, `mathpazo`, `palatino` | TeX Gyre Pagella |
| `XCharter`, `charter` | XCharter |
| `libertine` / `libertinus` | Linux Libertine O / Libertinus Serif |
| `fontspec` `\setmainfont{X}` | X |

  Check the family is visible: `fc-list : family | grep -i "<name>"`. `cairo_pdf`
  silently substitutes a missing font, so check before trusting the output (e.g.
  `pdffonts <file>.pdf`).

If `asset/paper-style.md` is missing or stale, look at the manuscript `.tex`; if it is
not available, ask rather than guess.

## While the project is in progress

- Do not create shared figure-helper code files yet.
- In each figure script, define the style once near the top from the current
  `asset/paper-style.md` values and use it for every plot in that script:

```r
# manuscript style (from asset/paper-style.md, checked <date>)
paper_family     <- "Latin Modern Roman"
paper_base_size  <- 11      # pt, documentclass option
paper_text_width <- 6.5     # in, \textwidth

p <- p +
  theme_minimal(base_size = paper_base_size, base_family = paper_family) +
  theme(panel.grid.minor = element_blank(), legend.position = "bottom")

ggsave(here("output", "<task>", "figures", "<name>.pdf"), p,
       device = cairo_pdf, width = paper_text_width * 1, height = paper_text_width * 0.618,
       units = "in")
```

- Set the width factor to the share of `\textwidth` used in `\includegraphics`
  (e.g. `width=0.8\textwidth` -> `paper_text_width * 0.8`).
- Text layers (`geom_text()`, `geom_label()`, `annotate()`) do not inherit the theme
  font: pass `family = paper_family`.
- PDF only; no PNG or other raster figures unless the user asks.
- Python: same values; save with `savefig("<name>.pdf")`, `figsize` width = text width
  times the fraction, and pass styling via `matplotlib.rc_context` rather than global
  `rcParams`.

## When the project is done (consolidation)

When the user says the manuscript style is final, replace the per-script values with
shared code: create `code/analysis/<task>/00-figures.R` (in the first task that makes
figures; other tasks source it and list it as a Make dependency) and
`code/paper_style.R` from the reference
implementation below, switch figure scripts to `theme_paper(paper_style)` and
`save_figure_pdf()`, make figure Make targets depend on both files, add unit tests in
`tests/testthat/test-figures.R`, and rerun the figure targets. This reference was
tested on 2026-12-20 (nix-shell, R with ggplot2; Latin Modern embedded at 6.5in).

### Reference: `code/analysis/<task>/00-figures.R`

```r
# -----------------------------------------------------------------------------
# Initial date: 2026-12-20
# Modified date: 2026-12-20
# Maintainer: Hyoungchul Kim
# Task: Shared figure helpers
# Description: Pure helpers that make ggplot2 figures match the manuscript text.
#   Figures are saved as PDF with cairo_pdf (fonts embedded) at the manuscript
#   text width, using the manuscript font family and size from a style list
#   (see code/paper_style.R). Include figures in LaTeX at the same width
#   fraction (e.g. \includegraphics[width=\textwidth]{...}) so text is not
#   rescaled.
# Input: none (functions only)
# Output: none (functions only)
# -----------------------------------------------------------------------------

# Build and validate a manuscript style list.
#   family:     system font family name visible to fontconfig (e.g. "Latin Modern Roman")
#   base_size:  manuscript body font size in pt (the documentclass option, e.g. 11)
#   text_width: LaTeX \textwidth in inches (pt / 72.27)
new_paper_style <- function(family, base_size, text_width) {
  stopifnot(
    is.character(family), length(family) == 1L, nzchar(family),
    is.numeric(base_size), length(base_size) == 1L, base_size > 0,
    is.numeric(text_width), length(text_width) == 1L, text_width > 0
  )

  list(family = family, base_size = base_size, text_width = text_width)
}


# Convert a TeX length in pt (e.g. from \the\textwidth) to inches.
tex_pt_to_in <- function(pt) {
  stopifnot(is.numeric(pt), all(pt > 0))

  pt / 72.27
}


# Figure width and height in inches for a style.
#   width_frac: share of \textwidth the figure occupies in the manuscript
#   height:     height in inches; if NULL, width * aspect
figure_dims <- function(style, width_frac = 1, aspect = 0.618, height = NULL) {
  stopifnot(is.numeric(width_frac), length(width_frac) == 1L, width_frac > 0, width_frac <= 1)

  width <- style$text_width * width_frac

  if (is.null(height)) {
    stopifnot(is.numeric(aspect), length(aspect) == 1L, aspect > 0)
    height <- width * aspect
  }
  stopifnot(is.numeric(height), length(height) == 1L, height > 0)

  c(width = width, height = height)
}


# Minimal statistical theme in the manuscript font and size. Text layers
# (geom_text, geom_label, annotate) do not inherit the theme font: pass
# family = style$family to them explicitly.
theme_paper <- function(style) {
  ggplot2::theme_minimal(base_size = style$base_size, base_family = style$family) +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      legend.position = "bottom",
      plot.title.position = "plot"
    )
}


# TRUE/FALSE if fontconfig lists the family; NA if fc-list is unavailable.
font_available <- function(family) {
  fc_list <- Sys.which("fc-list")
  if (!nzchar(fc_list)) return(NA)

  listed <- system2(fc_list, c(":", "family"), stdout = TRUE)
  listed <- trimws(unlist(strsplit(listed, ",", fixed = TRUE)))

  family %in% listed
}


# Save a ggplot as a PDF sized to the manuscript, with fonts embedded by cairo.
# Stops if the font is missing, because cairo would silently substitute another.
# Returns the path invisibly.
save_figure_pdf <- function(plot, path, style, width_frac = 1, aspect = 0.618,
                            height = NULL) {
  stopifnot(inherits(plot, "ggplot"), grepl("\\.pdf$", path, ignore.case = TRUE))

  has_font <- font_available(style$family)
  if (isFALSE(has_font)) {
    stop("Font '", style$family, "' is not visible to fontconfig; cairo_pdf would ",
         "substitute another font. Install it or add its folder to fontconfig.")
  }
  if (is.na(has_font)) {
    warning("fc-list not found; could not verify font '", style$family, "'.")
  }

  dims <- figure_dims(style, width_frac = width_frac, aspect = aspect, height = height)

  ggplot2::ggsave(
    filename = path, plot = plot, device = grDevices::cairo_pdf,
    width = dims[["width"]], height = dims[["height"]], units = "in"
  )

  invisible(path)
}
```

### Reference: `code/paper_style.R`

```r
# -----------------------------------------------------------------------------
# Initial date: 2026-12-20
# Modified date: 2026-12-20
# Maintainer: Hyoungchul Kim
# Task: Project manuscript style for figures
# Description: One place for the manuscript font, font size, and text width used
#   by every figure (via 00-figures.R). Update these values whenever the Overleaf
#   document changes its class options, font package, or geometry, then rerun
#   figure targets (they depend on this file in Make).
#
#   How to read the values from the manuscript:
#   - base_size: \documentclass option (10pt is the default when none is given).
#   - text_width: add \typeout{TEXTWIDTH=\the\textwidth} after \begin{document},
#     compile, and read the pt value from the log; convert with tex_pt_to_in().
#   - family: system font matching the LaTeX font setup, e.g.
#       no font package / lmodern       -> "Latin Modern Roman"
#       newtx, mathptmx, times          -> "TeX Gyre Termes"
#       newpx, mathpazo, palatino       -> "TeX Gyre Pagella"
#       XCharter, charter               -> "XCharter"
#       libertine / libertinus          -> "Linux Libertine O" / "Libertinus Serif"
#       fontspec \setmainfont{X}        -> "X"
#     Check the family is visible with: fc-list : family | grep -i "<name>"
# Input: code/analysis/<task>/00-figures.R (new_paper_style)
# Output: paper_style (list) in the calling environment
# -----------------------------------------------------------------------------

# Default: 11pt article, Computer Modern, 1in margins on US letter (6.5in text).
paper_style <- new_paper_style(
  family = "Latin Modern Roman",
  base_size = 11,
  text_width = tex_pt_to_in(469.75499)
)
```
