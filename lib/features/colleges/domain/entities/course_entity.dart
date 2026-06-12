import 'package:equatable/equatable.dart';

/// Mirrors the member type used to determine which commission column to
/// display. Until Admin assigns a type, [unassigned] falls back to the
/// Consultant slab (per app-wide commission display rule).
enum MemberType { student, teacher, consultant, unassigned }

class CourseEntity extends Equatable {
  final String id;
  final String name;
  final double fee;
  final double studentCommission;
  final double teacherCommission;
  final double consultantCommission;
  final DateTime closingDate;

  const CourseEntity({
    required this.id,
    required this.name,
    required this.fee,
    required this.studentCommission,
    required this.teacherCommission,
    required this.consultantCommission,
    required this.closingDate,
  });

  double getDisplayCommission(MemberType type) {
    switch (type) {
      case MemberType.student:
        return studentCommission;
      case MemberType.teacher:
        return teacherCommission;
      case MemberType.consultant:
      case MemberType.unassigned:
        return consultantCommission;
    }
  }

  bool get isClosed => closingDate.isBefore(DateTime.now());

  @override
  List<Object?> get props => [
        id,
        name,
        fee,
        studentCommission,
        teacherCommission,
        consultantCommission,
        closingDate,
      ];
}
