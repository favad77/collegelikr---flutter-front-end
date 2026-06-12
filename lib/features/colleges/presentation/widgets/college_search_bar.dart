import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Search field + sort toggle button for the Colleges page.
class CollegeSearchBar extends StatelessWidget {
  const CollegeSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSortTap,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onSortTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.outlineGrey),
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: 'Search colleges, courses, location...',
                hintStyle: AppTextStyles.inputPlaceholder,
                prefixIcon: const Icon(Icons.search, color: AppColors.darkGrey),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: InputBorder.none,
                isDense: true,
              ),
              style: AppTextStyles.inputText,
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onSortTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.outlineGrey),
            ),
            child: const Icon(Icons.swap_vert, color: AppColors.navyBlue),
          ),
        ),
      ],
    );
  }
}
