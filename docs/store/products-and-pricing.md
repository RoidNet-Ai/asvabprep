# Products and pricing — asvabprep

Product ids (code: lib/core/billing/billing.dart BillingConfig):
- pro_weekly $3.99/week, pro_monthly $9.99/month,
  pro_yearly $29.99/year, pro_yearly_discount $19.99/year (discount
  offering, shown when the first paywall closes),
  pro_lifetime $39.99, pro_lifetime_discount $29.99.
- RevenueCat: entitlement `pro`, default offering with
  weekly/monthly/yearly/lifetime packages, `discount` (fallback
  `welcome`) offering with the two discount products.
- Store product id shape follows the fleet pattern
  com.roidnet.asvabprep.<product> on Apple; Play ids per
  .github/play_products.py pattern in sibling repos.

Status 2026-12-17: the app has no Play Console or App Store Connect
record yet, so store products cannot be created until the owner
creates the app records (no API creates a store app). RevenueCat
project creation runs through CI (REVENUECAT_DEV_KEY org secret)
once that secret reaches this repo; see probe_secrets workflow.
Nothing is submitted to stores before the owner APK test.
