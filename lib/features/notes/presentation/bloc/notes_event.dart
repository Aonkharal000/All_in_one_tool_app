import 'package:equatable/equatable.dart';
import '../../data/models/note_model.dart';

abstract class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object?> get props => [];
}

/// 1. Notes ko database se fetch karne ke liye
class FetchNotes extends NotesEvent {
  const FetchNotes();
}

/// 2. Naya note save karne ke liye
class AddNote extends NotesEvent {
  final NoteModel note;
  const AddNote(this.note);

  @override
  List<Object?> get props => [note];
}

/// 3. Mojooda note ko update karne ke liye
class UpdateNote extends NotesEvent {
  final NoteModel note;
  const UpdateNote(this.note);

  @override
  List<Object?> get props => [note];
}

/// 4. Note ko delete karne ke liye (ID ke zariye)
class DeleteNote extends NotesEvent {
  final String id;
  const DeleteNote(this.id);

  @override
  List<Object?> get props => [id];
}

/// 5. Real-time search functionality ke liye
class SearchNotes extends NotesEvent {
  final String query;
  const SearchNotes(this.query);

  @override
  List<Object?> get props => [query]; // Props add karna zaroori hai refresh ke liye
}