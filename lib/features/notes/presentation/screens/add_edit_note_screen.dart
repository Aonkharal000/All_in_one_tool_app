import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/note_model.dart';
import '../bloc/notes_bloc.dart';
import '../bloc/notes_event.dart';

class AddEditNoteScreen extends StatefulWidget {
  final NoteModel? note;

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  bool _isPinned = false;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? "");
    _contentController = TextEditingController(text: widget.note?.content ?? "");
    _isPinned = widget.note?.isPinned ?? false;

    // Image path ko file mein convert karna agar edit mode ho
    if (widget.note?.imageUrl != null && widget.note!.imageUrl!.isNotEmpty) {
      _selectedImage = File(widget.note!.imageUrl!);
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  void _saveNote() {
    String title = _titleController.text.trim();
    String content = _contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Title aur Content compulsery!")),
      );
      return;
    }

    final newNote = NoteModel(
      id: widget.note?.id ?? const Uuid().v4(),
      title: title,
      content: content,
      createdAt: DateTime.now(),
      isPinned: _isPinned,
      imageUrl: _selectedImage?.path,
    );

    // Bloc event trigger karna
    if (widget.note == null) {
      context.read<NotesBloc>().add(AddNote(newNote));
    } else {
      context.read<NotesBloc>().add(UpdateNote(newNote));
    }

    // Save hote hi screen band karna
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(_isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                color: _isPinned ? const Color(0xFF1565C0) : Colors.grey),
            onPressed: () => setState(() => _isPinned = !_isPinned),
          ),
          TextButton(
            onPressed: _saveNote,
            child: Text(
              "Save",
              style: GoogleFonts.inter(
                color: const Color(0xFF1565C0),
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
              ),
            ),
          ),
          SizedBox(width: 10.w),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_selectedImage != null)
                _buildImagePreview(),
              TextField(
                controller: _titleController,
                style: GoogleFonts.inter(
                  fontSize: 26.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                decoration: InputDecoration(
                  hintText: "Title",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  border: InputBorder.none,
                ),
              ),
              SizedBox(height: 5.h),
              TextField(
                controller: _contentController,
                maxLines: null,
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  color: Colors.black87,
                  height: 1.6,
                ),
                decoration: InputDecoration(
                  hintText: "Start typing...",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  border: InputBorder.none,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildImagePreview() {
    return Stack(
      children: [
        Container(
          height: 200.h,
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 20.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            image: DecorationImage(
              image: FileImage(_selectedImage!),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: GestureDetector(
            onTap: () => setState(() => _selectedImage = null),
            child: const CircleAvatar(
              backgroundColor: Colors.black54,
              child: Icon(Icons.close, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom + 10.h,
          left: 20.w,
          right: 20.w
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _pickImage,
            icon: const Icon(Icons.image_outlined, color: Colors.grey),
          ),
          const Spacer(),
          Text(
            "Edited ${DateTime.now().hour}:${DateTime.now().minute}",
            style: TextStyle(color: Colors.grey, fontSize: 12.sp),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }
}