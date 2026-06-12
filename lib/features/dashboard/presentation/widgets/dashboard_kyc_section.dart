import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../kyc/domain/entities/kyc_document_entity.dart';
import '../../../kyc/presentation/widgets/kyc_document_card.dart';

/// "KYC Status" section on the dashboard: lets a member upload Aadhaar/PAN
/// inline without leaving the dashboard. Shown until both are verified.
class DashboardKycSection extends StatelessWidget {
  const DashboardKycSection({
    super.key,
    required this.aadhaar,
    required this.pan,
    required this.isVerified,
    required this.onAadhaarNumberChanged,
    required this.onAadhaarFilePicked,
    required this.onPanNumberChanged,
    required this.onPanFilePicked,
    required this.verifyEnabled,
    required this.onVerifyTap,
  });

  final KycDocumentEntity aadhaar;
  final KycDocumentEntity pan;
  final bool isVerified;
  final ValueChanged<String> onAadhaarNumberChanged;
  final ValueChanged<String> onAadhaarFilePicked;
  final ValueChanged<String> onPanNumberChanged;
  final ValueChanged<String> onPanFilePicked;
  final bool verifyEnabled;
  final VoidCallback onVerifyTap;

  @override
  Widget build(BuildContext context) {
    final editable =
        aadhaar.status == KycStatus.notAdded ||
        aadhaar.status == KycStatus.error ||
        pan.status == KycStatus.notAdded ||
        pan.status == KycStatus.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'KYC Status',
          style: AppTextStyles.subheader.copyWith(color: AppColors.black),
        ),
        const SizedBox(height: 12),
        KycDocumentCard(
          document: aadhaar,
          showVerifyButton: false,
          onNumberChanged: onAadhaarNumberChanged,
          onFilePicked: onAadhaarFilePicked,
          onSubmit: (_, _) {},
        ),
        KycDocumentCard(
          document: pan,
          showVerifyButton: false,
          onNumberChanged: onPanNumberChanged,
          onFilePicked: onPanFilePicked,
          onSubmit: (_, _) {},
        ),
        if (editable) ...[
          const SizedBox(height: 4),
          AppPrimaryButton(
            label: 'Get Verified',
            onPressed: verifyEnabled ? onVerifyTap : null,
          ),
        ],
      ],
    );
  }
}
