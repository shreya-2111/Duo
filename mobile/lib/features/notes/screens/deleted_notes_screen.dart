import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../models/note_model.dart';
import '../services/note_database_service.dart';

class DeletedNotesScreen extends StatefulWidget {
  const DeletedNotesScreen({super.key});

  @override
  State<DeletedNotesScreen> createState() => _DeletedNotesScreenState();
}

class _DeletedNotesScreenState extends State<DeletedNotesScreen> {
  List<NoteModel> _notes = [];
  bool _loading = true;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await NoteDatabaseService.getDeletedNotes();
    if (mounted) {
      setState(() {
        _notes = items;
        _loading = false;
      });
    }
  }

  Future<void> _restore(NoteModel note) async {
    await NoteDatabaseService.restoreFromTrash(note);
    _changed = true;
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note restored')),
      );
    }
  }

  Future<void> _deletePermanently(NoteModel note) async {
    final p = context.duoColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete Forever?',
          style: DuoTypography.cardHeading.copyWith(color: p.textPrimary),
        ),
        content: Text(
          '“${note.displayTitle}” will be permanently deleted and cannot be recovered.',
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
            child: const Text('Delete Forever'),
          ),
        ],
      ),
    );
    if (confirmed == true && note.id != null) {
      await NoteDatabaseService.deletePermanently(note.id!);
      _changed = true;
      await _load();
    }
  }

  Future<void> _emptyTrash() async {
    final p = context.duoColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Empty Recently Deleted?',
          style: DuoTypography.cardHeading.copyWith(color: p.textPrimary),
        ),
        content: Text(
          'All ${_notes.length} deleted notes will be permanently removed.',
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
            child: const Text('Empty Trash'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await NoteDatabaseService.emptyTrash();
      _changed = true;
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        backgroundColor: p.background,
        appBar: AppBar(
          backgroundColor: p.background,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: p.textPrimary),
            onPressed: () => Navigator.of(context).pop(_changed),
          ),
          title: Text(
            'Recently Deleted',
            style: DuoTypography.sectionTitle.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: p.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            if (_notes.isNotEmpty)
              TextButton(
                onPressed: _emptyTrash,
                child: Text(
                  'Empty',
                  style: TextStyle(
                    color: p.expense,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        body: _loading
            ? Center(child: CircularProgressIndicator(color: p.primary))
            : _notes.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: p.secondarySurface,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 30,
                              color: p.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Trash is empty',
                            style: DuoTypography.cardHeading.copyWith(
                              color: p.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Deleted notes stay here until you restore or remove them.',
                            textAlign: TextAlign.center,
                            style: DuoTypography.secondaryLabel.copyWith(
                              color: p.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: _notes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final note = _notes[idx];
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: p.divider),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    note.displayTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: DuoTypography.cardHeading.copyWith(
                                      color: p.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (note.previewText.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      note.previewText,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: DuoTypography.secondaryLabel
                                          .copyWith(color: p.textSecondary),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  Text(
                                    'Deleted ${DateFormat('d MMM yyyy').format(note.updatedAt)}',
                                    style:
                                        DuoTypography.secondaryLabel.copyWith(
                                      fontSize: 11,
                                      color: p.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.restore_from_trash_rounded,
                                color: p.primary,
                              ),
                              tooltip: 'Restore note',
                              onPressed: () => _restore(note),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_forever_rounded,
                                color: p.expense,
                              ),
                              tooltip: 'Delete forever',
                              onPressed: () => _deletePermanently(note),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
