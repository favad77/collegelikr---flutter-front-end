import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/formatters.dart';
import 'app_primary_button.dart';

/// Tier-based extra credit applied from the *second* recharge onwards.
/// The tier is determined by the current recharge amount, not the
/// member's first-ever recharge amount.
int calculateExtraCredit(int amount, int? firstRechargeAmount) {
  if (firstRechargeAmount == null) return 0;
  if (amount >= 500000) return (amount * 0.50).toInt();
  if (amount >= 400000) return (amount * 0.30).toInt();
  if (amount >= 300000) return (amount * 0.25).toInt();
  if (amount >= 200000) return (amount * 0.20).toInt();
  if (amount >= 100000) return (amount * 0.15).toInt();
  if (amount >= 10000) return (amount * 0.10).toInt();
  return 0;
}

String? tierLabel(int amount, int? firstRechargeAmount) {
  if (firstRechargeAmount == null) return null;
  if (amount >= 500000) return '50%';
  if (amount >= 400000) return '30%';
  if (amount >= 300000) return '25%';
  if (amount >= 200000) return '20%';
  if (amount >= 100000) return '15%';
  if (amount >= 10000) return '10%';
  return null;
}

/// Shows the 3-step "Add Funds" bottom sheet (amount → confirmation → success).
/// [onSuccess] is called with the total amount (recharge + extra credit) once
/// the mock payment completes, so the caller can update the wallet balance.
Future<void> showWalletRechargeSheet(
  BuildContext context, {
  required double currentBalance,
  required int? firstRechargeAmount,
  required ValueChanged<int> onSuccess,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _WalletRechargeSheet(
      currentBalance: currentBalance,
      firstRechargeAmount: firstRechargeAmount,
      onSuccess: onSuccess,
    ),
  );
}

class _WalletRechargeSheet extends StatefulWidget {
  const _WalletRechargeSheet({
    required this.currentBalance,
    required this.firstRechargeAmount,
    required this.onSuccess,
  });

  final double currentBalance;
  final int? firstRechargeAmount;
  final ValueChanged<int> onSuccess;

  @override
  State<_WalletRechargeSheet> createState() => _WalletRechargeSheetState();
}

class _WalletRechargeSheetState extends State<_WalletRechargeSheet> {
  final TextEditingController _amountController = TextEditingController();
  int _step = 0;
  bool _isProcessing = false;
  late final String _invoiceNumber;
  late final DateTime _paymentDate;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(() => setState(() {}));
    _invoiceNumber = 'INV-${10000 + DateTime.now().millisecond + DateTime.now().second}';
    _paymentDate = DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  int get _amount => int.tryParse(_amountController.text) ?? 0;
  int get _extraCredit => calculateExtraCredit(_amount, widget.firstRechargeAmount);
  int get _totalCredit => _amount + _extraCredit;

  Future<void> _proceedToPayment() async {
    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _step = 2;
    });
  }

  void _onDone() {
    widget.onSuccess(_totalCredit);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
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
                Text(
                  _step == 0
                      ? 'Add Funds'
                      : _step == 1
                          ? 'Payment Summary'
                          : 'Payment Successful!',
                  style: AppTextStyles.header.copyWith(fontSize: 18),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.darkGrey),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_step == 0) _buildAmountStep(),
            if (_step == 1) _buildConfirmationStep(),
            if (_step == 2) _buildSuccessStep(),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountStep() {
    final tier = tierLabel(_amount, widget.firstRechargeAmount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Current Balance: ${AppFormatters.currency(widget.currentBalance)}',
          style: AppTextStyles.body.copyWith(
            color: widget.currentBalance < 0 ? AppColors.errorRed : AppColors.darkGrey,
          ),
        ),
        const SizedBox(height: 20),
        Text('ENTER AMOUNT (₹)', style: AppTextStyles.label),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.outlineGrey, width: 1.0),
          ),
          child: TextFormField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'e.g. 10000',
              hintStyle: AppTextStyles.inputPlaceholder,
              prefixText: '₹ ',
              prefixStyle: AppTextStyles.inputText,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: InputBorder.none,
              isDense: true,
            ),
            style: AppTextStyles.inputText,
          ),
        ),
        if (tier != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.lightOrange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_outline, color: AppColors.lightOrange, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Recharge ${AppFormatters.currency(_amount)} to get $tier extra credit',
                    style: AppTextStyles.caption,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        AppPrimaryButton(
          label: 'Proceed',
          onPressed: _amount > 0 ? () => setState(() => _step = 1) : null,
        ),
      ],
    );
  }

  Widget _buildConfirmationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        _summaryRow('Recharge Amount', AppFormatters.currency(_amount)),
        if (_extraCredit > 0) ...[
          const SizedBox(height: 8),
          _summaryRow('Extra Credit', '+${AppFormatters.currency(_extraCredit)}', valueColor: Colors.green),
        ],
        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: AppColors.outlineGrey)),
        _summaryRow('Total to be Added', AppFormatters.currency(_totalCredit), bold: true),
        const SizedBox(height: 16),
        Text(
          'GST will be charged on the base amount at checkout.',
          style: AppTextStyles.caption.copyWith(color: AppColors.darkGrey),
        ),
        const SizedBox(height: 24),
        AppPrimaryButton(
          label: 'Pay via Razorpay',
          isLoading: _isProcessing,
          onPressed: _isProcessing ? null : _proceedToPayment,
        ),
      ],
    );
  }

  Widget _buildSuccessStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        const Center(
          child: Icon(Icons.check_circle, color: Colors.green, size: 56),
        ),
        const SizedBox(height: 16),
        _summaryRow(
          'Amount',
          _extraCredit > 0
              ? '${AppFormatters.currency(_amount)} + ${AppFormatters.currency(_extraCredit)}'
              : AppFormatters.currency(_amount),
        ),
        const SizedBox(height: 8),
        _summaryRow('Invoice', _invoiceNumber),
        const SizedBox(height: 8),
        _summaryRow('Method', 'UPI'),
        const SizedBox(height: 8),
        _summaryRow('Date', AppFormatters.dateTime(_paymentDate)),
        const SizedBox(height: 24),
        AppPrimaryButton(label: 'Done', onPressed: _onDone),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.body),
        Text(
          value,
          style: (bold ? AppTextStyles.bodyBold : AppTextStyles.bodyBold).copyWith(
            fontSize: bold ? 16 : 14,
            color: valueColor ?? AppColors.black,
          ),
        ),
      ],
    );
  }
}
