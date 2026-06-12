import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/course_entity.dart';

/// Renders the application-link CTA for a course row:
/// - Closed (closing date passed) → "Closed" label, no action
/// - Not yet generated → "Generate" button
/// - Generated → Copy + Share icon buttons
class ApplicationLinkActions extends StatelessWidget {
  const ApplicationLinkActions({
    super.key,
    required this.course,
    required this.generatedLink,
    required this.onGenerateTap,
  });

  final CourseEntity course;
  final String? generatedLink;
  final VoidCallback onGenerateTap;

  @override
  Widget build(BuildContext context) {
    if (course.isClosed) {
      return Text('Closed', style: AppTextStyles.captionBold.copyWith(color: AppColors.errorRed));
    }

    if (generatedLink == null) {
      return InkWell(
        onTap: onGenerateTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.navyBlue,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text('Generate', style: AppTextStyles.captionBold.copyWith(color: AppColors.white)),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () async {
            await Clipboard.setData(ClipboardData(text: generatedLink!));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link copied to clipboard')));
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: SvgPicture.asset(
              'assets/icons/figma/clone.svg',
              width: 18,
              height: 18,
              colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
            ),
          ),
        ),
        InkWell(
          onTap: () => SharePlus.instance.share(ShareParams(text: generatedLink!)),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: SvgPicture.asset(
              'assets/icons/figma/share.svg',
              width: 18,
              height: 18,
              colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
            ),
          ),
        ),
      ],
    );
  }
}
