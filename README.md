<div align="center">

<a href="https://github.com/widushan/Instivra-Teacher-Mobile-App">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/images/footer-logo.png" />
    <source media="(prefers-color-scheme: light)" srcset="./assets/images/instivra-logo.png" />
    <img src="./assets/images/instivra-logo.png" alt="Instivra — Teacher Mobile App" width="300" />
  </picture>
</a>

<h3>Your Classes, Organized in One Place.</h3>

<p>
  <strong>The official cross-platform Teacher Companion Mobile App for Instivra</strong> — built with Flutter &amp; Dart and powered by the live Laravel 12 Sanctum REST API, TiDB Cloud, and Cloudinary CDN so educators can track delivered classes, enrolled students, fee rosters, and monthly income anywhere.
</p>

<p>
  <a href="https://instivra.vercel.app/">
    <img src="https://img.shields.io/badge/Marketing%20Site-instivra.vercel.app-1FBF84?style=for-the-badge&logo=vercel&logoColor=white" alt="Marketing Site" />
  </a>
  <a href="https://instivra.onrender.com/">
    <img src="https://img.shields.io/badge/Live%20API-instivra.onrender.com-0F2A24?style=for-the-badge&logo=render&logoColor=1FBF84" alt="Live API" />
  </a>
  <a href="#-testing--verification">
    <img src="https://img.shields.io/badge/Flutter%20Analyze-0%20Issues-147a55?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter Analyze Clean" />
  </a>
</p>

<p>
  <img src="https://img.shields.io/badge/Flutter-Cross%20Platform-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.14+-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Auth-Sanctum%20Bearer%20Token-1FBF84?style=flat-square&logo=laravel&logoColor=white" alt="Sanctum Auth" />
  <img src="https://img.shields.io/badge/Database-TiDB%20Cloud-E30C34?style=flat-square&logo=mysql&logoColor=white" alt="TiDB Cloud" />
  <img src="https://img.shields.io/badge/Media-Cloudinary%20CDN-3448C5?style=flat-square&logo=cloudinary&logoColor=white" alt="Cloudinary" />
  <img src="https://img.shields.io/badge/Targets-Android%20%7C%20iOS%20%7C%20Web-0F2A24?style=flat-square" alt="Android iOS Web" />
</p>

<p>
  <a href="#-about-instivra-teacher-app">About</a> &bull;
  <a href="#-architecture-overview">Architecture</a> &bull;
  <a href="#-screens--navigation">Screens</a> &bull;
  <a href="#-connected-rest-api-v1">Teacher API</a> &bull;
  <a href="#-design-system">Design System</a> &bull;
  <a href="#-project-structure">Structure</a> &bull;
  <a href="#-getting-started">Getting Started</a> &bull;
  <a href="#-roadmap">Roadmap</a>
</p>

</div>

---

## ✨ About Instivra Teacher App

