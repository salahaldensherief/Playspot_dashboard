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
## Open Time continuation (local only)

Actual OpenTimeSessionDialog now loads the existing room activity-pricing Cubit,
shows enabled activities and single/multi indicative hourly rates with the room's
Open Time mode, and submits the selected activity/revision through BookingCubit,
repository and data source. Normal legacy room start remains available. Refresh,
loading and error states are explicit; changing activities never writes equipment.
The server receipt must confirm activity, room, running status, server start and
positive agreed rate. A persisted start operation survives lost responses/recreated
data sources and is retired only after a valid receipt, allowing a later new session.
Ending still uses canonical complete_booking_session and never collects payment.

15 focused tests passed (9 Open Time response/retry cases + 6 pricing/editor cases,
including actual AR/EN translations at narrow width/text scaling). These are mocked
transport/widget tests, not authenticated interactive UI acceptance. Backend local
19 SQL and 5 concurrent Auth/API groups are recorded in the canonical Mobile handover.
Final combined analysis/build and manual acceptance remain separate gates.
# Final feature-gate continuation — 2 November

Operational Booking model now reads the canonical activity snapshot, explicit
postpay agreement and verified deposit fields from paginated/live server reads.
Verified partial deposits and agreed no-deposit transfers can use the existing
session start path. Completion remains separate from payment. Historical missing
flags fail closed; both partial and partially_paid are decoded compatibly.

Completed agreed no-deposit transfers expose an authorized actual-funds
attestation using verify_booking_no_deposit_transfer. A stable persisted operation
ID survives data-source recreation/lost ACK, and a matching canonical receipt is
required for success. Own open shift, evidence reference and explicit actual-bank
confirmation are required; this is lounge custody only. Mixed/previously collected
or historical final transfers remain a reconciliation case, never legacy approval.

45 focused tests passed (no-deposit/deposit/cash receipts, Open Time response,
room pricing/equipment/selector, branch permission writes and blind shift close).
Full analysis: clean, format 1149 files unchanged. Four-phase actual local Dart
journey used new synthetic branch at 127.0.0.1:56821: owner configuration -> Mobile
quote60/deposit0/confirmation -> cashier start/complete/final transfer60 with lost
ACK -> Mobile history. Independent SQL and concurrent API settlement prove one
payment/movement/shift, commission9/net51. This is actual client/API evidence, NOT
interactive browser/device acceptance or verified external funds.

Required new backend source order is recorded in canonical Mobile handover and
tooling/dev-stack/README.md. Full final Web artifact check follows this source
stage. No hosted access, remote changes, deployment or Production compatibility
claim. Production release HOLD.

