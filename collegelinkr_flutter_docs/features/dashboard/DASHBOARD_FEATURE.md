# Feature: Dashboard (`features/dashboard/`)

The Dashboard is the post-login landing screen — the member's command centre.

---

## Folder Structure

```
features/dashboard/
├── data/
│   ├── datasources/
│   │   └── dashboard_remote_data_source.dart
│   ├── models/
│   │   ├── dashboard_metrics_model.dart
│   │   ├── notification_model.dart
│   │   └── revert_alert_model.dart
│   └── repositories/
│       └── dashboard_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   ├── dashboard_metrics_entity.dart
│   │   ├── notification_entity.dart
│   │   └── revert_alert_entity.dart
│   ├── repositories/
│   │   └── dashboard_repository.dart
│   └── usecases/
│       ├── get_dashboard_metrics_usecase.dart
│       ├── get_notifications_usecase.dart
│       ├── get_revert_alerts_usecase.dart
│       ├── complete_profile_usecase.dart
│       └── raise_concern_usecase.dart
│
└── presentation/
    ├── bloc/
    │   ├── dashboard_bloc.dart
    │   ├── dashboard_event.dart
    │   └── dashboard_state.dart
    ├── pages/
    │   └── dashboard_page.dart
    └── widgets/
        ├── dashboard_banner.dart           ← Dynamic message banner
        ├── revert_alert_banner.dart        ← Day-specific countdown alert
        ├── metric_card.dart                ← Available Balance, Revenue, Leads, Apps
        ├── wallet_balance_card.dart        ← Balance + Add Fund CTA
        ├── complete_profile_section.dart   ← WhatsApp/social registrants
        ├── recent_activity_section.dart    ← Latest 3 notifications
        ├── tutorial_video_widget.dart      ← In-app Chewie player
        ├── raise_concern_button.dart
        └── raise_concern_bottom_sheet.dart ← Pop-up form
```

---

## BLoC: Events & States

### Events

```dart
abstract class DashboardEvent extends Equatable {}

class DashboardLoaded extends DashboardEvent {}

class CompleteProfileSubmitted extends DashboardEvent {
  final String? fullName;
  final String? email;
  final String? phone;
  final String? companyName;
}

class RaiseConcernSubmitted extends DashboardEvent {
  final String concernType;
  final String comment;
  final String? filePath;
}

class AddFundTapped extends DashboardEvent {}

class WalletRechargeConfirmed extends DashboardEvent {
  final int amount; // in rupees
}
```

### States

```dart
abstract class DashboardState extends Equatable {}

class DashboardInitial extends DashboardState {}
class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardMetricsEntity metrics;
  final List<NotificationEntity> recentNotifications;
  final List<RevertAlertEntity> activeReverts;  // may be empty
  final DashboardBannerType bannerType;         // none | profileIncomplete | kycPending
}

class ProfileCompleted extends DashboardState {}
class ConcernRaised extends DashboardState {
  final String ticketNumber;
}
class DashboardError extends DashboardState {
  final String message;
}
```

---

## Banner Logic

The dashboard can show at most **one** top banner at a time. Priority order:

1. **Revert alert** (highest priority — shown above metric cards, per active revert)
2. **KYC pending** — documents submitted but not verified
3. **Profile incomplete** — name/email/phone missing

Implement `DashboardBannerType` as an enum:
```dart
enum DashboardBannerType { none, profileIncomplete, kycPending }
```

Revert alerts are a separate list below the banner — each active revert gets its own dismissible alert card showing the day-specific message.

---

## Metric Cards Layout

Four fixed-position cards in a 2×2 grid:

| Card | Value | Special Behaviour |
|---|---|---|
| Available Balance | Current wallet balance | Negative → show in red. Has "Add Fund" button. |
| Total Revenue | Lifetime processed commissions only | Excludes unprocessed. Reverts subtracted. |
| Total Leads Picked | Lifetime count | Simple integer |
| Active Applications | Lifetime count (all statuses) | Sub-label: "X with payment pending" |

---

## Raise Concern Bottom Sheet

Show as a `showModalBottomSheet` with the following form:
- **Concern Type**: `DropdownButtonFormField` with 6 options (from PRD 4.3.3)
- **Comment**: `TextFormField`, multiline, 50–500 char validation with live counter
- **File Upload**: optional, one file, PDF/JPG/PNG, max 5MB — use `file_picker`
- Submit → `RaiseConcernSubmitted` event

Concern types:
1. Documentation and Account Verification
2. Application Form
3. Commission
4. Payment Link
5. Admission Related
6. Other Issues

---

## Tutorial Video

Use `video_player` + `chewie` packages. Features required:
- In-app playback (no external redirect)
- Controls: play, pause, seek, speed, fullscreen
- Sharing disabled — override `ChewieController` share option
- Graceful error if video fails to load

---

## Complete Profile Section

Visible only when `member.name == null || member.email == null || member.phone == null`.

Fields shown depend on registration method:
- **WhatsApp reg**: phone pre-filled + locked. Show Name, Email (with OTP), Company.
- **Social reg**: email pre-filled + locked. Show Name, Phone (with OTP), Company.
- **Form reg**: This section should never appear (all fields collected at registration).

OTP verification for newly added email/phone is handled by the `AuthBloc` OTP flow, then the result is passed back to `CompleteProfileSubmitted`.

---

## Screens Reference

- See [`/screens/dashboard_screen.md`](../../screens/dashboard_screen.md)
