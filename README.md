# Duo

> **Money Managed. Tasks Shared.**

Duo is a full-stack mobile application built for couples, roommates, and accountability partners. It provides strict personal privacy for personal finances and monthly budgets, while seamlessly synchronizing shared to-dos and task assignments.

---

## Brand & Design Direction
* **Primary Color**: `#8B5CF6` (Premium Lavender Purple)
* **Background Color**: `#F8F7FC` (Clean Light Surface)
* **Accents**: Soft Lavender `#EDE5FF` / `#DCCEFF`, Mint `#D9F2E5`, Peach `#FFE2D6`
* **Theme**: Premium light lavender & white (Strictly light mode)
* **Currency**: Indian Rupee (`₹` INR)
* **Timezone**: `Asia/Kolkata`

---

## Monorepo Project Structure

```
Duo/
├── DUO_Logos/            # Official brand assets (PNG, SVG, JPG, PDF)
│
├── backend/              # Python Django + Django REST Framework + MySQL
│   ├── venv/             # Python 3.14 virtual environment
│   ├── duo_backend/      # Project settings, JWT auth, MySQL config, URLs
│   ├── apps/
│   │   ├── accounts/         # Custom User model, JWT token views, profile, dashboard
│   │   ├── connections/      # Unique invitation codes & partner linking
│   │   ├── expenses/         # Private expenses (INR), monthly summary
│   │   ├── budgets/          # Monthly budgets & 80%, 100%, >100% alert engine
│   │   ├── tasks/            # Personal (private) vs Shared tasks (assignable)
│   │   └── notifications/    # Partner task & connection notifications
│   ├── manage.py
│   ├── requirements.txt
│   └── .env.example
│
├── mobile/               # Flutter 3.41.2 + SQLite local cache
│   ├── assets/
│   │   ├── icons/        # Brand icons and logos
│   │   └── images/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── core/         # Theme, ApiService, AuthStorage, SQLite LocalDb, Formatters
│   │   ├── features/     # Auth, Dashboard, Expenses, Budgets, Tasks, Partner, Profile
│   │   └── shared/       # DuoButton, BudgetAlertBadge, DuoCards
│   ├── test/             # Unit and widget test suite (12/12 passing)
│   └── build/            # Output directory for release APK
│
└── test_qa_audit.py      # Automated 16-case QA Audit Suite for 2-user testing
```

---

## Test Accounts (Pre-Seeded)

Run `python manage.py seed_demo_data` in the backend folder to initialize demo accounts:

| User | Email | Password | Role / Budget |
| :--- | :--- | :--- | :--- |
| **User A (You)** | `alex.sharma@duo.app` | `password123` | Alex Sharma (₹35,000/mo budget) |
| **User B (Partner)** | `priya.patel@duo.app` | `password123` | Priya Patel (₹40,000/mo budget) |
| **Admin** | `admin@duo.com` | `admin1234` | System Administrator |

---

## Quality Assurance & Verification

### 1. Two-User End-to-End QA Audit (16 Cases)
Run the automated two-user test suite against the live backend:
```powershell
python test_qa_audit.py
```
*Result: 16 / 16 PASSED.*

### 2. Backend Tests & Checks
```powershell
cd backend
.\venv\Scripts\activate
python manage.py check
python manage.py test apps.accounts apps.connections apps.budgets apps.expenses apps.tasks apps.notifications
```
*Result: 28 / 28 PASSED.*

### 3. Flutter Tests & Static Analysis
```powershell
cd mobile
flutter analyze
flutter test
```
*Result: 0 analysis issues, 12 / 12 tests passed.*

---

## How to Run

### 1. Start the Backend (Django + MySQL)
```powershell
cd backend
.\venv\Scripts\activate
python manage.py migrate
python manage.py seed_demo_data
python manage.py runserver 0.0.0.0:8000
```

### 2. Run the Mobile App (Flutter)

#### A. Web Browser (Chrome)
To run in Chrome without font network latency:
```powershell
cd mobile
flutter run -d chrome --web-renderer html
```

#### B. Android Device or Emulator
Connect your Android phone via USB (with USB Debugging enabled) or start an Android Emulator:
```powershell
cd mobile
flutter run
```

---

## Production Cloud Deployment (100% Free Tier Verified)

* **Live API Backend:** [`https://duo-backend-31bu.onrender.com`](https://duo-backend-31bu.onrender.com)
* **Health Check:** [`https://duo-backend-31bu.onrender.com/api/health/`](https://duo-backend-31bu.onrender.com/api/health/)
* **Database:** TiDB Cloud Serverless (MySQL 8.0 wire protocol on port 4000 with TLS/SSL encryption)
* **Hosting:** Render Free Web Service (`duo-backend-31bu`)
* **QA Audit Status:** **16/16 Passed (100.0%)** on live cloud backend

---

## Release Android APK (Ready for Delhi & Cross-City Use)

The release APK has been compiled and linked to your live cloud backend:
* **File Path:** `mobile/build/app/outputs/flutter-apk/app-release.apk`
* **File Size:** `54.4 MB` (51.9 MB uncompressed)
* **API Base URL:** `https://duo-backend-31bu.onrender.com/api`

### How to Share with Your Friend in Delhi:
1. Locate the file at:
   `D:\Duo\mobile\build\app\outputs\flutter-apk\app-release.apk`
2. Send this file to your friend via **WhatsApp**, **Google Drive**, or **Telegram**.
3. Install the APK on both devices (enable *"Install unknown apps"* if prompted by Android).
4. **How to test together:**
   * **You in Ahmedabad:** Open Duo → Sign up with your personal email (or log in as `alex.sharma@duo.app` with password `password123`).
   * **Your Friend in Delhi:** Open Duo → Sign up with their email (or log in as `priya.patel@duo.app` with password `password123`).
   * Both accounts operate with **strict data isolation**—each person has their own private expenses, monthly budgets, and to-do lists, permanently synced to TiDB Cloud.
