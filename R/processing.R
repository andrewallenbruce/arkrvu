#' Process RVU Zip File Link Table
#'
#' Processes the downloaded table of RVU source zip file links from the CMS
#' website. Used internally to populate and update the `rvu_zip_links` dataset.
#'
#' @param x `<data.frame>` output of [download_rvu_zip_links()]
#' @returns `<tibble>` containing information about RVU source files
#' @examplesIf FALSE
#' process_rvu_zip_links(download_rvu_zip_links(2024))
#' @keywords internal
#' @export
process_rvu_zip_links <- function(x) {
  x <- purrr::map(x, parse_rvu_zip_link) |>
    collapse::rowbind() |>
    collapse::qTBL()

  x <- collapse::av(
    x,
    column = cheapr::case(
      stringr::str_detect(
        x$info,
        "Physician Fee Schedule|PFS Relative Value Files|revised|revisions|changes"
      ) ~ "description",
      stringr::str_detect(x$info, "MB$") ~ "size",
      stringr::str_detect(x$info, "[Uu]pdated|Posted") ~ "updated",
      .default = "file"
    )
  )

  x <- collapse::join(
    collapse::ss(x, x$column %==% "file", c("url", "info")) |>
      rlang::set_names(c("url", "file")),
    collapse::ss(x, x$column %==% "description", c("url", "info")) |>
      rlang::set_names(c("url", "description")),
    on = "url"
  ) |>
    collapse::join(
      collapse::ss(x, x$column %==% "size", c("url", "info")) |>
        rlang::set_names(c("url", "size")),
      on = "url"
    ) |>
    collapse::join(
      collapse::ss(x, x$column %==% "updated", c("url", "info")) |>
        rlang::set_names(c("url", "updated")),
      on = "url"
    )

  x <- collapse::av(
    x,
    year = as.integer(
      vctrs::vec_fill_missing(
        stringr::str_extract(
          x$description,
          "2[012][0-9][0-9]"
        )
      )
    )
  )

  mname <- rlang::set_names(rep.int(1:12, 2L), c(month.name, month.abb))
  monrx <- "(Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:tember)?|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)"
  month <- stringr::str_extract(x$description, stringr::regex(monrx))
  month <- unname(mname[month])

  x <- collapse::av(
    x,
    date = clock::date_build(
      year = x$year,
      month = cheapr::if_else_(cheapr::is_na(x$mon), 1L, x$mon),
      day = 1L
    )
  )
  collapse::colorderv(
    x,
    c("year", "file", "date", "updated", "size", "description", "url")
  ) |>
    collapse::roworderv(c("year", "file"), decreasing = TRUE)
}

#' @noRd
parse_rvu_zip_link <- function(x) {
  cheapr::new_df(
    .args = list(
      url = stringr::str_c(
        "https://www.cms.gov",
        rvest::html_elements(x, css = "a") |>
          rvest::html_attr("href") |>
          collapse::funique() |>
          stringr::str_subset(".zip") |>
          stringr::str_remove(stringr::fixed(" /apps/ama/license.asp?file="))
      ),
      info = rvest::html_elements(x, css = ".field") |>
        rvest::html_text2() |>
        collapse::funique() |>
        stringr::str_subset("Dynamic List", negate = TRUE) |>
        stringr::str_subset("File Name|Description|File Size|Downloads") |>
        stringr::str_replace_all("\\n", " ") |>
        stringr::str_remove_all("File Name |Description |File Size |Downloads ")
    )
  )
}
