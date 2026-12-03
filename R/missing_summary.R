
#' Summarize Missing Values
#'
#' Count missing values and calculate their percentage in each column.
#'
#' @param data A data frame with one-dimensional atomic columns, such as
#'   numeric, character, logical, factor, or Date columns. List and matrix
#'   columns are not supported.
#' @return A data frame containing column names, missing counts,
#'   and missing percentages. Percentages are NA when there are no rows.
#' @details Missing values are identified with \code{is.na()}, so numeric
#'   \code{NaN} values are counted too. Blank strings and values such as
#'   \code{-999} are not treated as missing. The input is not changed.
#' @seealso \code{\link{data_check}}
#' @export
#' @examples
#' scores <- data.frame(
#'   student = c('Ana', 'Luis', 'Maria'),
#'   grade = c(90, NA, 85)
#' )
#' missing_summary(scores)
missing_summary <- function(data) {

  validate_data(data)

  missing_count <- vapply(data, function(column) sum(is.na(column)), numeric(1))

  if (nrow(data) == 0) {
    missing_percent <- rep(NA_real_, ncol(data))
  } else {
    missing_percent <- round(
      missing_count / nrow(data) * 100, 2
    )
  }

  results <- data.frame(
    column = as.character(names(data)),
    missing_count = as.integer(missing_count),
    missing_percent = as.numeric(missing_percent),
    row.names = NULL
  )

  return(results)
}

