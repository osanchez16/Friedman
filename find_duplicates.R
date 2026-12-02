#' Find Duplicate Rows
#'
#' Return rows that repeat another row in a data frame.
#'
#' @param data A data frame with one-dimensional atomic columns. List and
#'   matrix columns are not supported.
#' @param include_first A single TRUE or FALSE. If FALSE, return only repeated
#'   occurrences after the first. If TRUE, return every row belonging to a
#'   duplicate group, including the first occurrence.
#' @return A data frame with the matching rows, in their original order,
#'   with their original row names and column types. If no rows match,
#'   returns a data frame with zero rows and the original columns.
#' @details All columns are compared using base R's \code{duplicated()}.
#'   Missing values in the same positions can match. This function does not
#'   remove rows from the input. With zero columns, rows are treated as
#'   identical empty records.
#' @seealso \code{\link[base]{duplicated}}, \code{\link{data_check}}
#' @examples
#' scores <- data.frame(student = c("Ana", "Luis", "Ana"),
#'                      grade = c(90, 85, 90))
#' find_duplicates(scores)
#' find_duplicates(scores, include_first = TRUE)
#' @export
find_duplicates <- function(data, include_first = FALSE) {
  validate_data(data)

  if (!is.logical(include_first) || length(include_first) != 1L ||
      is.na(include_first)) {
    stop("include_first must be a single TRUE or FALSE.", call. = FALSE)
  }

  if (ncol(data) == 0L) {
    repeated <- seq_len(nrow(data)) > 1L
    if (include_first && nrow(data) > 1L) {
      repeated[] <- TRUE
    }
  } else {
    repeated <- duplicated(data)
    if (include_first) {
      repeated <- repeated | duplicated(data, fromLast = TRUE)
    }
  }

  data[repeated, , drop = FALSE]
}
