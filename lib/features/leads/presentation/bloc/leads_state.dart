import 'package:equatable/equatable.dart';

import '../../domain/entities/lead_entity.dart';
import '../../domain/entities/lead_filters.dart';

abstract class LeadsState extends Equatable {
  const LeadsState();

  @override
  List<Object?> get props => [];
}

class LeadsInitial extends LeadsState {
  const LeadsInitial();
}

class LeadsLoading extends LeadsState {
  const LeadsLoading();
}

/// Main page state: holds both tabs' lists plus shared wallet info.
/// [totalLockedCount]/[totalUnlockedCount] are the unfiltered totals shown in
/// the tab labels; the visible lists may be shorter after search/filter.
class LeadsLoaded extends LeadsState {
  const LeadsLoaded({
    required this.lockedLeads,
    required this.unlockedLeads,
    required this.totalLockedCount,
    required this.totalUnlockedCount,
    required this.walletBalance,
    required this.firstRechargeAmount,
    required this.activeFilters,
    this.searchQuery = '',
  });

  final List<LeadEntity> lockedLeads;
  final List<LeadEntity> unlockedLeads;
  final int totalLockedCount;
  final int totalUnlockedCount;
  final double walletBalance;

  /// Null until the member has made their first recharge (no bonus tier yet).
  final int? firstRechargeAmount;
  final LeadFilters activeFilters;
  final String searchQuery;

  LeadsLoaded copyWith({
    List<LeadEntity>? lockedLeads,
    List<LeadEntity>? unlockedLeads,
    int? totalLockedCount,
    int? totalUnlockedCount,
    double? walletBalance,
    int? firstRechargeAmount,
    LeadFilters? activeFilters,
    String? searchQuery,
  }) {
    return LeadsLoaded(
      lockedLeads: lockedLeads ?? this.lockedLeads,
      unlockedLeads: unlockedLeads ?? this.unlockedLeads,
      totalLockedCount: totalLockedCount ?? this.totalLockedCount,
      totalUnlockedCount: totalUnlockedCount ?? this.totalUnlockedCount,
      walletBalance: walletBalance ?? this.walletBalance,
      firstRechargeAmount: firstRechargeAmount ?? this.firstRechargeAmount,
      activeFilters: activeFilters ?? this.activeFilters,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
        lockedLeads,
        unlockedLeads,
        totalLockedCount,
        totalUnlockedCount,
        walletBalance,
        firstRechargeAmount,
        activeFilters,
        searchQuery,
      ];
}

/// Transient signal: pick failed because the wallet balance is too low.
/// The page keeps showing the last [LeadsLoaded] and reacts via a listener.
class LeadPickInsufficientBalance extends LeadsState {
  const LeadPickInsufficientBalance({required this.lead, required this.shortfall});
  final LeadEntity lead;
  final double shortfall;

  @override
  List<Object?> get props => [lead, shortfall];
}

/// Transient signal: a lead was successfully picked.
class LeadPickSuccess extends LeadsState {
  const LeadPickSuccess(this.leadId);
  final String leadId;

  @override
  List<Object?> get props => [leadId];
}

/// Transient signal: export email was queued.
class LeadsExportInitiated extends LeadsState {
  const LeadsExportInitiated();
}

class LeadsError extends LeadsState {
  const LeadsError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
