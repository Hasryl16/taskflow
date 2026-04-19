# TaskFlow

**Employee Task Management with QR-based Completion**

TaskFlow is a mobile application that streamlines workforce task management. Admins create and assign tasks with QR codes; employees scan QR codes in the field to log completions with photo evidence — even without internet connectivity.

---

## Features

### Admin
- Create, assign, edit, and soft-delete tasks
- Generate unique QR codes per task
- Set due dates, photo requirements, and status
- View all task completions with photo evidence
- Analytics dashboard — daily, weekly, monthly, and yearly completion trends

### Employee
- Dashboard with today's tasks and personal completion stats
- Scan task QR codes with the phone camera
- Manual code entry as a fallback
- Upload photo evidence (camera or gallery)
- Add notes to completions
- Works offline — pending submissions sync automatically when connectivity is restored

---

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter (Dart) |
| Architecture | Clean Architecture + BLoC |
| Backend | Supabase (PostgreSQL + Auth + Storage + Realtime) |
| Local DB | SQLite via sqflite |
| State Management | flutter_bloc |
| QR Generation | qr_flutter |
| QR Scanning | mobile_scanner |
| Charts | fl_chart |
| Photo Picker | image_picker |
| Dependency Injection | get_it |

---

## Project Structure

```
lib/
├── core/
│   ├── constants/        # App-wide constants (table names, bucket names)
│   ├── database/         # SQLite singleton and schema
│   ├── di/               # GetIt dependency injection container
│   ├── errors/           # Failure and exception classes
│   ├── network/          # Connectivity info and sync manager
│   └── usecases/         # Abstract UseCase base class
│
└── features/
    ├── auth/             # Login, registration, session management
    ├── tasks/            # Task CRUD, completion flow, BLoCs
    ├── qr/               # QR scanning BLoC and pages
    ├── dashboard/        # Admin analytics and charts
    └── sync/             # Offline sync BLoC and status banner
```

Each feature follows Clean Architecture layers:
```
feature/
├── data/
│   ├── datasources/      # remote/ (Supabase) and local/ (SQLite)
│   ├── models/           # JSON + SQLite serialization
│   └── repositories/     # Implements domain contracts
├── domain/
│   ├── entities/         # Pure Dart business objects
│   ├── repositories/     # Abstract contracts
│   └── usecases/         # Single-responsibility use cases
└── presentation/
    ├── bloc/             # Events, states, BLoC logic
    ├── pages/            # Screens
    └── widgets/          # Reusable UI components
```

---

## Database Schema

```sql
profiles          -- Extends auth.users; stores role (admin | employee)
tasks             -- Core task records with QR code and soft delete
task_completions  -- Evidence records with photo URLs and status
sync_queue        -- Local offline operation queue
```

Row-Level Security is enabled on all tables. Admins have full access; employees can only view their assigned tasks and insert their own completions. A `SECURITY DEFINER` trigger automatically updates task status when a completion is recorded — no client-side status writes required.

---

## Getting Started

### Prerequisites

- Flutter SDK `>=3.0.0`
- A [Supabase](https://supabase.com) project
- Android SDK (minSdk 21) or Xcode for iOS

### 1. Clone the repo

```bash
git clone https://github.com/hasryll/taskflow.git
cd taskflow
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Apply Supabase migrations

Run the SQL files in order against your Supabase project (SQL Editor or Supabase CLI):

```
supabase/migrations/001_init.sql               # profiles table + RLS
supabase/migrations/002_tasks.sql              # tasks, completions, analytics RPC
supabase/migrations/003_storage.sql            # task-photos bucket + storage policies
supabase/migrations/004_completion_trigger.sql # auto-sync task status on completion
```

### 4. Configure environment

Pass your Supabase credentials at build time via `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

For VS Code, add a `.vscode/launch.json`:

```json
{
  "configurations": [
    {
      "name": "TaskFlow",
      "request": "launch",
      "type": "dart",
      "args": [
        "--dart-define=SUPABASE_URL=https://your-project.supabase.co",
        "--dart-define=SUPABASE_ANON_KEY=your-anon-key"
      ]
    }
  ]
}
```

### 5. Run the app

```bash
flutter run
```

---

## Roles

| Role | Access |
|---|---|
| `admin` | Full task CRUD, QR generation, analytics dashboard, view all completions |
| `employee` | View assigned tasks, scan QR codes, submit completions with photos |

> **Admin accounts must be provisioned directly in the database** (or via a secure server-side flow). The registration screen always creates `employee` accounts — role escalation through the client is not possible.

---

## Offline Support

TaskFlow is designed for environments with unreliable connectivity:

- **Reads** return cached SQLite data immediately when offline
- **Writes** (completions, status updates) are rejected with a clear error when offline — a sync queue drain loop is included in the architecture for a future release
- A status banner appears when the device is offline showing the count of pending operations
- Connectivity is monitored continuously; the sync manager triggers a drain on reconnect

---

## Security

- All Supabase credentials are passed via `--dart-define` — never committed to source
- RLS enforces data isolation at the database level for every table and storage bucket
- Admin privilege is granted server-side only; no client path can escalate to admin
- Photo storage uses signed URLs (7-day expiry) — not publicly guessable URLs
- Task status is updated via a `SECURITY DEFINER` trigger, not a client write
- Auth error messages are sanitized before display — internal Supabase details are never shown to users

---

## Commands

| Command | Description |
|---|---|
| `flutter run` | Run in debug mode |
| `flutter build apk` | Build Android APK |
| `flutter build ios` | Build iOS archive |
| `flutter analyze` | Static analysis (0 errors, 0 warnings) |
| `flutter test` | Run unit tests |

---

## License

MIT
