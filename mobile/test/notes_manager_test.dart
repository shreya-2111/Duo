import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:duo/core/theme/app_theme.dart';
import 'package:duo/features/navigation/screens/main_navigation_screen.dart';
import 'package:duo/features/notes/models/note_model.dart';
import 'package:duo/features/notes/screens/notes_screen.dart';
import 'package:duo/features/notes/services/note_database_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    NoteDatabaseService.clearInMemoryForTest();
  });

  group('NoteModel unit tests', () {
    test('toMap and fromMap preserve all fields', () {
      final now = DateTime(2027, 1, 1, 12, 30);
      final note = NoteModel(
        id: 7,
        title: 'Sprint Plan',
        content: 'Finish Notes module',
        category: 'Work',
        color: 'sage',
        isPinned: true,
        isFavorite: true,
        isArchived: false,
        isDeleted: false,
        createdAt: now,
        updatedAt: now,
      );

      final parsed = NoteModel.fromMap(note.toMap());
      expect(parsed.id, 7);
      expect(parsed.title, 'Sprint Plan');
      expect(parsed.category, 'Work');
      expect(parsed.color, 'sage');
      expect(parsed.isPinned, isTrue);
      expect(parsed.isFavorite, isTrue);
      expect(parsed.isArchived, isFalse);
      expect(parsed.isDeleted, isFalse);
    });

    test('displayTitle falls back to first content line or Untitled Note', () {
      final now = DateTime.now();
      final fromContent = NoteModel(
        title: '   ',
        content: '- [ ] Buy milk\n- [x] Bread',
        createdAt: now,
        updatedAt: now,
      );
      expect(fromContent.displayTitle, 'Buy milk');

      final empty = NoteModel(
        title: '',
        content: '',
        createdAt: now,
        updatedAt: now,
      );
      expect(empty.displayTitle, 'Untitled Note');
    });

    test('checklist parsing and toggling work accurately', () {
      final now = DateTime.now();
      final note = NoteModel(
        title: 'Groceries',
        content: '- [ ] Apples\n- [x] Coffee\nNote line',
        createdAt: now,
        updatedAt: now,
      );
      expect(note.hasChecklist, isTrue);
      expect(note.checklistItems.length, 2);
      expect(note.checklistItems[0].isChecked, isFalse);
      expect(note.checklistItems[1].isChecked, isTrue);

      final toggled = note.toggleChecklistAt(0);
      expect(toggled, '- [x] Apples\n- [x] Coffee\nNote line');
    });
  });

  group('NoteDatabaseService CRUD, search, filter, archive & trash', () {
    test('supports create, update, pin, favorite, archive, trash & restore', () async {
      final now = DateTime.now();
      final created = await NoteDatabaseService.createNote(
        NoteModel(
          title: 'Project Ideas',
          content: 'Build offline Notes manager',
          category: 'Ideas',
          createdAt: now,
          updatedAt: now,
        ),
      );
      expect(created.id, isNotNull);

      final pinned = await NoteDatabaseService.togglePin(created);
      expect(pinned.isPinned, isTrue);

      final fav = await NoteDatabaseService.toggleFavorite(pinned);
      expect(fav.isFavorite, isTrue);

      // Search & category filter
      final byQuery = await NoteDatabaseService.getActiveNotes(query: 'offline');
      expect(byQuery.length, 1);
      final byCat = await NoteDatabaseService.getActiveNotes(category: 'Ideas');
      expect(byCat.length, 1);
      final wrongCat = await NoteDatabaseService.getActiveNotes(category: 'Work');
      expect(wrongCat, isEmpty);

      // Archive and restore
      await NoteDatabaseService.archiveNote(fav);
      expect(await NoteDatabaseService.getActiveNotes(), isEmpty);
      final archived = await NoteDatabaseService.getArchivedNotes();
      expect(archived.length, 1);
      await NoteDatabaseService.unarchiveNote(archived.first);
      expect((await NoteDatabaseService.getActiveNotes()).length, 1);

      // Move to trash, restore, then permanent delete
      final active = (await NoteDatabaseService.getActiveNotes()).first;
      await NoteDatabaseService.moveToTrash(active);
      expect(await NoteDatabaseService.getActiveNotes(), isEmpty);
      final deleted = await NoteDatabaseService.getDeletedNotes();
      expect(deleted.length, 1);
      await NoteDatabaseService.restoreFromTrash(deleted.first);
      expect((await NoteDatabaseService.getActiveNotes()).length, 1);

      await NoteDatabaseService.deletePermanently(active.id!);
      expect(await NoteDatabaseService.getActiveNotes(), isEmpty);
      expect(await NoteDatabaseService.getDeletedNotes(), isEmpty);
    });

    test('alphabetical sorting orders notes A-Z', () async {
      final now = DateTime.now();
      await NoteDatabaseService.createNote(
        NoteModel(title: 'Zebra', content: 'z', createdAt: now, updatedAt: now),
      );
      await NoteDatabaseService.createNote(
        NoteModel(title: 'Alpha', content: 'a', createdAt: now, updatedAt: now),
      );

      final sorted = await NoteDatabaseService.getActiveNotes(
        sort: NoteSortOption.alphabetical,
      );
      expect(sorted.map((n) => n.title).toList(), ['Alpha', 'Zebra']);
    });
  });

  group('Notes UI & Navigation integration tests', () {
    testWidgets('MainNavigationScreen shows Home, Expenses, Tasks, Notes tabs',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MainNavigationScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Expenses'), findsOneWidget);
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Notes'), findsOneWidget);

      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();

      expect(find.text('My Notes'), findsOneWidget);
    });

    testWidgets('NotesScreen creates a note via editor and displays it',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: const NotesScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No notes yet'), findsOneWidget);

      // Tap FAB to open editor
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Meeting Notes');
      await tester.enterText(
        find.byType(TextField).last,
        'Review Q1 budget targets',
      );
      await tester.pumpAndSettle();

      // Navigate back (triggers auto-save)
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(find.text('Meeting Notes'), findsOneWidget);
      expect(find.text('Review Q1 budget targets'), findsOneWidget);
    });
  });
}
