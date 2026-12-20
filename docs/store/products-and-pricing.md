# Products and pricing — asvabprep

Product ids (code: lib/core/billing/billing.dart BillingConfig):
- pro_weekly $3.99/week, pro_monthly $9.99/month,
  pro_yearly $29.99/year, pro_lifetime $39.99.
- Discount offer (shown when the first paywall closes; closing it
  goes home): yearly $19.99/year, lifetime $29.99.
  - Apple: pro_yearly_offer, pro_lifetime_offer
    (com.roidnet.asvabprep.pro_yearly_offer /
    com.roidnet.asvabprep.pro_lifetime_offer). The Apple records
    named pro_yearly_discount / pro_lifetime_discount are burned
    V1-only CREATED records that can neither be deleted nor
    recreated (verified 2026-12-20), so they are not used anywhere
    on the Apple path.
  - Google Play keeps its identifiers: pro_yearly_discount
    (base plan yearly-discount) and
    com.roidnet.asvabprep.pro_lifetime_discount.
- RevenueCat: project projf7a07bfe, entitlement `pro`, default
  offering with weekly/monthly/yearly/lifetime packages, `discount`
  offering with the yearly/lifetime offer packages holding the
  Apple offer products plus the Play discount products. The burned
  Apple products are detached from the entitlement and every
  package.
- Store product id shape follows the fleet pattern
  com.roidnet.asvabprep.<product> on Apple.

Status 2026-12-20: Apple version 1.0 is PREPARE_FOR_SUBMISSION
(not submitted). Nothing is submitted to stores before the owner
APK test.
