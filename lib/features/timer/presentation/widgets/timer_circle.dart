import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class TimerCircle extends StatelessWidget {
  final int duration;
  final bool isTimer;

  const TimerCircle({
    super.key,
    required this.duration,
    required this.isTimer,
  });

  @override
  Widget build(BuildContext context) {
    // Logic: Timer ke liye progress kam hogi (1.0 se 0.0)
    // Stopwatch ke liye progress bar hum hamesha full ya aage barhta dikhayenge
    // Yahan 3600 (1 hour) ko max base maana hai progress calculation ke liye
    double progress = isTimer
        ? (duration / 1500).clamp(0.0, 1.0) // 1500 sec (25 min) base for Timer
        : (duration / 3600).clamp(0.0, 1.0); // 3600 sec (1 hr) base for Stopwatch

    // Time Formatting
    String minutes = (duration ~/ 60).toString().padLeft(2, '0');
    String seconds = (duration % 60).toString().padLeft(2, '0');

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer Glow/Shadow effect for a premium look
          Container(
            width: 230.r,
            height: 230.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1565C0).withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
          ),

          // Main Progress Indicator
          SizedBox(
            width: 210.r,
            height: 210.r,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 12.w,
              backgroundColor: const Color(0xFFE3F2FD),
              strokeCap: StrokeCap.round, // Modern rounded corners
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1565C0)),
            ),
          ),

          // Central Text Logic
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "$minutes:$seconds",
                style: GoogleFonts.inter(
                  fontSize: 48.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF1565C0),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                isTimer ? "REMAINING" : "STOPWATCH",
                style: GoogleFonts.inter(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black38,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}