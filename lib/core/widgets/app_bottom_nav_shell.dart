import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Persistent bottom navigation shell for the 5 main tabs (Dashboard,
/// Colleges, Leads, Applications, Billings). Used as the builder for a
/// [StatefulShellRoute.indexedStack] in [AppRouter] so each tab keeps its
/// own navigation stack.
class AppBottomNavShell extends StatelessWidget {
  const AppBottomNavShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _tabs = [
    _NavTab(iconAsset: 'assets/icons/figma/grid.svg', label: 'Dashboard'),
    _NavTab(iconAsset: 'assets/icons/figma/course.svg', label: 'Colleges'),
    _NavTab(iconAsset: 'assets/icons/figma/users.svg', label: 'Leads'),
    _NavTab(iconAsset: 'assets/icons/figma/file.svg', label: 'Applications'),
    _NavTab(iconAsset: 'assets/icons/figma/card.svg', label: 'Billings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: Border(top: BorderSide(color: AppColors.grey, width: 1)),
          ),
          child: Row(
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Expanded(
                  child: _NavBarItem(
                    tab: _tabs[i],
                    isSelected: navigationShell.currentIndex == i,
                    onTap: () => navigationShell.goBranch(
                      i,
                      initialLocation: i == navigationShell.currentIndex,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTab {
  const _NavTab({required this.iconAsset, required this.label});

  final String iconAsset;
  final String label;
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({required this.tab, required this.isSelected, required this.onTap});

  final _NavTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.darkOrange : AppColors.outlineGrey;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              tab.iconAsset,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            const SizedBox(height: 4),
            Text(
              tab.label,
              style: AppTextStyles.caption.copyWith(
                color: color,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
