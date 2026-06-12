import 'package:equatable/equatable.dart';

enum CollegeSortOrder { commissionHighToLow, commissionLowToHigh }

abstract class CollegesEvent extends Equatable {
  const CollegesEvent();

  @override
  List<Object?> get props => [];
}

/// Loads/refreshes the colleges list.
class CollegesDataRequested extends CollegesEvent {}

class CollegesSearched extends CollegesEvent {
  final String query;

  const CollegesSearched(this.query);

  @override
  List<Object?> get props => [query];
}

class CollegesSorted extends CollegesEvent {
  final CollegeSortOrder order;

  const CollegesSorted(this.order);

  @override
  List<Object?> get props => [order];
}

class CollegeCardExpanded extends CollegesEvent {
  final String collegeId;

  const CollegeCardExpanded(this.collegeId);

  @override
  List<Object?> get props => [collegeId];
}

class ApplicationLinkGenerateRequested extends CollegesEvent {
  final String courseId;

  const ApplicationLinkGenerateRequested(this.courseId);

  @override
  List<Object?> get props => [courseId];
}
