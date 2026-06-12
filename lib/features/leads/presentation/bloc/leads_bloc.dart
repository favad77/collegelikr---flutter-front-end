import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/lead_entity.dart';
import '../../domain/entities/lead_filters.dart';
import 'leads_event.dart';
import 'leads_state.dart';

class LeadsBloc extends Bloc<LeadsEvent, LeadsState> {
  LeadsBloc() : super(const LeadsInitial()) {
    on<LeadsRequested>(_onRequested);
    on<LeadPickRequested>(_onPickRequested);
    on<LeadPickConfirmedViaOnline>(_onPickConfirmedViaOnline);
    on<WalletCredited>(_onWalletCredited);
    on<LeadsSearched>(_onSearched);
    on<LeadFiltersApplied>(_onFiltersApplied);
    on<LeadFiltersReset>(_onFiltersReset);
    on<LeadsExportRequested>(_onExportRequested);
  }

  // Canonical (unfiltered) data held on the bloc so transient pick/export
  // states don't lose it; each handler re-emits a freshly-built LeadsLoaded.
  final List<LeadEntity> _locked = [];
  final List<LeadEntity> _unlocked = [];
  double _walletBalance = 0;
  int? _firstRechargeAmount;
  LeadFilters _filters = const LeadFilters();
  String _query = '';

  Future<void> _onRequested(LeadsRequested event, Emitter<LeadsState> emit) async {
    emit(const LeadsLoading());
    await Future.delayed(const Duration(milliseconds: 600));
    _locked
      ..clear()
      ..addAll(_mockLockedLeads());
    _unlocked
      ..clear()
      ..addAll(_mockUnlockedLeads());
    _walletBalance = 4200;
    _firstRechargeAmount = 10000; // member has recharged before → bonus tiers apply
    _filters = const LeadFilters();
    _query = '';
    emit(_buildLoaded());
  }

  void _onPickRequested(LeadPickRequested event, Emitter<LeadsState> emit) {
    final index = _locked.indexWhere((l) => l.id == event.leadId);
    if (index == -1) {
      emit(const LeadsError('This lead is no longer available.'));
      emit(_buildLoaded());
      return;
    }
    final lead = _locked[index];
    if (_walletBalance < lead.costToPick) {
      emit(LeadPickInsufficientBalance(lead: lead, shortfall: lead.costToPick - _walletBalance));
      emit(_buildLoaded());
      return;
    }
    _walletBalance -= lead.costToPick;
    _movePicked(index);
    emit(LeadPickSuccess(lead.id));
    emit(_buildLoaded());
  }

  void _onPickConfirmedViaOnline(LeadPickConfirmedViaOnline event, Emitter<LeadsState> emit) {
    final index = _locked.indexWhere((l) => l.id == event.leadId);
    if (index == -1) {
      emit(const LeadsError('This lead is no longer available.'));
      emit(_buildLoaded());
      return;
    }
    final leadId = _locked[index].id;
    // Paid online — wallet is untouched.
    _movePicked(index);
    emit(LeadPickSuccess(leadId));
    emit(_buildLoaded());
  }

  void _onWalletCredited(WalletCredited event, Emitter<LeadsState> emit) {
    _walletBalance += event.totalCredit;
    emit(_buildLoaded());
  }

  void _onSearched(LeadsSearched event, Emitter<LeadsState> emit) {
    _query = event.query;
    emit(_buildLoaded());
  }

  void _onFiltersApplied(LeadFiltersApplied event, Emitter<LeadsState> emit) {
    _filters = event.filters;
    emit(_buildLoaded());
  }

  void _onFiltersReset(LeadFiltersReset event, Emitter<LeadsState> emit) {
    _filters = const LeadFilters();
    emit(_buildLoaded());
  }

  Future<void> _onExportRequested(LeadsExportRequested event, Emitter<LeadsState> emit) async {
    await Future.delayed(const Duration(milliseconds: 400));
    emit(const LeadsExportInitiated());
    emit(_buildLoaded());
  }

  /// Moves the lead at [lockedIndex] into the unlocked list with contact
  /// details + invoice populated.
  void _movePicked(int lockedIndex) {
    final lead = _locked.removeAt(lockedIndex);
    _unlocked.insert(
      0,
      lead.copyWith(
        isPicked: true,
        phone: '+91 9${lead.id.hashCode.abs() % 1000000000}'.padRight(14, '0').substring(0, 14),
        email: '${lead.name.split(' ').first.toLowerCase()}@email.com',
        pickedDate: DateTime.now(),
        invoiceNumber: 'INV-L${1000 + _unlocked.length}',
      ),
    );
  }

  LeadsLoaded _buildLoaded() {
    return LeadsLoaded(
      lockedLeads: _applyView(_locked, isUnlocked: false),
      unlockedLeads: _applyView(_unlocked, isUnlocked: true),
      totalLockedCount: _locked.length,
      totalUnlockedCount: _unlocked.length,
      walletBalance: _walletBalance,
      firstRechargeAmount: _firstRechargeAmount,
      activeFilters: _filters,
      searchQuery: _query,
    );
  }

