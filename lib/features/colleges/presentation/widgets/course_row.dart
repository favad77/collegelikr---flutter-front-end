import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/course_entity.dart';
import 'application_link_actions.dart';

/// Column widths shared between [CourseTableHeader] and [CourseRow] so the
/// table stays aligned inside its horizontal-scroll wrapper.
class CourseTableLayout {
  CourseTableLayout._();

  static const double courseWidth = 160;
  static const double feeWidth = 90;
  static const double commissionWidth = 90;
  static const double dateWidth = 90;
  static const double ctaWidth = 90;
  static const double rowHeight = 56;

  static double get totalWidth => courseWidth + feeWidth + commissionWidth + dateWidth + ctaWidth;
}

class CourseTableHeader extends StatelessWidget {
  const CourseTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        color: AppColors.coolOffWhite,
        border: Border(bottom: BorderSide(color: AppColors.grey)),
      ),
      child: Row(
        children: [
          SizedBox(width: CourseTableLayout.courseWidth, child: Text('Course', style: AppTextStyles.label)),
          SizedBox(width: CourseTableLayout.feeWidth, child: Text('Fee', style: AppTextStyles.label)),
          SizedBox(width: CourseTableLayout.commissionWidth, child: Text('Commission', style: AppTextStyles.label)),
          SizedBox(width: CourseTableLayout.dateWidth, child: Text('Closing', style: AppTextStyles.label)),
          SizedBox(width: CourseTableLayout.ctaWidth, child: Text('Link', style: AppTextStyles.label)),
        ],
      ),
    );
  }
}

class CourseRow extends StatelessWidget {
  const CourseRow({
    super.key,
    required this.course,
    required this.memberType,
    required this.generatedLink,
    required this.onGenerateTap,
  });

  final CourseEntity course;
  final MemberType memberType;
  final String? generatedLink;
  final VoidCallback onGenerateTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: CourseTableLayout.rowHeight,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.grey, width: 0.5)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: CourseTableLayout.courseWidth,
            child: Text(
              course.name,
              style: AppTextStyles.bodyBold,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: CourseTableLayout.feeWidth,
            child: Text(AppFormatters.currency(course.fee), style: AppTextStyles.body),
          ),
          SizedBox(
            width: CourseTableLayout.commissionWidth,
            child: Text(
              AppFormatters.currency(course.getDisplayCommission(memberType)),
              style: AppTextStyles.bodyBold.copyWith(color: AppColors.darkOrange),
            ),
          ),
          SizedBox(
            width: CourseTableLayout.dateWidth,
            child: Text(
              AppFormatters.date(course.closingDate),
              style: AppTextStyles.caption.copyWith(color: course.isClosed ? AppColors.errorRed : AppColors.darkGrey),
            ),
          ),
          SizedBox(
            width: CourseTableLayout.ctaWidth,
            child: ApplicationLinkActions(
              course: course,
              generatedLink: generatedLink,
              onGenerateTap: onGenerateTap,
            ),
          ),
        ],
      ),
    );
  }
}
