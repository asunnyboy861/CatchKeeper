# Pricing Configuration

## Monetization Model: Freemium with IAP (One-Time Purchase)

Free tier lets users log 3 catches and experience the 3-second recording flow. CatchKeeper Pro is a single non-consumable $4.99 one-time buyout that unlocks everything forever. **No subscription, no auto-renewal, ever** — this is a core brand promise and a primary differentiator vs Fishbrain ($59.99/yr).

## Subscription Group
- **Group Name**: N/A — this app has NO auto-renewable subscriptions
- **Products in group**: none

## One-Time Purchases (Non-Consumable)

### 1. CatchKeeper Pro
- **Reference Name**: CatchKeeper Pro Lifetime
- **Product ID**: `catchkeeper.pro.lifetime`
- **Type**: Non-consumable (one-time purchase, permanently unlocked)
- **Price**: $4.99 USD (one-time)
- **Display Name**: `CatchKeeper Pro` (15 chars, ≤35 ✅)
- **Description**: `Unlimited catches, advanced stats, share cards, export` (54 chars, ≤55 ✅)
- **Localization**: English (US)
- **Restore Purchases**: ✅ Required (StoreKit 2 `AppStore.sync()` + `Transaction.currentEntitlements`)
- **Note**: Zero ongoing costs (100% local storage + free WeatherKit tier) — lifetime buyout is sustainable

## Free Tier (Default)

- **Price**: Free
- **Features**:
  - Log up to 3 catches (full 3-second flow with auto GPS + weather)
  - Timeline browsing with full catch cards
  - Private spot map viewing
  - Basic statistics (by species)
  - Photo attachment
- **Conversion hooks**:
  - Paywall presented at the 4th catch attempt (after habit is formed, per guide §3.5)
  - "Maybe Later" always available — browsing existing records is never blocked
  - Pro feature rows shown as locked (not hidden) to advertise value

## Pro Features Unlocked (All Paid Tiers)

Cross-referenced with capabilities.md (PHASE 2). Watch/Widget targets are generated in PHASE 4+5 per us.md; list in Paywall only if included in the shipped build.

| Feature | Free | Pro ($4.99 one-time) |
|---------|:----:|:--------------------:|
| Catch logging | First 3 catches | Unlimited |
| Advanced stats (pressure trend / moon phase / solunar windows) | ❌ | ✅ |
| Leak-proof share cards | ❌ | ✅ |
| CSV / GPX export | ❌ | ✅ |
| Hot spot auto-detection (3+ catches) | ❌ | ✅ |
| Offline weather backfill | ❌ | ✅ |
| Trash (30-day restore) | ❌ | ✅ |
| Apple Watch app / Widgets / Live Activity | ❌ | ✅ (if shipped in build) |
| All future updates | ❌ | ✅ |

## Free Trial
- **Duration**: None (free tier with 3 catches serves as the trial)
- **Type**: N/A — no auto-renewable subscriptions

## Policy Pages Required
- Support Page: ✅ (must include purchase management + restore instructions)
- Privacy Policy: ✅ (Data Not Collected)
- Terms of Use (EULA): ✅ (recommended — paywall includes legal links; standard Apple EULA referenced)
- **Total policy pages**: 3

## Apple IAP Compliance Checklist
- [x] No auto-renewal terms needed (no subscriptions) — standard Apple EULA applies
- [x] Purchase/restore instructions included in Support Page
- [x] Pricing clearly stated in PaywallView ($4.99, "One-time. No subscription. Ever.")
- [x] Restore purchases functionality implemented
- [x] No external payment links (Guideline 3.1.1)
- [x] No price references to outside-App-Store options
- [x] All IAP descriptions ≤ 55 characters
- [x] All IAP display names ≤ 35 characters
- [x] Value anchors (vs Fishbrain/Creel) are factual comparisons, no dark patterns
