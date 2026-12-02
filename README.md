# Friedman

Simple tools for checking a small data frame before analysis.

Friedman summarizes missing values, finds repeated rows, and standardizes
column names. A combined report helps students review these issues in one
place. The checks do not remove records or fill in missing values.

Author: Omar Sanchez. Version: 0.1.0. License: CC0.

## Install

Run this once to install from GitHub:

```r
install.packages("devtools") # Only needed if devtools is not installed
devtools::install_github("osanchez16/Friedman", build_vignettes = TRUE)
```

Then load the package in each new R session:

```r
library(Friedman)
```

The four public functions use base R and have no runtime package imports.
`knitr` and `rmarkdown` are suggested packages for building the optional
vignette, rather than requirements for running the functions. If these
packages are unavailable, install without the vignette:

```r
devtools::install_github("osanchez16/Friedman", build_vignettes = FALSE)
```

## Functions

| Function | What it returns |
| --- | --- |
| `missing_summary(data)` | Column names, missing counts, and missing percentages |
| `find_duplicates(data, include_first = FALSE)` | Repeated rows after their first occurrence |
| `clean_names(data)` | A copy with lowercase, unique column names |
| `data_check(data)` | An S3 report combining all three checks |

The package also defines the registered S3 method `print.friedman_check()`
and one internal helper, `validate_data()`. The helper is not exported.

## Worked example

This small example is created in the code; it is not a bundled dataset.

```r
scores <- data.frame(
  "Student Name" = c("Ana", "Luis", "Maria", "Ana", "Jose"),
  "Final Score" = c(90, NA, 85, 90, NA),
  "Attendance" = c(10, 9, NA, 10, 8),
  check.names = FALSE
)

missing_summary(scores)
```

```text
        column missing_count missing_percent
1 Student Name             0               0
2  Final Score             2              40
3   Attendance             1              20
```

```r
find_duplicates(scores)
```

```text
  Student Name Final Score Attendance
4          Ana          90         10
```

Row 4 repeats row 1 across all columns. To see both rows, use
`find_duplicates(scores, include_first = TRUE)`. The default count refers
to extra occurrences after the first, not every member of a duplicate group.

```r
cleaned_scores <- clean_names(scores)
names(cleaned_scores)
```

```text
[1] "student_name" "final_score"  "attendance"
```

`scores` keeps its original names and values. Save the returned object to
use the cleaned names in later analysis.

```r
report <- data_check(scores)
report
```

```text
Friedman data check
Rows: 5 | Columns: 3
Missing cells: 3 (20.00%)
Duplicate rows after the first: 1
Column names changed by clean_names(): 3

       column missing_count missing_percent
 Student Name             0               0
  Final Score             2              40
   Attendance             1              20
```

## Classes and methods

`data_check()` returns a list with the S3 class `friedman_check`:

```r
class(report)
# [1] "friedman_check"

names(report)
# [1] "n_rows" "n_columns" "missing" "duplicate_rows" "name_changes"

report$duplicate_rows
report$name_changes
```

The five components store the dimensions, missing-value summary, repeated
rows, and original-to-cleaned name mapping. Calling `print(report)` uses
the base `print()` generic, which dispatches to `print.friedman_check()`.
The method displays the report and returns it invisibly. S3 is sufficient
for this small list-based report; the package does not define S4 classes.

## Design choices and limits

- Inputs must be data frames with one-dimensional atomic columns. Numeric,
  character, logical, factor, and Date columns are supported. List and matrix
  columns are rejected with an error.
- Missing means `is.na()` is true, including `NaN`. Empty strings and special
  codes such as `-999` are not counted. With no rows, missing percentages
  are `NA` because there is no denominator.
- Duplicates must match across every column. Matching missing values can
  form duplicates. For zero-column data frames, all rows are empty records,
  so every row after the first is a duplicate.
- Name cleaning uses ASCII letters, digits, and underscores. It handles
  blank names, leading digits, reserved words, and collisions, but does not
  transliterate accented characters or split camelCase.
- The package does not decide whether a duplicate should be removed or how
  missing values should be replaced. Those decisions depend on the data.

These operations also exist in base R and in more extensive packages.
[janitor](https://cran.r-project.org/package=janitor), for example, provides
name cleaning, duplicate exploration, and tabulation tools. Friedman's
contribution is a small, readable workflow for students learning data checks
and package development, with no runtime imports. It does not attempt to
replace a broader cleaning package.

## Documentation and development

Every public function and the S3 method has a help page with arguments,
return values, and runnable examples:

```r
?missing_summary
?find_duplicates
?clean_names
?data_check
?print.friedman_check
browseVignettes("Friedman")
```

The source is in `R/`. Roxygen2 comments generate `man/` help files and
`NAMESPACE`; do not edit those generated files by hand. The tutorial source
is in `vignettes/`, and base R tests are in `tests/check-functions.R`.

`DESCRIPTION` records the author, maintainer email, title, description,
version, R requirement, CC0 license, documentation suggestions, and GitHub
URLs. CC0 permits reuse under the terms in `LICENSE`. There are no bundled
datasets and no `LazyData` field.

From the package project in RStudio, rebuild and check with:

```r
devtools::document()
devtools::check()
devtools::build()
devtools::install()
```

The GitHub folder is the source package. Building produces the bundled
`Friedman_0.1.0.tar.gz`. Installing places the package in an R library;
`library(Friedman)` loads it into memory. Windows and macOS binary packages
must be built on the appropriate platform. This repository provides source,
which can be installed on either platform without compiling package code.

## AI use statement

OpenAI ChatGPT (Codex) assisted with implementing the new functions and S3
method, revising the documentation, drafting the tutorial and example, and
writing and running checks. The starting point was the Assignment 10 Friedman
package supplied by Omar Sanchez, including its original `missing_summary()`
function. The new code and documentation in this update were prepared with
AI assistance; no independent author revisions to this draft are recorded.
