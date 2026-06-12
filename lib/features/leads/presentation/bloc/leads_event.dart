import 'package:equatable/equatable.dart';

import '../../domain/entities/lead_filters.dart';

abstract class LeadsEvent extends Equatable {
  const LeadsEvent();

  @override
  List<Object?> get props => [];
}

/// Loads both Locked and Unlocked leads plus the wallet balance.
/// (Named `...Requested` to avoid colliding with the `LeadsLoaded` state.)
class LeadsRequested extends LeadsEvent {
  const LeadsRequested();
}

/// User confirmed "Pick Lead" (after the confirm dialog). The bloc checks the
/// wallet balance and either completes the pick (deducting the cost) or emits
/// [LeadPickInsufficientBalance] so the page can show the Add Fund | Pay
/// Online sheet.
class LeadPickRequested extends LeadsEvent {
  const LeadPickRequested(this.leadId);
  final String leadId;

  @override
  List<Object?> get props => [leadId];
}

/// Confirmed pick paid online (mock Razorpay) from the insufficient-balance
/// sheet — picks the lead without deducting from the wallet.
class LeadPickConfirmedViaOnline extends LeadsEvent {
  const LeadPickConfirmedViaOnline(this.leadId);
  final String leadId;

  @override
  List<Object?> get props => [leadId];
}

/// Wallet was recharged via the shared recharge sheet; add [totalCredit].
class WalletCredited extends LeadsEvent {
  const WalletCredited(this.totalCredit);
  final int totalCredit;

  @override
  List<Object?> get props => [totalCredit];
}

class LeadsSearched extends LeadsEvent {
  const LeadsSearched(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}

class LeadFiltersApplied extends LeadsEvent {
  const LeadFiltersApplied(this.filters);
  final LeadFilters filters;

  @override
  List<Object?> get props => [filters];
}

class LeadFiltersReset extends LeadsEvent {
  const LeadFiltersReset();
}

/// "Send All Leads to My Mail" export.
class LeadsExportRequested extends LeadsEvent {
  const LeadsExportRequested();
}
