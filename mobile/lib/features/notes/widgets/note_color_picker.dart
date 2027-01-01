import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/note_model.dart';

class NoteColorPicker extends StatelessWidget {
  final String selectedColorKey;
  final ValueChanged<String> onSelected;

  const NoteColorPicker({
    super.key,
    required this.selectedColorKey,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;

    return Row(
      children: NoteColors.options.map((option) {
        final isSelected = option.key == selectedColorKey;
        final bg = option.resolveBackground(p);
        return Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Tooltip(
            message: option.label,
            child: InkWell(
              onTap: () => onSelected(option.key),
              borderRadius: BorderRadius.circular(18),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? p.primary : p.divider,
                    width: isSelected ? 2.2 : 1.2,
                  ),
                ),
                child: isSelected
                    ? Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: p.primary,
                      )
                    : null,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
