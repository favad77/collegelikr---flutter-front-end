import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/wallet_recharge_sheet.dart';
import '../../domain/entities/application_entity.dart';
import '../bloc/applications_bloc.dart';
import '../bloc/applications_event.dart';
import '../bloc/applications_state.dart';
import '../widgets/application_card.dart';
import '../widgets/application_status_style.dart';
import '../widgets/conflict_card.dart';
import '../widgets/expert_help_bottom_sheet.dart';
import '../widgets/fee_receipt_upload_widget.dart';
import '../widgets/payment_link_share_sheet.dart';
import '../widgets/processing_card.dart';
import '../widgets/return_commission_bottom_sheet.dart';
import '../widgets/revert_card.dart';

class ApplicationsPage extends StatelessWidget {
  const ApplicationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ApplicationsBloc()..add(const ApplicationsRequested()),
      child: const _ApplicationsView(),
    );
  }
}

class _ApplicationsView extends StatefulWidget {
  const _ApplicationsView();

  @override
  State<_ApplicationsView> createState() => _ApplicationsViewState();
}

class _ApplicationsViewState extends State<_ApplicationsView> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  ApplicationsLoaded? _lastLoaded;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openRecharge(BuildContext context, ApplicationsLoaded loaded) {
    final bloc = context.read<ApplicationsBloc>();
    showWalletRechargeSheet(
      context,
      currentBalance: loaded.walletBalance,
      firstRechargeAmount: 10000,
      onSuccess: (totalCredit) => bloc.add(WalletCredited(totalCredit)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      body: SafeArea(
        child: BlocConsumer<ApplicationsBloc, ApplicationsState>(
          listener: (context, state) {
            if (state is ApplicationsLoaded) {
              _lastLoaded = state;
            } else if (state is FeeReceiptUploaded) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Receipt uploaded. Moved to Processing.')),
              );
            } else if (state is PaymentLinkGenerated) {
              final app = _lastLoaded?.applications.firstWhere(
                (a) => a.id == state.applicationId,
                orElse: () => _lastLoaded!.applications.first,
              );
              showPaymentLinkShareSheet(
                context,
                applicationNumber: app?.applicationNumber ?? '',
                paymentLink: state.paymentLink,
              );
            } else if (state is RevertRefundSubmitted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
            } else if (state is RevertWalletInsufficient) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Insufficient wallet balance. Add funds first.'), backgroundColor: AppColors.errorRed),
              );
            } else if (state is ApplicationsError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: AppColors.errorRed),
              );
            }
          },
          builder: (context, state) {
            final loaded = state is ApplicationsLoaded ? state : _lastLoaded;
            if (loaded == null) {
              return const Center(child: CircularProgressIndicator(color: AppColors.navyBlue));
            }
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Applications', style: AppTextStyles.header),
                  ),
                ),
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: AppColors.navyBlue,
                  unselectedLabelColor: AppColors.darkGrey,
                  indicatorColor: AppColors.navyBlue,
                  labelStyle: AppTextStyles.bodyBold,
                  tabs: [
                    Tab(text: 'Apps (${loaded.totalApplicationsCount})'),
                    Tab(text: 'Processing (${loaded.totalProcessingCount})'),
                    Tab(text: 'Conflict (${loaded.totalConflictCount})'),
                    Tab(text: 'Revert (${loaded.totalRevertCount})'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildApplicationsTab(context, loaded),
                      _buildProcessingTab(context, loaded),
                      _buildConflictTab(loaded),
                      _buildRevertTab(context, loaded),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Applications tab ─────────────────────────────────────────────────────

  Widget _buildApplicationsTab(BuildContext context, ApplicationsLoaded loaded) {
    return Column(
      children: [
        _ApplicationFilterBar(
          active: loaded.applicationsFilter,
          onSelected: (s) => context.read<ApplicationsBloc>().add(ApplicationsFilterApplied(s)),
        ),
        Expanded(
          child: loaded.applications.isEmpty
              ? const EmptyState(message: 'No applications', icon: Icons.description_outlined)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: loaded.applications.length,
                  itemBuilder: (context, index) {
                    final app = loaded.applications[index];
                    return ApplicationCard(
                      application: app,
                      onViewApp: () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Opening application ${app.applicationNumber}...')),
                      ),
                      onPaymentLink: () => context.read<ApplicationsBloc>().add(PaymentLinkGenerateRequested(app.id)),
                      onShare: () => SharePlus.instance.share(
                        ShareParams(text: 'Application ${app.applicationNumber} for ${app.leadName} at ${app.collegeName}.'),
                      ),
                      onExpertHelp: () => showExpertHelpBottomSheet(context, expert: app.assignedExpert),
                      onUploadReceipt: () => _uploadReceipt(context, app),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _uploadReceipt(BuildContext context, ApplicationEntity app) async {
    final bloc = context.read<ApplicationsBloc>();
    final file = await pickFeeReceipt(context);
    if (file == null) return;
    bloc.add(FeeReceiptUploadRequested(applicationId: app.id, fileName: file.name, fileSize: file.size));
  }

  // ── Processing tab ─────────────────────────────────────────────────────

  Widget _buildProcessingTab(BuildContext context, ApplicationsLoaded loaded) {
    return Column(
      children: [
        _ProcessingFilterBar(
          active: loaded.processingFilter,
          onSelected: (s) => context.read<ApplicationsBloc>().add(ProcessingFilterApplied(s)),
        ),
        Expanded(
          child: loaded.processingApps.isEmpty
              ? const EmptyState(message: 'Nothing in processing', icon: Icons.hourglass_empty)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: loaded.processingApps.length,
                  itemBuilder: (context, index) {
                    final app = loaded.processingApps[index];
                    return ProcessingCard(
                      application: app,
                      onExpertHelp: () => showExpertHelpBottomSheet(context, expert: app.assignedExpert),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ── Conflict tab ─────────────────────────────────────────────────────

  Widget _buildConflictTab(ApplicationsLoaded loaded) {
    if (loaded.conflictApps.isEmpty) {
      return const EmptyState(message: 'No conflicts', icon: Icons.check_circle_outline);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: loaded.conflictApps.length,
      itemBuilder: (context, index) => ConflictCard(application: loaded.conflictApps[index]),
    );
  }

  // ── Revert tab ─────────────────────────────────────────────────────

  Widget _buildRevertTab(BuildContext context, ApplicationsLoaded loaded) {
    if (loaded.reverts.isEmpty) {
      return const EmptyState(message: 'No reverts', icon: Icons.assignment_return_outlined);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: loaded.reverts.length,
      itemBuilder: (context, index) {
        final revert = loaded.reverts[index];
        return RevertCard(
          revert: revert,
          onReturnCommission: () => showReturnCommissionBottomSheet(
            context,
            revert: revert,
            walletBalance: loaded.walletBalance,
            onAddFund: () => _openRecharge(context, loaded),
          ),
        );
      },
    );
  }
}

class _ApplicationFilterBar extends StatelessWidget {
  const _ApplicationFilterBar({required this.active, required this.onSelected});

  final ApplicationStatus? active;
  final ValueChanged<ApplicationStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _FilterChip(label: 'All', selected: active == null, onTap: () => onSelected(null)),
          for (final status in ApplicationStatus.values)
            _FilterChip(
              label: ApplicationStatusStyle.applicationLabel(status),
              selected: active == status,
              onTap: () => onSelected(status),
            ),
        ],
      ),
    );
  }
}

class _ProcessingFilterBar extends StatelessWidget {
  const _ProcessingFilterBar({required this.active, required this.onSelected});

  final ProcessingStatus? active;
  final ValueChanged<ProcessingStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _FilterChip(label: 'All', selected: active == null, onTap: () => onSelected(null)),
          for (final status in ProcessingStatus.values)
            _FilterChip(
              label: ApplicationStatusStyle.processingLabel(status),
              selected: active == status,
              onTap: () => onSelected(status),
            ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.navyBlue : AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? AppColors.navyBlue : AppColors.outlineGrey),
          ),
          child: Text(
            label,
            style: AppTextStyles.captionBold.copyWith(color: selected ? AppColors.white : AppColors.darkGrey),
          ),
        ),
      ),
    );
  }
}
