import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../models/note_model.dart';
import '../services/note_database_service.dart';

class NoteEditorScreen extends StatefulWidget {
  final NoteModel? existingNote;

  const NoteEditorScreen({super.key, this.existingNote});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _bodyController;
  late TextEditingController _newChecklistController;

  NoteModel? _savedNote;
  late String _category;
  late bool _isPinned;
  late bool _isFavorite;
  late DateTime _createdAt;
  late DateTime _updatedAt;

  final List<_EditableChecklistRow> _checklistRows = [];
  bool _showChecklistInput = false;
  String _saveStatus = 'Ready';
  Timer? _debounce;
  bool _isSaving = false;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _savedNote = widget.existingNote;
    final note = widget.existingNote;

    _titleController = TextEditingController(text: note?.title ?? '');
    _newChecklistController = TextEditingController();

    _category = note?.category ?? 'Personal';
    _isPinned = note?.isPinned ?? false;
    _isFavorite = note?.isFavorite ?? false;
    _createdAt = note?.createdAt ?? DateTime.now();
    _updatedAt = note?.updatedAt ?? DateTime.now();

    final bodyLines = <String>[];
    if (note != null && note.content.isNotEmpty) {
      for (final line in note.content.split('\n')) {
        if (line.startsWith('- [ ] ')) {
          _checklistRows.add(_EditableChecklistRow(
            text: line.substring(6),
            isChecked: false,
          ));
        } else if (line.startsWith('- [x] ') || line.startsWith('- [X] ')) {
          _checklistRows.add(_EditableChecklistRow(
            text: line.substring(6),
            isChecked: true,
          ));
        } else {
          bodyLines.add(line);
        }
      }
    }
    _bodyController = TextEditingController(text: bodyLines.join('\n'));
    if (_checklistRows.isNotEmpty) {
      _showChecklistInput = true;
    }
    _saveStatus = note != null ? 'Saved' : 'New note';
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _titleController.dispose();
    _bodyController.dispose();
    _newChecklistController.dispose();
    for (final row in _checklistRows) {
      row.controller.dispose();
    }
    super.dispose();
  }

  String _composeContent() {
    final parts = <String>[];
    for (final row in _checklistRows) {
      final text = row.controller.text.trim();
      if (text.isNotEmpty) {
        parts.add('${row.isChecked ? '- [x]' : '- [ ]'} $text');
      }
    }
    final body = _bodyController.text.trimRight();
    if (body.isNotEmpty) {
      parts.add(body);
    }
    return parts.join('\n');
  }

  bool get _hasContent {
    return _titleController.text.trim().isNotEmpty ||
        _composeContent().trim().isNotEmpty;
  }

  void _scheduleAutoSave() {
    if (_isClosing) return;
    setState(() => _saveStatus = 'Editing...');
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 550), () {
      _persistNow();
    });
  }

  Future<bool> _persistNow() async {
    if (_isSaving || !_hasContent) {
      if (!_hasContent && mounted) {
        setState(() => _saveStatus = 'Empty');
      }
      return false;
    }
    _isSaving = true;
    if (mounted) setState(() => _saveStatus = 'Saving...');

    try {
      final content = _composeContent();
      final title = _titleController.text.trim();
      final model = NoteModel(
        id: _savedNote?.id,
        title: title,
        content: content,
        category: _category,
        color: 'default',
        isPinned: _isPinned,
        isFavorite: _isFavorite,
        isArchived: _savedNote?.isArchived ?? false,
        isDeleted: _savedNote?.isDeleted ?? false,
        createdAt: _createdAt,
        updatedAt: DateTime.now(),
      );

      final persisted = _savedNote?.id == null
          ? await NoteDatabaseService.createNote(model)
          : await NoteDatabaseService.updateNote(model);

      _savedNote = persisted;
      _updatedAt = persisted.updatedAt;
      if (mounted) {
        setState(() => _saveStatus = 'Saved');
      }
      return true;
    } catch (_) {
      if (mounted) {
        setState(() => _saveStatus = 'Save failed');
      }
      return false;
    } finally {
      _isSaving = false;
    }
  }

  Future<void> _handleExplicitSave() async {
    _debounce?.cancel();
    if (!_hasContent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a title or note content first.')),
      );
      return;
    }
    final ok = await _persistNow();
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _handleBack() async {
    if (_isClosing) return;
    _isClosing = true;
    _debounce?.cancel();
    if (_hasContent) {
      await _persistNow();
    }
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  void _addChecklistItem() {
    final text = _newChecklistController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _checklistRows.add(_EditableChecklistRow(text: text, isChecked: false));
      _newChecklistController.clear();
    });
    _scheduleAutoSave();
  }

  Future<void> _archiveAndClose() async {
    _debounce?.cancel();
    await _persistNow();
    if (_savedNote != null) {
      await NoteDatabaseService.archiveNote(_savedNote!);
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _confirmAndDelete() async {
    final p = context.duoColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Move to Recently Deleted?',
          style: DuoTypography.cardHeading.copyWith(color: p.textPrimary),
        ),
        content: Text(
          'You can restore this note later from Recently Deleted.',
          style: DuoTypography.body.copyWith(color: p.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel', style: TextStyle(color: p.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: p.expense,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Move to Trash'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _debounce?.cancel();
      if (_savedNote?.id != null) {
        await NoteDatabaseService.moveToTrash(_savedNote!);
      }
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final formattedCreated = DateFormat('d MMM yyyy, h:mm a').format(_createdAt);
    final formattedUpdated = DateFormat('d MMM yyyy, h:mm a').format(_updatedAt);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _handleBack();
      },
      child: Scaffold(
        backgroundColor: p.background,
        appBar: AppBar(
          backgroundColor: p.background,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: p.textPrimary),
            onPressed: _handleBack,
            tooltip: 'Back',
          ),
          titleSpacing: 0,
          title: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: p.secondarySurface.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _saveStatus,
              style: DuoTypography.secondaryLabel.copyWith(
                fontFamily: DuoTypography.displayFont,
                color: p.primary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                color: _isPinned ? p.primary : p.textSecondary,
              ),
              tooltip: _isPinned ? 'Unpin' : 'Pin note',
              onPressed: () {
                setState(() => _isPinned = !_isPinned);
                _scheduleAutoSave();
              },
            ),
            IconButton(
              icon: Icon(
                Icons.check_box_outlined,
                color: _showChecklistInput ? p.primary : p.textSecondary,
              ),
              tooltip: 'Add checklist',
              onPressed: () {
                setState(() => _showChecklistInput = !_showChecklistInput);
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: TextButton(
                onPressed: _handleExplicitSave,
                style: TextButton.styleFrom(
                  backgroundColor: p.primary,
                  foregroundColor: p.isDark ? p.background : Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Save',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: p.textPrimary),
              color: p.elevatedSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              onSelected: (value) {
                if (value == 'archive') _archiveAndClose();
                if (value == 'delete') _confirmAndDelete();
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'archive',
                  child: Row(
                    children: [
                      Icon(Icons.archive_outlined, size: 18, color: p.textPrimary),
                      const SizedBox(width: 10),
                      const Text('Archive note'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 18, color: p.expense),
                      const SizedBox(width: 10),
                      Text('Move to Trash', style: TextStyle(color: p.expense)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    // Title Input
                    TextField(
                      controller: _titleController,
                      onChanged: (_) => _scheduleAutoSave(),
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: null,
                      style: DuoTypography.pageTitle.copyWith(
                        fontFamily: DuoTypography.displayFont,
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Note title',
                        hintStyle: DuoTypography.pageTitle.copyWith(
                          fontFamily: DuoTypography.displayFont,
                          fontSize: 23,
                          fontWeight: FontWeight.w600,
                          color: p.textMuted,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Category Dropdown + Favorite aligned on one line
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: p.divider),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _category,
                                isExpanded: true,
                                dropdownColor: p.elevatedSurface,
                                icon: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: p.textSecondary,
                                ),
                                style: DuoTypography.bodyMedium.copyWith(
                                  fontFamily: DuoTypography.displayFont,
                                  color: p.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                                items: NoteCategories.all.map((cat) {
                                  return DropdownMenuItem<String>(
                                    value: cat,
                                    child: Text(cat),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _category = val);
                                    _scheduleAutoSave();
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Material(
                          color: _isFavorite ? p.secondarySurface : p.surface,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () {
                              setState(() => _isFavorite = !_isFavorite);
                              _scheduleAutoSave();
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              height: 42,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _isFavorite
                                      ? p.accent.withValues(alpha: 0.6)
                                      : p.divider,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _isFavorite
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 18,
                                    color: _isFavorite
                                        ? p.accent
                                        : p.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Favorite',
                                    style: DuoTypography.secondaryLabelMedium
                                        .copyWith(
                                      fontFamily: DuoTypography.displayFont,
                                      color: _isFavorite
                                          ? p.textPrimary
                                          : p.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Divider(color: p.divider, height: 1),
                    const SizedBox(height: 14),

                    // Interactive Checklist Section
                    if (_showChecklistInput || _checklistRows.isNotEmpty) ...[
                      ...List.generate(_checklistRows.length, (i) {
                        final row = _checklistRows[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              Checkbox(
                                value: row.isChecked,
                                activeColor: p.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                onChanged: (val) {
                                  setState(() => row.isChecked = val ?? false);
                                  _scheduleAutoSave();
                                },
                              ),
                              Expanded(
                                child: TextField(
                                  controller: row.controller,
                                  onChanged: (_) => _scheduleAutoSave(),
                                  style: DuoTypography.body.copyWith(
                                    color: row.isChecked
                                        ? p.textMuted
                                        : p.textPrimary,
                                    decoration: row.isChecked
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    filled: false,
                                    isDense: true,
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 6),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: p.textMuted,
                                ),
                                onPressed: () {
                                  setState(() {
                                    final removed = _checklistRows.removeAt(i);
                                    removed.controller.dispose();
                                  });
                                  _scheduleAutoSave();
                                },
                              ),
                            ],
                          ),
                        );
                      }),
                      if (_showChecklistInput)
                        Row(
                          children: [
                            const SizedBox(width: 10),
                            Icon(
                              Icons.add_box_outlined,
                              size: 20,
                              color: p.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _newChecklistController,
                                onSubmitted: (_) => _addChecklistItem(),
                                textInputAction: TextInputAction.done,
                                style: DuoTypography.body
                                    .copyWith(color: p.textPrimary),
                                decoration: InputDecoration(
                                  hintText: 'Add checklist item...',
                                  hintStyle: DuoTypography.body
                                      .copyWith(color: p.textMuted),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  isDense: true,
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _addChecklistItem,
                              child: Text(
                                'Add',
                                style: TextStyle(
                                  color: p.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 12),
                    ],

                    // Main Content Editor inside clean surface card matching app style
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: p.divider),
                        boxShadow: p.subtleShadow,
                      ),
                      child: TextField(
                        controller: _bodyController,
                        onChanged: (_) => _scheduleAutoSave(),
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: null,
                        minLines: 10,
                        style: DuoTypography.body.copyWith(
                          fontFamily: DuoTypography.bodyFont,
                          fontSize: 15.5,
                          height: 1.6,
                          color: p.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Start writing your thoughts...',
                          hintStyle: DuoTypography.body.copyWith(
                            fontSize: 15.5,
                            color: p.textMuted,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Timestamps Footer
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: p.divider)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Created $formattedCreated',
                        overflow: TextOverflow.ellipsis,
                        style: DuoTypography.secondaryLabel.copyWith(
                          fontSize: 11,
                          color: p.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        'Edited $formattedUpdated',
                        overflow: TextOverflow.ellipsis,
                        style: DuoTypography.secondaryLabel.copyWith(
                          fontSize: 11,
                          color: p.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditableChecklistRow {
  final TextEditingController controller;
  bool isChecked;

  _EditableChecklistRow({required String text, required this.isChecked})
      : controller = TextEditingController(text: text);
}
