import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

// Blocs & Widgets
import '../bloc/stopwatch_bloc.dart';
import '../bloc/stopwatch_event.dart';
import '../bloc/stopwatch_state.dart';
import '../widgets/timer_circle.dart';

class StopwatchScreen extends StatelessWidget {
  const StopwatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: _buildAppBar(context),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            SizedBox(height: 40.h),

            // Stopwatch Display
            BlocBuilder<StopwatchBloc, StopwatchState>(
              builder: (context, state) => TimerCircle(
                  duration: state.duration,
                  isTimer: false
              ),
            ),

            SizedBox(height: 40.h),
            _buildStopwatchControls(context),

            SizedBox(height: 30.h),
            _buildInfoCard(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCustomStopwatchPicker(context),
        backgroundColor: const Color(0xFF1565C0),
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  // --- Logic: Custom Stopwatch Picker Modal ---
  void _showCustomStopwatchPicker(BuildContext context) {
    final TextEditingController minController = TextEditingController();
    final TextEditingController secController = TextEditingController();
    final stopwatchBloc = context.read<StopwatchBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20.h,
          left: 25.w, right: 25.w, top: 20.h,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40.w, height: 4.h, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
            SizedBox(height: 20.h),
            Text("Set Custom Start Time",
                style: GoogleFonts.inter(fontSize: 18.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1565C0))),
            SizedBox(height: 20.h),
            Row(children: [
              Expanded(child: _buildTimeField(minController, "Mins")),
              SizedBox(width: 15.w),
              Expanded(child: _buildTimeField(secController, "Secs")),
            ]),
            SizedBox(height: 25.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
                ),
                onPressed: () {
                  final int mins = int.tryParse(minController.text) ?? 0;
                  final int secs = int.tryParse(secController.text) ?? 0;
                  final int total = (mins * 60) + secs;

                  // Pehle purana timer reset karein phir naye duration ke sath start karein
                  stopwatchBloc.add(StopwatchReset());
                  stopwatchBloc.add(StopwatchStarted(initialDuration: total));

                  Navigator.pop(sheetContext);
                },
                child: Text("Set & Start", style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI Helpers ---

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      centerTitle: true,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new, color: const Color(0xFF1565C0), size: 18.sp),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text("Stopwatch", style: GoogleFonts.inter(color: const Color(0xFF1565C0), fontWeight: FontWeight.w700, fontSize: 16.sp)),
    );
  }

  Widget _buildStopwatchControls(BuildContext context) {
    return BlocBuilder<StopwatchBloc, StopwatchState>(
      builder: (context, state) {
        final bloc = context.read<StopwatchBloc>();
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Reset Button
            _iconBtn(Icons.refresh, () {
              HapticFeedback.lightImpact();
              bloc.add(StopwatchReset());
            }),

            SizedBox(width: 30.w),

            // Start/Pause Button
            _mainPlayBtn(
              isRunning: state is StopwatchRunInProgress,
              onTap: () {
                if (state is StopwatchRunInProgress) {
                  bloc.add(StopwatchPaused());
                } else {
                  // Agar state initial hai ya paused hai toh duration wahi se continue hogi
                  bloc.add(StopwatchStarted(initialDuration: state.duration));
                }
              },
            ),

            SizedBox(width: 30.w),

            // Stop Button (Is app mein reset aur stop same kaam karte hain)
            _iconBtn(Icons.stop_rounded, () {
              HapticFeedback.lightImpact();
              bloc.add(StopwatchReset());
            }),
          ],
        );
      },
    );
  }

  Widget _buildTimeField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        labelText: label, filled: true, fillColor: const Color(0xFFF3F6F9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _mainPlayBtn({required bool isRunning, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        onTap();
      },
      child: Container(
        height: 75.r, width: 75.r,
        decoration: BoxDecoration(
            color: const Color(0xFF1565C0), shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: const Color(0xFF1565C0).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]
        ),
        child: Icon(isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 40.sp),
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]
        ),
        child: Icon(icon, color: Colors.black45, size: 24.sp),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(22.r), color: const Color(0xFFE3F2FD)),
      child: Text(
        "Custom stopwatch starts from your set time and counts upwards.",
        style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: const Color(0xFF1565C0), fontSize: 13.sp),
        textAlign: TextAlign.center,
      ),
    );
  }
}