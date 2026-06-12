import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/kyc_document_entity.dart';

/// Status pill for a KYC document. Not Uploaded | Awaiting Review | Error | Verified.
class KycStatusBadge extends StatelessWidget {
  const KycStatusBadge({super.key, required this.status});

  final KycStatus status;

  @override
  Widget build(BuildContext context) {
    return StatusBadge(label: labelFor(status), color: colorFor(status));
  }

  static String labelFor(KycStatus status) {
    switch (status) {
      case KycStatus.notAdded:
        return 'Not Uploaded';
      case KycStatus.awaitingReview:
        return 'Awaiting Review';
      case KycStatus.error:
        return 'Error';
      case KycStatus.verified:
        return 'Verified';
    }
  }

  static Color colorFor(KycStatus status) {
    switch (status) {
      case KycStatus.notAdded:
        return AppColors.darkGrey;
      case KycStatus.awaitingReview:
        return AppColors.lightOrange;
      case KycStatus.error:
        return AppColors.errorRed;
      case KycStatus.verified:
        return const Color(0xFF2E7D32);
    }
  }
}
