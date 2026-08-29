# Git Repositories

## Main App (iOS Application)

| Item | Value |
|------|-------|
| **Repository Name** | CatchKeeper |
| **Git URL** | git@github.com:asunnyboy861/CatchKeeper.git |
| **Repo URL** | https://github.com/asunnyboy861/CatchKeeper |
| **Visibility** | Public |
| **Primary Language** | Swift |
| **GitHub Pages** | ✅ **ENABLED** (from `/docs` folder) |

## Policy Pages (Deployed from Main Repository /docs)

| Page | URL | Status |
|------|-----|--------|
| Landing Page | https://asunnyboy861.github.io/CatchKeeper/ | ✅ Active |
| Support | https://asunnyboy861.github.io/CatchKeeper/support.html | ✅ Active |
| Privacy Policy | https://asunnyboy861.github.io/CatchKeeper/privacy.html | ✅ Active |
| Terms of Use | https://asunnyboy861.github.io/CatchKeeper/terms.html | ✅ Active |

## Repository Structure

```
CatchKeeper/
├── CatchKeeper/                    # iOS App Source Code
│   ├── CatchKeeper.xcodeproj/      # Xcode Project
│   ├── CatchKeeper/                # Swift Source Files
│   │   ├── Views/
│   │   ├── Models/
│   │   ├── Services/
│   │   ├── ViewModels/
│   │   └── Shared/
│   └── CatchKeeperTests/
├── docs/                          # Policy Pages (GitHub Pages source)
│   ├── index.html
│   ├── support.html
│   ├── privacy.html
│   └── terms.html
├── .github/workflows/
│   └── deploy.yml
├── us.md
├── capabilities.md
├── icon.md
├── price.md
├── nowgit.md
├── keytext.md              # ⚠️ EXCLUDED from repo (.gitignore — confidential ASO strategy)
├── COMPETITOR_REPORT.md    # ⚠️ EXCLUDED from repo (.gitignore — confidential competitor analysis)
```
