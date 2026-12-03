library(Friedman)

# A small, fully specified example checks values rather than just object types.
scores <- data.frame(
  "Student Name" = c("Ana", "Luis", "Maria", "Ana", "Jose"),
  "Final Score" = c(90, NA, 85, 90, NA),
  "Attendance" = c(10, 9, NA, 10, 8),
  check.names = FALSE
)
original <- scores

missing <- missing_summary(scores)
stopifnot(
  identical(missing$column, names(scores)),
  identical(missing$missing_count, c(0L, 2L, 1L)),
  identical(missing$missing_percent, c(0, 40, 20)),
  identical(find_duplicates(scores), scores[4, , drop = FALSE]),
  identical(find_duplicates(scores, TRUE), scores[c(1, 4), , drop = FALSE])
)

cleaned <- clean_names(scores)
stopifnot(
  identical(names(cleaned), c("student_name", "final_score", "attendance")),
  identical(unname(cleaned), unname(scores)),
  identical(scores, original)
)

# Duplicates can contain NA. Factors and Date columns keep their types.
typed <- data.frame(
  group = factor(c("A", "B", "A")),
  day = as.Date(c("2026-11-01", "2026-11-02", "2026-11-01")),
  value = c(NA, 2, NA)
)
stopifnot(identical(find_duplicates(typed), typed[3, , drop = FALSE]))
stopifnot(identical(clean_names(typed), typed))

# Empty data and data with no duplicates keep usable output shapes.
empty <- scores[FALSE, , drop = FALSE]
stopifnot(
  all(missing_summary(empty)$missing_count == 0L),
  all(is.na(missing_summary(empty)$missing_percent)),
  identical(find_duplicates(empty), empty),
  identical(find_duplicates(scores[1:3, ]), empty)
)
no_columns <- data.frame(row.names = c("a", "b", "c"))
stopifnot(
  identical(names(missing_summary(no_columns)),
            c("column", "missing_count", "missing_percent")),
  nrow(missing_summary(no_columns)) == 0L,
  identical(find_duplicates(no_columns), no_columns[2:3, , drop = FALSE]),
  identical(find_duplicates(no_columns, TRUE), no_columns),
  ncol(clean_names(no_columns)) == 0L
)

# Names remain unique even when a generated suffix already exists.
awkward <- data.frame(matrix(1:10, nrow = 1))
names(awkward) <- c("A B", "A-B", "a_b_1", "", NA, "123", "if",
                    "while", "StudentName", "!!!")
new_names <- names(clean_names(awkward))
stopifnot(
  identical(new_names[1:3], c("a_b", "a_b_2", "a_b_1")),
  identical(new_names[4:10], c("column", "column_1", "x_123", "if_",
                              "while_", "studentname", "column_2")),
  anyDuplicated(new_names) == 0L,
  identical(names(clean_names(clean_names(awkward))), new_names),
  identical(names(awkward)[1], "A B")
)

# The report's method must dispatch and return the report invisibly.
report <- data_check(scores)
printed <- capture.output(result <- withVisible(print(report)))
stopifnot(
  identical(class(report), "friedman_check"),
  identical(report$missing, missing),
  identical(report$duplicate_rows, scores[4, , drop = FALSE]),
  identical(report$name_changes$cleaned, names(cleaned)),
  any(grepl("Duplicate rows after the first: 1", printed, fixed = TRUE)),
  identical(result$value, report),
  identical(result$visible, FALSE)
)
invisible(capture.output(print(data_check(empty))))
invisible(capture.output(print(data_check(no_columns))))
invisible(capture.output(print(data_check(awkward))))

# Invalid inputs fail with an informative error rather than a partial result.
for (fun in list(missing_summary, find_duplicates, clean_names, data_check)) {
  error <- tryCatch(fun(1:3), error = identity)
  stopifnot(inherits(error, "error"),
            grepl("data frame", conditionMessage(error), fixed = TRUE))

  nested <- data.frame(id = 1:2)
  nested$values <- list(1:2, 3:4)
  stopifnot(inherits(tryCatch(fun(nested), error = identity), "error"))

  matrix_column <- data.frame(id = 1:2)
  matrix_column$values <- matrix(1:4, nrow = 2)
  stopifnot(inherits(tryCatch(fun(matrix_column), error = identity), "error"))
}
for (value in list(NA, NULL, c(TRUE, FALSE), "TRUE", 1)) {
  stopifnot(inherits(tryCatch(find_duplicates(scores, value), error = identity),
                     "error"))
}
