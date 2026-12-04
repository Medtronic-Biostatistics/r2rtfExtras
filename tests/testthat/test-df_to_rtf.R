df_test <- data.frame(Col1="1", Col2="2", Col3="3", Col4="4", Col5="5")

# Call df_to_rtf with valid defaults; override/drop args via `...`
call_df_to_rtf <- function(..., .drop = character()) {
  args <- list(df              = df_test,
               file_name       = "MyTable.rtf",
               table_title     = "Table 1. My table",
               col_widths1     = c(3, 2, 2, 2, 2),
               col_just1       = c("l", "c", "c", "c", "c"),
               footer_snapshot = "Analysis 2025",
               path_program    = "C:\\\\program\\\\path\\\\code.r",
               path_output     = "C:\\\\output\\\\path\\\\MyTable.rtf",
               output          = FALSE)
  overrides <- list(...)
  args[names(overrides)] <- overrides
  args[.drop] <- NULL
  do.call(df_to_rtf, args)
}

# Required arguments ----------------------------------------------------------

test_that("df_to_rtf fails with no df", {
  expect_error(call_df_to_rtf(.drop = "df"), "'df' is required")
})

test_that("df_to_rtf fails with no filename", {
  expect_error(call_df_to_rtf(.drop = "file_name"), "'file_name' is required")
})

test_that("df_to_rtf fails with no table title", {
  expect_error(call_df_to_rtf(.drop = "table_title"), "'table_title' is required")
})

test_that("df_to_rtf fails with no footer snapshot", {
  expect_error(call_df_to_rtf(.drop = "footer_snapshot"), "'footer_snapshot' is required")
})

test_that("df_to_rtf fails with no program path", {
  expect_error(call_df_to_rtf(.drop = "path_program"), "'path_program' is required")
})

test_that("df_to_rtf accepts positional arguments", {
  rtf <- df_to_rtf(df_test, "MyTable.rtf",
                   table_title     = "Table 1. My table",
                   footer_snapshot = "Analysis 2025",
                   path_program    = "code.r",
                   output          = FALSE)
  expect_true(grepl("bkmkstart MyTable", paste(rtf$start, rtf$body)))
})

# Argument validation ---------------------------------------------------------

test_that("df_to_rtf rejects invalid orientation", {
  expect_error(call_df_to_rtf(orientation = "sideways"), "should be one of")
})

test_that("df_to_rtf accepts portrait orientation", {
  expect_no_error(call_df_to_rtf(orientation = "portrait"))
})

test_that("df_to_rtf rejects invalid title_as_heading", {
  expect_error(call_df_to_rtf(title_as_heading = 5), "title_as_heading")
  expect_error(call_df_to_rtf(title_as_heading = -1), "title_as_heading")
})

test_that("df_to_rtf title_as_heading = 0 inserts no heading", {
  rtf <- call_df_to_rtf(title_as_heading = 0)
  expect_false(grepl("\\s2", rtf$body, fixed = TRUE))
})

test_that("df_to_rtf rejects margin of wrong length", {
  expect_error(call_df_to_rtf(margin = c(1, 1, 1, 1)), "'margin' must be")
})

test_that("df_to_rtf rejects col_widths1 of wrong length", {
  expect_error(call_df_to_rtf(col_widths1 = c(1, 2)), "'col_widths1'")
})

test_that("df_to_rtf rejects header_table1 of wrong length", {
  expect_error(call_df_to_rtf(header_table1 = c("A", "B")), "'header_table1'")
})

test_that("df_to_rtf rejects cell_indents of wrong length", {
  expect_error(call_df_to_rtf(cell_indents = c(0, 0)), "'cell_indents'")
})

test_that("df_to_rtf accepts cell_indents of correct length", {
  expect_no_error(call_df_to_rtf(cell_indents = rep(0, nrow(df_test) * ncol(df_test))))
})

test_that("df_to_rtf colspans work", {
  expect_no_error(call_df_to_rtf(header_table0 = c(" ", "Cspan1", "CSpan2"),
                                 col_widths0   = c(3, 4, 4),
                                 col_just0     = c("l", "c", "c")))
})

# Output content --------------------------------------------------------------

test_that("df_to_rtf level 2 heading inserts", {
  rtf <- call_df_to_rtf()
  expect_true(grepl("s2", rtf$body))
})

test_that("df_to_rtf bookmark inserts", {
  rtf <- call_df_to_rtf(bookmark_inc_title = TRUE)
  res_check <- grepl("bkmkstart",rtf$start) & grepl("bkmkend",rtf$end)
  expect_true(res_check)
})

test_that("df_to_rtf bookmark matches filename sans extension", {
  rtf <- call_df_to_rtf(bookmark_inc_title = TRUE)
  res_check <- grepl("bkmkstart MyTable",rtf$start) & grepl("bkmkend MyTable",rtf$end)
  expect_true(res_check)
})

# Two-row data with unique cell text so formatting can be checked per cell
df_face <- data.frame(Col1 = c("C1R1", "C1R2"), Col2 = c("C2R1", "C2R2"),
                      Col3 = c("C3R1", "C3R2"), Col4 = c("C4R1", "C4R2"),
                      Col5 = c("C5R1", "C5R2"))

test_that("df_to_rtf font_face defaults to plain body text", {
  rtf <- call_df_to_rtf(df = df_face)
  expect_true(grepl("{\\f5 C1R1}", rtf$body, fixed = TRUE))
  expect_false(grepl("\\b C1R1", rtf$body, fixed = TRUE))
})

test_that("df_to_rtf scalar font_face applies to all body cells", {
  rtf <- call_df_to_rtf(df = df_face, font_face = "b")
  for (cell in unlist(df_face)) {
    expect_true(grepl(paste0("{\\f5\\b ", cell, "}"), rtf$body, fixed = TRUE))
  }
})

test_that("df_to_rtf matrix font_face applies cell-specific formatting", {
  fmt <- matrix("", nrow = nrow(df_face), ncol = ncol(df_face))
  fmt[1, 1] <- "b"
  fmt[2, 3] <- "i"
  rtf <- call_df_to_rtf(df = df_face, font_face = fmt)
  expect_true(grepl("{\\f5\\b C1R1}", rtf$body, fixed = TRUE))
  expect_true(grepl("{\\f5\\i C3R2}", rtf$body, fixed = TRUE))
  expect_true(grepl("{\\f5 C1R2}", rtf$body, fixed = TRUE))
  expect_true(grepl("{\\f5 C2R1}", rtf$body, fixed = TRUE))
})

test_that("df_to_rtf tab inserts into header and footer", {
  rtf <- call_df_to_rtf(bookmark_inc_title = TRUE)
  res_check <- grepl("header\\n\\{\\\\pard\\\\tqr\\\\tx", rtf$body) &
    grepl("footer\\n\\{\\\\pard\\\\tqr\\\\tx", rtf$body)
  expect_true(res_check)
})
