import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class NoteCategories {
  static const List<String> all = [
    'Personal',
    'Work',
    'Study',
    'Ideas',
    'Shopping',
    'Other',
  ];
}

enum NoteSortOption {
  recentlyUpdated('Recently Updated'),
  newestFirst('Newest First'),
  oldestFirst('Oldest First'),
  alphabetical('Alphabetical');

  final String label;
  const NoteSortOption(this.label);
}

class NoteColorOption {
  final String key;
  final String label;
  final Color? lightBackground;
  final Color? darkBackground;

  const NoteColorOption({
    required this.key,
    required this.label,
    this.lightBackground,
    this.darkBackground,
  });

  Color resolveBackground(DuoPalette palette) {
    if (key == 'default') return palette.surface;
    return palette.isDark
        ? (darkBackground ?? palette.surface)
        : (lightBackground ?? palette.surface);
  }
}

class NoteColors {
  static const List<NoteColorOption> options = [
    NoteColorOption(
      key: 'default',
      label: 'Default',
    ),
    NoteColorOption(
      key: 'sage',
      label: 'Sage',
      lightBackground: Color(0xFFEBF3EC),
      darkBackground: Color(0xFF213027),
    ),
    NoteColorOption(
      key: 'ivory',
      label: 'Sand',
      lightBackground: Color(0xFFF5EFE2),
      darkBackground: Color(0xFF2E2A21),
    ),
    NoteColorOption(
      key: 'mint',
      label: 'Mint',
      lightBackground: Color(0xFFE4F2EC),
      darkBackground: Color(0xFF1E2F29),
    ),
    NoteColorOption(
      key: 'gold',
      label: 'Amber',
      lightBackground: Color(0xFFF7F0DC),
      darkBackground: Color(0xFF312B1E),
    ),
    NoteColorOption(
      key: 'rose',
      label: 'Clay',
      lightBackground: Color(0xFFF7EAE8),
      darkBackground: Color(0xFF322322),
    ),
  ];

  static NoteColorOption byKey(String? key) {
    if (key == null || key.isEmpty) return options.first;
    return options.firstWhere(
      (c) => c.key == key,
      orElse: () => options.first,
    );
  }
}

class NoteChecklistItem {
  final int lineIndex;
  final String text;
  final bool isChecked;

  const NoteChecklistItem({
    required this.lineIndex,
    required this.text,
    required this.isChecked,
  });
}

class NoteModel {
  final int? id;
  final String title;
  final String content;
  final String category;
  final String color;
  final bool isPinned;
  final bool isFavorite;
  final bool isArchived;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  const NoteModel({
    this.id,
    required this.title,
    required this.content,
    this.category = 'Personal',
    this.color = 'default',
    this.isPinned = false,
    this.isFavorite = false,
    this.isArchived = false,
    this.isDeleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  String get displayTitle {
    final trimmed = title.trim();
    if (trimmed.isNotEmpty) return trimmed;
    final firstLine = content
        .split('\n')
        .map((l) => l.replaceFirst(RegExp(r'^- \[[ xX]\] '), '').trim())
        .firstWhere((l) => l.isNotEmpty, orElse: () => '');
    return firstLine.isNotEmpty ? firstLine : 'Untitled Note';
  }

  List<NoteChecklistItem> get checklistItems {
    final lines = content.split('\n');
    final items = <NoteChecklistItem>[];
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.startsWith('- [ ] ')) {
        items.add(NoteChecklistItem(
          lineIndex: i,
          text: line.substring(6),
          isChecked: false,
        ));
      } else if (line.startsWith('- [x] ') || line.startsWith('- [X] ')) {
        items.add(NoteChecklistItem(
          lineIndex: i,
          text: line.substring(6),
          isChecked: true,
        ));
      }
    }
    return items;
  }

  bool get hasChecklist => checklistItems.isNotEmpty;

  String toggleChecklistAt(int lineIndex) {
    final lines = content.split('\n');
    if (lineIndex < 0 || lineIndex >= lines.length) return content;
    final line = lines[lineIndex];
    if (line.startsWith('- [ ] ')) {
      lines[lineIndex] = '- [x] ${line.substring(6)}';
    } else if (line.startsWith('- [x] ') || line.startsWith('- [X] ')) {
      lines[lineIndex] = '- [ ] ${line.substring(6)}';
    }
    return lines.join('\n');
  }

  String get previewText {
    final lines = content
        .split('\n')
        .map((l) => l.replaceFirst(RegExp(r'^- \[[ xX]\] '), '').trim())
        .where((l) => l.isNotEmpty)
        .toList();
    return lines.join('\n');
  }

  NoteModel copyWith({
    int? id,
    String? title,
    String? content,
    String? category,
    String? color,
    bool? isPinned,
    bool? isFavorite,
    bool? isArchived,
    bool? isDeleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      color: color ?? this.color,
      isPinned: isPinned ?? this.isPinned,
      isFavorite: isFavorite ?? this.isFavorite,
      isArchived: isArchived ?? this.isArchived,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'content': content,
      'category': category,
      'color': color,
      'is_pinned': isPinned ? 1 : 0,
      'is_favorite': isFavorite ? 1 : 0,
      'is_archived': isArchived ? 1 : 0,
      'is_deleted': isDeleted ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map['id'] is int ? map['id'] as int : int.tryParse('${map['id']}'),
      title: map['title']?.toString() ?? '',
      content: map['content']?.toString() ?? '',
      category: map['category']?.toString().isNotEmpty == true
          ? map['category'].toString()
          : 'Personal',
      color: map['color']?.toString().isNotEmpty == true
          ? map['color'].toString()
          : 'default',
      isPinned: (map['is_pinned'] ?? 0) == 1,
      isFavorite: (map['is_favorite'] ?? 0) == 1,
      isArchived: (map['is_archived'] ?? 0) == 1,
      isDeleted: (map['is_deleted'] ?? 0) == 1,
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
