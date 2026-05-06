import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TorchButton extends StatelessWidget {
  final bool isOn;
  final VoidCallback onTap;
  final bool isFrontMode; // Naya parameter front/back differentiate karne ke liye

  const TorchButton({
    super.key,
    required this.isOn,
    required this.onTap,
    this.isFrontMode = false, // Default back mode
  });

  @override
  Widget build(BuildContext context) {
    // Colors define kar letay hain context ke mutabiq
    final Color activeColor = isFrontMode ? Colors.orange : const Color(0xFF0061BC);
    final Color inactiveColor = const Color(0xFF0061BC);

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Outer Soft Glow (Sirf tab dikhay jab ON ho)
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: isOn ? 240.r : 200.r,
            height: isOn ? 240.r : 200.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: isOn
                      ? activeColor.withOpacity(0.15)
                      : Colors.black.withOpacity(0.05),
                  blurRadius: isOn ? 40 : 20,
                  spreadRadius: isOn ? 10 : 2,
                )
              ],
            ),
          ),

          // 2. Middle Ring (Border)
          Container(
            width: 170.r,
            height: 170.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isOn ? activeColor.withOpacity(0.2) : Colors.blue.withOpacity(0.1),
                width: 2,
              ),
            ),
          ),

          // 3. Main Action Button
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 110.r,
            height: 110.r,
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // Infinix physical flash ya Screen flash ke liye color change
              color: isOn ? activeColor : inactiveColor,
              boxShadow: [
                if (isOn)
                  BoxShadow(
                    color: activeColor.withOpacity(0.4),
                    blurRadius: 25,
                    offset: const Offset(0, 8),
                  )
              ],
            ),
            child: Icon(
              isOn ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded,
              color: Colors.white,
              size: 40.sp,
            ),
          ),

          // 4. Indicator Text (Optional: Button ke bilkul niche state dikhane ke liye)
          if (isOn)
            Positioned(
              bottom: 10.r,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  isFrontMode ? "FRONT" : "BACK",
                  style: TextStyle(
                    fontSize: 8.sp,
                    fontWeight: FontWeight.bold,
                    color: activeColor,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}