The **Instivra Teacher Mobile App** brings the full power of the [Instivra Web Management System](https://github.com/widushan/Institute-Management-System) Teacher Portal into a fast, pocket-ready Flutter experience for tutors and lecturers.

Teachers sign in using the exact email and password credentials provisioned by their Institute Admin — sharing one live database and authentication backbone across Web and Mobile:

- **Strict Teacher-Only Security:** Enforces `role == 'teacher'` on every Sanctum login and session restore; non-teacher tokens are immediately revoked.
- **Live Multi-Tenant Institute Branding:** Dynamically displays the teacher's institute logo, name, district, and scoped academic records.
- **Zero-Friction Mobile UX:** Floating capsule 5-tab bottom navigation, pull-to-refresh on every screen, interactive 12-month bar charts, circular fee collection gauges, and live search/filtering.

---

## 🏗️ Architecture Overview

```mermaid
flowchart LR
    APP["Instivra Teacher App\n(Flutter — Android / iOS / Web)"] -->|"Sanctum Bearer Token\n/api/v1/auth/* & /teacher/*"| API["Laravel 12 REST API\ninstivra.onrender.com"]
    WEB["Instivra Web Portal\n(Super Admin / Admin / Teacher / Student)"] -->|"Shared Auth & Data"| API
    API --> DB[("TiDB Cloud Starter\n(MySQL + TLS)")]
    API --> CDN["Cloudinary CDN\nInstitute Logos & Student Avatars"]
```

---

## 📱 Screens & Navigation

### Onboarding & Authentication
- **Curved Editorial Landing Screen:** Full-bleed 3D emerald desk illustration with an upward-curving white bottom arch, crisp Instivra logo, bold headline, **`Get Started →`** CTA pill, and clickable **`Powered by Instivra`** link (`https://instivra.vercel.app/`).
- **Branded Teacher Login Screen:** Mirrors the Instivra Web Login experience with concentric emerald backdrop rings, gradient-rimmed white card, Show/Hide password eye toggle, inline Laravel validation alerts, and automatic session persistence (`SharedPreferences`).

### Floating Capsule 5-Tab Bottom Navigation Bar

| Tab | Screen | Powered By | Key Capabilities |
| :--- | :--- | :--- | :--- |
| **🏠 Home** | `DashboardTab` | `GET /teacher/dashboard` | Greeting header with Institute logo, `< Month >` switcher, **Circular Collection `%` Ring + Full Income Hero Card**, 2×2 pastel KPI cards (Classes, Students + Full/Half/Free breakdown, Past Month, All-Time), Class-Wise cards with `Roster →`, and an **interactive 12-month bar chart** (tap any bar to switch month). |
| **🏫 Classes** | `ClassesTab` & `ClassDetailScreen` | `GET /teacher/classes` & `/teacher/classes/{id}` | All delivered classes with Grade/Subject tags, Full/Half fee structure, Paid/Unpaid progress bar, and drill-down **Class Detail Roster** featuring live search, **`All \| Paid \| Unpaid`** filter pills, student avatars, card badges, and counter receipts (`RCP-...`). |
| **👥 Students** | `StudentsTab` | `GET /teacher/students` | Searchable directory of every unique student enrolled in the teacher's classes with horizontal **Class Filter Pills**, Cloudinary student avatars, student codes, phone/email, and per-class **Full / Half / Free Card** badges. |
| **📊 Income** | `IncomePaymentsTab` | `GET /teacher/reports/income` & `/teacher/payments` | 3-segment switcher (**`Overview`** • **`Class-Wise`** • **`Receipts`**): Teacher Monthly Full Income vs Past Month & All-Time, Full/Half/Free card distribution, 12-month chart & log, per-class earnings breakdown, and class-filterable fee payment receipts. |
| **👤 Profile** | `ProfileTab` | `PUT /auth/password` & `POST /auth/logout` | Dark Forest profile hero card with 3-stat glass strip (`Classes \| Students \| All-Time`), Institute Workspace card, NIC/Contact/Subject info, **Change Password** bottom sheet, and **Sign Out**. |

---

## 🔌 Connected REST API (`v1`)

Focused strictly on **Sanctum Authentication** and the **Teacher Portal** endpoints documented in Instivra's `/api-doc`:

| Method | Endpoint | Purpose |
| :---: | :--- | :--- |
| `POST` | `/api/v1/auth/login` | Authenticate teacher & issue Sanctum Bearer token (`device_name: instivra-teacher-mobile`) |
| `GET` | `/api/v1/auth/me` | Restore & validate active Teacher session on app startup |
| `PUT` | `/api/v1/auth/password` | Update teacher password from Profile screen |
| `POST` | `/api/v1/auth/logout` | Revoke current device Sanctum token on Sign Out |
| `GET` | `/api/v1/teacher/dashboard` | Monthly KPIs, class-wise Full/Half/Free student counts, and 12-month full income |
| `GET` | `/api/v1/teacher/reports/income` | Teacher Full Monthly Income & Class-Wise Income analytics |
| `GET` | `/api/v1/teacher/classes` | Delivered classes with monthly collection progress & fee config |
| `GET` | `/api/v1/teacher/classes/{schoolClass}` | Class student roster with `all / paid / unpaid` filter & search |
| `GET` | `/api/v1/teacher/students` | Unique students enrolled across teacher's classes (searchable & filterable by class) |
| `GET` | `/api/v1/teacher/payments` | Monthly fee receipts log & collection summary across classes |

---

## 🎨 Design System

100% aligned with the **Instivra** visual identity across [Marketing-Web](https://github.com/widushan/Instivra-Portfolio) and [Web-Management-System](https://github.com/widushan/Institute-Management-System):

| Token | Hex | Usage |
| :--- | :---: | :--- |
| **Primary Emerald** | `#1FBF84` | Primary CTAs, active progress rings, paid badges, bar chart highlights |
| **Deep Emerald** | `#179B6B` | Accent typography, gradient endpoints, links |
| **Dark Forest** | `#0F2A24` | Hero cards, active bottom nav pill, `Get Started` button, profile header |
| **Soft Mint** | `#E8F8F1` | Summary strips, login canvas gradients, mint KPI cards |
| **Canvas Neutral** | `#F7FAF8` | App scaffold background for crisp card elevation |

- **Display / Headings:** `Playfair Display` (Editorial Serif via `google_fonts`)
- **Body / Interface:** `Plus Jakarta Sans` (Geometric Sans via `google_fonts`)

---

## 📁 Project Structure

```text
instivra_teacher_mobile_app/
├── assets/
│   └── images/
│       ├── instivra-logo.png             # Primary light-background brand logo
│       ├── footer-logo.png               # White-text dark-background logo
│       ├── instivra-icon.png             # Square Instivra emblem icon
│       └── landing-bg.jpg                # 3D emerald teacher desk landing artwork
├── web/
│   ├── index.html                        # Branded "Instivra - Teacher" title & favicons
│   ├── manifest.json                     # Instivra PWA manifest (#1FBF84 theme)
│   ├── favicon.ico / favicon.png         # Instivra browser tab favicons
│   └── icons/favicon/                    # Full SVG / PNG / Apple Touch icon suite
├── lib/
│   ├── main.dart                         # App entry & Sanctum session gate
│   ├── core/
│   │   ├── config/api_config.dart        # Live Render API base URL & Teacher route constants
│   │   ├── theme/app_colors.dart         # Instivra brand color tokens
│   │   ├── theme/app_theme.dart          # Material theme & Playfair/Jakarta typography
│   │   └── utils/formatters.dart         # LKR currency, month math & card-type helpers
│   ├── models/
│   │   └── teacher_user.dart             # TeacherUser & InstituteSummary models
│   ├── services/
│   │   ├── api_client.dart               # Sanctum Bearer HTTP client & error extractor
│   │   ├── auth_service.dart             # Login, strict Teacher role guard, password & logout
│   │   └── teacher_api_service.dart      # Typed client for all 6 Teacher Portal endpoints
│   ├── widgets/
│   │   └── teacher_ui_components.dart    # Month switcher, progress ring, bar chart, badges, avatars
│   └── screens/
│       ├── landing_screen.dart           # Curved hero landing + Get Started + Instivra link
│       ├── login_screen.dart             # Branded Teacher login card with eye toggle
│       ├── teacher_home_screen.dart      # 5-tab floating capsule bottom navigation shell
│       ├── class_detail_screen.dart      # Class roster drill-down (All / Paid / Unpaid)
│       └── tabs/
│           ├── dashboard_tab.dart        # Home analytics, KPIs & 12-month interactive chart
│           ├── classes_tab.dart          # Delivered classes & monthly collection progress
│           ├── students_tab.dart         # Searchable & class-filterable student directory
│           ├── income_payments_tab.dart  # Overview, Class-Wise Income & Receipts tabs
│           └── profile_tab.dart          # Dark Forest profile card, Change Password & Sign Out
└── test/
    └── widget_test.dart                  # Landing → Login navigation widget tests
```

---

## ⚡ Getting Started

### Prerequisites
- **Flutter SDK** (`3.x`, Dart `^3.14.0`)
- Chrome (for Web mobile preview) or Android Studio / Xcode (for Android / iOS emulators)

### Installation & Run

```bash
# 1. Clone the repository
git clone https://github.com/widushan/Instivra-Teacher-Mobile-App.git
cd Instivra-Teacher-Mobile-App

# 2. Install Flutter dependencies
flutter pub get

# 3. Run against the live Render production API (default: https://instivra.onrender.com/api/v1)
flutter run -d chrome
# or on an Android / iOS device:
flutter run
```

### Pointing to a Local Laravel Backend (Optional)

Override `API_BASE_URL` at launch time without editing source files:

```bash
# Chrome / iOS Simulator
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1

# Android Emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

### Production Builds

```bash
# Android Release APK
flutter build apk --release

# Flutter Web Bundle
flutter build web --release
```

---

## 🧪 Testing & Verification

```bash
# Static analysis (0 issues)
flutter analyze --no-pub

# Widget test suite
flutter test --no-pub
```

---

## 🗺️ Roadmap

- [x] **Phase 1:** Instivra Brand Identity, Favicons, Curved Landing Page & Sanctum Teacher Login
- [x] **Phase 2:** 5-Tab Floating Bottom Nav Shell — Dashboard, My Classes, Class Roster, My Students, Income & Payments, Profile & Password Update
- [ ] **Phase 3:** Push Notifications (New Class Assignments, Monthly Fee Updates & Admin Notices)
- [ ] **Phase 4:** Teacher → Student Targeted Broadcasts & Lecture PDF/Document Sharing
- [ ] **Phase 5:** Exportable PDF Income Statements, Offline Caching & Play Store / App Store Release

---

<div align="center">

Part of the **Instivra Ecosystem** — [Marketing Showcase](https://github.com/widushan/Instivra-Portfolio) &bull; [Web Management System &amp; API](https://github.com/widushan/Institute-Management-System) &bull; [Teacher Mobile App](https://github.com/widushan/Instivra-Teacher-Mobile-App)

Built with ❤️ for modern education institutes by <a href="https://pasindu-widushan.vercel.app/"><strong>Pasindu Widushan</strong></a>

</div>
