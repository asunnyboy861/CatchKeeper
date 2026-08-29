# CatchKeeper - iOS Development Guide

## Executive Summary

**CatchKeeper — Private Fishing Journal** is a privacy-first, offline-capable fishing catch logging app for the US market (50M+ anglers). Users record every catch in **3 seconds / 3 steps**: tap Log Catch → pick species → drag weight slider → Save. GPS location and weather are captured automatically; offline catches get weather backfilled when signal returns. All data lives 100% on-device (SwiftData). No account, no server, no ads, no tracking, **no subscription — ever**.

**Target audience**: US freshwater/saltwater anglers (bass, trout, pike, walleye, catfish…), aged 25–65, frustrated with Fishbrain's $59.99/yr subscription, fake maps, and social pressure.

**Key differentiators**:
1. **3-second catch logging** — fastest in category (competitors require multi-screen forms)
2. **$4.99 one-time purchase** vs Fishbrain $59.99/yr and Creel $19.99
3. **Leak-proof share cards** — species + weight + weather + brand, but NO GPS, NO spot name, NO timestamp, NO EXIF
4. **Offline weather backfill** — WeatherKit historical query when signal returns
5. **Personal Best celebration** — gold particle burst + haptic pattern (achievement emotion)
6. **Private spot map** — hot spot auto-detection (3+ catches), only the user sees it
7. **Data Not Collected** — App Store privacy label is clean

**Monetization**: Free tier (3 catches logged max, full browsing) + **CatchKeeper Pro $4.99 one-time** (unlimited catches, advanced stats, share cards, CSV/GPX export, hot spots, trash bin, all future updates). StoreKit 2 non-consumable IAP. NO subscription, NO auto-renewal.

