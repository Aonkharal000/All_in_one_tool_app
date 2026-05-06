import 'dart:io'; // Ye import zaroori hai File use karne ke liye
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/note_model.dart';

class NoteCard extends StatelessWidget {
  final NoteModel note;
  const NoteCard({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Image Section (Fixed) ---
          if (note.imageUrl != null && note.imageUrl!.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Image.file(
                File(note.imageUrl!), // Image.network ki jagah Image.file use kiya
                height: 160.h,
                width: double.infinity,
                fit: BoxFit.cover,
                // Error handling agar file na mile
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 100.h,
                    color: Colors.grey.shade100,
                    child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                  );
                },
              ),
            ),
            SizedBox(height: 12.h),
          ],

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  note.title,
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              if (note.isPinned)
                Icon(Icons.push_pin, size: 16.sp, color: Colors.blue.shade700),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            note.content,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 13.sp,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
          ),

          // --- Footer info (Optional) ---
          SizedBox(height: 10.h),
          Row(
            children: [
              Icon(Icons.access_time, size: 12.sp, color: Colors.grey),
              SizedBox(width: 4.w),
              Text(
                "${note.createdAt.day}/${note.createdAt.month}",
                style: TextStyle(fontSize: 11.sp, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}