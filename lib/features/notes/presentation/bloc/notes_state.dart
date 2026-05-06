import 'package:equatable/equatable.dart';
import '../../data/models/note_model.dart';

abstract class NotesState extends Equatable {
  const NotesState();

  @override
  List<Object?> get props => [];
}

// Shuruati state
class NotesInitial extends NotesState {}

// Jab data load ho raha ho
class NotesLoading extends NotesState {}

// Jab notes kamyabi se load ho jayein (UI design ke mutabiq list dikhane ke liye)
class NotesLoaded extends NotesState {
  final List<NoteModel> notes;
  const NotesLoaded(this.notes);

  @override
  List<Object?> get props => [notes];
}

// Agar koi masla/error aaye
class NotesError extends NotesState {
  final String message;
  const NotesError(this.message);

  @override
  List<Object?> get props => [message];
}