import 'package:equatable/equatable.dart';

import '../../domain/entities/college_entity.dart';
import '../../domain/entities/course_entity.dart';
import 'colleges_event.dart';

abstract class CollegesState extends Equatable {
  const CollegesState();

  @override
  List<Object?> get props => [];
}

class CollegesInitial extends CollegesState {}

class CollegesLoading extends CollegesState {}

class CollegesLoaded extends CollegesState {
  final List<CollegeEntity> colleges;
  final String searchQuery;
  final CollegeSortOrder sortOrder;
  final int totalCount;
  final Set<String> expandedCollegeIds;
  final Map<String, String> generatedLinks;
  final MemberType memberType;

  const CollegesLoaded({
    required this.colleges,
    required this.searchQuery,
    required this.sortOrder,
    required this.totalCount,
    required this.expandedCollegeIds,
    required this.generatedLinks,
    required this.memberType,
  });

  CollegesLoaded copyWith({
    List<CollegeEntity>? colleges,
    String? searchQuery,
    CollegeSortOrder? sortOrder,
    Set<String>? expandedCollegeIds,
    Map<String, String>? generatedLinks,
  }) {
    return CollegesLoaded(
      colleges: colleges ?? this.colleges,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOrder: sortOrder ?? this.sortOrder,
      totalCount: totalCount,
      expandedCollegeIds: expandedCollegeIds ?? this.expandedCollegeIds,
      generatedLinks: generatedLinks ?? this.generatedLinks,
      memberType: memberType,
    );
  }

  @override
  List<Object?> get props => [colleges, searchQuery, sortOrder, totalCount, expandedCollegeIds, generatedLinks, memberType];
}

class CollegesError extends CollegesState {
  final String message;

  const CollegesError(this.message);

  @override
  List<Object?> get props => [message];
}
