import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/section_card.dart';
import '../../domain/entities/college_entity.dart';
import '../../domain/entities/course_entity.dart';
import 'course_row.dart';

/// Collapsible college card. When expanded, shows the course table with a
/// sticky header and a fixed-height (5 rows) scrollable course list.
class CollegeCard extends StatelessWidget {
  const CollegeCard({
    super.key,
    required this.college,
    required this.isExpanded,
    required this.memberType,
    required this.generatedLinks,
    required this.onToggleExpanded,
    required this.onGenerateLink,
  });

  final CollegeEntity college;
  final bool isExpanded;
  final MemberType memberType;
  final Map<String, String> generatedLinks;
  final VoidCallback onToggleExpanded;
  final ValueChanged<String> onGenerateLink;

  String _formatK(double amount) {
    final k = (amount / 1000).round();
    return '₹${k}k';
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          InkWell(
            onTap: onToggleExpanded,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.navyBlue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/icons/figma/bank.svg',
                        width: 22,
                        height: 22,
                        colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(college.name, style: AppTextStyles.bodyBold.copyWith(fontSize: 15)),
                        const SizedBox(height: 2),
                        Text(college.location, style: AppTextStyles.caption),
                        const SizedBox(height: 4),
                        Text(
                          'Up to ${_formatK(college.highestCommission(memberType))} commission',
                          style: AppTextStyles.captionBold.copyWith(color: AppColors.darkOrange),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: SvgPicture.asset(
                      'assets/icons/figma/chevron_down.svg',
                      width: 20,
                      height: 20,
                      colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1, color: AppColors.grey),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: CourseTableLayout.totalWidth,
                child: Column(
                  children: [
                    const CourseTableHeader(),
                    SizedBox(
                      height: CourseTableLayout.rowHeight * 5,
                      child: ListView.builder(
                        itemCount: college.courses.length,
                        itemBuilder: (context, index) {
                          final course = college.courses[index];
                          return CourseRow(
                            course: course,
                            memberType: memberType,
                            generatedLink: generatedLinks[course.id],
                            onGenerateTap: () => onGenerateLink(course.id),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
