# PesaPap Growth Analytics

## Project Summary

This repository analyzes growth performance for **PesaPap**, a Kenyan digital-payments start-up, using SQLite (`pesapap.db`), SQL (`sql/queries.sql`), Python (`pesapap_analysis.ipynb`), and a one-page growth memo (`reports/growth_memo.md`). It covers data validation, KPI scorecards, RFM segmentation, cohort retention, and an A/B onboarding experiment.

## Table Descriptions

- **`users`:** Registered users (`user_id` **PK**, `signup_date`, `county`, `acquisition_channel`) — 3,000 rows.
- **`transactions`:** Payment transactions (`txn_id` **PK**, `user_id` **FK → users.user_id**, `txn_date`, `product`, `amount`) — 12,000 rows.
- **`experiment`:** Onboarding A/B test assignments (`user_id` **PK / FK → users.user_id**, `group`, `converted`) — 3,000 rows.

## How to Run

1. Install dependencies: `pip install -r requirements.txt`
2. Generate raw CSVs: `python generate_data.py`
3. Run `pesapap_analysis.ipynb` from top to bottom (builds `pesapap.db` and executes `sql/queries.sql`).

## Headline Recommendation

**Roll out the Group B simplified sign-up screen to 100% of new users**, as it delivers a statistically significant lift in onboarding conversion ($p < 0.05$), while monitoring 30-day cohort retention post-launch.
