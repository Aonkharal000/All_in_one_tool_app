import 'package:hive/hive.dart';

// Is line ke liye terminal mein 'dart run build_runner build' chalana zaroori hai
part 'note_model.g.dart';

@HiveType(typeId: 0)
class NoteModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  final String? imageUrl;

  @HiveField(5)
  final bool isPinned;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.imageUrl,
    this.isPinned = false,
  });

  // --- COPYWITH METHOD ---
  // Iska faida ye hai ke aap existing note ki properties change karke naya object bana sakte hain
  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    String? imageUrl,
    bool? isPinned,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      imageUrl: imageUrl ?? this.imageUrl,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  // --- JSON MAPPING (Optional but recommended) ---
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'imageUrl': imageUrl,
      'isPinned': isPinned,
    };
  }

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      imageUrl: json['imageUrl'],
      isPinned: json['isPinned'] ?? false,
    );
  }
}