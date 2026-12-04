library(ggplot2)

plt_test <- ggplot(data    = mtcars,
                   mapping = aes(x=.data$mpg, y=.data$disp)) +
  geom_point() +
  theme_classic()

# Call fig_to_rtf with valid defaults; override/drop args via `...`
call_fig_to_rtf <- function(..., .drop = character()) {
  args <- list(plot_obj        = plt_test,
               file_name       = "MyFigure.rtf",
               figure_title    = "Figure 1. My figure",
               footer_snapshot = "Analysis 2025",
               path_program    = "C:\\\\program\\\\path\\\\code.r",
               path_output     = "C:\\\\output\\\\path\\\\MyFigure.rtf",
               fig_width       = 7,
               fig_height      = 3.2,
               output          = FALSE)
  overrides <- list(...)
  args[names(overrides)] <- overrides
  args[.drop] <- NULL
  do.call(fig_to_rtf, args)
}

# Required arguments ----------------------------------------------------------

test_that("fig_to_rtf fails with no plot object", {
  expect_error(call_fig_to_rtf(.drop = "plot_obj"), "'plot_obj' is required")
})

test_that("fig_to_rtf fails with no filename", {
  expect_error(call_fig_to_rtf(.drop = "file_name"), "'file_name' is required")
})

test_that("fig_to_rtf fails with no figure title", {
  expect_error(call_fig_to_rtf(.drop = "figure_title"), "'figure_title' is required")
})

test_that("fig_to_rtf fails with no footer snapshot", {
  expect_error(call_fig_to_rtf(.drop = "footer_snapshot"), "'footer_snapshot' is required")
})

test_that("fig_to_rtf fails with no program path", {
  expect_error(call_fig_to_rtf(.drop = "path_program"), "'path_program' is required")
})

test_that("fig_to_rtf accepts positional arguments", {
  rtf <- fig_to_rtf(plt_test, "MyFigure.rtf",
                    figure_title    = "Figure 1. My figure",
                    footer_snapshot = "Analysis 2025",
                    path_program    = "code.r",
                    output          = FALSE)
  expect_true(grepl("bkmkstart MyFigure", paste(rtf$start, rtf$body)))
})

# Argument validation ---------------------------------------------------------

test_that("fig_to_rtf rejects invalid orientation", {
  expect_error(call_fig_to_rtf(orientation = "sideways"), "should be one of")
})

test_that("fig_to_rtf rejects invalid title_as_heading", {
  expect_error(call_fig_to_rtf(title_as_heading = 5), "title_as_heading")
  expect_error(call_fig_to_rtf(title_as_heading = -1), "title_as_heading")
})

test_that("fig_to_rtf rejects margin of wrong length", {
  expect_error(call_fig_to_rtf(margin = c(1, 1, 1, 1)), "'margin' must be")
})

test_that("fig_to_rtf rejects non-plot objects", {
  expect_error(call_fig_to_rtf(plot_obj = mtcars), "must be of class 'ggplot' or 'recordedplot'")
})

test_that("fig_to_rtf rejects invalid fig_width and fig_height", {
  for (bad in list(0, -1, "5", NA_real_, c(1, 2))) {
    expect_error(call_fig_to_rtf(fig_width = bad), "'fig_width' must be")
    expect_error(call_fig_to_rtf(fig_height = bad), "'fig_height' must be")
  }
})

# recordedplot support --------------------------------------------------------

make_recorded_plot <- function() {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  grDevices::dev.control("enable")
  plot(mtcars$mpg, mtcars$disp, pch = 16)
  grDevices::recordPlot()
}

test_that("fig_to_rtf handles recordedplot input", {
  rec <- make_recorded_plot()
  rtf <- call_fig_to_rtf(plot_obj = rec)
  expect_true(grepl("pngblip", paste(rtf$body, collapse = "")))
  expect_true(grepl("bkmkstart MyFigure", paste(rtf$start, rtf$body)))
})

test_that("fig_to_rtf handles legacy recordedplot with added ggplot class", {
  rec <- make_recorded_plot()
  class(rec) <- c(class(rec), "ggplot")
  rtf <- call_fig_to_rtf(plot_obj = rec)
  expect_true(grepl("pngblip", paste(rtf$body, collapse = "")))
})

test_that("fig_to_rtf leaves no graphics device open for recordedplot", {
  rec <- make_recorded_plot()
  before <- grDevices::dev.list()
  call_fig_to_rtf(plot_obj = rec)
  expect_identical(grDevices::dev.list(), before)
})

# Output content --------------------------------------------------------------

test_that("fig_to_rtf level 2 heading inserts", {
  rtf <- call_fig_to_rtf()
  expect_true(grepl("s2", rtf$body))
})

test_that("fig_to_rtf bookmark inserts", {
  rtf <- call_fig_to_rtf(bookmark_inc_title = TRUE)
  res_check <- grepl("bkmkstart",rtf$start) & grepl("bkmkend",rtf$end)
  expect_true(res_check)
})

test_that("fig_to_rtf bookmark matches filename sans extension", {
  rtf <- call_fig_to_rtf(bookmark_inc_title = TRUE)
  res_check <- grepl("bkmkstart MyFigure",rtf$start) & grepl("bkmkend MyFigure",rtf$end)
  expect_true(res_check)
})

test_that("fig_to_rtf inserts footnote_figure text", {
  footnotes <- c("Note A first footnote.", "Note B second footnote.")
  rtf <- call_fig_to_rtf(footnote_figure = footnotes)
  body <- paste(rtf$body, collapse = "")
  for (fn in footnotes) {
    expect_true(grepl(fn, body, fixed = TRUE))
  }
})

test_that("fig_to_rtf omits footnote when footnote_figure is missing", {
  footnote <- "Note A first footnote."
  rtf <- call_fig_to_rtf()
  expect_false(grepl(footnote, paste(rtf$body, collapse = ""), fixed = TRUE))
  rtf_fn <- call_fig_to_rtf(footnote_figure = footnote)
  expect_gt(nchar(paste(rtf_fn$body, collapse = "")),
            nchar(paste(rtf$body, collapse = "")))
})

test_that("fig_to_rtf tab inserts into header and footer", {
  rtf <- call_fig_to_rtf(bookmark_inc_title = TRUE)
  res_check <- grepl("header\\n\\{\\\\pard\\\\tqr\\\\tx", rtf$body) &
    grepl("footer\\n\\{\\\\pard\\\\tqr\\\\tx", rtf$body)
  expect_true(res_check)
})
