import 'package:flutter/material.dart';

import 'package:pocket_pal/application/state/huggingface_state.dart';
import 'package:pocket_pal/domain/enums/hf_enums.dart';

/// Swiss Minimalist filter chips for HuggingFace model tasks.
/// Text-only buttons that invert colors on select.
class HFFilterChips extends StatelessWidget {
  const HFFilterChips({
    super.key,
    required this.selectedTask,
    required this.onTaskSelected,
  });

  final HFModelTask? selectedTask;
  final void Function(HFModelTask?) onTaskSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // All filter
          _MinimalistChip(
            label: 'All',
            isSelected: selectedTask == null,
            onTap: () => onTaskSelected(null),
          ),
          const SizedBox(width: 8),
          // Task filters
          ...HFModelTask.values.map(
            (task) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _MinimalistChip(
                label: task.displayName,
                isSelected: selectedTask == task,
                onTap: () => onTaskSelected(task),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Swiss Minimalist chip: text-only, inverts on select.
class _MinimalistChip extends StatelessWidget {
  const _MinimalistChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          // Invert colors on select
          color: isSelected ? colorScheme.onSurface : Colors.transparent,
          border: Border.all(color: colorScheme.onSurface, width: 1),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: isSelected ? colorScheme.surface : colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// Size and RAM filter row.
class HFSizeRamFilters extends StatelessWidget {
  const HFSizeRamFilters({
    super.key,
    required this.sizeFilter,
    required this.ramFilter,
    required this.onSizeChanged,
    required this.onRamChanged,
  });

  final SizeFilter sizeFilter;
  final RamFilter ramFilter;
  final void Function(SizeFilter) onSizeChanged;
  final void Function(RamFilter) onRamChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Size filter dropdown
          Expanded(
            child: _MinimalistDropdown<SizeFilter>(
              label: 'Size',
              value: sizeFilter,
              items: SizeFilter.values,
              getDisplayName: (s) => s.displayName,
              onChanged: onSizeChanged,
            ),
          ),
          const SizedBox(width: 16),
          // RAM filter dropdown
          Expanded(
            child: _MinimalistDropdown<RamFilter>(
              label: 'RAM',
              value: ramFilter,
              items: RamFilter.values,
              getDisplayName: (r) => r.displayName,
              onChanged: onRamChanged,
            ),
          ),
        ],
      ),
    );
  }
}

/// Swiss Minimalist dropdown with 1px border.
class _MinimalistDropdown<T> extends StatelessWidget {
  const _MinimalistDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.getDisplayName,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final String Function(T) getDisplayName;
  final void Function(T) onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outline, width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          style: theme.textTheme.bodyMedium,
          items: items.map((item) {
            return DropdownMenuItem<T>(
              value: item,
              child: Text(getDisplayName(item)),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

/// Sort dropdown for HuggingFace models.
class HFSortDropdown extends StatelessWidget {
  const HFSortDropdown({
    super.key,
    required this.sortOrder,
    required this.onSortChanged,
  });

  final HFSortOrder sortOrder;
  final void Function(HFSortOrder) onSortChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DropdownButton<HFSortOrder>(
      value: sortOrder,
      underline: const SizedBox(),
      style: theme.textTheme.bodyMedium,
      items: HFSortOrder.values.map((order) {
        return DropdownMenuItem<HFSortOrder>(
          value: order,
          child: Text(order.displayName),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          onSortChanged(value);
        }
      },
    );
  }
}