**Branding**: Slogan "Catch it. Keep it. Forever." Color system: deep-sea navy backgrounds (#0A1628 / #142339 / #1E3358), gold accent #FFD700 (achievement), ocean blue #4A90E2 (brand), success green #34C759.

## Competitive Analysis

| App | Price / Model | Strengths | Weaknesses | Our Advantage |
|-----|--------------|-----------|------------|---------------|
| Fishbrain | $59.99/yr subscription; 4.6★ overall but ~2.4★ recent (128.5K reviews) | Huge community, spot data | Expensive subscription, unreliable map spots, bugs/crashes, social pressure, AI-generated posts | 91% cheaper, private, no social, no account, offline-first |
| Fishing Journal: Angler Log | Free + one-time IAP | Trip tracking, Dynamic Island, Watch, 160+ species | Feature-heavy/stacked UI, not minimal | Radically simpler 3-second flow, cleaner privacy |
| Creel | $19.99 one-time | Leak-proof sharing, offline weather backfill | Expensive, no free tier, minimal ecosystem | 75% cheaper with a real free tier |
| FishCatch / Fish Catch Diary | Free + IAP / ads (Diary contains ads) | Local storage, PDF/CSV export | Ads (Diary), no WeatherKit auto-capture, no ecosystem | Zero ads, auto weather+GPS, Watch/Widget/Live Activity |
| FishLogger | Monthly/Yearly/Lifetime | Photo-first, 3 free catches | Still has subscription option, choice fatigue | One simple choice: $4.99 forever |

**Market validation**: Multiple indie devs entered this space in 2025–2026 (demand proven), but none has significant ratings yet — execution gap we exploit with speed + price + privacy.

## Apple Design Guidelines Compliance

- **HIG iOS 17+**: Native SwiftUI, TabView navigation (Timeline / Map / Stats / More), system components (sheet, toolbar, context menus)
- **Dark-mode-first**: Fishing happens at dawn/dusk; deep navy palette optimized for low light; supports system light/dark switching
- **Wet-hand ergonomics**: Large tap targets (≥52pt), weight slider with detent haptics, big buttons, minimal keyboard input
- **Haptics**: UIImpactFeedbackGenerator/UINotificationFeedbackGenerator suite — light tap on start, medium on species select, detent ticks on slider, celebration pattern on Personal Best
- **Accessibility**: VoiceOver labels on all interactive elements, Dynamic Type support, Reduce Motion respected for celebration animation, color-blind safe (icons + color), high contrast support
- **Permissions**: Location/Weather/Camera requested once during onboarding with "Allow All / Skip"; app fully functional with manual entry if denied
- **Privacy**: Data Not Collected; photo EXIF stripped on share; CoreLocation used only while logging (when-in-use)

## Technical Architecture

- **Language**: Swift 5.9+
- **UI**: SwiftUI (iOS 17+), MVVM + @Observable
- **Data**: SwiftData (@Model: Catch, Spot, Species, Trip), ModelContainer shared
- **Location**: CoreLocation (CLLocationManager, when-in-use)
- **Weather**: WeatherKit (current + hourly history for pressure trend + past-weather backfill)
- **Map**: MapKit (Map with Marker/annotation, user-privacy: annotations from local data only)
- **Charts**: Swift Charts (monthly bars, species pie, pressure trend line)
- **Photos**: PhotosUI (PhotosPicker) + camera (UIImagePickerController), JPEG compression 0.7
- **Payments**: StoreKit 2 (Product, Transaction.currentEntitlements, AppStore.sync) — non-consumable `catchkeeper.pro.lifetime`
- **Widgets**: WidgetKit (Home Screen: catch count/last trip/moon phase; Lock Screen: quick stats) — separate widget extension target
- **Live Activity**: ActivityKit (trip in progress on Dynamic Island/Lock Screen) — same widget extension
- **Watch**: watchOS 10 SwiftUI companion (one-tap log, feeding windows, haptics) — separate watch target
- **Network monitoring**: NWPathMonitor (offline detection → weather pending queue)
- **Export**: CSV (custom string builder) + GPX (XML builder), ShareLink / UIActivityViewController

**App structure note**: The user has pre-created a blank `CatchKeeper.xcodeproj` (iOS App template, SwiftUI). PHASE 4+5 generates all Swift sources into this project. Widget/Live Activity and Watch require additional targets — implement as separate targets added to the project if tooling permits; priority order: (1) core iOS app complete and building, (2) widget extension, (3) watch app.

## Module Structure

```
CatchKeeper/
├── App/
│   ├── CatchKeeperApp.swift          # @main, ModelContainer, environment wiring
│   └── RootTabView.swift             # Timeline/Map/Stats/More tabs + floating Log button
├── Models/
│   ├── Catch.swift                   # @Model — full catch record
│   ├── Spot.swift                    # @Model — fishing spot
│   ├── Species.swift                 # @Model — species + personal bests
│   ├── Trip.swift                    # @Model — fishing trip session
│   └── WeatherSnapshot.swift         # struct — weather fields
├── Services/
│   ├── LocationManager.swift         # CoreLocation wrapper
│   ├── WeatherService.swift          # WeatherKit wrapper
│   ├── WeatherBackfillService.swift  # offline pending → historical fill
│   ├── MoonPhaseCalculator.swift     # phase/name/icon/feeding intensity
│   ├── PressureTrendAnalyzer.swift   # rising/falling/steady + activity rating
│   ├── SolunarCalculator.swift       # feeding windows
│   ├── HotSpotDetector.swift         # 3+ catches → isHotSpot
│   ├── ShareCardGenerator.swift      # leak-proof card renderer (no EXIF)
│   ├── ExportService.swift           # CSV + GPX builders
│   ├── HapticManager.swift           # haptic patterns
│   └── TrashService.swift            # soft delete + 30-day restore
├── ViewModels/
│   ├── CatchRecorder.swift           # 3-step recording orchestrator
│   ├── PurchaseManager.swift         # StoreKit 2
│   ├── StatsViewModel.swift          # chart aggregation
│   └── SettingsViewModel.swift       # units, preferences
├── Views/
│   ├── Onboarding/
│   │   ├── WelcomeView.swift
│   │   └── PermissionRequestView.swift
│   ├── Timeline/
│   │   ├── TimelineView.swift        # home, card stream
│   │   ├── CatchCardView.swift
│   │   ├── CatchDetailView.swift
│   │   └── EmptyStateView.swift
│   ├── LogCatch/
│   │   ├── LogCatchView.swift        # Step1 species grid, Step2 slider, Step3 done
│   │   ├── SpeciesGridView.swift
│   │   ├── WeightSliderView.swift
│   │   └── PersonalBestCelebrationView.swift  # gold particles + banner
│   ├── Map/
│   │   ├── SpotMapView.swift
│   │   └── SpotDetailView.swift
│   ├── Stats/
│   │   ├── StatsView.swift
│   │   ├── MonthlyChartView.swift
│   │   ├── SpeciesPieView.swift
│   │   ├── PressureTrendChart.swift
│   │   └── MoonPhaseCard.swift
│   ├── Share/
│   │   └── ShareCardView.swift
│   └── Settings/
│       ├── SettingsView.swift
│       ├── PaywallView.swift
│       ├── TrashView.swift
│       └── ExportView.swift
├── Shared/
│   ├── Theme.swift                   # colors, gradients, typography
│   └── Extensions.swift
└── Resources/
    └── Assets.xcassets
```

## ⚠️ Feature Inventory (MANDATORY — Every Feature Must Be Listed)

### Primary Features

| # | Feature | User Operation Flow | Data Input | Processing | Data Output | Persistence | Acceptance Criteria |
|---|---------|--------------------|------------|------------|-------------|-------------|---------------------|
| 1 | Onboarding (30s) | 1. First launch shows Welcome ("CatchKeeper / Your private fishing journal" + [Start Logging]) → 2. Permission page: Location/Weather(N/A auto)/Camera with [Allow All]/[Skip] → 3. Empty-state home with pulsing [+ Log Catch] | Tap choices; permission grants/denials | Store permission states; denied → manual-entry fallback flags | Welcome → permissions → empty home | UserDefaults (`hasOnboarded`, permission flags) | Fresh install never shows login/signup; denied permissions still allow full manual logging |
| 2 | 3-Second Catch Logging (core) | 1. Tap [+ Log Catch] (auto: timestamp + GPS fetch + weather fetch async + light haptic) → 2. Tap species icon in grid (highlight + medium haptic) → 3. Drag weight slider (detent haptics), tap [Save Catch] (green, large) → Step3 done screen | Species selection, weight (slider), optional length/bait/notes/photo, isReleased toggle | CatchRecorder: assemble Catch object (date, GPS, weather snapshot, moon phase), compute Personal Best vs species record, update species stats, update/create Spot, insert into SwiftData | Step3 confirmation ("Catch Saved!") with optional [Add Photo]/[Add Notes]/[Save Spot Name]/[Done]; if PB → gold celebration; new card at top of Timeline | SwiftData `Catch`, `Species.totalCaught/personalBestWeight`, `Spot.catchCount/isHotSpot` | From tap to saved ≤3s with ≤3 interactions; works offline (weather=nil → pending); haptic on every step |
| 3 | Auto GPS capture | Automatic on Step 0; denied → manual spot name + map pin fallback | CoreLocation one-shot fix | LocationManager.requestLocation (when-in-use); attach lat/lon to Catch | Timeline card shows spot name (user-defined or "Spot N") | Catch.latitude/longitude, Spot row | Coordinates present when permission granted; no crash/timeout when denied |
| 4 | Auto Weather + Pressure trend | Automatic async on Step 0 | WeatherKit current weather at GPS | Map to WeatherSnapshot: temp°F, pressure hPa, trend(rising/falling/steady), wind, cloud, humidity, condition code; compute activity rating (falling=excellent ⭐⭐⭐⭐⭐) | Timeline card weather row (72°F 📉 1013hPa 🌙 Full); Stats pressure chart | Catch.weather* fields, isWeatherFilled=true | Weather fields populated when online; nil-safe rendering when absent |
| 5 | Offline weather backfill | Automatic — user records offline → NWPathMonitor detects reconnect → background fill | Date+GPS of pending catches | WeatherBackfillService: fetch all isWeatherFilled=false, query WeatherKit historical, fill fields, save | "Weather data restored" subtle notice; complete cards in Timeline | Catch.weather* fields updated | After reconnect, previously pending catches show full weather data |
| 6 | Private Spot Map | Tab [🗺️ Map] → MapView shows all spots: blue=normal, red🔥=hot(3+), gold⭐=PB spot → tap marker → SpotDetail (all catches at spot, stats) | Local Spot + Catch data | HotSpotDetector (catchCount>=3 → isHotSpot); reverse geocode optional; spots NEVER leave device | Map annotations, spot detail list | Spot @Model | All user spots render; no map network calls share data; tap marker opens correct list |
| 7 | Statistics Dashboard | Tab [📊 Stats] → Personal Bests list (per species w/ spot) → Catches by Month (bar chart) → Top Species (pie) → Pressure Trend (line, 6h) → Moon Phase card (phase icon + feeding intensity stars) | SwiftData aggregation queries | StatsViewModel: group by month/species/spot; Swift Charts rendering; MoonPhaseCalculator feedingIntensity | Charts + PB leaderboard | Read-only from Catch/Species | Charts render with real user data; empty state when no data |
| 8 | Timeline (Home) | Tab [📅 Timeline] → reverse-chronological catch cards (species, weight, spot, weather, moon, photo thumb, relative time) → tap card → CatchDetail (full info, edit, share, delete) | Local Catch data | Sort by date desc; relative date formatting (2 hours ago / Yesterday) | Card stream; detail sheet | Read-only | New catch appears at top instantly; card shows all captured dimensions |
| 9 | Leak-proof Share Card | CatchDetail/celebration → [Share] → ShareCardView preview (1080×1920: photo, species name, gold weight, date-only, weather, brand watermark) → [Save to Photos]/[ShareLink to Instagram/TikTok/Messages] | Selected Catch | ShareCardGenerator: UIGraphicsImageRenderer re-render (EXIF-free by construction); EXCLUDE GPS, spot name, timestamp (date-only), EXIF | Shareable UIImage + share sheet | None (ephemeral render) | Generated card contains NO location data and NO EXIF (verify via strip check); brand watermark present |
| 10 | StoreKit 2 Pro ($4.99 one-time) | Free user logs 3 catches → 4th attempt → Paywall sheet (feature list, $4.99 One-time. No subscription. Ever., value anchors vs Fishbrain/Creel, [Unlock Now]/[Maybe Later]) → purchase → celebration + unlock | Tap purchase / [Restore Purchase] in Settings | PurchaseManager: Product.products, product.purchase(), Transaction.currentEntitlements check, AppStore.sync for restore; canLogMoreCatches guard | Paywall UI; Pro badge; unlimited logging | StoreKit entitlement (no local fake persistence needed — but cache isProUser) | Paywall appears exactly at 4th-catch attempt; [Maybe Later] keeps browsing; restore works; no subscription anywhere in UI |
| 11 | CSV / GPX Export | Settings → Export → [Export CSV]/[Export GPX] → ShareLink with generated file | Local Catch data | ExportService: CSV columns (date,species,weight,length,bait,released,lat,lon,spot,temp,pressure,wind,moon); GPX wpt per catch | .csv/.gpx file via share sheet | None (ephemeral file) | Export opens share sheet with valid file; data matches records |
| 12 | Search & Filter (Timeline) | Timeline toolbar search field → type species/spot/bait → filtered list; filter chips (species, favorites) | Text query / chip selection | SwiftData predicate filtering | Filtered card list | Read-only | Filtering correct for partial matches; clear resets |
| 13 | Trash (30-day restore) | CatchDetail → Delete → soft-deleted → Settings → Trash → [Restore]/[Delete Permanently]; auto-purge >30 days | Delete action | TrashService: deletedAt timestamp; purge check on launch | Trash list view | Catch.deletedAt (SwiftData) | Deleted item leaves Timeline, appears in Trash, restorable within 30 days |
| 14 | Settings | Tab [⚙️ More] → Units (lbs/kg, in/cm — persisted), default species sort, iCloud toggle (optional), Export, Restore Purchase, Trash, Privacy Policy link, version display | Tap toggles/pickers | SettingsViewModel + @AppStorage | Updated app-wide unit display | @AppStorage keys | Unit switch instantly converts all visible weights |
| 15 | Personal Best Celebration | On save, weight > species PB → full-screen overlay: gold particles, "NEW PERSONAL BEST!", huge weight, stars, previous best comparison, [Share Your Catch]/[Done]; heavy+success haptics | Computed from save | PB check in CatchRecorder; Respect Reduce Motion | Celebration overlay | Catch.isPersonalBest=true, Species.PB updated | Triggers only on actual PB; shows previous best delta; haptic pattern fires |
| 16 | Moon Phase + Solunar feeding windows | Stats Moon card + Timeline cards show moon phase; feed intensity 1–5⭐; next feeding window time | Date | MoonPhaseCalculator (29.53d cycle from reference new moon); SolunarCalculator windows | Moon icon/name/intensity in UI | Cached on Catch (moonPhase, moonPhaseName) | Phase name matches real lunar calendar ±1 day; stars computed |
| 17 | Photo capture & attach | Step3 [Add Photo] or CatchDetail → PhotosPicker/camera → attach → compressed JPEG 0.7 stored | UIImage | Downscale + JPEG compress; store Data in Catch.photoData | Photo thumb in cards, full in detail | Catch.photoData | Photo persists; reasonable size (≤ ~500KB); removable |

### Sub-Features & Detail Interactions

| # | Parent | Sub-Feature | Detail | Interaction |
|---|--------|-------------|--------|-------------|
| 2.1 | Logging | Species grid smart order | Frequently-caught species float to front of grid | Auto sort by totalCaught |
| 2.2 | Logging | kg/lbs switch | Toggle near slider; remembers last choice; converts slider range | Toggle |
| 2.3 | Logging | Wet-hand slider | Large track, 0–30 lb range (0–14 kg), 0.1 detents with tick haptics, big value display | Drag |
| 2.4 | Logging | Optional fields collapsible | Length (in), Bait text, Lure text, Notes — all skippable | Tap to expand |
| 2.5 | Logging | Released toggle | isReleased mark (catch & release) | Toggle |
| 10.1 | Paywall | Value anchors | "vs Fishbrain $59.99/yr → save $55/yr", "vs Creel $19.99 → save $15" | Static copy |
| 14.1 | Settings | Privacy Policy link | Opens hosted policy page (PHASE 7 URL) | Tap → Safari/SFSafariView |
| 14.2 | Settings | App version | Read from Bundle.main.infoDictionary — NEVER hardcode | Static |
| 8.1 | Timeline | Trip context | Cards grouped/annotated by Trip when trip active | Display |
| 16.1 | Moon | Next feeding window | "Next window: 6:42 PM" from solunar calc | Display |

### Cross-Feature Dependencies

| Dependency | Source | Target | Data Passed | Trigger |
|------------|--------|--------|-------------|---------|
| Save catch → Timeline | Logging | Timeline | New Catch object | On save |
| Save catch → Map | Logging | Map | Spot upsert (50m radius match) | On save with GPS |
| Save catch → Stats | Logging | Stats | Catch inserted | On save |
| Save catch → PB check | Logging | Celebration | species.personalBestWeight comparison | On save with weight |
| Offline save → Backfill | Logging | WeatherBackfill | isWeatherFilled=false queue | On reconnect |
| Free tier count → Paywall | Logging | Paywall | currentCount vs 3 | 4th attempt |
| Purchase → unlock all | Paywall | Logging/Share/Export/Trash/HotSpot | isProUser=true | Successful transaction |
| Species stats → grid order | Logging | Species grid | totalCaught sorting | On each save |
| Trash → Timeline | Trash | Timeline | Restore removes deletedAt | On restore |
| Settings units → all displays | Settings | Everywhere | unitMode @AppStorage | On change |

**VERIFICATION CHECK**: Chinese guide features mapped: ✅ 17 primary features cover guide sections 3.2–3.5, 4.1–4.3, 5.2–5.8, 6.3, 7.3–7.5. (Watch app / Widget / Live Activity from guide 2.1 Week3 are documented in Technical Architecture and implementation flow as extension targets — implemented after core app builds.)

## ⚠️ Data Flow Diagram (MANDATORY)

```
Feature: 3-Second Catch Logging
┌───────────────────────────────────────────────────────────┐
│  User Input                                               │
│  └── Tap [Log Catch] → species tap → slider → [Save]     │
│       │                                                   │
│  ViewModel Processing (CatchRecorder.swift)               │
│  └── startRecording(): Date.now + CLLocation + weather    │
│      async; saveCatch(): assemble Catch, PB check vs      │
│      Species.personalBestWeight, Spot upsert (50m rule,   │
│      hot if ≥3), haptics (light→medium→celebrate)         │
│       │                                                   │
│  Model/Persistence (SwiftData)                            │
│  └── insert Catch; update Species.totalCaught/PB;         │
│      update Spot.catchCount/isHotSpot; try? save()        │
│       │                                                   │
│  Display Output                                           │
│  └── Step3 confirmation / PB gold overlay; Timeline card  │
│      at top; Map marker; Stats charts include new record  │
│       │                                                   │
│  Cross-Feature Output                                     │
│  └── If offline: isWeatherFilled=false → backfill queue;  │
│      if count==3 and !isProUser: next attempt → Paywall   │
└───────────────────────────────────────────────────────────┘

Feature: Offline Weather Backfill
User logs offline (weather=nil, isWeatherFilled=false) → stored in SwiftData
→ NWPathMonitor satisfied → WeatherBackfillService fetches pending catches
→ WeatherKit historical (date+location) → fill temperature/pressure/wind/…
→ save → Timeline renders complete card + "Weather restored" notice

Feature: Leak-proof Share
Catch selected → ShareCardGenerator renders 1080×1920 via UIGraphicsImageRenderer
(inputs: photoData, speciesName, weight, date-only, weather, brand)
→ HARD EXCLUSIONS: latitude/longitude, spotName, time-of-day, EXIF (re-render kills metadata)
→ UIImage → ShareLink / Save to Photos. No persistence.

Feature: Purchase
Paywall tap → PurchaseManager.purchasePro() → Product.purchase()
→ .verified(transaction) → finish() → isProUser=true → celebrate() haptic
→ all Pro gates open (logging limit removed, share/export/trash/hotspot enabled)
Restore: AppStore.sync() → Transaction.currentEntitlements scan → isProUser
```

**VERIFICATION CHECK**: Every feature's data path terminates in SwiftData persistence or ephemeral render/share. ✅ No orphan displays.

## Implementation Flow

1. Configure project: bundle id com.zzoutuo.CatchKeeper, iOS 17.0, icon (PHASE 2)
2. Theme.swift color system + HapticManager
3. SwiftData models: Catch, Spot, Species, Trip + ModelContainer in App
4. Species seed data (common US freshwater/saltwater species with SF Symbols)
5. LocationManager + WeatherService + MoonPhaseCalculator + PressureTrendAnalyzer + SolunarCalculator
6. CatchRecorder + LogCatchView (3-step flow) + celebration overlay
7. Timeline + CatchCard + CatchDetail + search/filter
8. SpotMap + SpotDetail + HotSpotDetector
9. StatsView with Swift Charts + moon card
10. ShareCardGenerator + ShareCardView
11. PurchaseManager + PaywallView + free-tier gate
12. Settings + Trash + Export (CSV/GPX)
13. Onboarding flow + permissions + empty states
14. Widget extension (Home/Lock Screen) + Live Activity (trip) — extension target
15. watchOS companion app — watch target
16. Tests: MoonPhaseCalculator, PressureTrendAnalyzer, ExportService, HotSpotDetector, PB logic
17. Build on iPhone + iPad simulators, fix, verify

## UI/UX Design Specifications

- **Colors**: Background #0A1628, Surface #142339, Card #1E3358, Gold #FFD700 (PB/brand), Ocean #4A90E2, Success #34C759; Text: #FFFFFF / #B0BEC5 / #78909C
- **Typography**: System font (SF Pro); weight value displayed at 40–96pt bold; species names 22pt semibold
- **Layout**: TabView with 4 tabs + prominent centered/floating gold [+ Log Catch] button; cards with 16pt corner radius, subtle shadow
- **Animations**: Button pulse on empty state; save success checkmark scale-in; PB gold particle burst (CAEmitterLayer/particles, disabled under Reduce Motion); card insertion from top
- **Haptics**: start=light, species select=medium, slider detents=selectionChanged ticks, save=success, PB=celebrate pattern (light→medium→heavy→success over 0.3s)
- **Dark-mode-first**: Deep navy default; light mode uses softened equivalents

## Code Generation Rules

- Follow Swift API Design Guidelines; MVVM + @Observable; @MainActor for UI state
- errors: `throws` + typed errors; async/await for I/O
- Privacy-first: no network except WeatherKit + StoreKit + optional iCloud
- Comments in English; never hardcode app version (read from Bundle)
- No third-party dependencies (all Apple frameworks)
- Code written from scratch — no GPL (anglers-log) code copying; design reference only
- Units conversion centralized (store canonical, display per settings)

## Build & Deployment Checklist

1. `xcodebuild` iOS simulator build passes (iPhone + iPad)
2. All 17 primary features manually verifiable
3. Paywall shows at 4th catch (test with StoreKit configuration file)
4. Share card verified to contain no GPS/spot/time metadata
5. Privacy Policy / Terms URLs live (PHASE 7) and linked in Settings + Paywall
6. App icon set complete (PHASE 2)
7. Restore Purchase works in sandbox
8. App Store metadata: Title "CatchKeeper", Subtitle "Private Fishing Journal"
9. Privacy label: Data Not Collected
