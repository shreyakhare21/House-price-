# Clean the raw listings and write data/houses.csv.
# Run from the project folder:  Rscript R/prepare.R

raw <- read.csv("data/raw_listings.csv", check.names = FALSE)
cities <- read.csv("data/cities.csv")
cat("Raw listings:", nrow(raw), "\n")

raw <- unique(raw)
cat("After removing exact duplicates:", nrow(raw), "\n")

# The latitude and longitude headings are swapped in the source file.
h <- data.frame(
  latitude = raw$LONGITUDE,
  longitude = raw$LATITUDE,
  listed_as = trimws(sub(".*,", "", raw$ADDRESS)),
  # Rounded because the source worked area out from price, so its decimals hint at the price.
  square_feet = round(raw$SQUARE_FT, -1),
  bhk = raw$`BHK_NO.`,
  listed_by = raw$POSTED_BY,
  status = ifelse(raw$READY_TO_MOVE == 1, "Ready to move", "Under construction"),
  sale = ifelse(raw$RESALE == 1, "Resale", "New"),
  rera = ifelse(raw$RERA == 1, "Yes", "No"),
  price_lakh = raw$`TARGET(PRICE_IN_LACS)`
)

km <- function(lat1, lon1, lat2, lon2)
  sqrt(((lat1 - lat2) * 111)^2 + ((lon1 - lon2) * 111 * cos(lat2 * pi / 180))^2)
keep <- function(d, rule, why) {
  rule[is.na(rule)] <- FALSE
  cat(sprintf("Removed %5d: %s\n", sum(!rule), why))
  d[rule, ]
}

# 1. Location must agree with the address.
# "Lalitpur" and "Maharashtra" are region labels in the source, not real cities:
# their localities are in Mumbai, Pune and elsewhere in Maharashtra.
h <- keep(h, !(abs(h$latitude - 24.69028) < 1e-4 & abs(h$longitude - 78.41889) < 1e-4),
          "placeholder location shared by 1,000+ listings")
region <- h$listed_as %in% c("Lalitpur", "Maharashtra")
ref <- cities[match(h$listed_as, cities$listed_as), ]
near_city <- km(h$latitude, h$longitude, ref$latitude, ref$longitude) <= 50
in_maharashtra <- h$latitude > 15.6 & h$latitude < 22.1 & h$longitude > 72.5 & h$longitude < 80.9
h <- keep(h, ifelse(region, in_maharashtra, near_city), "location does not match the address")

# 2. Values that are almost certainly typing errors.
rate <- h$price_lakh * 1e5 / h$square_feet
h <- keep(h, h$square_feet >= 200 & h$square_feet <= 10000 & h$bhk <= 6 &
            h$price_lakh >= 5 & h$price_lakh <= 5000 & rate >= 500 & rate <= 100000,
          "impossible size, BHK count or price")

# 3. Give every listing its nearest city, using cities with at least 30 listings.
counts <- table(h$listed_as)
main <- cities[cities$listed_as %in% names(counts)[counts >= 30], ]
main <- main[!duplicated(paste(main$latitude, main$longitude)), ]
d <- sapply(seq_len(nrow(main)), function(i)
  km(h$latitude, h$longitude, main$latitude[i], main$longitude[i]))
h$city <- main$name[max.col(-d, ties.method = "first")]
h <- keep(h, apply(d, 1, min) <= 60, "more than 60 km from every main city")

h$listed_as <- NULL
before <- nrow(h)
h <- unique(h)  # rounding can reveal more copies; a copy must not sit in both train and test
cat(sprintf("Removed %5d: repeated listings\n", before - nrow(h)))
main <- main[main$name %in% h$city, ]
main$listings <- as.vector(table(h$city)[main$name])
write.csv(h, "data/houses.csv", row.names = FALSE)
write.csv(main[order(-main$listings), c("name", "latitude", "longitude", "listings")],
          "data/main_cities.csv", row.names = FALSE)
cat("Clean listings:", nrow(h), "in", nrow(main), "cities\n")
