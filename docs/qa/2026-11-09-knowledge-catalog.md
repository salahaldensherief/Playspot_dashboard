# Integrated Dashboard knowledge catalog — 9 November 2026

Local source implementation, not deployment or authenticated browser acceptance.
12 AR/EN articles in the authenticated lounge shell, searchable by all query words,
with topic filters, role relevance and contextual top-bar links. Owners/managers
see configuration guidance; cashiers/staff see operational guidance. Help grants
no permission and makes no backend requests or mutations. Unknown topic safely
falls back to all topics. Support tickets and the approved operational UI remain.

Content follows current RoomDialog/activity pricing controls, AddBookingDialog,
StationControlDrawer/booking payment actions, canonical cash receipt workflow,
manual deposit attestation, shift controls and branch-operation guard. End session,
submitted proof and refund eligibility are explicitly distinct from real money.
No Bridge control is added to core. No invented timer or collected balance.

Verification:
- 5 focused tests PASS: bilingual key coverage/role filtering, multi-word/topic
  search, contextual route mapping, AR/EN420px and1.6 text scale, empty/clear.
- 8 affected analysis targets: no issues46.4s.
- Full lib/test format1163 files/0 changes19.56s.
- Local Web build and actual contextual navigation/search acceptance pending.
- No CI/remote/hosted compatibility or Android acceptance claimed.
