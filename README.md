# India House Price Predictor (R)

Estimates the price of a home in 63 Indian cities. A linear regression model in R (`lm`), a [plumber](https://www.rplumber.io) API, a clickable map of India, and a Postman test collection.

Other branches: `main` is the California version in Python, `r-version` is the California version in R.

![Screenshot](docs/screenshot.png)

## Results

Trained on 18,402 listings, tested on 4,601 the model never saw.

| Measure | Linear regression |
|---|---|
| Test R² (log prices) | 0.788 |
| Cross-validation R² | 0.793 |
| Typical error | 21.9% |
| Estimates within 25% of the price | 55 in 100 |

Typical error is the median: half the estimates were closer than this. Always guessing the median price has a typical error of 48.8%.

## Run it

- **Windows:** double-click `run.bat`. It installs R too if you don't have it. It also installs Python if that is missing, though the app itself only needs R.

Or install [R](https://cran.r-project.org) yourself and use one of these:

- **RStudio:** open `run.R`, choose Session > Set Working Directory > To Source File Location, then click **Source**
- **Terminal:** `Rscript run.R`

The app opens at http://127.0.0.1:8000, or the next free port. API docs are at `/__docs__/`.

To clean the data and train again: `Rscript R/prepare.R`, then `Rscript R/train.R`

## API

| Method | Path | What it does |
|---|---|---|
| GET | `/api/health` | Check that the API is up |
| GET | `/api/model` | Model scores and feature importance |
| POST | `/api/predict` | Estimate a price |
| GET | `/api/area` | Price per sq ft near a location |
| GET | `/api/map` | India outline, cities and listing locations |

```json
{"latitude": 19.1197, "longitude": 72.8464, "square_feet": 1000, "bhk": 2,
 "listed_by": "Owner", "status": "Ready to move", "sale": "Resale", "rera": "No"}
```

The first four fields are required.

## Test with Postman

Start the app, import `postman/house-price-api.postman_collection.json` into Postman, and choose **Run**. There are 17 requests with 39 checks. If the app is not on port 8000, change `base_url` in the collection's variables.

## Data cleaning

`R/prepare.R` takes 29,451 raw listings down to 23,003:

| Removed | Why |
|---|---|
| 401 | exact duplicates |
| 997 | one placeholder location shared by many listings |
| 3,231 | location does not match the address |
| 250 | impossible size, BHK count or price |
| 828 | more than 60 km from every main city |
| 741 | repeats that appear after rounding the area |

The source file has its latitude and longitude headings swapped, which is corrected. Its area column looks like it was worked out from the price (price ÷ area is always a whole number), so areas are rounded to 10 sq ft. Real-world errors may still be larger than shown above.

## Limits

- These are asking prices from a dataset published in 2020, not today's sale prices.
- There are no listings under Delhi, Hyderabad or Ahmedabad.
- The model mostly works at city level. Moving the pin inside a city changes the price only a little.
- Floor, age, furnishing and parking are not in the data.

## Sources

- Listings: [House Price Prediction Challenge](https://www.kaggle.com/datasets/anmolkumar/house-price-prediction-challenge) (MachineHack, via Kaggle), reported as GPL-2.0
- City coordinates: [GeoNames](https://www.geonames.org), CC BY 4.0
- India outline: [Natural Earth](https://www.naturalearthdata.com), India point-of-view boundaries, public domain
