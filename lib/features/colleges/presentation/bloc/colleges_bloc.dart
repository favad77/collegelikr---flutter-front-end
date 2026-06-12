import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/college_entity.dart';
import '../../domain/entities/course_entity.dart';
import 'colleges_event.dart';
import 'colleges_state.dart';

class CollegesBloc extends Bloc<CollegesEvent, CollegesState> {
  CollegesBloc() : super(CollegesInitial()) {
    on<CollegesDataRequested>(_onDataRequested);
    on<CollegesSearched>(_onSearched);
    on<CollegesSorted>(_onSorted);
    on<CollegeCardExpanded>(_onCardExpanded);
    on<ApplicationLinkGenerateRequested>(_onLinkGenerateRequested);
  }

  // Until Admin assigns a member type, display the Consultant slab.
  static const MemberType _memberType = MemberType.unassigned;

  List<CollegeEntity> _allColleges = [];

  void _onDataRequested(CollegesDataRequested event, Emitter<CollegesState> emit) async {
    emit(CollegesLoading());
    await Future.delayed(const Duration(milliseconds: 600));

    _allColleges = _mockColleges();
    final sorted = _filterAndSort('', CollegeSortOrder.commissionHighToLow);

    emit(
      CollegesLoaded(
        colleges: sorted,
        searchQuery: '',
        sortOrder: CollegeSortOrder.commissionHighToLow,
        totalCount: _allColleges.length,
        expandedCollegeIds: const {},
        generatedLinks: const {},
        memberType: _memberType,
      ),
    );
  }

  void _onSearched(CollegesSearched event, Emitter<CollegesState> emit) {
    final current = state;
    if (current is! CollegesLoaded) return;

    emit(
      current.copyWith(
        colleges: _filterAndSort(event.query, current.sortOrder),
        searchQuery: event.query,
      ),
    );
  }

  void _onSorted(CollegesSorted event, Emitter<CollegesState> emit) {
    final current = state;
    if (current is! CollegesLoaded) return;

    emit(
      current.copyWith(
        colleges: _filterAndSort(current.searchQuery, event.order),
        sortOrder: event.order,
      ),
    );
  }

  void _onCardExpanded(CollegeCardExpanded event, Emitter<CollegesState> emit) {
    final current = state;
    if (current is! CollegesLoaded) return;

    final expanded = Set<String>.from(current.expandedCollegeIds);
    if (!expanded.add(event.collegeId)) {
      expanded.remove(event.collegeId);
    }

    emit(current.copyWith(expandedCollegeIds: expanded));
  }

  void _onLinkGenerateRequested(ApplicationLinkGenerateRequested event, Emitter<CollegesState> emit) async {
    final current = state;
    if (current is! CollegesLoaded) return;

    final link = 'https://collegelinkr.com/apply/${event.courseId}?ref=COLKr776655';
    await Clipboard.setData(ClipboardData(text: link));

    final links = Map<String, String>.from(current.generatedLinks)..[event.courseId] = link;
    emit(current.copyWith(generatedLinks: links));
  }

  /// Filters colleges by name/location/course-name, sorts colleges by their
  /// highest applicable commission, and within each college sorts courses
  /// (matching courses float to the top while searching).
  List<CollegeEntity> _filterAndSort(String query, CollegeSortOrder order) {
    final q = query.trim().toLowerCase();

    var colleges = _allColleges.where((college) {
      if (q.isEmpty) return true;
      if (college.name.toLowerCase().contains(q)) return true;
      if (college.location.toLowerCase().contains(q)) return true;
      return college.courses.any((c) => c.name.toLowerCase().contains(q));
    }).toList();

    colleges = colleges.map((college) {
      final courses = [...college.courses];
      courses.sort((a, b) {
        if (q.isNotEmpty) {
          final aMatches = a.name.toLowerCase().contains(q);
          final bMatches = b.name.toLowerCase().contains(q);
          if (aMatches != bMatches) return aMatches ? -1 : 1;
        }
        final cmp = b.getDisplayCommission(_memberType).compareTo(a.getDisplayCommission(_memberType));
        return order == CollegeSortOrder.commissionHighToLow ? cmp : -cmp;
      });
      return college.copyWith(courses: courses);
    }).toList();

    colleges.sort((a, b) {
      final cmp = b.highestCommission(_memberType).compareTo(a.highestCommission(_memberType));
      return order == CollegeSortOrder.commissionHighToLow ? cmp : -cmp;
    });

    return colleges;
  }

