# Setup Guide - Hostel Allocation System (HAS)

A Flutter app (Android + Web) for applying for university hostel rooms and
managing bed allocations. The backend is Supabase (Auth + PostgreSQL).

- **Students** can apply for a hostel, view their application and request cancellation.
- **Admins** can approve or reject applications, assign beds, confirm cancellations
  and view room availability and the occupancy report.

## Project structure

```
lib/
  main.dart                 App entry, theme, providers
  config.dart               Supabase URL + key (fill these in)
  models/                   student, application, room, allocation
  services/                 auth_service.dart, hostel_service.dart (all Supabase calls)
  screens/login/            Login
  screens/student/          Student Dashboard, Apply for Hostel, My Application
  screens/admin/            Admin Dashboard, Applications, Application Details,
                            Room Availability, Cancellation Requests, Occupancy Report
  theme/app_theme.dart      Every colour (named constants), text styles, spacing, Material 3 theme
  widgets/                  GroupedSection/ListRow, InfoRow/DetailSection, MetricsStrip,
                            StatusChip, EmptyState, SectionHeader/PageHeader, StatusTimeline,
                            UnderlineTabs, BottomActionBar, ApplicationSections
assets/fonts/               IBM Plex Sans Regular/Medium/SemiBold + licence
  utils/messages.dart       Every user-facing message (must match the SRS)
  utils/validators.dart     Form validation (incl. CNIC, CGPA) + vacant-bed / report calculations
  utils/ui_helpers.dart     SnackBar helper and date formatting
supabase/schema.sql         Tables, constraints, RLS, is_admin(), assign_bed, confirm_cancellation
supabase/seed.sql           Reset + test data matching the test plan
test/                       Unit and widget tests (mocked, no network)
integration_test/           End-to-end student flow (uses the real Supabase project)
```

## 1. Create the Supabase project

1. Sign in at <https://supabase.com> and click **New project**.
2. Choose a name (e.g. `has`), a database password and a region, then wait for it to start.

## 2. Disable "Confirm email"

Users log in with an internal email (`01-135232-101@has.test`) that cannot receive mail.

1. Go to **Authentication → Sign In / Providers** (older dashboards: **Authentication → Providers → Email**).
2. Turn **Confirm email** off and click **Save**.

(The seed script already marks the test users as confirmed, but turning this off
avoids problems if you add users later.)

## 3. Create the database

1. Open **SQL Editor → New query**.
2. Paste all of `supabase/schema.sql` and click **Run**.
3. Open a new query, paste all of `supabase/seed.sql` and click **Run**.
   The last result should show:

   | hostel_name | total_capacity | occupied | vacant |
   |-------------|----------------|----------|--------|
   | Hostel A    | 5              | 3        | 2      |
   | Hostel B    | 4              | 0        | 4      |
   | Hostel C    | 20             | 6        | 14     |
   | Hostel D    | 20             | 5        | 15     |

**Reset before each test cycle:** run `seed.sql` again. Its first section deletes all
HAS data and test users and then re-creates them.

**After a schema change** (for example after updating to a new version of this
project): run `schema.sql` first, then `seed.sql`. `schema.sql` drops and recreates
every HAS table, so the seed must be run after it.

### Test accounts

| ID    | Name           | Login (Student option) | Password  | Starting state                                        |
|-------|----------------|------------------------|-----------|-------------------------------------------------------|
| S1    | Zeeshan Aslam  | 01-135232-101          | Test@1234 | No application                                        |
| S2    | Sadia Rehman   | 01-135232-102          | Test@1234 | Pending (Hostel B)                                    |
| S3    | Faisal Mustafa | 01-135232-103          | Test@1234 | Allocated – Hostel A, A-101                           |
| S4    | Rimsha Nazir   | 01-135232-104          | Test@1234 | Rejected – "Eligibility documents not verified"       |
| S5    | Asad Shaukat   | 01-135232-105          | Test@1234 | Approved, no bed yet                                  |
| S6    | Haris Riaz     | 01-135232-106          | Test@1234 | Allocated – Hostel A, A-102 (bed 1)                   |
| S7    | Nouman Tariq   | 01-135232-107          | Test@1234 | Allocated – Hostel A, A-102 (bed 2, room now full)    |
| Admin | Hostel Admin   | admin01 (Admin option) | Admin@1234 |                                                      |

Rooms: A-101 (capacity 3), A-102 (capacity 2, full), B-201 (capacity 4, empty).

