# Room activity pricing — local implementation checkpoint

Production HOLD. No hosted access, push, deployment or main change.

The actual existing-room editor opens owner pricing configuration through the
existing repository architecture and canonical get/configure RPCs. Unified,
activity-specific and mixed modes preserve equipment and unrelated room fields.
Inherited/override inputs and the saved effective base hourly rate are explicit.
Assignments must be saved before pricing; disabled activities and server owner
authorization are retained. An uncertain write requires canonical reload, never
an invented success. No new dependency, financial engine or global redesign.

Actual local verification on 127.0.0.1:56821:

- Real owner Auth/data source/repository created the synthetic room at 100 base,
  saved all three modes, cards 60, inherited game 100; equipment unchanged.
- The real Mobile repository booked cards at 60/deposit 12. This Dashboard changed
  cards to 80; the Mobile stale quote was rejected and confirmed booking stayed 60.
- Actual cashier data source denied unverified session start, verified synthetic
  deposit, started session, canonical completion and final cash 48. A successful
  collection response was deliberately dropped and retry succeeded. Independent
  SQL confirmed one booking, two movements, one payment, two shift entries,
  commission 9 and lounge net 51. No real money or interactive UI E2E claim.
- Eleven focused room tests passed. The six pricing tests were then rerun with
  real Arabic/English translations at 440px and 1.6 text scale; all passed. Tests
  also cover duplicate save suppression, permission failure and nonowner denial.
- Full analysis exited 0 (one test-only braces info subsequently corrected);
  final targeted analysis found no issues. Format passed. Main release Web build
  passed, with existing optional Wasm incompatibility warnings (JS Web succeeded).

Commands: `flutter test --no-pub test/features/rooms/room_activity_pricing_test.dart
test/features/rooms/room_activity_selector_test.dart
test/features/rooms/room_resource_type_save_test.dart`; `flutter analyze --no-pub
--no-fatal-infos`; `flutter build web --release --no-pub
--dart-define-from-file=.env.dev-local.json`.

Opt-in actual-client tests: `test/local/activity_pricing_local_acceptance_test.dart`;
set private `PLAYSPOT_LOCAL_TEST_DIR` and stage configure/change-rate/settle. Never
commit config/credentials or run against hosted backends. See canonical Mobile
`docs/audits/ACTIVITY_CLIENT_INTEGRATION_20261102.md` for ordering and sanitized
reports. Actual browser/installed-device acceptance and hosted compatibility remain
separate gates. The global cashier user/permission uniqueness limitation is recorded,
not bypassed with a broad permission rewrite.
