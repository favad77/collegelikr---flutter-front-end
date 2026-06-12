# Feature: Profile (`features/profile/`)

Manages member profile editing, password management, bank accounts, invoice info, concern tickets, account deletion, and all static profile menu items.

---

## Folder Structure

```
features/profile/
├── data/
│   ├── datasources/
│   │   └── profile_remote_data_source.dart
│   ├── models/
│   │   ├── member_profile_model.dart
│   │   ├── bank_account_model.dart
│   │   └── invoice_info_model.dart
│   └── repositories/
│       └── profile_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   ├── member_profile_entity.dart
│   │   ├── bank_account_entity.dart
│   │   └── invoice_info_entity.dart
│   ├── repositories/
│   │   └── profile_repository.dart
│   └── usecases/
│       ├── get_profile_usecase.dart
│       ├── update_profile_usecase.dart
│       ├── update_password_usecase.dart
│       ├── set_password_usecase.dart
│       ├── add_bank_account_usecase.dart
│       ├── update_bank_account_usecase.dart
│       ├── delete_bank_account_usecase.dart
│       ├── set_primary_bank_account_usecase.dart
│       ├── save_invoice_info_usecase.dart
│       └── delete_account_usecase.dart
│
└── presentation/
    ├── bloc/
    │   ├── profile_bloc.dart
    │   ├── profile_event.dart
    │   └── profile_state.dart
    ├── pages/
    │   ├── profile_page.dart            ← Menu list: all profile items
    │   ├── edit_profile_page.dart
    │   ├── update_password_page.dart
    │   ├── payment_info_page.dart       ← TabBar: Bank Account | Invoice Info
    │   ├── concern_tickets_page.dart
    │   ├── delete_account_page.dart
    │   ├── faq_page.dart
    │   └── about_us_page.dart
    └── widgets/
        ├── profile_avatar.dart
        ├── locked_field_widget.dart     ← Greyed-out non-editable field
        ├── bank_account_card.dart       ← Primary badge, edit, delete
        ├── add_bank_account_sheet.dart
        ├── invoice_info_form.dart
        ├── pincode_auto_fill_field.dart ← Auto-fills City + State
        ├── concern_ticket_card.dart
        ├── delete_account_form.dart
        └── logout_dialog.dart
```

---

## BLoC: Events & States

### Events

```dart
abstract class ProfileEvent extends Equatable {}

class ProfileLoaded extends ProfileEvent {}

class ProfileUpdateSubmitted extends ProfileEvent {
  final String? fullName;
  final String? whatsappNumber;
  final String? profileImagePath;
}

class PasswordUpdateSubmitted extends ProfileEvent {
  final String? currentPassword;  // null if no password set yet (Set flow)
  final String newPassword;
  final String confirmPassword;
}

class BankAccountAdded extends ProfileEvent {
  final BankAccountEntity account;
}

class BankAccountUpdated extends ProfileEvent {
  final BankAccountEntity account;
}

class BankAccountDeleted extends ProfileEvent {
  final String accountId;
}

class BankAccountSetPrimary extends ProfileEvent {
  final String accountId;
}

class InvoiceInfoSaved extends ProfileEvent {
  final InvoiceInfoEntity info;
}

class PincodeEntered extends ProfileEvent {
  final String pincode;
}

class DeleteAccountSubmitted extends ProfileEvent {
  final List<String> questionAnswers;
  final String? otherText;
  final String confirmationText; // must be "DELETE"
}

class LogoutRequested extends ProfileEvent {}
```

### States

```dart
abstract class ProfileState extends Equatable {}

class ProfileInitial extends ProfileState {}
class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final MemberProfileEntity profile;
  final List<BankAccountEntity> bankAccounts;
  final InvoiceInfoEntity? invoiceInfo;
  final bool hasPassword;  // determines Set vs Update password flow
}

class ProfileUpdateSuccess extends ProfileState {}
class PasswordUpdateSuccess extends ProfileState {} // triggers logout
class BankAccountSaveSuccess extends ProfileState {}
class InvoiceInfoSaveSuccess extends ProfileState {}
class PincodeResolved extends ProfileState {
  final String city;
  final String state;
}
class AccountDeleted extends ProfileState {} // triggers logout + navigate to login
class ProfileError extends ProfileState { final String message; }
```

