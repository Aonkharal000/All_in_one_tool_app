import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class ResultGauge extends StatelessWidget {
  final double bmiValue;

  const ResultGauge({super.key, required this.bmiValue});

  // --- Exact Logic for Pointer Position ---
  double _calculatePosition(double bmi) {
    // Hum total bar ko 4 barabar hisson mein divide kar rahe hain:
    // Underweight (0-25%), Normal (25-50%), Overweight (50-75%), Obese (75-100%)

    if (bmi < 18.5) {
      // 16.0 se 18.5 tak ka safar (0% se 25% tak)
      return ((bmi - 16) / (18.5 - 16)) * 0.25;
    } else if (bmi < 25.0) {
      // 18.5 se 25.0 tak ka safar (25% se 50% tak)
      return 0.25 + ((bmi - 18.5) / (25.0 - 18.5)) * 0.25;
    } else if (bmi < 30.0) {
      // 25.0 se 30.0 tak ka safar (50% se 75% tak)
      return 0.50 + ((bmi - 25.0) / (30.0 - 25.0)) * 0.25;
    } else {
      // 30.0 se 40.0 tak ka safar (75% se 100% tak)
      return 0.75 + ((bmi - 30.0) / (40.0 - 30.0)) * 0.25;
    }
  }

  @override
  Widget build(BuildContext context) {
    double position = _calculatePosition(bmiValue).clamp(0.0, 1.0);

    return Column(
      children: [
        // --- Scale Labels ---
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ["16.0", "18.5", "25.0", "30.0", "40.0"].map((label) {
              return Text(label,
                  style: GoogleFonts.inter(fontSize: 10.sp, color: Colors.grey.shade600, fontWeight: FontWeight.bold));
            }).toList(),
          ),
        ),
        SizedBox(height: 8.h),

        // --- The Gauge Bar ---
        LayoutBuilder(
          builder: (context, constraints) {
            double indicatorPosition = position * constraints.maxWidth;
            double indicatorSize = 14.r;

            return Stack(
              alignment: Alignment.centerLeft,
              clipBehavior: Clip.none,
              children: [
                // Multi-Color Bar (Exact match with image_34d9e2.png)
                Container(
                  height: 8.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.r),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF4B96F3), // Underweight
                        Color(0xFF26A69A), // Normal
                        Color(0xFF9CCC65), // Normal to Overweight
                        Color(0xFFFFA726), // Overweight
                        Color(0xFFEF5350), // Obese
                      ],
                      stops: [0.1, 0.3, 0.5, 0.7, 0.9],
                    ),
                  ),
                ),

                // Moving Pointer
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 1500),
                  curve: Curves.easeOutCubic,
                  left: (indicatorPosition - (indicatorSize / 2)).clamp(0, constraints.maxWidth - indicatorSize),
                  child: Container(
                    height: indicatorSize,
                    width: indicatorSize,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF333333), width: 2.5),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}