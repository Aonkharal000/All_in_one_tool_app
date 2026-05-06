import 'package:flutter_bloc/flutter_bloc.dart';
import 'notes_event.dart';
import 'notes_state.dart';
import '../../domain/usecases/manage_notes_usecases.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  final ManageNotesUseCases useCases;

  NotesBloc(this.useCases) : super(NotesInitial()) {

    // 1. Fetch Notes Logic
    on<FetchNotes>((event, emit) async {
      emit(NotesLoading());
      try {
        final notes = await useCases.executeFetch();
        emit(NotesLoaded(notes));
      } catch (e) {
        emit(NotesError("Failed to load notes: ${e.toString()}"));
      }
    });

    // 2. Search Notes Logic (Naya logic)
    on<SearchNotes>((event, emit) async {
      // Agar search box khali hai toh saaray notes wapis lao
      if (event.query.trim().isEmpty) {
        add(FetchNotes());
        return;
      }

      try {
        // Pehle saaray notes fetch karein
        final allNotes = await useCases.executeFetch();

        // Query ke mutabiq filter karein (Title ya Content mein match dhoondein)
        final filteredNotes = allNotes.where((note) {
          final query = event.query.toLowerCase();
          return note.title.toLowerCase().contains(query) ||
              note.content.toLowerCase().contains(query);
        }).toList();

        emit(NotesLoaded(filteredNotes));
      } catch (e) {
        emit(NotesError("Search process failed"));
      }
    });

    // 3. Add Note Logic
    on<AddNote>((event, emit) async {
      try {
        await useCases.executeAdd(event.note);
        add(FetchNotes());
      } catch (e) {
        emit(NotesError("Could not save note"));
      }
    });

    // 4. Update Note Logic
    on<UpdateNote>((event, emit) async {
      try {
        await useCases.executeUpdate(event.note);
        add(FetchNotes());
      } catch (e) {
        emit(NotesError("Failed to update note"));
      }
    });

    // 5. Delete Note Logic
    on<DeleteNote>((event, emit) async {
      try {
        await useCases.executeDelete(event.id);
        add(FetchNotes());
      } catch (e) {
        emit(NotesError("Failed to delete note"));
      }
    });
  }
}