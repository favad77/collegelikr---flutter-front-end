# Feature: Colleges (`features/colleges/`)

Allows members to browse colleges, view course details, search/sort, and generate attribution-tagged application links.

---

## Folder Structure

```
features/colleges/
├── data/
│   ├── datasources/
│   │   └── colleges_remote_data_source.dart
│   ├── models/
│   │   ├── college_model.dart
│   │   └── course_model.dart
│   └── repositories/
│       └── colleges_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   ├── college_entity.dart
│   │   └── course_entity.dart
│   ├── repositories/
│   │   └── colleges_repository.dart
│   └── usecases/
│       ├── get_colleges_usecase.dart
│       ├── search_colleges_usecase.dart
│       └── generate_application_link_usecase.dart
│
└── presentation/
    ├── bloc/
    │   ├── colleges_bloc.dart
    │   ├── colleges_event.dart
    │   └── colleges_state.dart
    ├── pages/
    │   └── colleges_page.dart
    └── widgets/
        ├── college_card.dart              ← Expandable/collapsable card
        ├── course_table.dart             ← Fixed header, 5-row height, scroll
        ├── course_row.dart               ← Individual row with link CTA
        ├── application_link_actions.dart ← Generate / Copy / Share / Closed
        ├── college_search_bar.dart
        └── sort_bottom_sheet.dart
```

---

## BLoC: Events & States

### Events

```dart
abstract class CollegesEvent extends Equatable {}

class CollegesLoaded extends CollegesEvent {}

class CollegesSearched extends CollegesEvent {
  final String query; // Searches: College Name, Course Name, Location
}

class CollegesSorted extends CollegesEvent {
  final CollegeSortOrder order; // commissionHighToLow | commissionLowToHigh
}

class CollegeCardExpanded extends CollegesEvent {
  final String collegeId;
}

class ApplicationLinkGenerateRequested extends CollegesEvent {
  final String courseId;
}

class ApplicationLinkCopyRequested extends CollegesEvent {
  final String courseId;
}

class ApplicationLinkShareRequested extends CollegesEvent {
  final String courseId;
}
```

### States

```dart
abstract class CollegesState extends Equatable {}

class CollegesInitial extends CollegesState {}
class CollegesLoading extends CollegesState {}

class CollegesLoaded extends CollegesState {
  final List<CollegeEntity> colleges;
  final String searchQuery;
  final CollegeSortOrder sortOrder;
  final int totalCount;
  final Set<String> expandedCollegeIds;
  final Map<String, String> generatedLinks; // courseId → link URL
}

class ApplicationLinkGenerated extends CollegesState {
  final String courseId;
  final String link;
}

class CollegesError extends CollegesState {
  final String message;
}
```

---

## Key Business Rules

### 1. Commission Display Per Member Type
The `CourseEntity` must carry commission amounts for all types:
```dart
class CourseEntity {
  final double studentCommission;
  final double teacherCommission;
  final double consultantCommission;
  // ...
}
```

The BLoC receives the member's current type from a shared `MemberCubit` or similar. Until Admin assigns a type, **always show Consultant commission**.

```dart
double getDisplayCommission(CourseEntity course, MemberType type) {
  switch (type) {
    case MemberType.student:    return course.studentCommission;
    case MemberType.teacher:    return course.teacherCommission;
    case MemberType.consultant:
    case MemberType.unassigned: return course.consultantCommission;
  }
}
```

### 2. "Up to Xk commission" Badge
Show the **highest** commission amount across all courses for a college, in the member's applicable type. Format: `Up to ₹25k commission` (round to nearest k).

### 3. Application Link Generation
On `Generate`:
1. Call `/colleges/courses/{courseId}/generate-link`
2. Backend returns a URL with the member's `COLKrXXXXXX` embedded
3. Auto-copy to clipboard using `Clipboard.setData()`
4. Replace Generate button with Copy + Share icons

Link is stored in `generatedLinks` map in BLoC state so it persists across rebuilds within the session.

### 4. Closing Date Check
If `course.closingDate.isBefore(DateTime.now())`:
- Replace all CTAs with "Closed" label
- Disable link generation
- This check happens client-side; backend also enforces at student payment step

### 5. Search Behaviour
Search filters across 3 fields simultaneously. Matching logic:
- College card is shown if **College Name**, **Location**, or **any Course Name** matches
- Inside expanded card, matching course rows are floated to the top of the table

### 6. Sort Scope
Sort applies at two levels simultaneously:
- **Card level**: Colleges ordered by highest commission (for the visible type)
- **Row level**: Courses within each expanded card ordered by commission

---

## Course Table Widget

The course table has:
- Fixed sticky header row
- Fixed height showing 5 visible rows
- Internal vertical scroll for >5 courses
- Horizontal scroll for narrow screens

Use `SingleChildScrollView` (horizontal) wrapping a `Column` with a fixed-height `ListView` (vertical) inside.

```dart
// Pseudocode
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: SizedBox(
    width: tableWidth,
    child: Column(
      children: [
        CourseTableHeader(),      // Sticky — outside scroll
        SizedBox(
          height: 5 * rowHeight, // Fixed height for 5 rows
          child: ListView.builder(
            itemCount: courses.length,
            itemBuilder: (_, i) => CourseRow(course: courses[i]),
          ),
        ),
      ],
    ),
  ),
)
```

---

## Screens Reference

- See [`/screens/colleges_screen.md`](../../screens/colleges_screen.md)
