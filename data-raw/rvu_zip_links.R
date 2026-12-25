# Only need 2012 - Present
# https://www.novitas-solutions.com/webcenter/portal/MedicareJH/FeeLookup

x <- download_rvu_zip_links(urls = get_pin("rvu_link_table")$url)
z <- process_rvu_zip_link(x)
dplyr::glimpse(z)

# y <- download_rvu_zip_links(urls = x$error)
# res <- c(x$success, c(y))

new <- parse_rvu_zip_links(x)
new$description

# new$description <- stringr::str_squish(new$description)
# new$year <- vctrs::vec_fill_missing(new$year)
# new$date_start[2] <- as.Date("2011-01-01")

links <- add_zip_link(new)

update_pin(
  links,
  name = "rvu_zip_links",
  title = "RVU Zip File Links",
  description = "RVU Zip File Links from CMS.gov"
)
