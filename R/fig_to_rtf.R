#' Output a figure to RTF with opinionated formatting.
#' 
#' \code{fig_to_rtf} is a convenience wrapper around \code{r2rtf} functionality
#'   for outputting a plot object to RTF. 
#'
#' @param plot_obj plot object. An object of class `ggplot` or `recordedplot`.
#'   `ggplot` objects are rendered with \code{ggplot2::ggsave()}; `recordedplot` objects
#'   (e.g., from \code{grDevices::recordPlot()}) are rendered with \code{grDevices::png()}
#'   and \code{grDevices::replayPlot()}.
#' 
#' @param file_name character. File path where the RTF file will be saved. Required.
#'   Strongly suggested to not include spaces in the file name to avoid issues with the bookmark functionality.
#'
#' @param header_page character. Header text for the page, typically the name of the study.
#' 
#' @param figure_title character. Title of the figure, the figure caption. Required.
#' 
#' @param footnote_figure character vector. Footnotes for the figure, if any.
#'  
#' @param footer_snapshot character. Data snapshot used, placed in top row of the page footer. Required.
#' 
#' @param path_program character. Path to the program that generated the figure, e.g., "path/to/program.R",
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
#' @param font_size_header numeric. Font size for the header and footer text. Default is 10.
#' 
#' @param fig_width numeric. Width of the figure in inches. Must be a single positive number. Default is 5.
#' 
#' @param fig_height numeric. Height of the figure in inches. Must be a single positive number. Default is 5.
#' 
#' @param orientation character. Orientation of the page. Must be one of "portrait" or "landscape".
#'   Default is "landscape".
#'  
#' @param margin numeric vector of length 6. The values set left, right, top, bottom, header and footer
#'   margins in order. Default is \code{c(1, 1, 0.75, 0.75, 0.5, 0.5)}.
#' 
#' @param title_as_heading numeric. Word heading level for the figure title. Must be 0 (no heading)
#'   or one of 1, 2, 3, or 4. Default is 2.
#'  
#' @param bookmark logical. If TRUE, a bookmark will be created in the RTF file with the same name as the 
#'   file (without extension).
#' 
#' @param bookmark_inc_title logical. If TRUE, the bookmark will be placed in the RTF file 
#'   such that the title of the figure is included. Otherwise, the title is excluded. Default is FALSE.
#'   
#' @param output logical. If TRUE, the RTF file will be written to the location specified in \code{file_name}.
#'   Otherwise, the RTF object is returned. Default is TRUE.
#' 
#' @details \code{fig_to_rtf} creates a formatted RTF file from a figure input.
#'
#' @returns An RTF file \code{file_name} when \code{output} is TRUE, otherwise an RTF object is returned.
#'
#' @examples
#' library(ggplot2)
#' plt <- ggplot(data    = mtcars, 
#'               mapping = aes(x=.data$mpg, y=.data$disp)) +
#'   geom_point() +
#'   theme_classic()
#' 
#' fig_to_rtf(plot_obj        = plt,
#'            file_name       = "MyFigure.rtf", 
#'            figure_title    = "Figure 1. My figure",
#'            footer_snapshot = "Analysis 2025", 
#'            path_program    = "C:\\\\program\\\\path\\\\code.r",
#'            path_output     = "C:\\\\output\\\\path\\\\MyFigure.rtf",
#'            fig_width       = 7, 
#'            fig_height      = 3.2,
#'            output          = FALSE)
#' 
#' # Base R plot captured with recordPlot()
#' grDevices::pdf(NULL)
#' grDevices::dev.control("enable")
#' plot(mtcars$mpg, mtcars$disp, pch = 16)
#' plt_record <- grDevices::recordPlot()
#' invisible(grDevices::dev.off())
#' 
#' fig_to_rtf(plot_obj        = plt_record,
#'            file_name       = "MyRecordedFigure.rtf", 
#'            figure_title    = "Figure 2. My recorded figure",
#'            footer_snapshot = "Analysis 2025", 
#'            path_program    = "C:\\\\program\\\\path\\\\code.r",
#'            fig_width       = 7, 
#'            fig_height      = 5,
#'            output          = FALSE)
#' 
#' @importFrom ggplot2 ggsave
#' @importFrom r2rtf rtf_read_figure rtf_figure rtf_page rtf_title rtf_page_header rtf_page_footer rtf_encode write_rtf
#' @importFrom tools file_path_sans_ext
#' @importFrom grDevices png dev.off replayPlot
#'
#' @export
fig_to_rtf <- function(plot_obj, file_name, 
                       org, header_page, 
                       figure_title, footnote_figure,
                       footer_snapshot, path_program, path_output,
                       font_family=6,
                       font_size_header=10,
                       fig_width=5, fig_height=5,
                       orientation="landscape",
                       margin=c(1,1, 0.75, 0.75, 0.5, 0.5),
                       title_as_heading = 2,
                       bookmark=TRUE,
                       bookmark_inc_title=FALSE,
                       output=TRUE){
  
  #-----------------------------------------------------------------------------
  # Check inputs
  #-----------------------------------------------------------------------------
  # Return error if required values not entered
  if(missing(plot_obj)) stop("Plot object 'plot_obj' is required.")
  if(missing(file_name)) stop("File save path 'file_name' is required.")  
  if(missing(figure_title)) stop("Figure title 'figure_title' is required.")  
  if(missing(footer_snapshot)) stop("Footer snapshot 'footer_snapshot' is required.")  
  if(missing(path_program)) stop("Path to program 'path_program' is required.")  
  
  # Check class
  if(!inherits(plot_obj, c("ggplot", "recordedplot"))){
    stop("Plot object 'plot_obj' must be of class 'ggplot' or 'recordedplot'.")
  }
  
  # Return error if incorrect values entered
  if(!font_family %in% 1:10) stop("Invalid font_family entered. See r2rtf:::font_type() for valid options.")
  orientation <- .check_orientation(orientation)
  .check_title_as_heading(title_as_heading)
  .check_margin(margin)
  .check_fig_dim(fig_width, "fig_width")
  .check_fig_dim(fig_height, "fig_height")
  
  # Set up defaults if not entered
  if(missing(org)) org <- ""
  if(missing(header_page)) header_page <- ""
  if(missing(path_output)) path_output <- .default_path_output(file_name)
  if(missing(footnote_figure)) footnote_figure <- NULL

  #-----------------------------------------------------------------------------
  # Write figure to temp png
  #-----------------------------------------------------------------------------
  filename <- tempfile(fileext = ".png")
  on.exit(unlink(filename), add = TRUE)
  
  # Check recordedplot first: ggsave() cannot render it, even if it also carries a ggplot class
  if(inherits(plot_obj, "recordedplot")){
    .write_recordedplot_png(plot_obj, filename, fig_width, fig_height)
  } else{
    ggsave(filename = filename, 
           plot     = plot_obj,
           width    = fig_width,
           height   = fig_height,
           units    = "in",
           dpi      = 300)
  }
  
  #-----------------------------------------------------------------------------
  # Set up page header and footer
  #-----------------------------------------------------------------------------
  header_page <- .build_header_lines(org, header_page)
  hdr_twips   <- .calc_hdr_twips(orientation, margin)
  footer_page <- .build_footer_lines(footer_snapshot, path_program, path_output)
  
  out <- rtf_read_figure(filename)
  
  out <- rtf_page(out,
                  orientation  = orientation,
                  col_width    = ifelse(orientation == "portrait", 6.5, 9),
                  margin       = margin,
                  border_first = "single", 
                  border_last  = "single",
                  nrow         = 1000) 
  
  out <- rtf_title(out,
                   title = figure_title, 
                   text_format="b", 
                   text_justification="l",
                   text_font = font_family)
  
  attr_title <- attr(out, "rtf_title")
  
  out <- rtf_page_header(out, 
                         text=header_page, 
                         text_font_size = font_size_header, 
                         text_justification="l",
                         text_font = font_family,
                         text_format = "b")
  
  if(!is.null(footnote_figure)){
    out <- rtf_footnote(out,
                        footnote = footnote_figure,
                        text_font = font_family)
  }
  
  out <- rtf_page_footer(out, 
                         text               = footer_page,
                         text_font_size     = font_size_header,
                         text_justification = "l",
                         text_convert       = FALSE,
                         text_font          = font_family,
                         text_format        = "b") 
  
  out <- rtf_figure(out,
                    fig_width = fig_width, 
                    fig_height = fig_height)
  
  out <- rtf_encode(out, doc_type = "figure") 
  
  if(title_as_heading %in% 1:4){
    # Check that title is bold, if not, raise an error
    if(attr(attr_title, "text_format")[1] != "b") stop("Figure title must be bold to insert as heading.")
    
    # Insert a stylesheet defining heading style
    out <- rtf_insert_stylesheet_headings(out)
    
    # Insert heading
    out <- rtf_insert_heading(out, heading_level=title_as_heading, caption = figure_title, font_family = font_family)  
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

#' Render a recordedplot to PNG, always closing the device it opens
#' @noRd
.write_recordedplot_png <- function(plot_obj, filename, width, height) {
  png(filename = filename, width = width, height = height, units = "in", res = 300)
  dev <- grDevices::dev.cur()
  on.exit(if (dev %in% grDevices::dev.list()) dev.off(dev), add = TRUE)
  replayPlot(plot_obj)
  invisible(filename)
}