  /// Applies the active search query + filters to [source] and returns a new
  /// (sorted) list. The picked-date range only applies to unlocked leads.
  List<LeadEntity> _applyView(List<LeadEntity> source, {required bool isUnlocked}) {
    Iterable<LeadEntity> result = source;

    if (_query.trim().isNotEmpty) {
      final q = _query.toLowerCase();
      result = result.where((l) =>
          l.name.toLowerCase().contains(q) ||
          l.stream.toLowerCase().contains(q) ||
          l.subStream.toLowerCase().contains(q) ||
          l.preferredLocationCity.toLowerCase().contains(q) ||
          l.currentLocationCity.toLowerCase().contains(q));
    }

    if (_filters.streams.isNotEmpty) {
      result = result.where((l) => _filters.streams.contains(l.stream));
    }
    if (_filters.subStreams.isNotEmpty) {
      result = result.where((l) => _filters.subStreams.contains(l.subStream));
    }
    if (_filters.preferredLocations.isNotEmpty) {
      result = result.where((l) => _filters.preferredLocations.contains(l.preferredLocationCity));
    }
    if (isUnlocked && _filters.pickedDateRange != null) {
      final range = _filters.pickedDateRange!;
      result = result.where((l) {
        final d = l.pickedDate;
        if (d == null) return false;
        return !d.isBefore(range.start) && !d.isAfter(range.end.add(const Duration(days: 1)));
      });
    }

    final list = result.toList();

    if (_filters.sortByCost != null) {
      list.sort((a, b) => _filters.sortByCost == LeadSortOrder.highToLow
          ? b.costToPick.compareTo(a.costToPick)
          : a.costToPick.compareTo(b.costToPick));
    } else if (_filters.sortByBudget != null) {
      list.sort((a, b) => _filters.sortByBudget == LeadSortOrder.highToLow
          ? b.budget.compareTo(a.budget)
          : a.budget.compareTo(b.budget));
    }

    return list;
  }

  // ── Mock data ──────────────────────────────────────────────────────────

  List<LeadEntity> _mockLockedLeads() => const [
        LeadEntity(
          id: 'lead_1',
          name: 'Rahul Sharma',
          currentLocationCity: 'Pune',
          preferredLocationCity: 'Delhi',
          stream: 'Engineering',
          subStream: 'Computer Science',
          budget: 80000,
          costToPick: 500,
          isPicked: false,
        ),
        LeadEntity(
          id: 'lead_2',
          name: 'Priya Nair',
          currentLocationCity: 'Kochi',
          preferredLocationCity: 'Bengaluru',
          stream: 'Management',
          subStream: 'MBA',
          budget: 120000,
          costToPick: 750,
          isPicked: false,
        ),
        LeadEntity(
          id: 'lead_3',
          name: 'Arjun Mehta',
          currentLocationCity: 'Jaipur',
          preferredLocationCity: 'Mumbai',
          stream: 'Medical',
          subStream: 'MBBS',
          budget: 250000,
          costToPick: 1200,
          isPicked: false,
        ),
        LeadEntity(
          id: 'lead_4',
          name: 'Sneha Reddy',
          currentLocationCity: 'Hyderabad',
          preferredLocationCity: 'Hyderabad',
          stream: 'Engineering',
          subStream: 'Mechanical',
          budget: 65000,
          costToPick: 400,
          isPicked: false,
        ),
        LeadEntity(
          id: 'lead_5',
          name: 'Mohammed Ali',
          currentLocationCity: 'Lucknow',
          preferredLocationCity: 'Delhi',
          stream: 'Law',
          subStream: 'BA LLB',
          budget: 95000,
          costToPick: 600,
          isPicked: false,
        ),
        LeadEntity(
          id: 'lead_6',
          name: 'Ananya Iyer',
          currentLocationCity: 'Chennai',
          preferredLocationCity: 'Bengaluru',
          stream: 'Management',
          subStream: 'BBA',
          budget: 70000,
          costToPick: 450,
          isPicked: false,
        ),
      ];

  List<LeadEntity> _mockUnlockedLeads() => [
        LeadEntity(
          id: 'lead_u1',
          name: 'Vikram Singh',
          currentLocationCity: 'Chandigarh',
          preferredLocationCity: 'Delhi',
          stream: 'Engineering',
          subStream: 'Computer Science',
          budget: 90000,
          costToPick: 550,
          isPicked: true,
          phone: '+91 98765 43210',
          email: 'vikram@email.com',
          pickedDate: DateTime.now().subtract(const Duration(days: 3)),
          invoiceNumber: 'INV-L0901',
        ),
        LeadEntity(
          id: 'lead_u2',
          name: 'Divya Menon',
          currentLocationCity: 'Thiruvananthapuram',
          preferredLocationCity: 'Bengaluru',
          stream: 'Medical',
          subStream: 'BDS',
          budget: 180000,
          costToPick: 900,
          isPicked: true,
          phone: '+91 91234 56780',
          email: 'divya@email.com',
          pickedDate: DateTime.now().subtract(const Duration(days: 10)),
          invoiceNumber: 'INV-L0902',
        ),
      ];
}
