# Dashboard – full doc

Photographer hub: main dashboard (stats), leaderboard (top ten), and checklist (onboarding tasks). DashboardController holds dashboard data, top ten, and checklist. Only relevant for logged-in photographers; tab 0 when verified photographer is Home = dashboard. Backend: Profile.getDashboardData, TransactionsBe.getTopTen, UserData.getProfileChecklist.

---

## Where things live

- **dashboard/dashboard-controller.dart** – DashboardController. dashbaordData, topTenModel, checklist (ChecklistModel). getDashboardData(), getTop10(), getChecklist().
- **dashboard/screens/dashboard/** – dashboard (DashboardScreen), dashboard-web, dashbaord-app.
- **dashboard/screens/rank/** – leaderboard (LeaderBoardScreen), leaderboard-web, leaderboard-app, leader-board-widget.
- **dashboard/screens/checklist/** – checklist (ChecklistScreen), checklist-screen-web, checklist-app.
- **dashboard/reused-widgets.dart** – Shared widgets for dashboard screens.

---

## DashboardController

**State:** isLoading, toptenLoading, checklist (ChecklistModel?), dashbaordData (Rx DashbaordData?), topTenModel (Rx TopTenModel).

**getDashboardData()** – isLoading true. Profile.getDashboardData() to dashbaordData. isLoading false. Stats: earnings, booking counts (DashbaordData model).

**getTop10()** – toptenLoading true. TransactionsBe.getTopTen() to topTenModel. toptenLoading false. Leaderboard list.

**getChecklist()** – isLoading true. UserData().getProfileChecklist() then ChecklistModel.fromMap(response). isLoading false. Onboarding task list.

---

## Screens

**DashboardScreen** – Stateful. Fetches getDashboardData. Picks DashboardScreenApp or DashboardWebScreen. Shows cards/stats. Links: calendar, packages, profile, leaderboard, checklist, create proposal. Put DashboardController when needed.

**LeaderBoardScreen** – Top ten from topTenModel. Picks LeaderboardAppScreen or LeaderboardScreenWeb. LeaderboardWidget for list. getTop10().

**ChecklistScreen** – Checklist from controller.checklist. Picks ChecklistScreenApp or ChecklistScreenWeb. getChecklist(). Nested: photographer profile. redirectToLogin.

---

## Routes

dashbaordScreen (shell). Nested: calenderScreen, profileScreen, packagesScreen, leaderBoardScreen, photoshootDetailScreen, checklistScreen, createProposal. approval_request_approved can send here (app.dart). Web: openUrl /dashboard.
