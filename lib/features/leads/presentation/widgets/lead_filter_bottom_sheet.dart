import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../domain/entities/lead_filters.dart';

/// Stream → sub-stream options used by the filter sheet. Sub-streams shown
/// depend on which streams are selected.
const Map<String, List<String>> kStreamSubStreams = {
  'Engineering': ['Computer Science', 'Mechanical', 'Civil', 'Electronics'],
  'Management': ['MBA', 'BBA', 'BCA'],
  'Medical': ['MBBS', 'BDS', 'BSc Nursing'],
  'Law': ['BA LLB', 'LLM'],
};

const List<String> kLocationOptions = [
  'Delhi',
  'Mumbai',
  'Bengaluru',
  'Hyderabad',
  'Pune',
  'Chennai',
];

/// Shows the leads filter sheet. [showPickedDateRange] is true only for the
/// Unlocked tab. Returns via [onApply]/[onReset].
Future<void> showLeadFilterBottomSheet(
  BuildContext context, {
  required LeadFilters current,
  required bool showPickedDateRange,
  required ValueChanged<LeadFilters> onApply,
  required VoidCallback onReset,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _LeadFilterSheet(
      current: current,
      showPickedDateRange: showPickedDateRange,
      onApply: onApply,
      onReset: onReset,
    ),
  );
}

class _LeadFilterSheet extends StatefulWidget {
  const _LeadFilterSheet({
    required this.current,
    required this.showPickedDateRange,
    required this.onApply,
    required this.onReset,
  });

  final LeadFilters current;
  final bool showPickedDateRange;
  final ValueChanged<LeadFilters> onApply;
  final VoidCallback onReset;

  @override
  State<_LeadFilterSheet> createState() => _LeadFilterSheetState();
}

class _LeadFilterSheetState extends State<_LeadFilterSheet> {
  late LeadSortOrder? _sortByCost;
  late LeadSortOrder? _sortByBudget;
  late List<String> _streams;
  late List<String> _subStreams;
  late List<String> _locations;
  DateTimeRange? _pickedDateRange;

  @override
  void initState() {
    super.initState();
    _sortByCost = widget.current.sortByCost;
    _sortByBudget = widget.current.sortByBudget;
    _streams = List.of(widget.current.streams);
    _subStreams = List.of(widget.current.subStreams);
    _locations = List.of(widget.current.preferredLocations);
    _pickedDateRange = widget.current.pickedDateRange;
  }

  List<String> get _availableSubStreams {
    final streams = _streams.isEmpty ? kStreamSubStreams.keys.toList() : _streams;
    return [
      for (final s in streams) ...?kStreamSubStreams[s],
    ];
  }

  void _apply() {
    // Drop any selected sub-streams no longer valid for the chosen streams.
    final valid = _availableSubStreams.toSet();
    final cleaned = _subStreams.where(valid.contains).toList();
    widget.onApply(LeadFilters(
      sortByCost: _sortByCost,
      sortByBudget: _sortByBudget,
      streams: _streams,
      subStreams: cleaned,
      preferredLocations: _locations,
      pickedDateRange: _pickedDateRange,
    ));
    Navigator.of(context).pop();
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      initialDateRange: _pickedDateRange,
    );
    if (range != null) setState(() => _pickedDateRange = range);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.coolOffWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Filters', style: AppTextStyles.header.copyWith(fontSize: 18)),
                    TextButton(
                      onPressed: () {
                        widget.onReset();
                        Navigator.of(context).pop();
                      },
                      child: Text('Reset', style: AppTextStyles.linkText.copyWith(color: AppColors.darkOrange)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  children: [
                    _sortSection(
                      'Sort by Lead Cost',
                      _sortByCost,
                      (v) => setState(() => _sortByCost = v),
                    ),
                    const SizedBox(height: 16),
                    _sortSection(
                      'Sort by Budget',
                      _sortByBudget,
                      (v) => setState(() => _sortByBudget = v),
                    ),
                    const SizedBox(height: 16),
                    _chipSection(
                      'Stream',
                      kStreamSubStreams.keys.toList(),
                      _streams,
                      (s) => setState(() {
                        if (_streams.contains(s)) {
                          _streams.remove(s);
                        } else {
                          _streams.add(s);
                        }
                      }),
                    ),
                    const SizedBox(height: 16),
                    _chipSection(
                      'Sub-stream',
                      _availableSubStreams,
                      _subStreams,
                      (s) => setState(() {
                        if (_subStreams.contains(s)) {
                          _subStreams.remove(s);
                        } else {
                          _subStreams.add(s);
                        }
                      }),
                    ),
                    const SizedBox(height: 16),
                    _chipSection(
                      'Preferred Location',
                      kLocationOptions,
                      _locations,
                      (s) => setState(() {
                        if (_locations.contains(s)) {
                          _locations.remove(s);
                        } else {
                          _locations.add(s);
                        }
                      }),
                    ),
                    if (widget.showPickedDateRange) ...[
                      const SizedBox(height: 16),
                      Text('Picked Date Range', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _pickDateRange,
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
                              Expanded(
                                child: Text(
                                  _pickedDateRange == null
                                      ? 'Select date range'
                                      : '${AppFormatters.date(_pickedDateRange!.start)} - ${AppFormatters.date(_pickedDateRange!.end)}',
                                  style: _pickedDateRange == null ? AppTextStyles.inputPlaceholder : AppTextStyles.inputText,
                                ),
                              ),
                              if (_pickedDateRange != null)
                                InkWell(
                                  onTap: () => setState(() => _pickedDateRange = null),
                                  child: SvgPicture.asset(
                                    'assets/icons/figma/xmark.svg',
                                    width: 18,
                                    height: 18,
                                    colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: AppPrimaryButton(label: 'Apply Filters', onPressed: _apply),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sortSection(String title, LeadSortOrder? value, ValueChanged<LeadSortOrder?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.label),
        const SizedBox(height: 8),
        Row(
          children: [
            _sortChip('High to Low', value == LeadSortOrder.highToLow,
                () => onChanged(value == LeadSortOrder.highToLow ? null : LeadSortOrder.highToLow)),
            const SizedBox(width: 8),
            _sortChip('Low to High', value == LeadSortOrder.lowToHigh,
                () => onChanged(value == LeadSortOrder.lowToHigh ? null : LeadSortOrder.lowToHigh)),
          ],
        ),
      ],
    );
  }

  Widget _sortChip(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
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

  Widget _chipSection(String title, List<String> options, List<String> selected, ValueChanged<String> onToggle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((opt) {
            final isSelected = selected.contains(opt);
            return InkWell(
              onTap: () => onToggle(opt),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.navyBlue.withValues(alpha: 0.1) : AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isSelected ? AppColors.navyBlue : AppColors.outlineGrey),
                ),
                child: Text(
                  opt,
                  style: AppTextStyles.caption.copyWith(
                    color: isSelected ? AppColors.navyBlue : AppColors.darkGrey,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
