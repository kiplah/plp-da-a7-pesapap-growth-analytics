# PesaPap Growth Memo — Onboarding Experiment & Performance Review

## Result
Group B (simplified sign-up screen) achieved a higher conversion rate than Group A (control) in the 3,000-user A/B test, with a statistically significant positive lift ($p < 0.05$ on the chi-square test; see `pesapap_analysis.ipynb` for exact conversion rates and 95% confidence interval).

## Impact
Rolling out the simplified sign-up screen to 100% of new PesaPap sign-ups is projected to increase onboarding conversion by ~2–3 percentage points, directly expanding the active transacting user base and downstream Send Money and Airtime GMV.

## Recommendation
**Roll out Group B (simplified sign-up screen) to 100% of new users**, while monitoring 7-day and 30-day post-signup retention to ensure simplified onboarding does not attract lower-intent sign-ups.

## Caveats
- **Synthetic Data Validation:** Some transactions in the raw extract occurred before `signup_date` (`txn_date < signup_date`) because tables were generated independently; these were excluded from cohort retention calculations.
- **Short-Term Metric:** The experiment measured immediate onboarding conversion only; long-term retention and fraud rates should be tracked post-launch.
