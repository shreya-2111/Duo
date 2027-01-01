import 'package:flutter/foundation.dart';
import '../../../core/storage/local_db.dart';
import '../models/note_model.dart';

class NoteDatabaseService {
  static final List<NoteModel> _inMemoryNotes = [];
  static int _inMemoryNextId = 1;

  @visibleForTesting
  static void clearInMemoryForTest() {
    _inMemoryNotes.clear();
    _inMemoryNextId = 1;
  }

  static Future<List<NoteModel>> getActiveNotes({
    String? query,
    String? category,
    bool favoritesOnly = false,
    NoteSortOption sort = NoteSortOption.recentlyUpdated,
  }) async {
    try {
      final db = await DuoLocalDb.database;
      List<NoteModel> notes;
      if (db == null) {
        notes = _inMemoryNotes
            .where((n) => !n.isArchived && !n.isDeleted)
            .toList();
      } else {
        final rows = await db.query(
          'notes',
          where: 'is_archived = ? AND is_deleted = ?',
          whereArgs: [0, 0],
        );
        notes = rows.map(NoteModel.fromMap).toList();
      }

      if (category != null && category.isNotEmpty && category != 'All') {
        notes = notes.where((n) => n.category == category).toList();
      }

      if (favoritesOnly) {
        notes = notes.where((n) => n.isFavorite).toList();
      }

      final q = query?.trim().toLowerCase() ?? '';
      if (q.isNotEmpty) {
        notes = notes.where((n) {
          return n.title.toLowerCase().contains(q) ||
              n.content.toLowerCase().contains(q) ||
              n.category.toLowerCase().contains(q);
        }).toList();
      }

      notes.sort((a, b) => _compareNotes(a, b, sort));
      return notes;
    } catch (e) {
      debugPrint('getActiveNotes error: $e');
      return [];
    }
  }

  static int _compareNotes(NoteModel a, NoteModel b, NoteSortOption sort) {
    switch (sort) {
      case NoteSortOption.recentlyUpdated:
        return b.updatedAt.compareTo(a.updatedAt);
      case NoteSortOption.newestFirst:
        return b.createdAt.compareTo(a.createdAt);
      case NoteSortOption.oldestFirst:
        return a.createdAt.compareTo(b.createdAt);
      case NoteSortOption.alphabetical:
        return a.displayTitle.toLowerCase().compareTo(
              b.displayTitle.toLowerCase(),
            );
    }
  }

  static Future<List<NoteModel>> getArchivedNotes() async {
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        final list = _inMemoryNotes
            .where((n) => n.isArchived && !n.isDeleted)
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        return list;
      }
      final rows = await db.query(
        'notes',
        where: 'is_archived = ? AND is_deleted = ?',
        whereArgs: [1, 0],
        orderBy: 'updated_at DESC',
      );
      return rows.map(NoteModel.fromMap).toList();
    } catch (e) {
      debugPrint('getArchivedNotes error: $e');
      return [];
    }
  }

  static Future<List<NoteModel>> getDeletedNotes() async {
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        final list = _inMemoryNotes.where((n) => n.isDeleted).toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        return list;
      }
      final rows = await db.query(
        'notes',
        where: 'is_deleted = ?',
        whereArgs: [1],
        orderBy: 'updated_at DESC',
      );
      return rows.map(NoteModel.fromMap).toList();
    } catch (e) {
      debugPrint('getDeletedNotes error: $e');
      return [];
    }
  }

  static Future<NoteModel> createNote(NoteModel note) async {
    final now = DateTime.now();
    final toInsert = note.copyWith(
      createdAt: note.createdAt,
      updatedAt: now,
    );
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        final created = toInsert.copyWith(id: _inMemoryNextId++);
        _inMemoryNotes.insert(0, created);
        return created;
      }
      final map = toInsert.toMap()..remove('id');
      final insertedId = await db.insert('notes', map);
      return toInsert.copyWith(id: insertedId);
    } catch (e) {
      debugPrint('createNote error: $e');
      rethrow;
    }
  }

  static Future<NoteModel> updateNote(NoteModel note) async {
    if (note.id == null) {
      return createNote(note);
    }
    final updated = note.copyWith(updatedAt: DateTime.now());
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        final idx = _inMemoryNotes.indexWhere((n) => n.id == updated.id);
        if (idx != -1) {
          _inMemoryNotes[idx] = updated;
        }
        return updated;
      }
      await db.update(
        'notes',
        updated.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
      return updated;
    } catch (e) {
      debugPrint('updateNote error: $e');
      rethrow;
    }
  }

  static Future<NoteModel> togglePin(NoteModel note) {
    return updateNote(note.copyWith(isPinned: !note.isPinned));
  }

  static Future<NoteModel> toggleFavorite(NoteModel note) {
    return updateNote(note.copyWith(isFavorite: !note.isFavorite));
  }

  static Future<void> archiveNote(NoteModel note) async {
    await updateNote(
      note.copyWith(isArchived: true, isPinned: false, isDeleted: false),
    );
  }

  static Future<void> unarchiveNote(NoteModel note) async {
    await updateNote(note.copyWith(isArchived: false, isDeleted: false));
  }

  static Future<void> moveToTrash(NoteModel note) async {
    await updateNote(
      note.copyWith(isDeleted: true, isPinned: false, isArchived: false),
    );
  }

  static Future<void> restoreFromTrash(NoteModel note) async {
    await updateNote(note.copyWith(isDeleted: false));
  }

  static Future<void> deletePermanently(int id) async {
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        _inMemoryNotes.removeWhere((n) => n.id == id);
        return;
      }
      await db.delete('notes', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      debugPrint('deletePermanently error: $e');
      rethrow;
    }
  }

  static Future<void> emptyTrash() async {
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        _inMemoryNotes.removeWhere((n) => n.isDeleted);
        return;
      }
      await db.delete('notes', where: 'is_deleted = ?', whereArgs: [1]);
    } catch (e) {
      debugPrint('emptyTrash error: $e');
      rethrow;
    }
  }
}
