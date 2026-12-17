# Hostel Allocation System (HAS)

A Flutter app (Android and Web) for applying for university hostel rooms and managing bed allocations. The backend is **Supabase** (Auth, PostgreSQL and Row Level Security).

Built as a group project for **Software Quality Assurance** at Bahria University, Islamabad Campus (BSIT 7-A), and tested end to end with manual testing, `flutter_test`, `integration_test` and Apache JMeter.

## Features

**Students**
- Log in with a registration number
- Apply for a hostel (personal, academic, guardian and hostel preference details, with validation for CNIC and CGPA)
- View application status and rejection reasons
- Request cancellation of an allocated bed

**Admins**
- Approve or reject applications (a rejection reason is required)
- Assign a bed to an approved applicant
- View room availability (vacant beds per room, "Full" label)
- Confirm cancellation requests, which releases the bed
- View the hostel-wise occupancy report

## Screenshots

| Login | Student Dashboard | Apply for Hostel |
|:---:|:---:|:---:|
| <img src="test/screenshots/01_login_student.png" width="220"> | <img src="test/screenshots/03_student_dashboard.png" width="220"> | <img src="test/screenshots/04_apply_form.png" width="220"> |

| My Application | Admin Dashboard | Applications |
|:---:|:---:|:---:|
| <img src="test/screenshots/06_my_application_allocated.png" width="220"> | <img src="test/screenshots/09_admin_dashboard.png" width="220"> | <img src="test/screenshots/10_applications.png" width="220"> |

| Room Availability | Occupancy Report | Cancellation Requests |
|:---:|:---:|:---:|
| <img src="test/screenshots/14_room_availability.png" width="220"> | <img src="test/screenshots/15_occupancy_report.png" width="220"> | <img src="test/screenshots/16_cancellation_requests.png" width="220"> |

## Tech stack

| Layer | Technology |
|---|---|
| App | Flutter (Dart), Material 3, `provider` for state |
| Backend | Supabase (Auth, PostgreSQL, Row Level Security, SQL functions) |
| Testing | `flutter_test`, `mocktail`, `integration_test`, Apache JMeter |

## Quick start

1. Create a Supabase project, then run `supabase/schema.sql` followed by `supabase/seed.sql` in the SQL Editor.
2. Put your Supabase URL and publishable key in `lib/config.dart`.
3. Run the app:

```bash
flutter pub get
flutter run
```

The full step-by-step guide, including test accounts and sample data, is in **[SETUP.md](SETUP.md)**.

## Project structure

```
lib/
  main.dart            App entry, theme, providers
  config.dart          Supabase URL and key
  models/              student, application, room, allocation
  services/            auth_service.dart, hostel_service.dart (all Supabase calls)
  screens/             login, student and admin screens
  widgets/             shared UI components
  theme/               colours, text styles, Material 3 theme
  utils/               messages, validators, UI helpers
supabase/              schema.sql (tables, RLS, functions) and seed.sql (test data)
test/                  unit and widget tests (Supabase mocked)
integration_test/      end-to-end tests that run on a device
```

## How the main rules are enforced

- **Role-based login:** after sign-in the app checks the user's role. If it does not match the chosen Student or Admin option, the user is signed out with an error.
- **No duplicate applications:** the app checks first, and a unique database index allows only one active application per student.
- **Safe bed assignment:** the `assign_bed` SQL function runs in one transaction. It checks the admin role, the Approved status and room capacity before it assigns the lowest free bed.
- **Cancellation:** a student can only move their own application from Allocated to Cancellation Requested. The bed is released only when an admin runs `confirm_cancellation`.
- **Security:** Row Level Security is on for every table. Students see only their own data, and admins can see and update everything.

## Testing

The full results are in [HAS_Assignment4_Test_Execution_Report.pdf](HAS_Assignment4_Test_Execution_Report.pdf). Manual testing ran on a real device (OnePlus HD1925, Android 12).

| Method | Executed | Passed | Pass rate |
|---|---:|---:|---:|
| Manual test cases | 15 | 15 | 100% |
| Unit and widget tests (`flutter_test`) | 74 | 74 | 100% |
| Automated UI tests (`integration_test`) | 14 | 12 | 85.7% |
| Load test (JMeter, 100 users) | 1000 requests | 997 | 99.7% |

- All 8 functional requirements (FR-01 to FR-08) were verified.
- The load test met the response-time target: the 95th percentile was 1048 ms against a 3000 ms limit.
- The 2 failed automated UI tests came from the test scripts, not the app. Both passed when run manually.

Run the tests yourself:

```bash
flutter test
```

```bash
flutter test integration_test/assignment3_test.dart -d <device-id>
```

## Team

- Muhammad Ehsan
- Raja Abdurrehman Momin Satti
- Noorullah

Course: Software Quality Assurance, submitted to Ms. Bibi Amna, Bahria University Islamabad Campus.

## Fonts

The app bundles IBM Plex Sans (SIL Open Font License, see `assets/fonts/OFL.txt`).
