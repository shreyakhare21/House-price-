# Train and test the linear regression model on Indian house listings.
# Run from the project folder:  Rscript R/train.R

source("R/features.R")
source("R/model.R")

r2 <- function(y, p) 1 - sum((y - p)^2) / sum((y - mean(y))^2)

# 1. Load the clean data and keep 20% aside for testing.
set.seed(42)
houses <- add_features(read.csv("data/houses.csv"))
houses$log_price <- log(houses$price_lakh)
test_rows <- sample(nrow(houses), round(0.2 * nrow(houses)))
train <- houses[-test_rows, ]
test <- houses[test_rows, ]

# 2. Five-fold cross-validation on the training part.
fold <- sample(rep(1:5, length.out = nrow(train)))
cv <- sapply(1:5, function(k) {
  held_out <- train[fold == k, ]
  r2(held_out$log_price, log(predict_lakh(fit_model(train[fold != k, ]), held_out)))
})

# 3. Train on the whole training part, then score on the unseen 20%.
model <- slim(fit_model(train))
y <- test$price_lakh
p <- predict_lakh(model, test)
score <- function(d) r2(d$log_price, log(predict_lakh(model, d)))

# 4. What matters most: how much R2 falls when one input is shuffled.
groups <- list(location = c("latitude", "longitude", "city"), area = c("square_feet", "log_area"),
               bhk = "bhk", listed_by = "listed_by", status = "status", sale = "sale", rera = "rera")
drop <- sapply(groups, function(cols) mean(replicate(5, {
  shuffled <- test
  shuffled[cols] <- shuffled[sample(nrow(test)), cols]
  score(test) - score(shuffled)
})))
drop <- sort(drop, decreasing = TRUE)

# 5. Save the model and its scores.
guess <- median(train$price_lakh)
metrics <- list(
  model = "Linear Regression",
  train_rows = nrow(train),
  test_rows = nrow(test),
  cv_r2 = round(mean(cv), 4),
  test_r2 = round(score(test), 4),
  test_mae_lakh = round(mean(abs(y - p)), 1),
  test_error_pct = round(median(abs(y - p) / y) * 100, 1),
  within_25_pct = round(mean(abs(y - p) / y <= 0.25) * 100),
  baseline_error_pct = round(median(abs(y - guess) / y) * 100, 1),
  price_min_lakh = min(houses$price_lakh),
  price_max_lakh = max(houses$price_lakh),
  feature_importance = data.frame(feature = names(drop), r2_drop = round(unname(drop), 4))
)
dir.create("models", showWarnings = FALSE)
saveRDS(model, "models/linear_regression.rds")
jsonlite::write_json(metrics, "models/metrics.json", auto_unbox = TRUE, pretty = TRUE, digits = NA)
str(metrics[1:9])
