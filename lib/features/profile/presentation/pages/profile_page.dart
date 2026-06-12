import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/section_card.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../widgets/profile_avatar.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc()..add(const ProfileRequested()),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  Future<void> _openUrl(BuildContext context, String url) async {
    if (!await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open the link.')));
    }
  }

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again to access your account.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go('/login');
            },
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      appBar: AppBar(
        title: Text('Profile', style: AppTextStyles.header.copyWith(fontSize: 18)),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0.5,
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state is! ProfileLoaded) {
            return const Center(child: CircularProgressIndicator(color: AppColors.navyBlue));
          }
          final profile = state.profile;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionCard(
                child: Row(
                  children: [
                    ProfileAvatar(name: profile.fullName, imageUrl: profile.profileImageUrl, radius: 30),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(profile.fullName, style: AppTextStyles.bodyBold.copyWith(fontSize: 17)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(profile.memberId, style: AppTextStyles.caption),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () {
                                  Clipboard.setData(ClipboardData(text: profile.memberId));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Member ID copied'), duration: Duration(seconds: 1)),
                                  );
                                },
                                child: SvgPicture.asset(
                                  'assets/icons/figma/clone.svg',
                                  width: 14,
                                  height: 14,
                                  colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _menuGroup([
                _MenuItem('assets/icons/figma/edit.svg', 'Edit Profile', () => context.push('/profile/edit')),
                _MenuItem('assets/icons/figma/unlock.svg', 'Update Password', () => context.push('/profile/password')),
                _MenuItem('assets/icons/figma/bank.svg', 'Payment Info', () => context.push('/profile/payment-info')),
              ]),
              const SizedBox(height: 12),
              _menuGroup([
                _MenuItem('assets/icons/figma/file_shield_alt.svg', 'KYC Documents', () => context.push('/profile/kyc')),
              ]),
              const SizedBox(height: 12),
              _menuGroup([
                _MenuItem('assets/icons/figma/ticket.svg', 'Concern Tickets', () => context.push('/profile/concerns')),
                _MenuItem('assets/icons/figma/circle_information.svg', 'FAQ', () => context.push('/profile/faq')),
              ]),
              const SizedBox(height: 12),
              _menuGroup([
                _MenuItem('assets/icons/figma/about_us_variant3.svg', 'About Us', () => context.push('/profile/about')),
                _MenuItem('assets/icons/figma/clone.svg', 'Terms & Conditions',
                    () => _openUrl(context, 'https://collegelinkr.com/terms')),
                _MenuItem('assets/icons/figma/clone.svg', 'Privacy Policy',
                    () => _openUrl(context, 'https://collegelinkr.com/privacy')),
                _MenuItem('assets/icons/figma/star.svg', 'Rate Us',
                    () => _openUrl(context, 'https://play.google.com/store/apps/details?id=com.example.collegelinkr')),
                _MenuItem('assets/icons/figma/share.svg', 'Share App', () {
                  Clipboard.setData(const ClipboardData(text: 'https://collegelinkr.com/app'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('App link copied to clipboard')),
                  );
                }),
              ]),
              const SizedBox(height: 12),
              _menuGroup([
                _MenuItem('assets/icons/figma/delete.svg', 'Delete Account', () => context.push('/profile/delete'), isDestructive: true),
                _MenuItem('assets/icons/figma/left_arrow.svg', 'Logout', () => _confirmLogout(context), isDestructive: true),
              ]),
            ],
          );
        },
      ),
    );
  }

  Widget _menuGroup(List<_MenuItem> items) {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            items[i],
            if (i < items.length - 1) const Divider(height: 1, color: AppColors.grey, indent: 52),
          ],
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem(this.iconAsset, this.label, this.onTap, {this.isDestructive = false});

  final String iconAsset;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.errorRed : AppColors.black;
    final iconColor = isDestructive ? AppColors.errorRed : AppColors.navyBlue;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(label, style: AppTextStyles.body.copyWith(color: color, fontWeight: FontWeight.w500))),
            if (!isDestructive) const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.darkGrey),
          ],
        ),
      ),
    );
  }
}
