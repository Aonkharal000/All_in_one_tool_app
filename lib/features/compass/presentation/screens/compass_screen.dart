import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bloc/compass_bloc.dart';
import '../bloc/compass_state.dart';
import '../widgets/compass_needle.dart';
import 'dart:math' as math;

class CompassScreen extends StatelessWidget {
  const CompassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFF),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1565C0), size: 20),
        ),
        title: Text(
          "Digital Compass",
          style: GoogleFonts.inter(
              color: const Color(0xFF1565C0),
              fontWeight: FontWeight.w800,
              fontSize: 18.sp
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocBuilder<CompassBloc, CompassState>(
        builder: (context, state) {
          if (state is CompassLoading) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF1565C0)));
          }

          if (state is CompassError) {
            return _buildStatusMessage(state.message, Icons.sensors_off_rounded);
          }

          if (state is CompassPermissionDenied) {
            return _buildStatusMessage("Location Permission Required", Icons.location_off_rounded);
          }

          double heading = 0;
          String cardinal = "N";

          if (state is CompassLoaded) {
            heading = state.heading;
            cardinal = state.cardinal;
          }

          return Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                SizedBox(height: 20.h),
                _buildInfoCard(heading, cardinal),
                SizedBox(height: 40.h),
                _buildAdvancedDial(heading),
                SizedBox(height: 40.h),
                _buildStatusCard(),
                const Spacer(),
                _buildFooterNote(),
                SizedBox(height: 30.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAdvancedDial(double heading) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 300.r,
            height: 300.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1565C0).withOpacity(0.08),
                  blurRadius: 40,
                  spreadRadius: 5,
                )
              ],
            ),
          ),

          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: heading),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (context, val, child) {
              return Transform.rotate(
                angle: (val * (math.pi / 180) * -1),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 260.r,
                      height: 260.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF1565C0).withOpacity(0.05), width: 2),
                      ),
                    ),
                    CustomPaint(
                      size: Size(260.r, 260.r),
                      painter: CompassTicksPainter(),
                    ),
                    // Ab yahan markers aur angles dono draw honge
                    ..._buildCardinalAndAngleMarkers(),
                  ],
                ),
              );
            },
          ),

          SizedBox(
            width: 190.r,
            height: 190.r,
            child: CompassNeedle(heading: heading),
          ),

          Positioned(
            top: 10.r,
            child: Container(
              width: 4.r,
              height: 22.r,
              decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(color: Colors.redAccent.withOpacity(0.4), blurRadius: 10)
                  ]
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- NEW: Draws both N,S,E,W and Degrees (0, 20, 40...) ---
  List<Widget> _buildCardinalAndAngleMarkers() {
    List<Widget> markers = [];

    // 1. Draw Angles (every 20 degrees)
    for (int i = 0; i < 360; i += 20) {
      // Letters ki jagah angles ko skip karenge taake overlap na ho
      if (i % 90 == 0) continue;

      markers.add(
        Transform.rotate(
          angle: i * (math.pi / 180),
          child: Container(
            padding: EdgeInsets.only(bottom: 220.r),
            child: Text(
              i.toString(),
              style: GoogleFonts.inter(
                color: Colors.blueGrey[300],
                fontWeight: FontWeight.w500,
                fontSize: 10.sp,
              ),
            ),
          ),
        ),
      );
    }

    // 2. Draw Cardinal Letters (N, E, S, W)
    final Map<String, int> cardinals = {'N': 0, 'E': 90, 'S': 180, 'W': 270};
    for (var entry in cardinals.entries) {
      markers.add(
        Transform.rotate(
          angle: entry.value * (math.pi / 180),
          child: Container(
            padding: EdgeInsets.only(bottom: 225.r),
            child: Text(
              entry.key,
              style: GoogleFonts.inter(
                color: entry.key == 'N' ? Colors.redAccent : const Color(0xFF1565C0),
                fontWeight: FontWeight.w900,
                fontSize: 18.sp,
              ),
            ),
          ),
        ),
      );
    }

    return markers;
  }

  Widget _buildInfoCard(double heading, String cardinal) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 25.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        children: [
          Text(
            "CURRENT ORIENTATION",
            style: GoogleFonts.inter(
              color: Colors.blueGrey[300],
              fontSize: 10.sp,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                "${heading.toInt()}°",
                style: GoogleFonts.inter(
                  fontSize: 40.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF1E293B),
                ),
              ),
              Text(
                " $cardinal",
                style: GoogleFonts.inter(
                  fontSize: 40.sp,
                  fontWeight: FontWeight.w300,
                  color: const Color(0xFF1565C0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD).withOpacity(0.5),
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded, color: Color(0xFF1565C0), size: 16),
          SizedBox(width: 8.w),
          Text(
            "MAGNETOMETER ACTIVE",
            style: GoogleFonts.inter(
              color: const Color(0xFF1565C0),
              fontWeight: FontWeight.w700,
              fontSize: 11.sp,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusMessage(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 50.r, color: Colors.blueGrey[300]),
          SizedBox(height: 15.h),
          Text(message, style: GoogleFonts.inter(color: Colors.blueGrey)),
        ],
      ),
    );
  }

  Widget _buildFooterNote() {
    return Text(
      "Keep your phone level for better accuracy",
      style: GoogleFonts.inter(
        color: Colors.blueGrey[300],
        fontSize: 11.sp,
        fontStyle: FontStyle.italic,
      ),
    );
  }
}

class CompassTicksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1565C0).withOpacity(0.2)
      ..strokeWidth = 1.2;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    for (var i = 0; i < 360; i += 2) { // 2 degrees for high density like image
      final angle = i * (math.pi / 180);
      final isMajor = i % 20 == 0;
      final isMedium = i % 10 == 0;

      final tickLength = isMajor ? 14.0.r : (isMedium ? 10.0.r : 6.0.r);

      final start = Offset(
        center.dx + (radius - tickLength) * math.cos(angle),
        center.dy + (radius - tickLength) * math.sin(angle),
      );
      final end = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      paint.color = isMajor ? const Color(0xFF1565C0).withOpacity(0.4) : const Color(0xFF1565C0).withOpacity(0.2);
      paint.strokeWidth = isMajor ? 2.0 : 1.0;
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}