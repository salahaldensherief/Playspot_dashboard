# Integrated Dashboard knowledge catalog — 9 November 2026

Local implementation and isolated authenticated OWNER browser acceptance.
No hosted compatibility or deployment claimed. See fresh cashier acceptance below.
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
- Bundled local Web release build PASS567.2s at6ff8dd2a; no CDN runtime assets.
- Real owner browser at127.0.0.1:51780: Live Operations contextual help opens
  /lounge-admin/knowledge?topic=sessions with session guidance; All topics and
  English search `server receipt` show the canonical collection article. Locale
  switch and Arabic search `إيصال` render matching RTL receipt/refund/shift guidance.
- Inspected captures in D:/PlaySpotFilmCapture/P1-branch-20261103:
  knowledge-en-owner-receipt-search-6ff8dd2a-20261109.jpg and
  knowledge-ar-owner-receipt-search-6ff8dd2a-20261109.jpg.
- Preserved build: D:/PlaySpotReleaseDelivery/20261109/
  core-dashboard-6ff8dd2a-bundled-local-assets. JS SHA256
  895bb592822857a1d3d06ea8e415eb6633758e5a35e80ac3184cd221a141363e.
  Artifact metadata pins public local API56821; known hosted/service-role refs absent.
- No CI/remote/hosted compatibility or Android acceptance claimed.

## Fresh cashier browser acceptance — 10 November 2026

Authenticated using the existing private synthetic cashier at local API56821,
in the real main.dart build6ff8dd2a on127.0.0.1:51780. No account/permission change.
Sidebar help is visible. Actual /lounge-admin/knowledge displays9 operational
articles; owner-only room setup, pricing configuration and employee permissions
are absent. Expanded Cash collection and receipts renders correctly in Arabic
RTL and English LTR at1280×800, including own open shift, canonical server receipt
and reuse of the same operation after a lost response. No collection executed.

Inspected captures: D:/PlaySpotFilmCapture/M55-20261110/
core-cashier-knowledge-ar-6ff8dd2a.png and
core-cashier-knowledge-en-6ff8dd2a.png. Owner contextual-link/search acceptance
above remains unchanged. Existing5 tests/analysis/build are reused because no
runtime source changed. This verifies help visibility/role presentation, not
backend authorization enforcement or a new financial journey. No CI/hosted claim.