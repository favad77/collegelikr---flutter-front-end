import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum LeadSortOrder { highToLow, lowToHigh }

/// Filter/sort selection applied to a leads list. The filter icon badge shows
/// [activeFilterCount].
class LeadFilters extends Equatable {
  const LeadFilters({
    this.sortByCost,
    this.sortByBudget,
    this.streams = const [],
    this.subStreams = const [],
    this.preferredLocations = const [],
    this.pickedDateRange,
  });

  final LeadSortOrder? sortByCost;
  final LeadSortOrder? sortByBudget;
  final List<String> streams;
  final List<String> subStreams;
  final List<String> preferredLocations;
  final DateTimeRange? pickedDateRange;

  bool get isEmpty => activeFilterCount == 0;

  int get activeFilterCount {
    int count = 0;
    if (sortByCost != null) count++;
    if (sortByBudget != null) count++;
    count += streams.length;
    count += subStreams.length;
    count += preferredLocations.length;
    if (pickedDateRange != null) count++;
    return count;
  }

  LeadFilters copyWith({
    LeadSortOrder? sortByCost,
    LeadSortOrder? sortByBudget,
    List<String>? streams,
    List<String>? subStreams,
    List<String>? preferredLocations,
    DateTimeRange? pickedDateRange,
    bool clearSortByCost = false,
    bool clearSortByBudget = false,
    bool clearPickedDateRange = false,
  }) {
    return LeadFilters(
      sortByCost: clearSortByCost ? null : (sortByCost ?? this.sortByCost),
      sortByBudget: clearSortByBudget ? null : (sortByBudget ?? this.sortByBudget),
      streams: streams ?? this.streams,
      subStreams: subStreams ?? this.subStreams,
      preferredLocations: preferredLocations ?? this.preferredLocations,
      pickedDateRange: clearPickedDateRange ? null : (pickedDateRange ?? this.pickedDateRange),
    );
  }

  @override
  List<Object?> get props => [
        sortByCost,
        sortByBudget,
        streams,
        subStreams,
        preferredLocations,
        pickedDateRange,
      ];
}
