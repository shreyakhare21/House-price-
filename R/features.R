# Shared by training and the API, so both build features the same way.

# plumber runs from inside backend/, one level below the project folder.
CITIES <- read.csv(if (dir.exists("data")) "data/main_cities.csv" else "../data/main_cities.csv")
CHOICES <- list(
  listed_by = c("Owner", "Dealer", "Builder"),
  status = c("Ready to move", "Under construction"),
  sale = c("Resale", "New"),
  rera = c("No", "Yes")
)
FEATURES <- c("latitude", "longitude", "city", "square_feet", "log_area", "bhk", names(CHOICES))

# Turn raw columns into model inputs.
add_features <- function(df) {
  df$log_area <- log(df$square_feet)
  df$city <- factor(df$city, levels = CITIES$name)
  for (f in names(CHOICES)) df[[f]] <- factor(df[[f]], levels = CHOICES[[f]])
  df
}

km_between <- function(lat, lon, lats, lons)
  sqrt(((lats - lat) * 111)^2 + ((lons - lon) * 111 * cos(lat * pi / 180))^2)
