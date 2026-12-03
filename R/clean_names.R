#' Standardize Column Names
#'
#' Return a copy of a data frame with simple, unique column names.
#'
#' @param data A data frame with one-dimensional atomic columns. List and
#'   matrix columns are not supported.
#' @return A data frame with lowercase, unique column names. Column values,
#'   column types, row order, and row names are unchanged.
#' @details Names are converted to lowercase. Runs of characters other than
#'   ASCII letters and digits are replaced with underscores, and leading or
#'   trailing underscores are removed. Missing or empty names become
#'   \code{column}. Names starting with a digit receive the prefix \code{x_}.
#'   Reserved R words receive a trailing underscore. Finally,
#'   \code{make.unique()} adds numeric suffixes to repeated names.
#'
#'   This intentionally small function does not transliterate accented
#'   characters or separate camelCase words. For example, \code{StudentName}
#'   becomes \code{studentname}. The original data frame is not changed.
#' @seealso \code{\link[base]{make.unique}}, \code{\link{data_check}}
#' @examples
#' scores <- data.frame("Student Name" = c("Ana", "Luis"),
#'                      "Final Score" = c(90, 85), check.names = FALSE)
#' names(clean_names(scores))
#' @export
clean_names <- function(data) {
  validate_data(data)

  new_names <- names(data)
  new_names[is.na(new_names)] <- ""
  new_names <- tolower(new_names)
  new_names <- gsub("[^a-z0-9]+", "_", new_names)
  new_names <- gsub("^_+|_+$", "", new_names)
  new_names[new_names == ""] <- "column"

  starts_with_digit <- grepl("^[0-9]", new_names)
  new_names[starts_with_digit] <- paste0("x_", new_names[starts_with_digit])

  reserved <- c("if", "else", "repeat", "while", "function", "for", "in",
                "next", "break")
  reserved_names <- new_names %in% reserved
  new_names[reserved_names] <- paste0(new_names[reserved_names], "_")

  names(data) <- make.unique(new_names, sep = "_")
  data
}
