# ShopEasy – Customer Analytics

## Project Overview
ShopEasy Customer Analytics is an end-to-end data analytics project on business performance, customer behaviour, marketing engagement and customer feedback for 2024–2025. It uses MySQL, Python and Power BI to turn raw data into business insights and interactive visualizations.

## Business Objectives
- Understand sales and business performance
- Identify customer journey patterns and drop-off points
- Evaluate marketing campaign performance
- Understand customer opinions through sentiment analysis
- Identify common feedback themes
- Support data-driven business decisions

## Tools & Technologies
MySQL, Python, Pandas, NLTK (VADER), Power BI

## Dataset
500 customers, 12 products, 569 orders, 3,000 website sessions, 16 email campaigns, 4,000 engagement records and 1,200 reviews.

## Project Workflow

### 1. SQL: Data Cleaning & Analysis
- Created the database and relational tables
- Removed duplicates, standardized categories and handled missing values
- Split combined views and clicks into separate columns
- Analyzed data using joins, aggregations, CTEs and window functions
- Covered conversion, campaign engagement, cost per click, average order value (product, city, age group), monthly revenue and running totals

### 2. Python: Review Sentiment Analysis
- Inspected data structure and missing values
- Scored reviews with VADER and classified them as Positive, Negative or Neutral
- Compared sentiment with star ratings to find mismatches
- Grouped reviews into themes: Delivery, Quality, Support, Price, Packaging, Returns & Refunds, General Experience
- Exported the results to CSV files

### 3. Power BI: Dashboard
| Page | Contents |
|---|---|
| Business Overview | Sales, orders, customers, average order value, monthly trend, sales by city, orders by gender |
| Customer Journey | Sessions, average duration, purchase and drop-off sessions, conversion funnel |
| Engagement | Views, clicks, campaign performance, monthly trend |
| Customer Feedback | Review count, average rating, positive and negative reviews, sentiment by rating and theme |

## Key KPIs (2024–2025)
| KPI | Value |
|---|---|
| Total sales | ₹16.49 lakh |
| Total orders | 569 |
| Average order value | ₹2,898 |
| Customers who ordered | 341 of 500 (68.2%) |
| Repeat customers (2+ orders) | 159 (46.6% of buyers) |
| Session purchase conversion | 19.0% |
| Sessions reaching checkout | 49.9% |
| Email click-through rate | 10.8% |
| Total campaign spend | ₹19.92 lakh |
| Average rating | 3.60 / 5 |
| Reviews rated 4–5 stars | 61.3% |
| Reviews rated 1–2 stars | 20.2% |

## Business Findings

### 1. Sales fell while marketing spend rose
| Metric | 2024 | 2025 | Change |
|---|---|---|---|
| Sales | ₹9.24 lakh | ₹7.25 lakh | -21.6% |
| Orders | 316 | 253 | -19.9% |
| Campaign spend | ₹7.85 lakh | ₹12.07 lakh | +53.7% |
| Email clicks | 9.90 lakh | 7.71 lakh | -22.2% |
| Click-through rate | 11.9% | 9.7% | -2.2 points |
| Cost per click | ₹0.79 | ₹1.57 | about 2x |

### 2. The biggest loss is between checkout and purchase
Of 3,000 sessions, 1,498 reached checkout but only 569 purchased. About 62% of checkout sessions did not buy. Purchase conversion fell from 21.3% in 2024 to 16.7% in 2025.

### 3. Sales depend heavily on a few products
Camping Tent brings in 25% of sales. Camping Tent, Tennis Racket and Running Shoes together bring in 52%.

### 4. City and season
Pune has the highest sales (₹2.40 lakh) and Bengaluru the lowest (₹1.58 lakh). Across both years combined, February and March are the strongest months and June is the weakest.

### 5. Customer support and service issues hurt ratings
Reviews mentioning support average about 2.6 stars. Wrong-item and pending-refund complaints are all 1 star.

## Recommendations
1. Review the 2025 email campaigns before increasing spend again: test subject lines, audience and offers.
2. Investigate the checkout step (payment options, delivery charges, errors) and send abandoned-cart reminders.
3. Set response-time targets for customer support and speed up refunds.
4. Bundle slower sellers with top products to reduce dependence on three items.
5. Plan offers for the April–August low period.

## Dashboard
### Overview
![Overview](PowerBI/Overview.png)
### Customer Journey
![Customer Journey](PowerBI/Screenshot%202026-12-11%20163301.png)
### Engagement
![Engagement](PowerBI/Screenshot%202026-12-11%20163331.png)
### Customer Feedback
![Customer Feedback](PowerBI/Screenshot%202026-12-11%20163356.png)

## Project Structure
```
ShopEasy-Customer-Analytics/
├── PowerBI/
│   ├── ShopEasy_Customer_Analytics.pbix
├── Python/
│   ├── check_data.py
│   ├── requirements.txt
│   ├── review_analysis.csv
│   ├── reviews.csv
│   ├── sentiment_analysis.py
│   ├── sentiment_mismatches.csv
│   ├── theme_sentiment_analysis.csv
│   ├── theme_sentiment_percentage.csv
├── README.md
├── shopeasy_Sql_file.sql
```

## Limitations
- VADER labels some complaints as positive (for example, "Customer support did not respond"), so findings here use star ratings.
- Campaigns are not linked to individual orders, so the data does not show that marketing caused the sales change.

## Conclusion
This project covers an end-to-end analytics workflow: database creation, data cleaning, SQL analysis, Python sentiment analysis and an interactive Power BI dashboard.

**Key skills:** SQL, MySQL, Python, Pandas, Sentiment Analysis, Data Cleaning, Data Analysis, Power BI
