import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFF),
      body: Stack(
        children: [
          // 1. Center Content
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo (Blue boxes design - exactly as per image)
                SizedBox(
                  width: 90.w,
                  height: 90.w,
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10.w,
                    crossAxisSpacing: 10.w,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildLogoBox(const Color(0xFF1E88E5), tl: 10, tr: 10, bl: 10, br: 10), // Top Left
                      _buildLogoBox(const Color(0xFF7CB9FF), tl: 10, tr: 10, bl: 10, br: 10), // Top Right
                      _buildLogoBox(const Color(0xFFE8EFFF), tl: 10, tr: 10, bl: 10, br: 10), // Bottom Left
                      _buildLogoBox(const Color(0xFF0064B1), tl: 10, tr: 10, bl: 10, br: 10), // Bottom Right
                    ],
                  ),
                ),
                SizedBox(height: 35.h),
                // App Name with correct styling
                Text(
                  "All In One",
                  style: GoogleFonts.inter(
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF005CAB),
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  "Tools",
                  style: GoogleFonts.inter(
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF005CAB),
                    height: 0.9,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),

          // 2. Bottom "Powered By" & Loading Bar
          Positioned(
            bottom: 50.h,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // Minimalist Loading Bar
                Container(
                  width: 50.w,
                  height: 2.5.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Stack(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(seconds: 2),
                        width: 25.w,
                        height: 2.5.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E88E5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                // Footer Text
                Text(
                  "CLEAN UTILITY SUITE  •  POWERED BY AZURE LOGIC",
                  style: GoogleFonts.inter(
                    fontSize: 9.sp,
                    letterSpacing: 1.0,
                    color: Colors.blueGrey.withOpacity(0.4),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget for precise border control
  Widget _buildLogoBox(Color color, {double tl = 0, double tr = 0, double bl = 0, double br = 0}) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(tl.r),
          topRight: Radius.circular(tr.r),
          bottomLeft: Radius.circular(bl.r),
          bottomRight: Radius.circular(br.r),
        ),
      ),
    );
  }
}