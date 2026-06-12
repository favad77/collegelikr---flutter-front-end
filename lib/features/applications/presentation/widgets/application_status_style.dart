import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/application_entity.dart';
import '../../domain/entities/revert_entity.dart';

/// Display label + badge color for the various application/revert statuses.
class ApplicationStatusStyle {
  ApplicationStatusStyle._();

  static String applicationLabel(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.inProgress:
        return 'In Progress';
      case ApplicationStatus.actionRequired:
        return 'Action Required';
      case ApplicationStatus.completed:
        return 'Completed';
    }
  }

  static Color applicationColor(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.inProgress:
        return AppColors.lightOrange;
      case ApplicationStatus.actionRequired:
        return AppColors.darkOrange;
      case ApplicationStatus.completed:
        return const Color(0xFF2E7D32);
    }
  }

  static String processingLabel(ProcessingStatus status) {
    switch (status) {
      case ProcessingStatus.inReview:
        return 'In Review';
      case ProcessingStatus.initiatedToCollege:
        return 'Initiated to College';
      case ProcessingStatus.paymentInProgress:
        return 'Payment In Progress';
    }
  }

  static Color processingColor(ProcessingStatus status) {
    switch (status) {
      case ProcessingStatus.inReview:
        return AppColors.lightOrange;
      case ProcessingStatus.initiatedToCollege:
        return AppColors.navyBlue;
      case ProcessingStatus.paymentInProgress:
        return AppColors.darkOrange;
    }
  }

  static String revertLabel(RevertStatus status) {
    switch (status) {
      case RevertStatus.revert:
        return 'Revert';
      case RevertStatus.inReview:
        return 'In Review';
      case RevertStatus.error:
        return 'Error';
      case RevertStatus.refundReceived:
        return 'Refund Received';
    }
  }

  static Color revertColor(RevertStatus status) {
    switch (status) {
      case RevertStatus.revert:
        return AppColors.darkOrange;
      case RevertStatus.inReview:
        return AppColors.lightOrange;
      case RevertStatus.error:
        return AppColors.errorRed;
      case RevertStatus.refundReceived:
        return const Color(0xFF2E7D32);
    }
  }

  /// Human-readable file size, e.g. 2202009 -> "2.1 MB".
  static String fileSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '$bytes B';
  }
}
