# Selected-branch refund and shift context — local verification

Source follows d7d706ae4e00c01084a08d27f29e80cc21261fc1 on
codex/branch-context-isolation-20261103. No backend/schema or financial-writer change.

- Refund entry checks selected operational lounge and freshly loaded permission,
  rather than the user's home lounge. Captured access revision invalidates old
  dialogs, including A → B → A. Late reads hide their summary after access changes;
  writes recheck the captured guard. Manual refund writes remain OFF by default.
- Shift history/report use selected branch, clear previous rows while loading,
  filter returned rows and discard old response generations, including after logout.
  Approval captures actor/branch/access revision; late approval responses cannot
  reload a previous branch. Existing server authorization is unchanged.

Recovered completed verification logs outside Git:
D:/PlaySpotFilmCapture/P1-branch-20261103/branch-finance-regression-final.log:
47 passed (shift scope, refund contracts/widgets and branch-operation guard).
branch-shift-analysis-verified.log: 3 items, no issues.
branch-refund-analysis-final.log: 2 items, no issues.
Earlier failing analysis was corrected; it is not counted as a pass.

These are unit/widget/source results, not interactive acceptance. A new release
Web build and selected-branch browser checks remain required. The running older
16291f4d artifact does not contain these changes. Original frozen RC is preserved.
Production/Hosted Staging/push/deployment/main/Google Play remain HOLD.
