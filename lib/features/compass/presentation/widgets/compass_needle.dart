import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:math' as math;

class CompassNeedle extends StatelessWidget {
  final double heading;

  const CompassNeedle({super.key, required this.heading});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // 1. 3D Rotating Needle Layer
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: heading),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutBack, // Realistic magnetic bounce
          builder: (context, val, child) {
            return Transform.rotate(
              // Negative multiply is crucial so the needle stays fixed to North
              // while the phone rotates around it.
              angle: (val * (math.pi / 180) * -1),
              child: CustomPaint(
                size: Size(220.r, 220.r),
                painter: PremiumNeedlePainter(),
              ),
            );
          },
        ),

        // 2. High-Tech Center Pivot (Fixed Pin)
        Container(
          width: 28.r,
          height: 28.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1565C0).withOpacity(0.4),
                blurRadius: 12,
                spreadRadius: 2,
              )
            ],
          ),
          child: Center(
            child: Container(
              width: 16.r,
              height: 16.r,
              decoration: const BoxDecoration(
                color: Color(0xFF1565C0),
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0xFF64B5F6), Color(0xFF0D47A1)],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class PremiumNeedlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final needleLength = size.height * 0.48;
    final needleWidth = 14.r; // Base width for the 3D effect

    // --- 1. GLOW EFFECT (NORTH TIP) ---
    final glowPaint = Paint()
      ..color = const Color(0xFF42A5F5).withOpacity(0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawCircle(Offset(center.dx, center.dy - needleLength), 12.r, glowPaint);

    // --- 2. DEFINE PATHS FOR BEVELED (3D) EFFECT ---

    // North Side - Left (Light Blue)
    final nLeftPath = Path()
      ..moveTo(center.dx, center.dy - needleLength)
      ..lineTo(center.dx - needleWidth, center.dy)
      ..lineTo(center.dx, center.dy)
      ..close();

    // North Side - Right (Dark Blue)
    final nRightPath = Path()
      ..moveTo(center.dx, center.dy - needleLength)
      ..lineTo(center.dx + needleWidth, center.dy)
      ..lineTo(center.dx, center.dy)
      ..close();

    // South Side - Left (Light Silver)
    final sLeftPath = Path()
      ..moveTo(center.dx, center.dy + needleLength)
      ..lineTo(center.dx - needleWidth, center.dy)
      ..lineTo(center.dx, center.dy)
      ..close();

    // South Side - Right (Dark Grey)
    final sRightPath = Path()
      ..moveTo(center.dx, center.dy + needleLength)
      ..lineTo(center.dx + needleWidth, center.dy)
      ..lineTo(center.dx, center.dy)
      ..close();

    // --- 3. DRAW SHADOWS ---
    // Combined paths for a clean shadow under the whole needle
    final northCombined = Path.combine(PathOperation.union, nLeftPath, nRightPath);
    final southCombined = Path.combine(PathOperation.union, sLeftPath, sRightPath);

    canvas.drawShadow(northCombined, Colors.black, 6, true);
    canvas.drawShadow(southCombined, Colors.black, 4, true);

    // --- 4. APPLY COLORS (THE BEVEL EFFECT) ---
    // North Facets
    canvas.drawPath(nLeftPath, Paint()..color = const Color(0xFF2196F3));
    canvas.drawPath(nRightPath, Paint()..color = const Color(0xFF1565C0));

    // South Facets
    canvas.drawPath(sLeftPath, Paint()..color = const Color(0xFFF5F5F5));
    canvas.drawPath(sRightPath, Paint()..color = const Color(0xFFBDBDBD));

    // --- 5. CENTER RIDGE LINE ---
    // Adds a sharp highlight line in the middle for more realism
    final ridgePaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
        Offset(center.dx, center.dy - needleLength),
        Offset(center.dx, center.dy + needleLength),
        ridgePaint
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}