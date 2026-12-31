import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';

class TaskFilterState {
  final String priority; // All, HIGH, MEDIUM, LOW
  final String category; // All, General, Work, ...
  final String status;   // All, Pending, In Progress, Completed
  final DateTime? dueDate;

  const TaskFilterState({
    this.priority = 'All',
    this.category = 'All',
    this.status = 'All',
    this.dueDate,
  });

  int get activeCount {
    int count = 0;
    if (priority != 'All') count++;
    if (category != 'All') count++;
    if (status != 'All') count++;
    if (dueDate != null) count++;
    return count;
  }

  TaskFilterState copyWith({
    String? priority,
    String? category,
    String? status,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) {
    return TaskFilterState(
      priority: priority ?? this.priority,
      category: category ?? this.category,
      status: status ?? this.status,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
    );
  }
}

class TaskFilterBottomSheet extends StatefulWidget {
  final TaskFilterState initial;
  final List<String> categories;

  const TaskFilterBottomSheet({
    super.key,
    required this.initial,
    required this.categories,
  });

  @override
  State<TaskFilterBottomSheet> createState() => _TaskFilterBottomSheetState();
}

class _TaskFilterBottomSheetState extends State<TaskFilterBottomSheet> {
  late String _priority;
  late String _category;
  late String _status;
  DateTime? _dueDate;

  static const List<String> _priorities = ['All', 'HIGH', 'MEDIUM', 'LOW'];
  static const List<String> _statuses = ['All', 'Pending', 'In Progress', 'Completed'];

  @override
  void initState() {
    super.initState();
    _priority = widget.initial.priority;
    _category = widget.initial.category;
    _status = widget.initial.status;
    _dueDate = widget.initial.dueDate;
  }

  String _priorityLabel(String p) {
    if (p == 'All') return 'All';
    return p[0] + p.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final hasAny = _priority != 'All' ||
        _category != 'All' ||
        _status != 'All' ||
        _dueDate != null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Tasks',
                  style: DuoTypography.sectionTitle.copyWith(
                    fontFamily: DuoTypography.displayFont,
                  ),
                ),
                if (hasAny)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _priority = 'All';
                        _category = 'All';
                        _status = 'All';
                        _dueDate = null;
                      });
                    },
                    child: const Text('Clear All'),
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // Priority
            Text(
              'Priority',
              style: DuoTypography.secondaryLabelMedium.copyWith(
                fontFamily: DuoTypography.displayFont,
                color: DuoColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _priorities.map((p) {
                return _SheetFilterChip(
                  label: _priorityLabel(p),
                  selected: _priority == p,
                  onTap: () => setState(() => _priority = p),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Category
            Text(
              'Category',
              style: DuoTypography.secondaryLabelMedium.copyWith(
                fontFamily: DuoTypography.displayFont,
                color: DuoColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.categories.map((cat) {
                return _SheetFilterChip(
                  label: cat,
                  selected: _category == cat,
                  onTap: () => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Completion Status
            Text(
              'Completion Status',
              style: DuoTypography.secondaryLabelMedium.copyWith(
                fontFamily: DuoTypography.displayFont,
                color: DuoColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _statuses.map((s) {
                return _SheetFilterChip(
                  label: s,
                  selected: _status == s,
                  onTap: () => setState(() => _status = s),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Due Date
            Text(
              'Due Date',
              style: DuoTypography.secondaryLabelMedium.copyWith(
                fontFamily: DuoTypography.displayFont,
                color: DuoColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _dueDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null && mounted) {
                        setState(() => _dueDate = picked);
                      }
                    },
                    icon: const Icon(Icons.event_rounded, size: 18),
                    label: Text(
                      _dueDate == null
                          ? 'Select Due Date'
                          : DateFormat('dd MMM yyyy').format(_dueDate!),
                    ),
                  ),
                ),
                if (_dueDate != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => setState(() => _dueDate = null),
                    icon: const Icon(Icons.clear_rounded, color: DuoColors.expenseRed),
                    tooltip: 'Clear Due Date',
                  ),
                ],
              ],
            ),
            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    TaskFilterState(
                      priority: _priority,
                      category: _category,
                      status: _status,
                      dueDate: _dueDate,
                    ),
                  );
                },
                child: const Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SheetFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return FilterChip(
      selected: selected,
      label: Text(label),
      labelStyle: DuoTypography.secondaryLabelMedium.copyWith(
        fontFamily: DuoTypography.displayFont,
        color: selected
            ? (p.isDark ? p.background : Colors.white)
            : p.textPrimary,
      ),
      backgroundColor: p.background,
      selectedColor: p.primary,
      checkmarkColor: p.isDark ? p.background : Colors.white,
      side: BorderSide(
        color: selected ? p.primary : p.divider,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (_) => onTap(),
    );
  }
}
