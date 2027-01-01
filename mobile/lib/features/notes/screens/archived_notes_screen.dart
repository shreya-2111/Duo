import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../models/note_model.dart';
import '../services/note_database_service.dart';
import 'note_editor_screen.dart';

class ArchivedNotesScreen extends StatefulWidget {
  const ArchivedNotesScreen({super.key});

  @override
  State<ArchivedNotesScreen> createState() => _ArchivedNotesScreenState();
}

class _ArchivedNotesScreenState extends State<ArchivedNotesScreen> {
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
    final items = await NoteDatabaseService.getArchivedNotes();
    if (mounted) {
      setState(() {
        _notes = items;
        _loading = false;
      });
    }
  }

  Future<void> _restore(NoteModel note) async {
    await NoteDatabaseService.unarchiveNote(note);
    _changed = true;
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note restored to My Notes')),
      );
    }
  }

  Future<void> _moveToTrash(NoteModel note) async {
    await NoteDatabaseService.moveToTrash(note);
    _changed = true;
    await _load();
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
            'Archived Notes',
            style: DuoTypography.sectionTitle.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: p.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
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
                              Icons.archive_outlined,
                              size: 30,
                              color: p.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No archived notes',
                            style: DuoTypography.cardHeading.copyWith(
                              color: p.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Notes you archive will appear here safely.',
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
                      final bg = NoteColors.byKey(note.color).resolveBackground(p);
                      return Material(
                        color: bg,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          onTap: () async {
                            final updated = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    NoteEditorScreen(existingNote: note),
                              ),
                            );
                            if (updated == true) {
                              _changed = true;
                              _load();
                            }
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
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
                                        '${note.category} • ${DateFormat('d MMM yyyy').format(note.updatedAt)}',
                                        style: DuoTypography.secondaryLabel
                                            .copyWith(
                                          fontSize: 11,
                                          color: p.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.unarchive_outlined,
                                    color: p.primary,
                                  ),
                                  tooltip: 'Restore note',
                                  onPressed: () => _restore(note),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: p.expense,
                                  ),
                                  tooltip: 'Move to Trash',
                                  onPressed: () => _moveToTrash(note),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
