import 'package:dartz/dartz.dart'; // Functional programming ke liye (Optional but recommended)
import '../../data/models/note_model.dart';
import '../repositories/notes_repository.dart';

class ManageNotesUseCases {
  final NotesRepository repository;

  ManageNotesUseCases(this.repository);

  /// 1. Fetch Notes
  /// Return type ko List ki jagah Future<Either<String, List<NoteModel>>>
  /// bhi kiya ja sakta hai agar aap properly failure handle karna chahein.
  Future<List<NoteModel>> executeFetch() async {
    try {
      final notes = await repository.getNotes();
      // Yahan aap sorting logic bhi daal sakte hain (e.g., latest notes first)
      notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return notes;
    } catch (e) {
      throw Exception("Usecase: Failed to fetch notes -> $e");
    }
  }

  /// 2. Add Note
  Future<void> executeAdd(NoteModel note) async {
    // Business Validation
    if (note.title.trim().isEmpty) {
      throw Exception("Note title cannot be empty");
    }

    // Aap yahan extra logic add kar sakte hain, jaise timestamp set karna
    return await repository.addNote(note);
  }

  /// 3. Update Note (Added)
  Future<void> executeUpdate(NoteModel note) async {
    return await repository.updateNote(note);
  }

  /// 4. Delete Note
  Future<void> executeDelete(String id) async {
    if (id.isEmpty) throw Exception("Invalid Note ID");
    return await repository.deleteNote(id);
  }
}