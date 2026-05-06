import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class PasswordTile extends StatelessWidget {
  final String serviceName;
  final String email;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const PasswordTile({
    super.key,
    required this.serviceName,
    required this.email,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          // Service Icon Placeholder
          Container(
            height: 45.h,
            width: 45.w,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(Icons.language, color: Colors.black54, size: 24.sp),
          ),
          SizedBox(width: 15.w),
          // Text Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  serviceName,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                ),
                Text(
                  email,
                  style: GoogleFonts.inter(
                    color: Colors.grey,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          // Copy & Delete Buttons
          IconButton(
            icon: Icon(Icons.copy_rounded, size: 18.sp, color: Colors.grey[400]),
            onPressed: onTap, // Clipboard logic yahan aayegi
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, size: 18.sp, color: Colors.red[300]),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}