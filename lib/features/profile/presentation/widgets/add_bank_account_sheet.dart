import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/bank_account_entity.dart';

/// Bottom sheet to add a new bank account. Returns the new account via [onAdd].
Future<void> showAddBankAccountSheet(BuildContext context, {required ValueChanged<BankAccountEntity> onAdd}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AddBankAccountSheet(onAdd: onAdd),
  );
}

class _AddBankAccountSheet extends StatefulWidget {
  const _AddBankAccountSheet({required this.onAdd});

  final ValueChanged<BankAccountEntity> onAdd;

  @override
  State<_AddBankAccountSheet> createState() => _AddBankAccountSheetState();
}

class _AddBankAccountSheetState extends State<_AddBankAccountSheet> {
  final _holderController = TextEditingController();
  final _numberController = TextEditingController();
  final _ifscController = TextEditingController();
  final _bankController = TextEditingController();

  @override
  void initState() {
    super.initState();
    for (final c in [_holderController, _numberController, _ifscController, _bankController]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _holderController.dispose();
    _numberController.dispose();
    _ifscController.dispose();
    _bankController.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _holderController.text.trim().isNotEmpty &&
      _numberController.text.trim().length >= 8 &&
      _ifscController.text.trim().length == 11 &&
      _bankController.text.trim().isNotEmpty;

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
                Text('Add Bank Account', style: AppTextStyles.header.copyWith(fontSize: 18)),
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
            const SizedBox(height: 8),
            AppTextField(label: 'Account Holder Name', controller: _holderController),
            const SizedBox(height: 16),
            AppTextField(label: 'Account Number', controller: _numberController, keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            AppTextField(label: 'IFSC Code', controller: _ifscController),
            const SizedBox(height: 16),
            AppTextField(label: 'Bank Name', controller: _bankController),
            const SizedBox(height: 24),
            AppPrimaryButton(
              label: 'Add Account',
              onPressed: _isValid
                  ? () {
                      widget.onAdd(BankAccountEntity(
                        id: 'bank_${DateTime.now().millisecondsSinceEpoch}',
                        accountHolderName: _holderController.text.trim(),
                        accountNumber: _numberController.text.trim(),
                        ifsc: _ifscController.text.trim().toUpperCase(),
                        bankName: _bankController.text.trim(),
                        isPrimary: false,
                      ));
                      Navigator.of(context).pop();
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
