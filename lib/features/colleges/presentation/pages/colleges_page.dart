import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../bloc/colleges_bloc.dart';
import '../bloc/colleges_event.dart';
import '../bloc/colleges_state.dart';
import '../widgets/college_card.dart';
import '../widgets/college_search_bar.dart';
import '../widgets/sort_bottom_sheet.dart';

class CollegesPage extends StatelessWidget {
  const CollegesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CollegesBloc()..add(CollegesDataRequested()),
      child: const _CollegesView(),
    );
  }
}

class _CollegesView extends StatefulWidget {
  const _CollegesView();

  @override
  State<_CollegesView> createState() => _CollegesViewState();
}

class _CollegesViewState extends State<_CollegesView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      body: SafeArea(
        child: BlocBuilder<CollegesBloc, CollegesState>(
          builder: (context, state) {
            if (state is CollegesLoading || state is CollegesInitial) {
              return const Center(child: CircularProgressIndicator(color: AppColors.navyBlue));
            }

            if (state is CollegesError) {
              return Center(child: Text(state.message, style: AppTextStyles.body));
            }

            final loaded = state as CollegesLoaded;

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Colleges (${loaded.totalCount})', style: AppTextStyles.header),
                  const SizedBox(height: 12),
                  CollegeSearchBar(
                    controller: _searchController,
                    onChanged: (query) => context.read<CollegesBloc>().add(CollegesSearched(query)),
                    onSortTap: () => showCollegeSortBottomSheet(
                      context,
                      current: loaded.sortOrder,
                      onSelected: (order) => context.read<CollegesBloc>().add(CollegesSorted(order)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: loaded.colleges.isEmpty
                        ? const EmptyState(
                            message: 'No colleges found',
                            subtitle: 'Try a different search term.',
                            icon: Icons.school_outlined,
                          )
                        : ListView.builder(
                            itemCount: loaded.colleges.length,
                            itemBuilder: (context, index) {
                              final college = loaded.colleges[index];
                              return CollegeCard(
                                college: college,
                                isExpanded: loaded.expandedCollegeIds.contains(college.id),
                                memberType: loaded.memberType,
                                generatedLinks: loaded.generatedLinks,
                                onToggleExpanded: () =>
                                    context.read<CollegesBloc>().add(CollegeCardExpanded(college.id)),
                                onGenerateLink: (courseId) =>
                                    context.read<CollegesBloc>().add(ApplicationLinkGenerateRequested(courseId)),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
