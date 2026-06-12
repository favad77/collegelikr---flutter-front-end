import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../domain/entities/revert_entity.dart';
import '../bloc/applications_bloc.dart';
import '../bloc/applications_event.dart';

/// "Return Commission" sheet for a revert. Two options:
///  A — Adjust Wallet (checks balance, deducts)
///  B — Account Transfer (form: txn id, date, pre-filled amount)
Future<void> showReturnCommissionBottomSheet(
  BuildContext context, {
  required RevertEntity revert,
  required double walletBalance,
  required VoidCallback onAddFund,
}) {
  final bloc = context.read<ApplicationsBloc>();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: _ReturnCommissionSheet(
        revert: revert,
        walletBalance: walletBalance,
        onAddFund: onAddFund,
      ),
    ),
  );
}

class _ReturnCommissionSheet extends StatefulWidget {
  const _ReturnCommissionSheet({
    required this.revert,
    required this.walletBalance,
    required this.onAddFund,
  });

  final RevertEntity revert;
  final double walletBalance;
  final VoidCallback onAddFund;

  @override
  State<_ReturnCommissionSheet> createState() => _ReturnCommissionSheetState();
}

class _ReturnCommissionSheetState extends State<_ReturnCommissionSheet> {
  int _option = 0; // 0 = wallet, 1 = account transfer
  final TextEditingController _txnController = TextEditingController();
  DateTime? _paymentDate;

  @override
  void initState() {
    super.initState();
    _txnController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _txnController.dispose();
    super.dispose();
  }

  bool get _accountFormValid => _txnController.text.trim().isNotEmpty && _paymentDate != null;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
      initialDate: now,
    );
    if (date != null) setState(() => _paymentDate = date);
  }

  @override
  Widget build(BuildContext context) {
    final revert = widget.revert;
    final sufficient = widget.walletBalance >= revert.amountToRevert;
    final shortfall = revert.amountToRevert - widget.walletBalance;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.coolOffWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Return Commission', style: AppTextStyles.header.copyWith(fontSize: 18)),
                IconButton(
                  icon: SvgPicture.asset(
                    'assets/icons/figma/xmark.svg',
                    width: 20,
                    height: 20,
                    colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Text('Amount to return: ${AppFormatters.currency(revert.amountToRevert)}', style: AppTextStyles.bodyBold),
            const SizedBox(height: 16),
            Row(
              children: [
                _optionToggle('Adjust Wallet', 0),
                const SizedBox(width: 8),
                _optionToggle('Account Transfer', 1),
              ],
            ),
            const SizedBox(height: 20),
            if (_option == 0) _buildWalletOption(context, sufficient, shortfall) else _buildAccountOption(context),
          ],
        ),
      ),
    );
  }

  Widget _optionToggle(String label, int value) {
    final selected = _option == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _option = value),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.navyBlue : AppColors.white,
            borderRadius: BorderRadius.circular(8),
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

  Widget _buildWalletOption(BuildContext context, bool sufficient, double shortfall) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Current Balance: ${AppFormatters.currency(widget.walletBalance)}',
          style: AppTextStyles.body.copyWith(color: widget.walletBalance < 0 ? AppColors.errorRed : AppColors.darkGrey),
        ),
        const SizedBox(height: 8),
        if (!sufficient)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.errorRed.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'You need ${AppFormatters.currency(shortfall)} more in your wallet. Add funds first.',
              style: AppTextStyles.caption.copyWith(color: AppColors.errorRed),
            ),
          ),
        const SizedBox(height: 16),
        if (sufficient)
          AppPrimaryButton(
            label: 'Confirm Wallet Adjustment',
            onPressed: () => context.read<ApplicationsBloc>().add(RevertWalletAdjustRequested(widget.revert.id)),
          )
        else
          AppPrimaryButton(
            label: 'Add Fund',
            onPressed: () {
              Navigator.of(context).pop();
              widget.onAddFund();
            },
          ),
      ],
    );
  }

  Widget _buildAccountOption(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('TRANSACTION ID', style: AppTextStyles.label),
        const SizedBox(height: 6),
        _field(controller: _txnController, hint: 'Enter bank transaction ID'),
        const SizedBox(height: 16),
        Text('PAYMENT DATE', style: AppTextStyles.label),
        const SizedBox(height: 6),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.outlineGrey),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/icons/figma/calendar.svg',
                  width: 18,
                  height: 18,
                  colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
                ),
                const SizedBox(width: 8),
                Text(
                  _paymentDate == null ? 'Select date' : AppFormatters.date(_paymentDate!),
                  style: _paymentDate == null ? AppTextStyles.inputPlaceholder : AppTextStyles.inputText,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('REFUND AMOUNT', style: AppTextStyles.label),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.grey.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.outlineGrey),
          ),
          child: Text(AppFormatters.currency(widget.revert.amountToRevert), style: AppTextStyles.inputText),
        ),
        const SizedBox(height: 20),
        AppPrimaryButton(
          label: 'Submit Transfer Details',
          onPressed: _accountFormValid
              ? () => context.read<ApplicationsBloc>().add(RevertAccountTransferSubmitted(
                    revertId: widget.revert.id,
                    transactionId: _txnController.text.trim(),
                    paymentDate: _paymentDate!,
                    refundAmount: widget.revert.amountToRevert,
                  ))
              : null,
        ),
      ],
    );
  }

  Widget _field({required TextEditingController controller, required String hint}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outlineGrey),
      ),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.inputPlaceholder,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: InputBorder.none,
          isDense: true,
        ),
        style: AppTextStyles.inputText,
      ),
    );
  }
}
