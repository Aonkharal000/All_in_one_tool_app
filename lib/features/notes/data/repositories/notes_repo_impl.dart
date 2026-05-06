import 'package:hive/hive.dart';
import '../../domain/repositories/notes_repository.dart';
import '../models/note_model.dart';

class NotesRepoImpl implements NotesRepository {
  final Box<NoteModel> noteBox;

  NotesRepoImpl(this.noteBox);

  @override
  Future<List<NoteModel>> getNotes() async {
    try {
      // Direct box se notes list nikalna
      return noteBox.values.toList();
    } catch (e) {
      throw Exception("Notes load nahi ho sakay: $e");
    }
  }

  @override
  Future<void> addNote(NoteModel note) async {
    try {
      // ID ko key bana kar save karna
      await noteBox.put(note.id, note);
    } catch (e) {
      throw Exception("Note save error: $e");
    }
  }

  @override
  Future<void> updateNote(NoteModel note) async {
    try {
      // Existing ID par data overwrite karna
      await noteBox.put(note.id, note);
    } catch (e) {
      throw Exception("Note update error: $e");
    }
  }

  @override
  Future<void> deleteNote(String id) async {
    try {
      await noteBox.delete(id);
    } catch (e) {
      throw Exception("Note delete error: $e");
    }
  }
}