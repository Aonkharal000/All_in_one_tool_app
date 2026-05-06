import '../../data/models/note_model.dart';

abstract class NotesRepository {
  Future<List<NoteModel>> getNotes();
  Future<void> addNote(NoteModel note);
  Future<void> deleteNote(String id);
  Future<void> updateNote(NoteModel note);
}