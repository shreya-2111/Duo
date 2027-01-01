import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/note_model.dart';
import '../services/note_database_service.dart';
import '../widgets/note_card.dart';
import '../widgets/note_search_bar.dart';
import 'archived_notes_screen.dart';
import 'deleted_notes_screen.dart';
import 'note_editor_screen.dart';

class NotesScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const NotesScreen({super.key, this.onBack});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<NoteModel> _notes = [];
  bool _isLoading = true;
  bool _isGridView = true; // true = Box (grid), false = Lines (list)
  String _selectedCategory = 'All';
  bool _favoritesOnly = false;
  NoteSortOption _sortOption = NoteSortOption.recentlyUpdated;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    setState(() => _isLoading = true);
    final items = await NoteDatabaseService.getActiveNotes(
      query: _searchController.text,
      category: _selectedCategory,
      favoritesOnly: _favoritesOnly,
      sort: _sortOption,
    );
    if (mounted) {
      setState(() {
        _notes = items;
        _isLoading = false;
      });
    }
  }

  Future<void> _openEditor([NoteModel? note]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => NoteEditorScreen(existingNote: note),
      ),
    );
    if (changed == true) {
      await _loadNotes();
    }
  }

  Future<void> _toggleChecklist(NoteModel note, int lineIndex) async {
    final updatedContent = note.toggleChecklistAt(lineIndex);
    await NoteDatabaseService.updateNote(
      note.copyWith(content: updatedContent),
    );
    await _loadNotes();
  }

  Future<void> _confirmMoveToTrash(NoteModel note) async {
    final p = context.duoColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete Note?',
          style: DuoTypography.cardHeading.copyWith(color: p.textPrimary),
        ),
        content: Text(
          'Move “${note.displayTitle}” to Recently Deleted?',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await NoteDatabaseService.moveToTrash(note);
      await _loadNotes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Moved to Recently Deleted')),
        );
      }
    }
  }

  void _showFilterSheet() {
    final p = context.duoColors;
    String tempCategory = _selectedCategory;
    bool tempFav = _favoritesOnly;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.elevatedSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final categories = ['All', ...NoteCategories.all];
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.divider,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter Notes',
                        style: DuoTypography.sectionTitle.copyWith(
                          fontFamily: DuoTypography.displayFont,
                          color: p.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            tempCategory = 'All';
                            tempFav = false;
                          });
                        },
                        child: Text(
                          'Clear All',
                          style: TextStyle(
                            color: p.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: p.primary,
                    secondary: Icon(Icons.star_rounded, color: p.accent),
                    title: Text(
                      'Favorites Only',
                      style: DuoTypography.bodyMedium.copyWith(
                        color: p.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    value: tempFav,
                    onChanged: (val) => setSheetState(() => tempFav = val),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Category',
                    style: DuoTypography.secondaryLabelMedium.copyWith(
                      color: p.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((cat) {
                      final selected = tempCategory == cat;
                      return ChoiceChip(
                        selected: selected,
                        showCheckmark: false,
                        label: Text(cat),
                        labelStyle: DuoTypography.secondaryLabelMedium.copyWith(
                          color: selected
                              ? (p.isDark ? p.background : Colors.white)
                              : p.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        backgroundColor: p.surface,
                        selectedColor: p.primary,
                        side: BorderSide(
                          color: selected ? p.primary : p.divider,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        onSelected: (_) =>
                            setSheetState(() => tempCategory = cat),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.primary,
                        foregroundColor:
                            p.isDark ? p.background : Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        setState(() {
                          _selectedCategory = tempCategory;
                          _favoritesOnly = tempFav;
                        });
                        _loadNotes();
                      },
                      child: const Text(
                        'Apply Filters',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showSortSheet() {
    final p = context.duoColors;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.elevatedSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.divider,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Sort Notes',
                style: DuoTypography.sectionTitle.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  color: p.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ...NoteSortOption.values.map((option) {
                final selected = option == _sortOption;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected ? p.primary : p.textMuted,
                  ),
                  title: Text(
                    option.label,
                    style: DuoTypography.body.copyWith(
                      color: p.textPrimary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    setState(() => _sortOption = option);
                    _loadNotes();
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotesLayout(List<NoteModel> items, double width) {
    final bool twoColumns = _isGridView && width >= 300;
    if (!twoColumns) {
      return Column(
        children: items
            .map((note) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildCard(note, isSquareBox: false),
                ))
            .toList(),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: width >= 600 ? 3 : 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.0,
      ),
      itemBuilder: (context, index) =>
          _buildCard(items[index], isSquareBox: true),
    );
  }

  Widget _buildCard(NoteModel note, {required bool isSquareBox}) {
    return NoteCard(
      note: note,
      isSquareBox: isSquareBox,
      onTap: () => _openEditor(note),
      onToggleChecklist: (lineIdx) => _toggleChecklist(note, lineIdx),
      onTogglePin: () async {
        await NoteDatabaseService.togglePin(note);
        await _loadNotes();
      },
      onToggleFavorite: () async {
        await NoteDatabaseService.toggleFavorite(note);
        await _loadNotes();
      },
      onArchive: () async {
        await NoteDatabaseService.archiveNote(note);
        await _loadNotes();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Note archived')),
          );
        }
      },
      onDelete: () => _confirmMoveToTrash(note),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final pinned = _notes.where((n) => n.isPinned).toList();
    final others = _notes.where((n) => !n.isPinned).toList();
    final hasFilterChipActive = _selectedCategory != 'All' || _favoritesOnly;
    final hasActiveFilters =
        _searchController.text.isNotEmpty || hasFilterChipActive;

    return Scaffold(
      backgroundColor: p.background,
      floatingActionButton: FloatingActionButton(
        heroTag: 'notes_fab',
        onPressed: () => _openEditor(),
        backgroundColor: p.primary,
        foregroundColor: p.isDark ? p.background : Colors.white,
        elevation: 2,
        tooltip: 'New Note',
        child: const Icon(Icons.add_rounded, size: 26),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: p.primary,
          onRefresh: _loadNotes,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final gridWidth = constraints.maxWidth - 40;
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
                children: [
                  // Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (widget.onBack != null ||
                          Navigator.canPop(context)) ...[
                        Material(
                          color: p.surface,
                          shape: CircleBorder(
                            side: BorderSide(
                              color: p.divider.withValues(alpha: 0.9),
                            ),
                          ),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: widget.onBack ??
                                () => Navigator.of(context).maybePop(),
                            child: Tooltip(
                              message: 'Back',
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.arrow_back_rounded,
                                  size: 20,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Text(
                          'My Notes',
                          style: DuoTypography.pageTitle.copyWith(
                            fontFamily: DuoTypography.displayFont,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          _isGridView
                              ? Icons.view_agenda_outlined
                              : Icons.grid_view_rounded,
                          color: p.textPrimary,
                        ),
                        tooltip: _isGridView ? 'Lines view' : 'Box view',
                        onPressed: () {
                          setState(() => _isGridView = !_isGridView);
                        },
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.archive_outlined,
                          color: p.textPrimary,
                        ),
                        tooltip: 'Archived Notes',
                        onPressed: () async {
                          final changed = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ArchivedNotesScreen(),
                            ),
                          );
                          if (changed == true) _loadNotes();
                        },
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: p.textPrimary,
                        ),
                        tooltip: 'Recently Deleted',
                        onPressed: () async {
                          final changed = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DeletedNotesScreen(),
                            ),
                          );
                          if (changed == true) _loadNotes();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Search + Filter + Sort on the same line
                  NoteSearchBar(
                    controller: _searchController,
                    onChanged: (_) => _loadNotes(),
                    onClear: () {
                      _searchController.clear();
                      _loadNotes();
                    },
                    hasActiveFilter: hasFilterChipActive,
                    onFilterTap: _showFilterSheet,
                    currentSort: _sortOption,
                    onSortTap: _showSortSheet,
                  ),
                  const SizedBox(height: 20),

                  if (_isLoading)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: CircularProgressIndicator(color: p.primary),
                      ),
                    )
                  else if (_notes.isEmpty)
                    _buildEmptyState(p, hasActiveFilters)
                  else ...[
                    if (pinned.isNotEmpty) ...[
                      Text(
                        'Pinned Notes',
                        style: DuoTypography.secondaryLabelMedium.copyWith(
                          fontFamily: DuoTypography.displayFont,
                          color: p.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildNotesLayout(pinned, gridWidth),
                      const SizedBox(height: 12),
                    ],
                    if (others.isNotEmpty) ...[
                      Text(
                        'All Notes',
                        style: DuoTypography.secondaryLabelMedium.copyWith(
                          fontFamily: DuoTypography.displayFont,
                          color: p.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildNotesLayout(others, gridWidth),
                    ],
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(DuoPalette p, bool hasActiveFilters) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.divider),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: p.secondarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasActiveFilters
                  ? Icons.search_off_rounded
                  : Icons.sticky_note_2_outlined,
              size: 28,
              color: p.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            hasActiveFilters ? 'No matching notes' : 'No notes yet',
            style: DuoTypography.cardHeading.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: p.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasActiveFilters
                ? 'Try a different keyword or clear your filters.'
                : 'Capture ideas, checklists, and daily thoughts in one place.',
            textAlign: TextAlign.center,
            style: DuoTypography.secondaryLabel.copyWith(
              color: p.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          if (hasActiveFilters)
            OutlinedButton(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _selectedCategory = 'All';
                  _favoritesOnly = false;
                });
                _loadNotes();
              },
              child: const Text('Clear Filters'),
            )
          else
            ElevatedButton.icon(
              onPressed: () => _openEditor(),
              style: ElevatedButton.styleFrom(
                backgroundColor: p.primary,
                foregroundColor: p.isDark ? p.background : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Create Note'),
            ),
        ],
      ),
    );
  }
}
