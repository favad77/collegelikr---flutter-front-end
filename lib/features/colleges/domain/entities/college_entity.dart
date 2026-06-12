import 'package:equatable/equatable.dart';

import 'course_entity.dart';

class CollegeEntity extends Equatable {
  final String id;
  final String name;
  final String location;
  final List<CourseEntity> courses;

  const CollegeEntity({
    required this.id,
    required this.name,
    required this.location,
    required this.courses,
  });

  /// Highest commission across all courses for the given member type,
  /// used for the "Up to ₹Xk commission" badge and for sorting.
  double highestCommission(MemberType memberType) {
    if (courses.isEmpty) return 0;
    return courses.map((c) => c.getDisplayCommission(memberType)).reduce((a, b) => a > b ? a : b);
  }

  CollegeEntity copyWith({List<CourseEntity>? courses}) {
    return CollegeEntity(
      id: id,
      name: name,
      location: location,
      courses: courses ?? this.courses,
    );
  }

  @override
  List<Object?> get props => [id, name, location, courses];
}
