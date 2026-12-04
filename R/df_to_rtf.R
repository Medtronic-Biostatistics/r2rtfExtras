#' Output a data frame to a table in RTF with opinionated formatting.
#' 
#' \code{df_to_rtf} is a convenience wrapper around \code{r2rtf} functionality
#'   for outputting an RTF table, optionally with one or more column-spanning headers. 
#'
#' @param df data.frame. Data frame to be output to RTF. Required.
#' 
#' @param file_name character. File path where the RTF file will be saved. Required.
#'   It is recommended to not include spaces in the file name to avoid issues with the bookmark functionality.
#'
#' @param header_page character. Header text for the page, typically the name of the study.
#' 
#' @param table_title character. Title of the table, the table caption. Required.
#' 
#' @param header_table0 character vector. Column spanning header for the table. Length of vector
#'   should be less than number of columns in \code{df}. Optional. 
#' 
#' @param header_table1 character vector. Column headers for the table. Length of vector
#'  must equal number of columns in \code{df}.
#' 
#' @param col_widths0 numeric vector. Relative widths for the column spanning header.
#'   Optional. Only used if \code{header_table0} is entered. The total sum of 
#'   \code{col_widths0} must equal the total sum of \code{col_widths1}.
#' 
#' @param col_widths1 numeric vector. Relative widths for the column headers. Length of vector
#'   must equal number of columns in \code{df}. Default is equal widths.
#' 
#' @param col_just0 character vector. Justification for the column spanning header.
#'   Optional. Only used if \code{header_table0} is entered.
#' 
#' @param col_just1 character vector. Justification for the column headers.
#' 
#' @param border_top1 character vector. Border style for the top border of each column header.
#'   Optional. Length of vector must equal number of columns in \code{df}.
#' 
#' @param footnote_table character vector. Footnotes for the table, if any.
#'
#' @param cell_indents numeric vector. Indentation for each cell in the table, in twips. Default
#'   is 0, no indentation. If supplied, \code{cell_indents} must be a vector of length
#'   \code{nrow(df)*ncol(df)}; or a matrix with same dimensions as \code{df}.
#'   With vector input, the first value controls the indentation of the cell at row 1, column 1; 
#'   the second value controls the indentation of the cell at row 1, column 2; and so on.
#'   
#' @param footer_snapshot character. Data snapshot used, placed in top row of the page footer. Required.
#' 
#' @param path_program character. Path to the program that generated the table, e.g., "path/to/program.R",
#'   placed in second row of the footer. Required. 
#' 
#' @param path_output character. Path to the output file, e.g., "path/to/output.rtf",
#'   placed in third row of the footer. If not entered, will use \code{file_name}.
#'   
#' @param org character. Organization name, placed in the top line of the page header,
#'   left-aligned on the same line as the right-aligned page number. Default is "" (no organization name).
#' 
#' @param font_family numeric. Font family for the RTF document. Default is 6 (Calibri).
#'   See \code{r2rtf:::font_type()} for other options.
#' 
#' @param font_face character. Font face for the RTF document. Default is NULL for normal.
#'   See \code{r2rtf:::text_format()} for other options. You may specify cell-specific formatting 
#'   using a matrix with the same dimensions as \code{df}.
#'   
#' @param font_size numeric. Font size for the body of the table, including table text,
#'   column headers, and table footnote. Default is 10.
#'   
#' @param font_size_header numeric. Font size for the header and footer text. Default is 10.
#'   
#' @param col_header_bg_color character. Background color for the column header rows, default is \code{"gray94"}. 
#'   
#' @param orientation character. Orientation of the page. Must be one of "portrait" or "landscape".
#'   Default is "landscape".
#'  
#' @param margin numeric vector of length 6. The values set left, right, top, bottom, header and footer
#'   margins in order. Default is \code{c(1, 1, 0.75, 0.75, 0.5, 0.5)}.
#' 
#' @param title_as_heading numeric. Word heading level for the table title. Must be 0 (no heading)
#'   or one of 1, 2, 3, or 4. Default is 2.
#' 
#' @param bookmark logical. If TRUE, a bookmark will be created in the RTF file with the same name as the 
#'   file (without extension).
#' 
#' @param bookmark_inc_title logical. If TRUE, the bookmark will be placed in the RTF file 
#'   such that the title of the table is included. Otherwise, the title is excluded. Default is FALSE.
#'   
#' @param output logical. If TRUE, the RTF file will be written to the location specified in \code{file_name}.
#'   Otherwise, the RTF object is returned. Default is TRUE.
#'  
#' @details \code{df_to_rtf} creates a formatted RTF file from a data frame input with optional
#'   colspans in the column headers. See examples for how to specify colspans. 
#'
#' @returns An RTF file \code{file_name} when \code{output} is TRUE, otherwise an RTF object is returned.
#'
#' @examples
#' df <- data.frame(Col1="1", Col2="2", Col3="3", Col4="4", Col5="5")
#' 
#' # Example: simple table without colspans
#' df_to_rtf(df              = df,
#'           file_name       = "MyTable.rtf", 
#'           table_title     = "Table 1. My table",
#'           col_widths1     = c(3, 2, 2, 2, 2),
#'           col_just1       = c("l", "c", "c", "c", "c"),
#'           footer_snapshot = "Analysis 2025", 
#'           path_program    = "C:\\\\program\\\\path\\\\code.r",
#'           path_output     = "C:\\\\output\\\\path\\\\MyTable.rtf",
#'           output          = FALSE)
#' 
#' 
#' # Example: table with colspans
#' # - Cspan1 spans Col2 and Col3, Cspan2 spans Col4 and Col5
#' df_to_rtf(df              = df,
#'           file_name       = "MyColSpanTable.rtf", 
#'           table_title     = "Table 1. My table",
#'           header_table0   = c(" ", "Cspan1", "Cspan2"), 
#'           col_widths0     = c(3, 4, 4),
#'           col_widths1     = c(3, 2, 2, 2, 2),
#'           col_just0       = c("l", "c", "c"), 
#'           col_just1       = c("l", "c", "c", "c", "c"),
#'           footer_snapshot = "Analysis 2025", 
#'           path_program    = "C:\\\\program\\\\path\\\\code.r",
#'           path_output     = "C:\\\\output\\\\path\\\\MyColSpanTable.rtf",
#'           output          = FALSE)
#' 
#' # Example: cell specific formatting
#' df <- data.frame(Col1=c("C1R1", "C1R2"), Col2=c("C2R1", "C2R2"), 
#'                  Col3=c("C3R1", "C3R2"), Col4=c("C4R1", "C4R2"), 
#'                  Col5=c("C5R1", "C5R2"))
#' 
#' fmt <- matrix("", nrow = nrow(df), ncol = ncol(df))
#' fmt[1, 1] <- "b"
#' 
#' cell_indents      <- matrix(0, nrow = nrow(df), ncol = ncol(df))
#' cell_indents[2,1] <- 200
#' 
#' df_to_rtf(df              = df,
#'           file_name       = "MyCellSpecificTable.rtf", 
#'           table_title     = "Table 1. My table",
#'           font_face       = fmt,
#'           col_widths1     = c(3, 2, 2, 2, 2),
#'           col_just1       = c("l", "c", "c", "c", "c"),
#'           footer_snapshot = "Analysis 2025", 
#'           path_program    = "C:\\\\program\\\\path\\\\code.r",
#'           path_output     = "C:\\\\output\\\\path\\\\MyCellSpecificTable.rtf",
#'           cell_indents    = cell_indents,
#'           output          = FALSE)
#'
#' @importFrom r2rtf rtf_page rtf_page_header rtf_title rtf_colheader rtf_body rtf_footnote rtf_page_footer rtf_encode write_rtf
#' @importFrom tools file_path_sans_ext
#' 
#' @export
df_to_rtf <- function(df, file_name, org, header_page, table_title, 
                      header_table0, header_table1,
                      col_widths0,col_widths1,
                      col_just0, col_just1,border_top1,
                      footnote_table,cell_indents,
                      footer_snapshot, path_program, path_output,
                      font_family=6,
                      font_face=NULL,
                      font_size=10,
                      font_size_header=10,
                      col_header_bg_color="gray94",
                      orientation="landscape",
                      margin=c(1,1, 0.75, 0.75, 0.5, 0.5),
                      title_as_heading=2,
                      bookmark=TRUE,
                      bookmark_inc_title=FALSE,
                      output=TRUE){
  
  #-----------------------------------------------------------------------------
  # Check inputs
  #-----------------------------------------------------------------------------
  # Check if colspans were entered
  has_colspans <- !missing(header_table0)
  
  # Return error if required values not entered
  if(missing(df)) stop("Data frame 'df' is required.")
  if(missing(file_name)) stop("File save path 'file_name' is required.")  
  if(missing(table_title)) stop("Table caption 'table_title' is required.")  
  if(missing(footer_snapshot)) stop("Footer snapshot 'footer_snapshot' is required.")  
  if(missing(path_program)) stop("Path to program 'path_program' is required.")  
  
  # Return error if incorrect values entered
  if(!font_family %in% 1:10) stop("Invalid font_family entered. See r2rtf:::font_type() for valid options.")
  orientation <- .check_orientation(orientation)
  .check_title_as_heading(title_as_heading)
  .check_margin(margin)
  if(!missing(header_table1) && length(header_table1) != ncol(df)){
    stop("Length of 'header_table1' must equal number of columns in 'df' (", ncol(df), ").")
  }
  if(!missing(col_widths1) && length(col_widths1) != ncol(df)){
    stop("Length of 'col_widths1' must equal number of columns in 'df' (", ncol(df), ").")
  }
  if(!missing(cell_indents) && length(cell_indents) != nrow(df) * ncol(df)){
    stop("Size of 'cell_indents' must equal nrow(df) * ncol(df) (", nrow(df) * ncol(df), ").")
  }
  
  # Set up defaults if not entered
  if(missing(org)) org <- ""
  if(missing(header_page)) header_page <- ""
  if(missing(header_table1)) header_table1 <- names(df)
  if(missing(col_widths1)) col_widths1 <- rep(1, ncol(df))
  if(missing(col_just1)) col_just1 <- rep("l",length(col_widths1))
  if(missing(border_top1)) border_top1 <- rep("single",length(col_widths1))
  if(missing(cell_indents)) cell_indents <- rep(0,nrow(df)*ncol(df))
  if(missing(footnote_table)) footnote_table <- NULL
  if(missing(path_output)) path_output <- .default_path_output(file_name)

  # Colspan-specific checks and defaults
  if(has_colspans){
    # Return error if required values not entered or entered incorrectly
    if(missing(col_widths0)) stop("Column widths for spanning header 'col_widths0' are required.")
    if(abs(sum(col_widths0) - sum(col_widths1)) > 1e-6) stop("Sum of 'col_widths0' must equal sum of 'col_widths1'.")  
    if(length(header_table0) > ncol(df)) stop("Length of 'header_table0' must be less than or equal to number of columns in 'df'.")
    
    # Set up defaults if not entered
    if(missing(col_just0)) col_just0 <- rep("l",length(col_widths0))
  }
  
  #-----------------------------------------------------------------------------
  # Set up page header and footer
  #-----------------------------------------------------------------------------
  header_page <- .build_header_lines(org, header_page)
  hdr_twips   <- .calc_hdr_twips(orientation, margin)
  footer_page <- .build_footer_lines(footer_snapshot, path_program, path_output)
  
  out <- rtf_page(df,
                  orientation  = orientation,
                  col_width    = ifelse(orientation == "portrait", 6.5, 9),
                  margin       = margin,
                  border_first = "single", 
                  border_last  = "single",
                  nrow         = 1000) 
  
  out <- rtf_page_header(out, 
                         text=header_page, 
                         text_font_size = font_size_header, 
                         text_justification="l",
                         text_font = font_family,
                         text_format = "b")
  
  out <- rtf_title(out, 
                   title = table_title, 
                   text_format="b", 
                   text_justification="l",
                   text_font = font_family)
  
  attr_title <- attr(out, "rtf_title")
  
  if(has_colspans){
    out <- rtf_colheader(out, 
                         colheader = paste0(header_table0, collapse="|"),
                         col_rel_width = col_widths0,
                         text_format = "b",
                         text_font_size = font_size,
                         text_justification = col_just0,
                         text_background_color=col_header_bg_color,
                         text_font = font_family)
  }
  
  out <- rtf_colheader(out, 
                       colheader = paste0(header_table1, collapse="|"),
                       col_rel_width = col_widths1,
                       border_top = border_top1,
                       text_format = "b",
                       text_font_size = font_size,
                       text_justification = col_just1,
                       text_background_color=col_header_bg_color,
                       text_font = font_family)
  
  out <- rtf_body(out, 
                  col_rel_width = col_widths1,
                  text_indent_left=cell_indents,
                  text_font_size = font_size,
                  text_justification = col_just1,
                  border_top = "single",
                  border_bottom = "single",
                  text_format = font_face,
                  text_font = font_family)
  
  if(!is.null(footnote_table)){
    out <- rtf_footnote(out,
                        text_font_size = font_size,
                        footnote = footnote_table,
                        text_font = font_family)
  }
  
  out <- rtf_page_footer(out, 
                         text               = footer_page,
                         text_font_size     = font_size_header,
                         text_justification = "l",
                         text_convert       = FALSE,
                         text_font          = font_family,
                         text_format        = "b") 
  
  out <- rtf_encode(out) 
  
  if(title_as_heading %in% 1:4){
    # Check that title is bold, if not, raise an error
    if(attr(attr_title, "text_format")[1] != "b") stop("Table title must be bold to insert as heading.")
    
    # Insert a stylesheet defining heading style
    out <- rtf_insert_stylesheet_headings(out)
    
    # Insert heading
    out <- rtf_insert_heading(out, heading_level=title_as_heading, caption = table_title, font_family = font_family)  
  }
  
  # Insert tab stop in header to right-align page number
  out <- rtf_tabstop(out, twips=hdr_twips, type="header")
  
  # Insert tab stop in footer to right-align creation date
  out <- rtf_tabstop(out, twips=hdr_twips, type="footer")
  
  # Set up bookmark
  if(bookmark){
    bookmark_name <- file_path_sans_ext(basename(file_name))
    out <- rtf_bookmark(out, bookmark_name, bookmark_inc_title)
  }
  
  if(output){
    write_rtf(out, file = file_name)  
  } else{
    return(out)
  }
  
}