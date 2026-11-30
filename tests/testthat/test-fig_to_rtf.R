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

test_that("fig_to_rtf tab inserts into header and footer", {
  rtf <- call_fig_to_rtf(bookmark_inc_title = TRUE)
  res_check <- grepl("header\\n\\{\\\\pard\\\\tqr\\\\tx", rtf$body) &
    grepl("footer\\n\\{\\\\pard\\\\tqr\\\\tx", rtf$body)
  expect_true(res_check)
})
