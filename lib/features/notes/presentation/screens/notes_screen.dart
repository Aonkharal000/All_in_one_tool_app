import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bloc/notes_bloc.dart';
import '../bloc/notes_event.dart';
import '../bloc/notes_state.dart';
import '../widgets/note_card.dart';
import 'add_edit_note_screen.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10.h),

              // --- Custom App Bar (3-dot icon removed) ---
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    "Notes",
                    style: GoogleFonts.inter(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1565C0),
                    ),
                  ),
                  // Right side icon yahan se remove kar diya gaya hai
                ],
              ),

              SizedBox(height: 20.h),

              // --- Search Bar ---
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: TextField(
                  onChanged: (value) {
                    context.read<NotesBloc>().add(SearchNotes(value));
                  },
                  style: GoogleFonts.inter(fontSize: 14.sp),
                  decoration: InputDecoration(
                    hintText: "Search notes...",
                    hintStyle: GoogleFonts.inter(color: Colors.grey, fontSize: 14.sp),
                    icon: const Icon(Icons.search, color: Colors.grey, size: 20),
                    border: InputBorder.none,
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              // --- Notes List ---
              Expanded(
                child: BlocBuilder<NotesBloc, NotesState>(
                  builder: (context, state) {
                    if (state is NotesLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is NotesLoaded) {
                      if (state.notes.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.note_alt_outlined, size: 50.sp, color: Colors.grey.shade300),
                              SizedBox(height: 10.h),
                              Text(
                                "No notes found!",
                                style: GoogleFonts.inter(color: Colors.grey),
                              ),
                            ],
                          ),
                        );
                      }
                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: state.notes.length,
                        itemBuilder: (context, index) {
                          final note = state.notes[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BlocProvider.value(
                                    value: context.read<NotesBloc>(),
                                    child: AddEditNoteScreen(note: note),
                                  ),
                                ),
                              );
                            },
                            child: NoteCard(note: note),
                          );
                        },
                      );
                    } else if (state is NotesError) {
                      return Center(child: Text("Error: ${state.message}"));
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<NotesBloc>(),
                child: const AddEditNoteScreen(),
              ),
            ),
          );
        },
        backgroundColor: const Color(0xFF1565C0),
        elevation: 5,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}