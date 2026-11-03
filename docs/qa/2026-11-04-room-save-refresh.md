# Room mutation visibility — local acceptance correction

Actual058 browser owner B created LOCAL Room First Acceptance 03 with zero
activities. The server saved it; list stayed unchanged until a new read. After
assignment save, immediate reopen likewise read the old room activities.
RoomCubit emitted success without refreshing, depending entirely on realtime.

Create/update/archive now force a repository read after confirmed server success.
Branch watch generation and room revision prevent late reads overwriting another
branch or newer realtime data. Returned rows are scoped; forced errors do not
substitute stale cached rooms. Server-confirmed save and refresh failure remain
distinct: no repeated mutation or invented row. No backend/financial change.

17 focused room mutation/branch/catalogue tests passed;5-item analysis found no
issues. New release build and interactive retest pending. Original058 and frozen
RC preserved. Canonical cross-stack record remains Mobile
docs/ANTIGRAVITY_FINAL_CODEX_HANDOFF.md. No push/deployment/hosted access.
