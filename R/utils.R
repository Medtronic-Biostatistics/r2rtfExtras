# Internal helpers shared by df_to_rtf() and fig_to_rtf()

#' Build page header lines
#' @noRd
.build_header_lines <- function(org, header_page) {
  c(paste0(org, " \\tab Page \\pagenumber of \\pagefield"), header_page)
}

#' Twips (1440 twips/inch) between left and right margins, used for right-aligned tab stops
#' @noRd
.calc_hdr_twips <- function(orientation, margin) {
  page_width <- if (orientation == "portrait") 8.5 else 11
  (page_width - margin[1] - margin[2]) * 1440
}

#' Build page footer lines
#' @noRd
.build_footer_lines <- function(footer_snapshot, path_program, path_output) {
  footer_line0 <- paste("Created on:",
                        toupper(format(Sys.time(), "%d%b%Y %H:%M:%S %Z")))
  c(paste0("DB lock (snapshot): ", footer_snapshot, " \\tab ", footer_line0),
    paste0("Program name: ", path_program),
    paste0("Output name: ", path_output))
}

#' Default output path for the footer
#'
#' The footer is written with `text_convert = FALSE`, so text is embedded as raw
#' RTF where a single backslash starts a control word. Backslashes in the
#' normalized Windows path are therefore doubled so they render literally.
#' @noRd
.default_path_output <- function(file_name) {
  gsub("\\", "\\\\", normalizePath(file_name, mustWork = FALSE), fixed = TRUE)
}

#' @noRd
.check_orientation <- function(orientation) {
  match.arg(orientation, c("portrait", "landscape"))
}

#' @noRd
.check_title_as_heading <- function(title_as_heading) {
  if (length(title_as_heading) != 1 || !title_as_heading %in% c(0, 1:4)) {
    stop("'title_as_heading' must be 0 (no heading) or 1-4.")
  }
  invisible(title_as_heading)
}

#' @noRd
.check_margin <- function(margin) {
  if (!is.numeric(margin) || length(margin) != 6) {
    stop("'margin' must be a numeric vector of length 6 (left, right, top, bottom, header, footer).")
  }
  invisible(margin)
}

#' @noRd
.check_fig_dim <- function(x, arg) {
  if (!is.numeric(x) || length(x) != 1 || !is.finite(x) || x <= 0) {
    stop("'", arg, "' must be a single positive number.")
  }
  invisible(x)
}
