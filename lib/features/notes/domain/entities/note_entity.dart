import 'package:equatable/equatable.dart';

class NoteEntity extends Equatable {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final String? imageUrl;
  final bool isPinned;

  const NoteEntity({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.imageUrl,
    this.isPinned = false,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    content,
    createdAt,
    imageUrl,
    isPinned,
  ];
}