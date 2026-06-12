# Feature: KYC & Documentation (`features/kyc/`)

Manages Aadhaar, PAN (mandatory) and GST, CIN, TAN (optional) document submission and status tracking.

---

## Folder Structure

```
features/kyc/
├── data/
│   ├── datasources/
│   │   └── kyc_remote_data_source.dart
│   ├── models/
│   │   └── kyc_document_model.dart
│   └── repositories/
│       └── kyc_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   └── kyc_document_entity.dart
│   ├── repositories/
│   │   └── kyc_repository.dart
│   └── usecases/
│       ├── submit_mandatory_kyc_usecase.dart
│       ├── submit_optional_kyc_usecase.dart
│       └── get_kyc_status_usecase.dart
│
└── presentation/
    ├── bloc/
    │   ├── kyc_bloc.dart
    │   ├── kyc_event.dart
    │   └── kyc_state.dart
    ├── pages/
    │   └── kyc_page.dart
    └── widgets/
        ├── kyc_document_card.dart        ← Shows status badge + upload controls
        ├── document_upload_tile.dart     ← File picker + preview + remove
        └── kyc_status_badge.dart        ← Not Added | Awaiting Review | Error | Verified
```

---

## BLoC: Events & States

### Events

```dart
abstract class KycEvent extends Equatable {}

class KycStatusLoaded extends KycEvent {}

class MandatoryKycSubmitted extends KycEvent {
  final String aadhaarNumber;
  final String aadhaarFilePath;
  final String panNumber;
  final String panFilePath;
}

class OptionalDocSubmitted extends KycEvent {
  final OptionalDocType docType; // gst | cin | tan
  final String docNumber;
  final String filePath;
}

class DocumentFileSelected extends KycEvent {
  final DocumentType docType;
  final String filePath;
}

class DocumentFileRemoved extends KycEvent {
  final DocumentType docType;
}
```

### States

```dart
abstract class KycState extends Equatable {}

class KycInitial extends KycState {}
class KycLoading extends KycState {}

class KycLoaded extends KycState {
  final KycDocumentEntity aadhaar;
  final KycDocumentEntity pan;
  final KycDocumentEntity? gst;
  final KycDocumentEntity? cin;
  final KycDocumentEntity? tan;
  final bool isAccountVerified; // both aadhaar + pan = Verified
}

class KycSubmissionSuccess extends KycState {}
class KycError extends KycState {
  final String message;
}
```

---

## Document Status Enum

```dart
enum KycStatus {
  notAdded,      // No document uploaded
  awaitingReview, // Submitted, pending Admin
  error,         // Admin rejected — rejection reason shown
  verified,      // Admin approved — non-editable
}
```

---

## Key Business Rules

### 1. Upload Control Gating
- `notAdded` → Show file picker button
- `awaitingReview` → Disable all controls; show tooltip "Under review by admin"
- `error` → Re-enable file picker; show rejection reason above the field
- `verified` → Read-only view with document number, file name, download icon

### 2. Mandatory Submission Guard
Both Aadhaar (number + file) and PAN (number + file) must be present before "Get Verified" is enabled.

### 3. Post-Verification Behaviour
Once `isAccountVerified == true`:
- Mandatory documents (Aadhaar, PAN) move to Profile section — no longer on Dashboard
- Optional documents still pending → remain on Dashboard KYC section
- Optional documents verified → move to Profile too

This logic lives in the `DashboardBloc` which checks `isAccountVerified` when deciding what to render.

### 4. No Limit on Resubmission
Members can re-upload after `error` status with no retry limit. Backend Admin handles permanent blocking separately.

---

## Inline Validation Rules

| Field | Rule |
|---|---|
| Aadhaar Number | Exactly 12 numeric digits. Reject non-numeric inline. |
| PAN Number | Exactly 10 chars. Format: 5 alpha + 4 numeric + 1 alpha (e.g. ABCDE1234F). Inline regex check. |
| GST Number | Exactly 15 alphanumeric chars |
| CIN Number | Exactly 21 alphanumeric chars |
| TAN Number | Exactly 10 alphanumeric chars |
| File size | Max 5 MB — check before upload |
| File type | PDF, JPG, JPEG, PNG only |

---

## File Upload Implementation

Use `file_picker` package:
```dart
FilePickerResult? result = await FilePicker.platform.pickFiles(
  type: FileType.custom,
  allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
);
```

After picking, validate size client-side:
```dart
if (result!.files.single.size > 5 * 1024 * 1024) {
  // Emit error: "File size exceeds 5 MB limit"
}
```

Then upload to backend via multipart form — the backend stores to S3.

---

## Screens Reference

- See [`/screens/kyc_screen.md`](../../screens/kyc_screen.md)
