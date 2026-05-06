import 'package:hive_flutter/hive_flutter.dart';
import '../models/note_model.dart';

// Interface (Abstract Class)
abstract class NotesLocalSource {
  Future<List<NoteModel>> getNotes();
  Future<void> saveNote(NoteModel note);
  Future<void> deleteNote(String id);
}

// Implementation
class NotesLocalSourceImpl implements NotesLocalSource {
  final Box<NoteModel> noteBox;

  // Constructor: Box injection container se aayega
  NotesLocalSourceImpl(this.noteBox);

  @override
  Future<List<NoteModel>> getNotes() async {
    try {
      final notes = noteBox.values.toList();
      // Sorting logic yahan ya usecase mein rakh sakte hain
      notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return notes;
    } catch (e) {
      throw Exception("Local Storage Error: $e");
    }
  }

  @override
  Future<void> saveNote(NoteModel note) async {
    try {
      await noteBox.put(note.id, note);
    } catch (e) {
      throw Exception("Save Error: $e");
    }
  }

  @override
  Future<void> deleteNote(String id) async {
    try {
      await noteBox.delete(id);
    } catch (e) {
      throw Exception("Delete Error: $e");
    }
  }
}