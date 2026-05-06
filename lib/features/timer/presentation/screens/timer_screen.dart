import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Blocs & Widgets
import '../bloc/timer_bloc.dart';
import '../bloc/timer_event.dart';
import '../bloc/timer_state.dart';
import '../widgets/timer_circle.dart';
import '../widgets/preset_card.dart';
import 'stopwatch_screen.dart';
import '../../data/models/timer_preset_model.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _defaultSessions = [
    {"title": "Morning Coffee", "seconds": 300},
    {"title": "Soft Boiled Egg", "seconds": 360},
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // UPDATED LOGIC: Ab ye function sirf LOAD karega, auto-start nahi.
  void _loadTimerAndScrollUp(int totalSeconds) {
    HapticFeedback.mediumImpact();

    // Timer ko reset karke sirf duration set kar rahe hain
    context.read<TimerBloc>().add(const TimerReset());

    // Hum TimerStarted event bhej rahe hain lekin state logic mein
    // isay as a "Set duration" treat kiya jayega jab tak ticker start na ho.
    context.read<TimerBloc>().add(TimerStarted(duration: totalSeconds));

    // Extra safety: Agar bloc foran start kar deta hai toh hum pause event bhej dete hain
    context.read<TimerBloc>().add(const TimerPaused());

    _scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutQuart,
    );
  }

  // Purana function delete nahi kiya, backup ke liye rakha hai agar kahin use ho raha ho
  void _startTimerAndScrollUp(int totalSeconds) {
    HapticFeedback.mediumImpact();
    context.read<TimerBloc>().add(const TimerReset());
    context.read<TimerBloc>().add(TimerStarted(duration: totalSeconds));

    _scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutQuart,
    );
  }

  Future<void> _saveSessionToHive(String title, int seconds) async {
    final box = Hive.box<TimerPresetModel>('timer_sessions');
    final newPreset = TimerPresetModel(
      title: title,
      durationInSeconds: seconds,
      iconPath: "assets/icons/timer.png",
    );
    await box.add(newPreset);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Session saved to history!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            SizedBox(height: 15.h),
            _buildCustomToggle(context),
            SizedBox(height: 30.h),

            BlocBuilder<TimerBloc, TimerState>(
              builder: (context, state) => TimerCircle(duration: state.duration, isTimer: true),
            ),

            SizedBox(height: 30.h),
            _buildTimerControls(),
            SizedBox(height: 40.h),

            _sectionHeader("QUICK START PRESETS"),
            SizedBox(height: 15.h),
            _buildPresetsGrid(),

            SizedBox(height: 30.h),
            _buildFocusCard(),
            SizedBox(height: 30.h),

            _sectionHeaderWithAction("Saved Sessions", "Clear All"),
            SizedBox(height: 15.h),

            _buildSavedSessionsList(),

            SizedBox(height: 100.h),
          ],
        ),
      ),
      floatingActionButton: _buildFab(context),
    );
  }

  void _showCustomTimePicker(BuildContext context) {
    final TextEditingController minController = TextEditingController();
    final TextEditingController secController = TextEditingController();
    final TextEditingController titleController = TextEditingController(text: "Custom Timer");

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
            Text("Set Custom Timer", style: GoogleFonts.inter(fontSize: 18.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1565C0))),
            SizedBox(height: 15.h),
            _buildTitleField(titleController),
            SizedBox(height: 15.h),
            Row(children: [
              Expanded(child: _buildTimeField(minController, "Mins")),
              SizedBox(width: 15.w),
              Expanded(child: _buildTimeField(secController, "Secs")),
            ]),
            SizedBox(height: 25.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      side: const BorderSide(color: Color(0xFF1565C0)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
                    ),
                    onPressed: () {
                      final int mins = int.tryParse(minController.text) ?? 0;
                      final int secs = int.tryParse(secController.text) ?? 0;
                      final int total = (mins * 60) + secs;
                      if (total > 0) {
                        _saveSessionToHive(titleController.text, total);
                        Navigator.pop(sheetContext);
                      }
                    },
                    child: Text("Save Only", style: GoogleFonts.inter(color: const Color(0xFF1565C0), fontWeight: FontWeight.bold)),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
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
                      if (total > 0) {
                        _saveSessionToHive(titleController.text, total);
                        Navigator.pop(sheetContext);
                        // Yahan humne LOAD wala function use kiya hai taake auto-start na ho
                        _loadTimerAndScrollUp(total);
                      }
                    },
                    child: Text("Load & Save", style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedSessionsList() {
    return ValueListenableBuilder(
      valueListenable: Hive.box<TimerPresetModel>('timer_sessions').listenable(),
      builder: (context, Box<TimerPresetModel> box, _) {
        if (box.isEmpty) {
          return Column(
            children: _defaultSessions.map((s) => _sessionTile(s['title'], s['seconds'], isDeleteable: false)).toList(),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: box.length,
          itemBuilder: (context, index) {
            final session = box.getAt(index);
            return _sessionTile(
              session?.title ?? "Custom Timer",
              session?.durationInSeconds ?? 0,
              onDelete: () => box.deleteAt(index),
            );
          },
        );
      },
    );
  }

  Widget _buildTitleField(TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: "Session Title",
        prefixIcon: const Icon(Icons.edit_note, color: Color(0xFF1565C0)),
        filled: true, fillColor: const Color(0xFFF3F6F9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r), borderSide: BorderSide.none),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white, elevation: 0.5, centerTitle: true,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new, color: const Color(0xFF1565C0), size: 18.sp),
        onPressed: () => Navigator.pop(context),
      ),
      title: BlocBuilder<TimerBloc, TimerState>(
        builder: (context, state) {
          bool isRunning = state is TimerRunInProgress;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Focus Timer", style: GoogleFonts.inter(color: const Color(0xFF1565C0), fontWeight: FontWeight.w700, fontSize: 16.sp)),
              if (isRunning)
                Text("RUNNING", style: GoogleFonts.inter(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 9.sp, letterSpacing: 1)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCustomToggle(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30.r)),
      child: Row(children: [
        Expanded(child: _toggleBtn("Timer", true, () {})),
        Expanded(child: _toggleBtn("Stopwatch", false, () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const StopwatchScreen()));
        })),
      ]),
    );
  }

  Widget _buildTimerControls() {
    return BlocBuilder<TimerBloc, TimerState>(
      builder: (context, state) {
        final bloc = context.read<TimerBloc>();
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _iconBtn(Icons.refresh, () => bloc.add(const TimerReset())),
            SizedBox(width: 30.w),
            _mainPlayBtn(
              isRunning: state is TimerRunInProgress,
              onTap: () {
                if (state is TimerRunInProgress) bloc.add(const TimerPaused());
                else if (state is TimerRunPause) bloc.add(const TimerResumed());
                else bloc.add(TimerStarted(duration: state.duration));
              },
            ),
            SizedBox(width: 30.w),
            _iconBtn(Icons.close, () => bloc.add(const TimerReset())),
          ],
        );
      },
    );
  }

  Widget _buildPresetsGrid() {
    return GridView.count(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2, mainAxisSpacing: 12.h, crossAxisSpacing: 12.w, childAspectRatio: 2.2,
      children: [5, 10, 15, 30].map((m) => PresetCard(
          time: "${m}m", label: "Work Block",
          onTap: () => _loadTimerAndScrollUp(m * 60) // Update to load only
      )).toList(),
    );
  }

  Widget _buildFab(BuildContext context) => FloatingActionButton(
    onPressed: () => _showCustomTimePicker(context),
    backgroundColor: const Color(0xFF1565C0),
    elevation: 4,
    child: const Icon(Icons.add, color: Colors.white, size: 28),
  );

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
      onTap: () { HapticFeedback.mediumImpact(); onTap(); },
      child: Container(
        height: 75.r, width: 75.r,
        decoration: BoxDecoration(
            color: const Color(0xFF1565C0),
            shape: BoxShape.circle,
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
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]),
        child: Icon(icon, color: Colors.black45, size: 24.sp),
      ),
    );
  }

  Widget _toggleBtn(String title, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF1565C0) : Colors.transparent,
          borderRadius: BorderRadius.circular(25.r),
        ),
        child: Center(child: Text(title, style: GoogleFonts.inter(color: active ? Colors.white : Colors.black54, fontWeight: FontWeight.w600, fontSize: 13.sp))),
      ),
    );
  }

  Widget _sessionTile(String title, int secs, {VoidCallback? onDelete, bool isDeleteable = true}) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22.r), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
      child: Row(children: [
        const Icon(Icons.timer_outlined, color: Color(0xFF1565C0)),
        SizedBox(width: 15.w),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14.sp)),
            Text("${(secs/60).floor()}m ${secs%60}s", style: TextStyle(fontSize: 11.sp, color: Colors.grey)),
          ],
        )),
        if (isDeleteable) IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20)),
        ElevatedButton(
          onPressed: () => _loadTimerAndScrollUp(secs), // Update to load only
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF1F4F8), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r))),
          child: Text("Load", style: TextStyle(color: const Color(0xFF1565C0), fontSize: 12.sp, fontWeight: FontWeight.bold)),
        )
      ]),
    );
  }

  Widget _sectionHeader(String t) => Align(alignment: Alignment.centerLeft, child: Text(t, style: GoogleFonts.inter(fontSize: 11.sp, fontWeight: FontWeight.bold, color: Colors.black45)));

  Widget _sectionHeaderWithAction(String t, String a) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(t, style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.bold)),
    GestureDetector(
      onTap: () => Hive.box<TimerPresetModel>('timer_sessions').clear(),
      child: Text(a, style: GoogleFonts.inter(color: const Color(0xFF1565C0), fontSize: 12.sp, fontWeight: FontWeight.w600)),
    ),
  ]);

  Widget _buildFocusCard() => Container(
    padding: EdgeInsets.all(20.r),
    width: double.infinity,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(22.r), color: const Color(0xFFE3F2FD)),
    child: Text("Stay present and complete your block.", style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: const Color(0xFF1565C0))),
  );
}