On **Apply for Hostel** only the **Registration Number** is filled in (read-only).
The tester enters every other field; **Room Type** defaults to Shared and
**Expected stay** to 2 semesters. (The student profiles in the seed still hold
department and semester, which the Student Dashboard header shows.)

### Sample data (so every screen looks full)

Hostel C (Boys) and Hostel D (Girls) have 7 rooms each (capacities 2-4; some full,
some empty, some partly filled). 29 extra students, `01-135232-108` to `01-135232-136`
(password `Test@1234`), all prefer Hostel C or D:

| Status                 | Reg nos     |
|------------------------|-------------|
| Pending                | 108 - 115   |
| Approved (no bed)      | 116 - 119   |
| Rejected               | 120 - 123   |
| Allocated              | 124 - 132   |
| Cancellation Requested | 133 - 134   |
| Cancelled              | 135 - 136   |

None of this touches Hostel A or B, so the test plan numbers stay the same.

## 4. Add the URL and key to the app

1. In Supabase go to **Project Settings → API Keys** (and **Data API** for the URL).
2. Copy the **Project URL** and the **anon public** key (Legacy API keys tab) or the
   **publishable** key (`sb_publishable_...`). Never use the `service_role` / secret key.
3. Paste them into `lib/config.dart`:

```dart
static const String supabaseUrl = 'https://xxxxxxxx.supabase.co';
static const String supabaseAnonKey = 'eyJhbGciOi...';
```

## 5. Run the app on the Android emulator

1. Install Flutter and Android Studio, then create an emulator in
   **Android Studio → Device Manager** and start it.
2. In this folder:

```bash
flutter pub get
```

```bash
flutter devices
```

```bash
flutter run -d emulator-5554
```

(Use the device id that `flutter devices` shows.) To run in Chrome instead: `flutter run -d chrome`.

The app uses **IBM Plex Sans**, bundled in `assets/fonts/` (SIL Open Font License,
see `assets/fonts/OFL.txt`), so it works offline.

## 6. Run the tests

Unit and widget tests (no network or Supabase needed; services are mocked with mocktail):

```bash
flutter test
```

| File                          | What it covers                                                          |
|-------------------------------|-------------------------------------------------------------------------|
| `test/avail_1a_test.dart`     | Vacant-bed calculation (FR-04), including a full room returning 0       |
| `test/validators_test.dart`   | Form validators incl. CNIC and CGPA, duplicate rule (FR-03), bed checks (FR-06), report (FR-08) |
| `test/login_1b_test.dart`     | Login validation and error messages, dashboard options (FR-01)          |
| `test/apply_form_test.dart`   | Apply for Hostel form: prefill, required/format errors, duplicate messages (FR-02, FR-03) |
| `test/screens_smoke_test.dart`| Renders every screen with sample data on a phone-sized screen (catches layout errors) |
| `test/screenshots_test.dart`  | Saves a PNG of every screen at 390 x 844 to `test/screenshots/` (real fonts and icons) |

To regenerate only the screenshots:

```bash
flutter test test/screenshots_test.dart
```

Integration test (runs on the emulator against your real Supabase project; run
`seed.sql` first because it applies as S1):

```bash
flutter test integration_test/student_apply_flow_test.dart -d emulator-5554
```

Static analysis:

```bash
flutter analyze
```

## How the main rules are enforced

- **Login (FR-01):** reg no / username is mapped to `<id>@has.test`. After sign-in the
  app reads `profiles.role`; if it doesn't match the chosen option it signs out and
  shows the error.
- **Duplicates (FR-03):** checked in the app before inserting, and also by a unique index
  allowing only one Pending / Approved / Allocated / Cancellation Requested application
  per student.
- **Bed assignment (FR-06):** the `assign_bed(p_application_id, p_room_id)` function locks
  the application and room rows, checks admin / Approved / room not full, picks the
  lowest free bed, inserts the allocation and sets the status to Allocated, all in one
  transaction. It returns `'OK'` or the error text the app shows.
- **Cancellation (FR-07):** students can only change their own status from Allocated to
  Cancellation Requested (RLS policy + trigger). The admin's
  `confirm_cancellation(p_application_id)` sets the allocation inactive (bed released)
  and the status to Cancelled.
- **Capacity:** a trigger on `allocations` stops a room from ever having more active
  allocations than its capacity. Unique indexes allow one active allocation per student
  and one student per bed.
- **Security:** RLS is on for every table. Students see only their own profile,
  applications and allocations; admins (`is_admin()`) can read and update everything.
