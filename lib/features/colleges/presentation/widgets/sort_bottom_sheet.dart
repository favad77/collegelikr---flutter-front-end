import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/colleges_event.dart';

/// "Sort by" bottom sheet — Commission High→Low (default) or Low→High.
Future<void> showCollegeSortBottomSheet(
  BuildContext context, {
  required CollegeSortOrder current,
  required ValueChanged<CollegeSortOrder> onSelected,
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Container(
        decoration: const BoxDecoration(
          color: AppColors.coolOffWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Sort By', style: AppTextStyles.header.copyWith(fontSize: 18)),
            const SizedBox(height: 12),
            _SortOption(
              label: 'Commission: High to Low',
              isSelected: current == CollegeSortOrder.commissionHighToLow,
              onTap: () {
                onSelected(CollegeSortOrder.commissionHighToLow);
                Navigator.of(context).pop();
              },
            ),
            _SortOption(
              label: 'Commission: Low to High',
              isSelected: current == CollegeSortOrder.commissionLowToHigh,
              onTap: () {
                onSelected(CollegeSortOrder.commissionLowToHigh);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      );
    },
  );
}

class _SortOption extends StatelessWidget {
  const _SortOption({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SvgPicture.asset(
              isSelected ? 'assets/icons/figma/radio_active.svg' : 'assets/icons/figma/radio_inactive.svg',
              width: 20,
              height: 20,
            ),
            const SizedBox(width: 12),
            Text(label, style: isSelected ? AppTextStyles.bodyBold : AppTextStyles.body),
          ],
        ),
      ),
    );
  }
}
