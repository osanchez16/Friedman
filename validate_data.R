# Internal input check shared by the four public functions.
validate_data <- function(data) {
  if (!is.data.frame(data)) {
    stop("Please provide a data frame.", call. = FALSE)
  }

  supported <- vapply(data, function(column) {
    is.atomic(column) && is.null(dim(column))
  }, logical(1))

  if (any(!supported)) {
    stop("List and matrix columns are not supported.", call. = FALSE)
  }

  invisible(NULL)
}
