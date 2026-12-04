test_that(".calc_hdr_twips computes usable width", {
  m <- c(1, 1, 0.75, 0.75, 0.5, 0.5)
  expect_equal(.calc_hdr_twips("landscape", m), 9 * 1440)
  expect_equal(.calc_hdr_twips("portrait", m), 6.5 * 1440)
})

test_that(".build_footer_lines returns three labelled lines", {
  out <- .build_footer_lines("snap", "prog.R", "out.rtf")
  expect_length(out, 3)
  expect_match(out[1], "^DB lock \\(snapshot\\): snap \\\\tab Created on:")
  expect_equal(out[2], "Program name: prog.R")
  expect_equal(out[3], "Output name: out.rtf")
})

test_that(".build_header_lines prepends page-number line", {
  out <- .build_header_lines("Org", "Study")
  expect_equal(out, c("Org \\tab Page \\pagenumber of \\pagefield", "Study"))
})

test_that(".default_path_output doubles backslashes", {
  out <- .default_path_output("MyTable.rtf")
  expect_false(grepl("(?<!\\\\)\\\\(?!\\\\)", out, perl = TRUE))
  expect_match(out, "MyTable.rtf$")
})

test_that("validators accept valid and reject invalid input", {
  expect_equal(.check_orientation("portrait"), "portrait")
  expect_error(.check_orientation("x"))
  expect_silent(.check_title_as_heading(0))
  expect_error(.check_title_as_heading(c(1, 2)))
  expect_silent(.check_margin(rep(1, 6)))
  expect_error(.check_margin("a"))
  expect_silent(.check_fig_dim(5, "fig_width"))
  expect_silent(.check_fig_dim(0.5, "fig_width"))
  expect_error(.check_fig_dim(0, "fig_width"), "'fig_width' must be")
  expect_error(.check_fig_dim(-1, "fig_width"), "'fig_width' must be")
  expect_error(.check_fig_dim("5", "fig_width"), "'fig_width' must be")
  expect_error(.check_fig_dim(NA_real_, "fig_width"), "'fig_width' must be")
  expect_error(.check_fig_dim(Inf, "fig_width"), "'fig_width' must be")
  expect_error(.check_fig_dim(c(1, 2), "fig_width"), "'fig_width' must be")
})
