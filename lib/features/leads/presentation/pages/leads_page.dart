import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/wallet_recharge_sheet.dart';
import '../../domain/entities/lead_entity.dart';
import '../bloc/leads_bloc.dart';
import '../bloc/leads_event.dart';
import '../bloc/leads_state.dart';
import '../widgets/insufficient_balance_sheet.dart';
import '../widgets/lead_filter_bottom_sheet.dart';
import '../widgets/locked_lead_card.dart';
import '../widgets/unlocked_lead_card.dart';
import '../widgets/wallet_balance_chip.dart';

class LeadsPage extends StatelessWidget {
  const LeadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LeadsBloc()..add(const LeadsRequested()),
      child: const _LeadsView(),
    );
  }
}

class _LeadsView extends StatefulWidget {
  const _LeadsView();

  @override
  State<_LeadsView> createState() => _LeadsViewState();
}

class _LeadsViewState extends State<_LeadsView> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  LeadsLoaded? _lastLoaded;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {})); // refresh filter scope on tab change
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openRecharge(BuildContext context, LeadsLoaded loaded) {
    final bloc = context.read<LeadsBloc>();
    showWalletRechargeSheet(
      context,
      currentBalance: loaded.walletBalance,
      firstRechargeAmount: loaded.firstRechargeAmount,
      onSuccess: (totalCredit) => bloc.add(WalletCredited(totalCredit)),
    );
  }

  void _confirmPick(BuildContext context, LeadEntity lead) {
    final bloc = context.read<LeadsBloc>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pick this lead?'),
        content: Text('${lead.name} will be unlocked and the cost deducted from your wallet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              bloc.add(LeadPickRequested(lead.id));
            },
            child: const Text('Pick Lead'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      body: SafeArea(
        child: BlocConsumer<LeadsBloc, LeadsState>(
          listener: (context, state) {
            if (state is LeadsLoaded) {
              _lastLoaded = state;
            } else if (state is LeadPickSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Lead unlocked! Moved to the Unlocked tab.')),
              );
            } else if (state is LeadPickInsufficientBalance) {
              showInsufficientBalanceSheet(
                context,
                lead: state.lead,
                shortfall: state.shortfall,
                onAddFund: () {
                  if (_lastLoaded != null) _openRecharge(context, _lastLoaded!);
                },
                onPayOnline: () => context.read<LeadsBloc>().add(LeadPickConfirmedViaOnline(state.lead.id)),
              );
            } else if (state is LeadsExportInitiated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Export sent to your registered email.')),
              );
            } else if (state is LeadsError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: AppColors.errorRed),
              );
            }
          },
          builder: (context, state) {
            final loaded = state is LeadsLoaded ? state : _lastLoaded;
            if (loaded == null) {
              return const Center(child: CircularProgressIndicator(color: AppColors.navyBlue));
            }
            return Column(
              children: [
                _buildHeader(context, loaded),
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.navyBlue,
                  unselectedLabelColor: AppColors.darkGrey,
                  indicatorColor: AppColors.navyBlue,
                  labelStyle: AppTextStyles.bodyBold,
                  tabs: [
                    Tab(text: 'Locked (${loaded.totalLockedCount})'),
                    Tab(text: 'Unlocked (${loaded.totalUnlockedCount})'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildLockedTab(context, loaded),
                      _buildUnlockedTab(context, loaded),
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

  Widget _buildHeader(BuildContext context, LeadsLoaded loaded) {
    final isUnlockedTab = _tabController.index == 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Leads', style: AppTextStyles.header),
          const SizedBox(height: 12),
          WalletBalanceChip(
            balance: loaded.walletBalance,
            onAddFund: () => _openRecharge(context, loaded),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.outlineGrey),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (q) => context.read<LeadsBloc>().add(LeadsSearched(q)),
                    decoration: InputDecoration(
                      hintText: 'Search leads...',
                      hintStyle: AppTextStyles.inputPlaceholder,
                      prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.darkGrey),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    style: AppTextStyles.inputText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _filterButton(context, loaded, isUnlockedTab),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filterButton(BuildContext context, LeadsLoaded loaded, bool isUnlockedTab) {
    final count = loaded.activeFilters.activeFilterCount;
    return InkWell(
      onTap: () => showLeadFilterBottomSheet(
        context,
        current: loaded.activeFilters,
        showPickedDateRange: isUnlockedTab,
        onApply: (f) => context.read<LeadsBloc>().add(LeadFiltersApplied(f)),
        onReset: () => context.read<LeadsBloc>().add(const LeadFiltersReset()),
      ),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: count > 0 ? AppColors.navyBlue : AppColors.outlineGrey),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.tune, size: 20, color: AppColors.navyBlue),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: const BoxDecoration(color: AppColors.darkOrange, shape: BoxShape.rectangle, borderRadius: BorderRadius.all(Radius.circular(10))),
                child: Text('$count', style: AppTextStyles.captionBold.copyWith(color: AppColors.white)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLockedTab(BuildContext context, LeadsLoaded loaded) {
    if (loaded.lockedLeads.isEmpty) {
      return const EmptyState(message: 'No leads found', icon: Icons.search_off, subtitle: 'Try adjusting your search or filters.');
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: loaded.lockedLeads.length,
      itemBuilder: (context, index) {
        final lead = loaded.lockedLeads[index];
        return LockedLeadCard(lead: lead, onPick: () => _confirmPick(context, lead));
      },
    );
  }

  Widget _buildUnlockedTab(BuildContext context, LeadsLoaded loaded) {
    if (loaded.unlockedLeads.isEmpty) {
      return const EmptyState(message: 'No unlocked leads yet', icon: Icons.lock_open_outlined, subtitle: 'Pick a lead to see contact details here.');
    }
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            itemCount: loaded.unlockedLeads.length,
            itemBuilder: (context, index) {
              final lead = loaded.unlockedLeads[index];
              return UnlockedLeadCard(
                lead: lead,
                onInvoiceTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Downloading invoice ${lead.invoiceNumber}...')),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: AppPrimaryButton(
            label: 'Send All Leads to My Mail',
            icon: SvgPicture.asset(
              'assets/icons/figma/mail.svg',
              width: 18,
              height: 18,
              colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
            ),
            onPressed: () => context.read<LeadsBloc>().add(const LeadsExportRequested()),
          ),
        ),
      ],
    );
  }
}
