# Manual booking command — local-only correction

Real f0415079 browser acceptance on isolated56821 exposed two linked defects:

- Owner and cashier both failed BOOKING_CREATE_PERMISSION_REQUIRED. Canonical
  Mobile/backend d98d6eab adds only20261105160518_manual_booking_permission_contract.sql:
  align entry with bookings.manage, preserve existing canonical walk-in trigger,
  enforce active actor/Auth/branch scope.21 real PG17.11 groups passed; no collection.
- After that correction, the UI's separate customer hold rejected its own manual
  booking (user_id=NULL) with SLOT_HELD_BY_ANOTHER_USER. Remove the pre-hold from
  this manual flow; the existing server writer still locks/checks room capacity
  and active holds. Do not alter/release customer holds or weaken their guard.

Dialog captures actor/branch/access revision, rechecks after confirmation and
before creation, ignores late UI completion after access changes. Unauthorized
quick-create is hidden and the dialog itself is disabled. Failures are visible
inside the dialog rather than behind its modal barrier. Arabic/English retained.
Financial collection remains a separate canonical cashier operation.

8 focused Flutter tests pass (6 new bilingual permission/error/stale-confirmation
cases plus existing quick action route and branch A→B→A guard). Tests prove the
manual flow does not acquire customer holds. Targeted3-item analysis clean;
full changed-source final check/build and browser rerun recorded in the canonical
Mobile handover after delivery. Earlier fixture typo/missing mock stream failures
were corrected; no blind golden updates or claims of Android acceptance.

Source is local-only, Production HOLD. Current f041 runtime predates this client
correction and cannot demonstrate the corrected session flow. Preserve its capture
and original RC; create a separate exact-source artifact for acceptance.
