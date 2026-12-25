get_pin("rvu_link_table")
pins::pin_meta(mount_board(), "rvu_link_table")

list_pins()

x <- download_rvu_link_table()

update_pin(
  data = x,
  pin = "rvu_link_table",
  title = "RVU Link Table"
)
