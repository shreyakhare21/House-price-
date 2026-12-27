# The model: linear regression, using R's built-in lm().
# It learns log(price), so a 10% error counts the same on a 30 lakh flat
# as on a 3 crore one.

FORMULA <- reformulate(FEATURES, "log_price")

fit_model <- function(d) lm(FORMULA, d)

# Price in lakh.
predict_lakh <- function(model, d) exp(unname(predict(model, d)))

# lm() keeps a copy of all its training rows. Prediction does not need them.
slim <- function(m) {
  m$residuals <- m$fitted.values <- m$effects <- m$model <- NULL
  m$qr$qr <- m$qr$qr[seq_len(m$rank), , drop = FALSE]
  attr(m$terms, ".Environment") <- globalenv()
  m
}
