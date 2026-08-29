# Capabilities Configuration

## Analysis
Based on operation guide (CatchKeeper — Private Fishing Journal) keyword scan:
- "定位/location/地图/map" → Location Services (when-in-use)
- "相机/拍照/照片/camera" → Camera + Photo Library
- "购买/premium" → In-App Purchase (StoreKit 2, non-consumable)
- "后台/background/回填/backfill" → Background processing (implemented with NWPathMonitor + foreground refresh — no Background Modes entitlement required)
- "iCloud/同步/sync (可选)" → iCloud (optional enhancement)
- "通知/提醒" → Local notifications only (UserNotifications — no push entitlement needed)
- "手表/Apple Watch" → Watch app (separate target, generated in PHASE 4+5)
- WeatherKit → no capability/entitlement required (automatic with signing team)

## Auto-Configured Capabilities
| Capability | Status | Method |
|------------|--------|--------|
| Location Services (when-in-use) | ✅ Configured | `INFOPLIST_KEY_NSLocationWhenInUseUsageDescription` in project.pbxproj (app Debug+Release) |
| Camera | ✅ Configured | `INFOPLIST_KEY_NSCameraUsageDescription` in project.pbxproj |
| Photo Library read | ✅ Configured | `INFOPLIST_KEY_NSPhotoLibraryUsageDescription` in project.pbxproj |
| Photo Library add | ✅ Configured | `INFOPLIST_KEY_NSPhotoLibraryAddUsageDescription` in project.pbxproj |
| In-App Purchase (StoreKit 2) | ✅ No entry required | Works automatically with Development Team JP4TN5PTS3 automatic signing; product configured via StoreKit configuration file for local testing |
| WeatherKit | ✅ No entry required | Entitlement-free; uses app signing |
| Bundle ID | ✅ Fixed | `com.zzoutuo.CatchKeeper` (was duplicated `.CatchKeeper` suffix) |
| Deployment target | ✅ Fixed | iOS 17.0 on all targets (was mixed 17/26.4) |

## Manual Configuration Required
| Capability | Status | Steps |
|------------|--------|-------|
| iCloud (CloudKit container, OPTIONAL) | ⏳ Optional | App works 100% locally by default (graceful degradation). To enable sync later: Xcode → Signing & Capabilities → + iCloud → Check CloudKit → create container `iCloud.com.zzoutuo.CatchKeeper` in Apple Developer portal. Not required for launch — guide marks iCloud as optional. |
| StoreKit product in App Store Connect | ⏳ At submission | Create non-consumable IAP `catchkeeper.pro.lifetime` ($4.99) in App Store Connect when submitting. Local testing uses StoreKit configuration file (PHASE 4+5). |

## No Configuration Needed
- Push Notifications (app uses local notifications only)
- Background Modes (backfill runs via NWPathMonitor while app active)
- HealthKit, Siri, Sign in with Apple (not in guide scope)

## Verification
- Build succeeded after configuration: ✅ (see PHASE 2 build verification)
- All entitlements correct: ✅ (no custom entitlements required)
