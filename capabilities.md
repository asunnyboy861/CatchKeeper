# CatchKeeper — 配置文档

生成时间：2026-08-29

---

## 一、⚠️ 手动配置（增强功能 — 不配置不影响基本使用）

> **重要说明**：以下配置项均为**上架相关增强项**。App 本身下载后即可完整使用全部核心功能（记录、地图、统计、分享、导出、联系支持），无需任何配置。

### 🔵 IAP StoreKit 配置（必须 — 否则无法完成真实购买）

**影响功能**：不创建 IAP 产品，付费墙会显示"无法加载购买选项"，用户无法解锁 Pro。免费层（3 条记录）与所有浏览功能不受影响。

**配置步骤**：
1. 打开 [App Store Connect](https://appstoreconnect.apple.com) → 我的 App → 选择 CatchKeeper（需先创建 App 记录）
2. 左侧 **功能 (Features)** → **App 内购买项目 (In-App Purchases)** → 点击 **"+"**
3. 类型选择 **非消耗型 (Non-Consumable)**，按以下信息填写：

| 字段 | 值 |
|------|-----|
| 参考名称 (Reference Name) | `CatchKeeper Pro Lifetime` |
| 产品 ID (Product ID) | `catchkeeper.pro.lifetime` |
| 价格 | $4.99 USD（层级对应） |
| 显示名称 (Display Name) | `CatchKeeper Pro`（≤35 字符） |
| 描述 (Description) | `Unlimited catches, advanced stats, share cards, export`（≤55 字符） |

4. 本地测试：在 Xcode 中 File → New → File → **StoreKit Configuration File**，添加同 ID 非消耗型产品，运行 Scheme 启用即可模拟购买
5. ⚠️ 产品创建后需与 App 一起通过 Apple 审核
6. 验证：App 内 更多 → CatchKeeper Pro → **Restore Purchase** 确认流程通畅

### 🟢 App Store Connect 审核信息配置（建议）

**影响功能**：不配置不影响功能，但缺少信息可能延长审核时间

**配置步骤**：
1. App Store Connect → CatchKeeper → **App 信息**：填写隐私政策 URL `https://asunnyboy861.github.io/CatchKeeper/privacy.html`
2. **App 隐私** 标签选择 **"未收集数据" (Data Not Collected)**
3. **App 审核信息 → 备注 (Notes)**：粘贴 `keytext.md` 中 `## Review Notes` 部分内容（含 IAP 测试说明）
4. 上架后获取 App ID：App Store Connect → App 信息 → Apple ID（数字）
5. 将该数字替换 `docs/index.html` 中的 `[APP_STORE_ID]` 占位符并推送 → Landing Page 下载按钮自动变为 "Download on the App Store"

### 🟡 Capabilities 增强配置（可选 — 当前无需任何操作）

- **iCloud 同步**：指南标记为"可选"。当前 App 为 100% 本地存储（这是隐私卖点），未实现 iCloud。如未来需要，在 Xcode → Signing & Capabilities 添加 iCloud → CloudKit，并在 Apple Developer 门户创建容器 `iCloud.com.zzoutuo.CatchKeeper`。**不建议上架前添加**。

---

## 二、✅ 自动配置记录（已由系统完成，无需操作）

### Capabilities 自动配置

| Capability | 说明 | 状态 |
|------------|------|------|
| 定位权限 (When In Use) | Info.plist 描述已配置（记录钓点，仅记录时使用） | ✅ 已配置 |
| 相机/相册权限 | 拍摄与附加渔获照片、保存分享卡描述已配置 | ✅ 已配置 |
| In-App Purchase | StoreKit 2 免额外 entitlement，随签名自动生效 | ✅ 已配置 |
| WeatherKit | 免 entitlement，随签名自动生效 | ✅ 已配置 |
| Bundle ID | `com.zzoutuo.CatchKeeper`（已修正重复后缀） | ✅ 已配置 |
| 部署目标 | iOS 17.0（全部 target 统一） | ✅ 已配置 |
| 应用图标 | Agnes 生成 1024px 深蓝金鱼盾徽，无 alpha，已装入 Asset Catalog | ✅ 已配置 |

### 后端服务

| 服务 | 说明 | 状态 |
|------|------|------|
| 联系客服后端 | Cloudflare Workers，地址硬编码于 ContactSupportView：`https://feedback-board.iocompile67692.workers.dev/api/feedback` | ✅ 已部署并集成 |
| 网络权限 | HTTPS 出站连接默认允许，无需 NSAppTransportSecurity 例外 | ✅ 已确认 |

### 代码生成

| 模块 | 说明 | 状态 |
|------|------|------|
| 核心功能 | MVVM + SwiftData，17 项主功能全部实现（30 个 Swift 文件） | ✅ 已完成 |
| ContactSupportView | 7 预设主题块、必填校验、后端对接、成功/错误反馈、隐私微文案 | ✅ 已完成 |
| PurchaseManager | StoreKit 2 非消耗型 + 反应式 isPro 绑定（COMPLIANCE-IAP） | ✅ 已完成 |
| 设置页 | 单位切换、回收站、导出、政策链接、动态版本号 | ✅ 已完成 |
| AI Module | 指南无 AI 功能 — 按设计跳过 | N/A |
| QA 迭代 | 1 轮迭代修复 9 项问题，iPhone/iPad 双模拟器实测通过 | ✅ 已完成 |

### 部署

| 项目 | 说明 | 状态 |
|------|------|------|
| GitHub 仓库 | https://github.com/asunnyboy861/CatchKeeper | ✅ 已推送 |
| GitHub Pages | 政策页 + Landing 已部署（/docs + Actions） | ✅ 已启用 |
| App Store 元数据 | keytext.md 已生成，15 项校验全部通过 | ✅ 已完成 |
| 定价配置 | price.md（免费 3 条 + $4.99 一次性买断） | ✅ 已完成 |

---

## 三、能力检测详情

> 以下为 PHASE 2 原始检测数据（已重组，Section 一/二 为最新状态）。

### Analysis

指南关键词扫描结果：定位/地图 → Location Services；相机/照片 → Camera & Photo Library；购买 → In-App Purchase (StoreKit 2)；后台/回填 → NWPathMonitor 方案（免 Background Modes entitlement）；iCloud(可选) → 本地优先优雅降级；通知 → 本地通知（免推送 entitlement）；手表 → 独立 target（本期延后）；WeatherKit → 免配置。

### No Configuration Needed

- Push Notifications（仅本地通知）
- Background Modes（回填在应用活跃时经 NWPathMonitor 执行）
- HealthKit、Siri、Sign in with Apple（指南未涉及）

### Verification

- 配置后构建成功：✅（iPhone 16 / iPad Pro 13-inch M5 模拟器实测通过）
- 所有 entitlement 正确：✅（无需自定义 entitlements）
