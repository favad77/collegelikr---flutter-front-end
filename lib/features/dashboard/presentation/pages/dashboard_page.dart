import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/widgets/wallet_recharge_sheet.dart';
import '../../../kyc/domain/entities/kyc_document_entity.dart';
import '../../../profile/domain/entities/member_profile_entity.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../widgets/complete_profile_section.dart';
import '../widgets/dashboard_banner.dart';
import '../widgets/dashboard_kyc_section.dart';
import '../widgets/metric_card.dart';
import '../widgets/raise_concern_bottom_sheet.dart';
import '../widgets/recent_activity_section.dart';
import '../widgets/revert_alert_banner.dart';
import '../widgets/tutorial_video_widget.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardBloc()..add(DashboardDataRequested()),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  DashboardLoaded? _lastLoaded;
  final Set<String> _dismissedReverts = {};

  String _aadhaarNumber = '';
  String? _aadhaarFile;
  String _panNumber = '';
  String? _panFile;

  bool get _kycReady =>
      _aadhaarNumber.isNotEmpty &&
      _aadhaarFile != null &&
      _panNumber.isNotEmpty &&
      _panFile != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      body: SafeArea(
        child: BlocConsumer<DashboardBloc, DashboardState>(
          listener: (context, state) {
            if (state is DashboardLoaded) {
              _lastLoaded = state;
            } else if (state is ProfileCompleted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile updated successfully.')),
              );
            } else if (state is ConcernRaised) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Concern raised. Ticket #${state.ticketNumber}',
                  ),
                ),
              );
            } else if (state is DashboardError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.errorRed,
                ),
              );
            }
          },
          builder: (context, state) {
            final loaded = state is DashboardLoaded ? state : _lastLoaded;

            if (loaded == null) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.navyBlue),
              );
            }

            return Stack(
              children: [
                Column(
                  children: [
                    _buildTopBar(context, loaded.memberProfile),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async => context
                            .read<DashboardBloc>()
                            .add(DashboardDataRequested()),
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                          children: [
                            for (final revert in loaded.activeReverts)
                              if (!_dismissedReverts.contains(revert.id))
                                RevertAlertBanner(
                                  revert: revert,
                                  onDismiss: () => setState(
                                    () => _dismissedReverts.add(revert.id),
                                  ),
                                  onActionTap: () =>
                                      context.go('/home/applications'),
                                ),
                            DashboardBanner(
                              type: loaded.bannerType,
                              onActionTap: () {
                                if (loaded.bannerType ==
                                    DashboardBannerType.kycPending) {
                                  context.push('/profile/kyc');
                                }
                              },
                            ),
                            DashboardMetricGrid(
                              metrics: loaded.metrics,
                              onAddFundTap: () => showWalletRechargeSheet(
                                context,
                                currentBalance: loaded.metrics.walletBalance,
                                firstRechargeAmount: loaded.firstRechargeAmount,
                                onSuccess: (total) => context
                                    .read<DashboardBloc>()
                                    .add(WalletRechargeConfirmed(total)),
                              ),
                            ),
                            if (loaded.bannerType ==
                                DashboardBannerType.profileIncomplete) ...[
                              const SizedBox(height: 16),
                              CompleteProfileSection(
                                lockedPhone: '+91 9876543210',
                                onSubmit:
                                    ({
                                      required fullName,
                                      email,
                                      required phone,
                                      companyName,
                                    }) {
                                      context.read<DashboardBloc>().add(
                                        CompleteProfileSubmitted(
                                          fullName: fullName,
                                          email: email,
                                          phone: phone,
                                          companyName: companyName,
                                        ),
                                      );
                                    },
                              ),
                            ],
                            const SizedBox(height: 16),
                            DashboardKycSection(
                              aadhaar: loaded.kycAadhaar,
                              pan: loaded.kycPan,
                              isVerified: loaded.isKycVerified,
                              onAadhaarNumberChanged: (v) =>
                                  setState(() => _aadhaarNumber = v),
                              onAadhaarFilePicked: (v) =>
                                  setState(() => _aadhaarFile = v),
                              onPanNumberChanged: (v) =>
                                  setState(() => _panNumber = v),
                              onPanFilePicked: (v) =>
                                  setState(() => _panFile = v),
                              verifyEnabled: _kycReady,
                              onVerifyTap: () {
                                context.read<DashboardBloc>().add(
                                  DashboardKycDocSubmitted(
                                    docType: DocumentType.aadhaar,
                                    docNumber: _aadhaarNumber.trim(),
                                    fileName: _aadhaarFile!,
                                  ),
                                );
                                context.read<DashboardBloc>().add(
                                  DashboardKycDocSubmitted(
                                    docType: DocumentType.pan,
                                    docNumber: _panNumber.trim().toUpperCase(),
                                    fileName: _panFile!,
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            RecentActivitySection(
                              notifications: loaded.recentNotifications,
                              onViewAllTap: () =>
                                  context.push('/notifications'),
                            ),
                            const SizedBox(height: 16),
                            const TutorialVideoWidget(),
                            const SizedBox(height: 16),
                            AppPrimaryButton(
                              label: 'Raise a Concern',
                              foregroundColor: AppColors.white,
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF7F00), Color(0xFF892414)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              onPressed: () =>
                                  showRaiseConcernBottomSheet(context),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (state is DashboardLoading && _lastLoaded != null)
                  const LoadingOverlay(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, MemberProfileEntity profile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF8BA55), Color(0xFFEF3E23)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi Member',
                  style: AppTextStyles.bodyBold.copyWith(
                    color: AppColors.white,
                    fontSize: 18,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Member ID: ${profile.memberId}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () {
                        Clipboard.setData(
                          ClipboardData(text: profile.memberId),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Member ID copied')),
                        );
                      },
                      child: const Icon(
                        Icons.copy_rounded,
                        size: 14,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.white,
            ),
            onPressed: () => context.push('/notifications'),
          ),
          InkWell(
            onTap: () => context.push('/profile'),
            borderRadius: BorderRadius.circular(20),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.white,
              backgroundImage: profile.profileImageUrl != null
                  ? NetworkImage(profile.profileImageUrl!)
                  : null,
              child: profile.profileImageUrl == null
                  ? const Icon(Icons.person, color: AppColors.darkOrange)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
