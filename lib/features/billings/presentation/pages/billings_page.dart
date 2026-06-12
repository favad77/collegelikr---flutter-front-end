import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../bloc/billings_bloc.dart';
import '../bloc/billings_event.dart';
import '../bloc/billings_state.dart';
import '../widgets/commission_card.dart';
import '../widgets/paid_application_card.dart';
import '../widgets/payment_info_cta.dart';
import '../widgets/refund_card.dart';
import '../widgets/wallet_transaction_card.dart';

class BillingsPage extends StatelessWidget {
  const BillingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BillingsBloc()..add(const BillingsRequested()),
      child: const _BillingsView(),
    );
  }
}

class _BillingsView extends StatefulWidget {
  const _BillingsView();

  @override
  State<_BillingsView> createState() => _BillingsViewState();
}

class _BillingsViewState extends State<_BillingsView> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      body: SafeArea(
        child: BlocBuilder<BillingsBloc, BillingsState>(
          builder: (context, state) {
            if (state is BillingsLoading || state is BillingsInitial) {
              return const Center(child: CircularProgressIndicator(color: AppColors.navyBlue));
            }
            if (state is BillingsError) {
              return Center(child: Text(state.message, style: AppTextStyles.body));
            }
            final loaded = state as BillingsLoaded;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Billings', style: AppTextStyles.header),
                      const SizedBox(height: 12),
                      PaymentInfoCta(onTap: () => context.push('/profile/payment-info')),
                    ],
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
                  tabs: const [
                    Tab(text: 'Wallet'),
                    Tab(text: 'Paid Applications'),
                    Tab(text: 'Commissions'),
                    Tab(text: 'Refunds'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _walletTab(loaded),
                      _paidTab(loaded),
                      _commissionsTab(loaded),
                      _refundsTab(loaded),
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

  Widget _walletTab(BillingsLoaded loaded) {
    if (loaded.transactions.isEmpty) {
      return const EmptyState(message: 'No wallet transactions', icon: Icons.account_balance_wallet_outlined);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: loaded.transactions.length,
      itemBuilder: (context, index) => WalletTransactionCard(transaction: loaded.transactions[index]),
    );
  }

  Widget _paidTab(BillingsLoaded loaded) {
    if (loaded.paidApplications.isEmpty) {
      return const EmptyState(message: 'No paid applications', icon: Icons.receipt_long_outlined);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: loaded.paidApplications.length,
      itemBuilder: (context, index) => PaidApplicationCard(application: loaded.paidApplications[index]),
    );
  }

  Widget _commissionsTab(BillingsLoaded loaded) {
    if (loaded.commissions.isEmpty) {
      return const EmptyState(message: 'No commissions yet', icon: Icons.savings_outlined);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: loaded.commissions.length,
      itemBuilder: (context, index) => CommissionCard(commission: loaded.commissions[index]),
    );
  }

  Widget _refundsTab(BillingsLoaded loaded) {
    if (loaded.refunds.isEmpty) {
      return const EmptyState(message: 'No refunds processed', icon: Icons.assignment_returned_outlined);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: loaded.refunds.length,
      itemBuilder: (context, index) => RefundCard(refund: loaded.refunds[index]),
    );
  }
}
