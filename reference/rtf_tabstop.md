# Insert a right-aligned tab stop in the first line of an RTF page header or footer

`rtf_tabstop` inserts a tab stop into the first line of an RTF page
header or footer.

## Usage

``` r
rtf_tabstop(rtf, twips, type = "header")
```

## Arguments

- rtf:

  list. List with 3 elements created by
  [`r2rtf::rtf_encode`](https://merck.github.io/r2rtf/reference/rtf_encode.html).

- twips:

  integer. The position of the tab stop in twips (1440 twips per inch).

- type:

  character. Either "header" or "footer", indicating whether to modify
  the page header or footer.

## Value

The input RTF object with the modified body.

## Details

`rtf_tabstop` modifies the RTF body to insert a right-aligned tab stop.
It is assumed that the first line of the header or footer already
contains a tab character. For example the first line of the header
should be the name of the organization followed by a tab character and
the page number field. The first line of the footer should be the data
(snapshot) information followed by a tab character and the date of
creation.

## Examples

``` r
# Create a simple RTF object with a header that includes a tab character
rtf <- list(
  start = "{\\rtf1\\ansi\\deff0{\\fonttbl{\\f0 Arial;}}",
  body = "{\\header\n{\\pard{Header Left \\tab Header Right}\\par}\n}{\\f0\\b RTF text.}",
  end = "}"
  )
 
# Insert the tab stop
rtf_tabstop(rtf   = rtf, 
            twips = 9360, 
            type = "header")
#> $start
#> [1] "{\\rtf1\\ansi\\deff0{\\fonttbl{\\f0 Arial;}}"
#> 
#> $body
#> [1] "{\\header\n{\\pard\\tqr\\tx9360{Header Left \\tab Header Right}\\par}\n}{\\f0\\b RTF text.}"
#> 
#> $end
#> [1] "}"
#> 
```
