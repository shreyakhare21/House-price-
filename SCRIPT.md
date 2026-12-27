# Presentation script

About 1.5 minutes.

## Introduction

Hello, my project is the India House Price Predictor. It estimates the price of a home in 63 Indian cities.

## Which problem does it solve?

When people buy or sell a home, they often don't know the fair price. This app gives a quick estimate from data, so they have a starting point instead of a guess.

## How did I make it?

First, I took about 29,000 Indian house listings from Kaggle. I removed duplicates and wrong locations, which left 23,000 clean listings.

Then I trained a linear regression model in R. I used 80% of the data for training and kept 20% for testing.

I built the backend with Plumber, tested the API with a Postman collection, and connected it to a web page with a map of India.

## How does it work?

The user selects a city, area, BHK and a few other details. The page sends them to the backend, the model calculates the price, and the answer appears in lakh or crore.

Linear regression is simple: it learns how much each detail pushes the price up or down. For example, a bigger area pushes it up.

## Result

The R² score is 0.79, so the model explains about 79% of the price differences. Half of its estimates are within 22% of the listed price.

## Limitation

The data is from 2020, so today's prices will be different. In the future, I would add newer data. Thank you.
