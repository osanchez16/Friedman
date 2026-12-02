#' Create a Data Check Report
#'
#' Combine missing-value, duplicate-row, and column-name checks in an S3 object.
#'
#' @param data A data frame with one-dimensional atomic columns. List and
#'   matrix columns are not supported.
#' @return An S3 object of class \code{friedman_check}, stored as a list with
#'   five components: \code{n_rows}, \code{n_columns}, \code{missing}
#'   (the output of \code{missing_summary()}), \code{duplicate_rows}
#'   (repeated rows after the first), and \code{name_changes} (a data frame
#'   containing \code{original} and \code{cleaned} column names).
#' @details The report uses the other three public functions. It reports
#'   suggested name changes without applying them to the input. Printing the
#'   object dispatches to \code{print.friedman_check()}.
#' @seealso \code{\link{missing_summary}}, \code{\link{find_duplicates}},
#'   \code{\link{clean_names}}, \code{\link{print.friedman_check}}
#' @examples
#' scores <- data.frame("Student Name" = c("Ana", "Luis", "Ana"),
#'                      "Final Score" = c(90, NA, 90), check.names = FALSE)
#' report <- data_check(scores)
#' report
#' class(report)
#' report$duplicate_rows
#' report$name_changes
#' @export
data_check <- function(data) {
  validate_data(data)

  structure(
    list(
      n_rows = nrow(data),
      n_columns = ncol(data),
      missing = missing_summary(data),
      duplicate_rows = find_duplicates(data),
      name_changes = data.frame(
        original = as.character(names(data)),
        cleaned = as.character(names(clean_names(data))),
        stringsAsFactors = FALSE
      )
    ),
    class = "friedman_check"
  )
}

#' Print a Data Check Report
#'
#' Display the dimensions, missing-value totals, duplicate count, and
#' suggested column-name changes from a Friedman report.
#'
#' @param x An object of class \code{friedman_check}, created by
#'   \code{data_check()}.
#' @param ... Additional arguments accepted for compatibility with the
#'   \code{print()} generic. They are not used.
#' @return The original object \code{x}, invisibly.
#' @details The duplicate count includes repeated occurrences after the first.
#'   The total missing percentage is NA if the data frame has no cells.
#' @seealso \code{\link{data_check}}
#' @examples
#' report <- data_check(data.frame(score = c(90, NA, 90)))
#' print(report)
#' @export
print.friedman_check <- function(x, ...) {
  missing_cells <- sum(x$missing$missing_count)
  total_cells <- as.double(x$n_rows) * x$n_columns
  missing_percent <- if (total_cells == 0) {
    "NA"
  } else {
    sprintf("%.2f", 100 * missing_cells / total_cells)
  }

  original <- x$name_changes$original
  changed_names <- sum(is.na(original) | original != x$name_changes$cleaned)

  cat("Friedman data check\n")
  cat("Rows:", x$n_rows, "| Columns:", x$n_columns, "\n")
  cat("Missing cells: ", missing_cells, " (", missing_percent, "%)\n", sep = "")
  cat("Duplicate rows after the first:", nrow(x$duplicate_rows), "\n")
  cat("Column names changed by clean_names():", changed_names, "\n\n")
  print(x$missing, row.names = FALSE)

  invisible(x)
}
