import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class VaultTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final IconData suffixIcon;
  final bool isPassword;

  const VaultTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.suffixIcon,
    this.isPassword = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10.sp,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 5,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13.sp),
              suffixIcon: Icon(suffixIcon, size: 18.sp, color: Colors.blue[200]),
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}