  List<CollegeEntity> _mockColleges() {
    final now = DateTime.now();

    return [
      CollegeEntity(
        id: 'col_1',
        name: 'GEC Bangalore',
        location: 'Bengaluru, KA',
        courses: [
          CourseEntity(
            id: 'crs_1_1',
            name: 'B.Tech Computer Science',
            fee: 250000,
            studentCommission: 5000,
            teacherCommission: 8000,
            consultantCommission: 25000,
            closingDate: now.add(const Duration(days: 45)),
          ),
          CourseEntity(
            id: 'crs_1_2',
            name: 'B.Tech Mechanical',
            fee: 220000,
            studentCommission: 4000,
            teacherCommission: 6000,
            consultantCommission: 18000,
            closingDate: now.add(const Duration(days: 20)),
          ),
          CourseEntity(
            id: 'crs_1_3',
            name: 'Diploma Civil',
            fee: 90000,
            studentCommission: 1500,
            teacherCommission: 2500,
            consultantCommission: 6000,
            closingDate: now.subtract(const Duration(days: 5)),
          ),
        ],
      ),
      CollegeEntity(
        id: 'col_2',
        name: 'ABC Institute of Technology',
        location: 'Pune, MH',
        courses: [
          CourseEntity(
            id: 'crs_2_1',
            name: 'MBA',
            fee: 800000,
            studentCommission: 8000,
            teacherCommission: 12000,
            consultantCommission: 40000,
            closingDate: now.add(const Duration(days: 60)),
          ),
          CourseEntity(
            id: 'crs_2_2',
            name: 'BCA',
            fee: 300000,
            studentCommission: 3000,
            teacherCommission: 5000,
            consultantCommission: 12000,
            closingDate: now.add(const Duration(days: 90)),
          ),
          CourseEntity(
            id: 'crs_2_3',
            name: 'BBA',
            fee: 280000,
            studentCommission: 2800,
            teacherCommission: 4500,
            consultantCommission: 11000,
            closingDate: now.add(const Duration(days: 5)),
          ),
          CourseEntity(
            id: 'crs_2_4',
            name: 'M.Tech',
            fee: 350000,
            studentCommission: 3500,
            teacherCommission: 6000,
            consultantCommission: 15000,
            closingDate: now.add(const Duration(days: 75)),
          ),
          CourseEntity(
            id: 'crs_2_5',
            name: 'MCA',
            fee: 320000,
            studentCommission: 3200,
            teacherCommission: 5500,
            consultantCommission: 13000,
            closingDate: now.add(const Duration(days: 30)),
          ),
          CourseEntity(
            id: 'crs_2_6',
            name: 'Diploma Mechanical',
            fee: 100000,
            studentCommission: 1200,
            teacherCommission: 2000,
            consultantCommission: 5000,
            closingDate: now.subtract(const Duration(days: 10)),
          ),
        ],
      ),
      CollegeEntity(
        id: 'col_3',
        name: 'Delhi College of Arts & Commerce',
        location: 'New Delhi, DL',
        courses: [
          CourseEntity(
            id: 'crs_3_1',
            name: 'B.Com',
            fee: 120000,
            studentCommission: 1800,
            teacherCommission: 3000,
            consultantCommission: 7000,
            closingDate: now.add(const Duration(days: 15)),
          ),
          CourseEntity(
            id: 'crs_3_2',
            name: 'BA Economics',
            fee: 100000,
            studentCommission: 1500,
            teacherCommission: 2500,
            consultantCommission: 6000,
            closingDate: now.add(const Duration(days: 40)),
          ),
        ],
      ),
      CollegeEntity(
        id: 'col_4',
        name: 'St. Xavier\'s Medical College',
        location: 'Mumbai, MH',
        courses: [
          CourseEntity(
            id: 'crs_4_1',
            name: 'MBBS',
            fee: 2500000,
            studentCommission: 15000,
            teacherCommission: 25000,
            consultantCommission: 75000,
            closingDate: now.add(const Duration(days: 100)),
          ),
          CourseEntity(
            id: 'crs_4_2',
            name: 'BDS',
            fee: 1500000,
            studentCommission: 10000,
            teacherCommission: 18000,
            consultantCommission: 45000,
            closingDate: now.add(const Duration(days: 50)),
          ),
        ],
      ),
      CollegeEntity(
        id: 'col_5',
        name: 'National Law University',
        location: 'Hyderabad, TS',
        courses: [
          CourseEntity(
            id: 'crs_5_1',
            name: 'BA LLB (Hons)',
            fee: 950000,
            studentCommission: 9000,
            teacherCommission: 14000,
            consultantCommission: 35000,
            closingDate: now.add(const Duration(days: 25)),
          ),
          CourseEntity(
            id: 'crs_5_2',
            name: 'LLM',
            fee: 400000,
            studentCommission: 4000,
            teacherCommission: 6500,
            consultantCommission: 16000,
            closingDate: now.subtract(const Duration(days: 2)),
          ),
        ],
      ),
      CollegeEntity(
        id: 'col_6',
        name: 'Coastal Institute of Hotel Management',
        location: 'Goa, GA',
        courses: [
          CourseEntity(
            id: 'crs_6_1',
            name: 'BSc Hospitality',
            fee: 180000,
            studentCommission: 2200,
            teacherCommission: 3500,
            consultantCommission: 9000,
            closingDate: now.add(const Duration(days: 35)),
          ),
          CourseEntity(
            id: 'crs_6_2',
            name: 'Diploma Culinary Arts',
            fee: 90000,
            studentCommission: 1000,
            teacherCommission: 1800,
            consultantCommission: 4500,
            closingDate: now.add(const Duration(days: 10)),
          ),
        ],
      ),
    ];
  }
}
