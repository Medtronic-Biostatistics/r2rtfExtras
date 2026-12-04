make_rtf <- function(body = "{\\f0\\b This is the body of the RTF document.}",
                     stylesheet = TRUE) {
  rtf <- list(
    start = "{\\rtf1\\ansi\\deff0{\\fonttbl{\\f0 Arial;}}",
    body  = body,
    end   = "}"
  )
  if (stylesheet) rtf <- rtf_insert_stylesheet_headings(rtf)
  rtf
}

caption <- "This is the body of the RTF document."

# Input validation ------------------------------------------------------------

test_that("rtf_heading error when RTF object is incomplete", {
  rtf <- list(
    start = "{\\rtf1\\ansi\\deff0{\\fonttbl{\\f0 Arial;}}",
    end = "}"
    )
  
  expect_error(rtf_insert_heading(rtf,2,"table title",1), "must be of length 3")
})

test_that("rtf_heading error when input is not a list", {
  expect_error(rtf_insert_heading("not a list", 2, caption, 1), "must be of class 'list'")
  expect_error(rtf_insert_heading(c(start = "a", body = "b", end = "c"), 2, caption, 1),
               "must be of class 'list'")
})

test_that("rtf_heading error when element names are wrong", {
  rtf <- list(a = "x", body = "y", end = "z")
  expect_error(rtf_insert_heading(rtf, 2, caption, 1), "elements start, body, and end")
})

test_that("rtf_heading error when elements are out of order", {
  rtf <- make_rtf()[c("body", "start", "end")]
  expect_error(rtf_insert_heading(rtf, 2, caption, 1), "elements start, body, and end")
})

test_that("rtf_heading error when no stylesheet defined", {
  rtf <- make_rtf(stylesheet = FALSE)
  expect_error(rtf_insert_heading(rtf,2,"table title",1), "stylesheet defined")
})

test_that("rtf_heading error when bad level entered", {
  rtf <- make_rtf()
  for (bad in list(0, 5, 8, -1, 2.5, "two")) {
    expect_error(rtf_insert_heading(rtf, bad, caption, 1), "Heading level must have a value")
  }
})

test_that("rtf_heading error when requested level missing from stylesheet", {
  rtf <- make_rtf(stylesheet = FALSE)
  rtf$start <- paste0(rtf$start, "{\\stylesheet{\\s1 heading 1;}}")
  expect_error(rtf_insert_heading(rtf, 2, caption, 1), "must have an s2 style defined")
})

# Heading insertion -----------------------------------------------------------

test_that("rtf_heading correctly inserts heading", {
  rtf <- rtf_insert_heading(rtf           = make_rtf(),
                            heading_level = 2,
                            caption       = caption,
                            font_family   = 1)
  
  expect_identical(rtf$body, paste0("\\s2{\\f0\\b ", caption, "}"))
})

test_that("rtf_heading works for every heading level 1-4", {
  for (lvl in 1:4) {
    rtf <- rtf_insert_heading(make_rtf(), lvl, caption, 1)
    expect_true(startsWith(rtf$body, paste0("\\s", lvl, "{\\f0\\b ")))
  }
})

test_that("rtf_heading maps font_family to zero-based RTF font index", {
  rtf <- make_rtf(body = paste0("{\\f5\\b ", caption, "}"))
  out <- rtf_insert_heading(rtf, 3, caption, font_family = 6)
  expect_identical(out$body, paste0("\\s3{\\f5\\b ", caption, "}"))
  
  # Mismatched font leaves body unchanged
  out_wrong <- rtf_insert_heading(rtf, 3, caption, font_family = 1)
  expect_identical(out_wrong$body, rtf$body)
})

test_that("rtf_heading leaves start and end unchanged", {
  rtf <- make_rtf()
  out <- rtf_insert_heading(rtf, 2, caption, 1)
  expect_identical(out$start, rtf$start)
  expect_identical(out$end, rtf$end)
  expect_named(out, c("start", "body", "end"))
})

test_that("rtf_heading ignores non-bold caption", {
  rtf <- make_rtf(body = paste0("{\\f0 ", caption, "}"))
  out <- rtf_insert_heading(rtf, 2, caption, 1)
  expect_identical(out$body, rtf$body)
})

test_that("rtf_heading treats caption literally, not as a regex", {
  cap <- "Table 1. Mean (SD) [n=10] + 5% $x^2$ a|b"
  rtf <- make_rtf(body = paste0("{\\f0\\b ", cap, "}"))
  out <- rtf_insert_heading(rtf, 1, cap, 1)
  expect_identical(out$body, paste0("\\s1{\\f0\\b ", cap, "}"))
})

test_that("rtf_heading tags every occurrence (e.g. repeated page titles)", {
  one <- paste0("{\\f0\\b ", caption, "}")
  rtf <- make_rtf(body = paste(one, "\\page", one))
  out <- rtf_insert_heading(rtf, 2, caption, 1)
  expect_equal(lengths(regmatches(out$body, gregexpr("\\s2{", out$body, fixed = TRUE))), 2)
})

test_that("rtf_heading quietly fails when caption not entered", {
  rtf <- rtf_insert_heading(rtf           = make_rtf(),
                            heading_level = 2,
                            caption       = paste0("X", caption),
                            font_family   = 1)
  expect_false(grepl("s2", rtf$body))
})

test_that("rtf_heading works on r2rtf-encoded output", {
  rtf <- head(iris) |>
    r2rtf::rtf_title("My title", text_format = "b", text_font = 6) |>
    r2rtf::rtf_body() |>
    r2rtf::rtf_encode() |>
    rtf_insert_stylesheet_headings()
  out <- rtf_insert_heading(rtf, 2, "My title", font_family = 6)
  expect_true(grepl("\\s2{\\f5\\b My title", out$body, fixed = TRUE))
})