---

## Profile Page Menu Items

The `ProfilePage` is a scrollable list of menu tiles:

```
┌─────────────────────────┐
│  [Avatar] Name          │
│  COLKrXXXXXX  [Copy]   │
└─────────────────────────┘
  Edit Profile             →
  Update Password          →
  Payment Info             →
──────────────────────────
  KYC Documents            → (only if docs pending review or optional docs)
──────────────────────────
  Concern Tickets          →
  FAQ                      →
──────────────────────────
  About Us                 →
  Terms & Conditions       → (device browser)
  Privacy Policy           → (device browser)
  Rate Us                  → (Play Store / App Store)
  Share App                (copies link)
──────────────────────────
  Delete Account           →
  Logout                   
```

---

## Edit Profile — Field Lock Logic

| Field | Condition | Behaviour |
|---|---|---|
| Full Name | Always | Editable |
| Member ID | Always | Greyed out + copy icon |
| Email | If verified | Locked (non-editable, greyed) |
| Email | If not yet added | Editable + OTP verification required |
| Phone | If verified | Locked |
| Phone | If not yet added | Editable + OTP verification required |
| WhatsApp | Always | Editable, no OTP. "Same as above" checkbox available |
| Profile Image | Always | Upload / Replace / Remove |

Once email or phone is verified through the profile page, it is permanently locked. No in-app change is possible — requires Admin intervention (via Concern Ticket).

---

## Bank Account Rules

- No upper limit on number of accounts
- **Always one Primary** — cannot be de-primaired without another becoming Primary
- If Primary is deleted → next account in list auto-becomes Primary
- Last account cannot be deleted (show prompt to add first)
- All fields are always editable

```dart
// Delete logic guard
if (bankAccounts.length == 1) {
  // Show: "At least one bank account is required. Please add a new account before deleting."
  return;
}
```

---

## Invoice Info — Pincode Auto-fill

On pincode field change (when 6 digits entered):
```dart
on<PincodeEntered>((event, emit) async {
  if (event.pincode.length != 6) return;
  final result = await resolvePincodeUseCase(event.pincode);
  result.fold(
    (failure) => emit(ProfileError('Invalid pincode')),
    (location) => emit(PincodeResolved(city: location.city, state: location.state)),
  );
});
```

City and State fields are `readOnly: true` — they only update via `PincodeResolved` state.

---

## Delete Account Flow

1. Load 5 backend-configured questions (single-select each)
2. If "Other" selected → show text field (10–250 chars)
3. "DELETE" confirmation field — case-insensitive check
4. Declaration checkbox
5. Confirmation dialog → "Yes, Delete Permanently" → call use case → navigate to login

```dart
bool isValidDeletion(String confirmText) =>
    confirmText.trim().toUpperCase() == 'DELETE';
```

---

## Password Update — Two Flows

**Set Password** (member has no password yet — social/WhatsApp registered):
- Fields shown: New Password, Confirm Password
- No "current password" field

**Update Password** (member already has a password):
- Fields shown: New Password, Confirm Password
- New password must ≠ current password (backend validates)
- On success → logout → navigate to login

Both flows use the same `UpdatePasswordPage` with a `hasPassword` flag controlling which fields are shown.

---

## Screens Reference

- See [`/screens/profile_screen.md`](../../screens/profile_screen.md)
- See [`/screens/edit_profile_screen.md`](../../screens/edit_profile_screen.md)
- See [`/screens/payment_info_screen.md`](../../screens/payment_info_screen.md)
- See [`/screens/delete_account_screen.md`](../../screens/delete_account_screen.md)
