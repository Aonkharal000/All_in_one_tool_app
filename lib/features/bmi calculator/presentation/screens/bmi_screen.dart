import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../bloc/bmi_bloc.dart';
import '../bloc/bmi_event.dart';
import '../bloc/bmi_state.dart';
import '../widgets/gender_card.dart';
import '../widgets/result_gauge.dart';

class BMIScreen extends StatefulWidget {
  const BMIScreen({super.key});

  @override
  State<BMIScreen> createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> {
  String selectedGender = "Male";

  bool isMetricHeight = true; // true = cm, false = ft/in
  bool isMetricWeight = true; // true = kg, false = lbs

  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _onCalculatePressed() {
    if (_heightController.text.isEmpty ||
        _weightController.text.isEmpty ||
        _ageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter all details first"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating, // Added for modern feel
        ),
      );
      return;
    }

    double height = double.tryParse(_heightController.text) ?? 0;
    double weight = double.tryParse(_weightController.text) ?? 0;
    int age = int.tryParse(_ageController.text) ?? 0;

    if (height <= 0 || weight <= 0) return;

    double processedHeight = isMetricHeight ? height : height * 30.48;
    double processedWeight = isMetricWeight ? weight : weight * 0.4535;

    context.read<BMIBloc>().add(CalculateBMIEvent(
      height: processedHeight,
      weight: processedWeight,
      age: age,
      gender: selectedGender,
      isMetric: true,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFF),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          // Updated to modern back icon
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1565C0), size: 20),
        ),
        title: Text("BMI Calculator",
            style: GoogleFonts.inter(color: const Color(0xFF1565C0), fontWeight: FontWeight.bold, fontSize: 18.sp)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10.h),
            _sectionLabel("SELECT GENDER"),
            SizedBox(height: 15.h),

            // Gender Selection
            Row(
              children: [
                Expanded(
                  child: GenderCard(
                    label: "Male",
                    icon: Icons.man_rounded, // Updated to modern icon
                    isSelected: selectedGender == "Male",
                    onTap: () => setState(() => selectedGender = "Male"),
                  ),
                ),
                SizedBox(width: 15.w),
                Expanded(
                  child: GenderCard(
                    label: "Female",
                    icon: Icons.woman_rounded, // Updated to modern icon
                    isSelected: selectedGender == "Female",
                    onTap: () => setState(() => selectedGender = "Female"),
                  ),
                ),
              ],
            ),
            SizedBox(height: 25.h),

            // --- Input Section ---
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F6FA),
                borderRadius: BorderRadius.circular(25.r),
                border: Border.all(color: Colors.white, width: 2), // Subtle border
              ),
              child: Column(
                children: [
                  _buildInputRow("Height", _heightController, "cm", "ft/in", isMetricHeight,
                          (val) => setState(() => isMetricHeight = val)),
                  _buildInputRow("Weight", _weightController, "kg", "lbs", isMetricWeight,
                          (val) => setState(() => isMetricWeight = val)),
                  _buildInputRow("Age", _ageController, "yrs", "", true, (val) {}),
                ],
              ),
            ),
            SizedBox(height: 25.h),

            // --- Calculate Button ---
            BlocBuilder<BMIBloc, BMIState>(
              builder: (context, state) {
                return SizedBox(
                  width: double.infinity,
                  height: 55.h,
                  child: ElevatedButton(
                    onPressed: state is BMILoading ? null : _onCalculatePressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25.r)),
                      elevation: 4, // Added slight shadow
                      shadowColor: const Color(0xFF1565C0).withOpacity(0.4),
                    ),
                    child: state is BMILoading
                        ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 3)
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Calculate BMI", style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16.sp)),
                        SizedBox(width: 10.w),
                        const Icon(Icons.flash_on_rounded, color: Colors.white, size: 18), // Modern icon
                      ],
                    ),
                  ),
                );
              },
            ),

            SizedBox(height: 25.h),

            // --- Results Display ---
            BlocBuilder<BMIBloc, BMIState>(
              builder: (context, state) {
                if (state is BMISuccess) {
                  return _buildResultSection(state.result);
                } else if (state is BMIError) {
                  return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
                }
                return const SizedBox.shrink();
              },
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  // --- UI Helpers ---

  Widget _sectionLabel(String text) => Text(text, style: GoogleFonts.inter(fontSize: 11.sp, color: Colors.blueGrey, fontWeight: FontWeight.bold, letterSpacing: 1.0));

  Widget _buildInputRow(String label, TextEditingController controller, String u1, String u2, bool isSelected, Function(bool) onToggle) {
    return Padding(
      padding: EdgeInsets.only(bottom: 15.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13.sp, color: const Color(0xFF263238))),
              if (u1.isNotEmpty && u2.isNotEmpty)
                Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r)),
                  padding: EdgeInsets.all(4.r),
                  child: Row(
                    children: [
                      GestureDetector(onTap: () => onToggle(true), child: _unitTab(u1, isSelected)),
                      GestureDetector(onTap: () => onToggle(false), child: _unitTab(u2, !isSelected)),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15.r),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Row(
              children: [
                Expanded(
                    child: TextField(
                        controller: controller,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.inter(fontSize: 18.sp, fontWeight: FontWeight.bold),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "00",
                          hintStyle: TextStyle(color: Colors.grey[300]),
                        )
                    )
                ),
                Text(isSelected ? u1 : u2, style: GoogleFonts.inter(color: Colors.grey[400], fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _unitTab(String label, bool active) {
    return AnimatedContainer( // Added animation for toggle
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF1565C0) : Colors.transparent,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(label, style: TextStyle(fontSize: 10.sp, color: active ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildResultSection(dynamic result) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(24.r),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25.r),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: Column(
            children: [
              Text("YOUR RESULTS", style: GoogleFonts.inter(fontSize: 11.sp, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1)),
              SizedBox(height: 25.h),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(height: 140.r, width: 140.r, child: CircularProgressIndicator(value: (result.bmiValue / 40).clamp(0.0, 1.0), strokeWidth: 10, color: result.statusColor, backgroundColor: const Color(0xFFF1F6FA))),
                  Column(children: [Text("${result.bmiValue}", style: GoogleFonts.inter(fontSize: 36.sp, fontWeight: FontWeight.w900)), Text("BMI Value", style: GoogleFonts.inter(fontSize: 12.sp, color: Colors.grey))]),
                ],
              ),
              SizedBox(height: 25.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                decoration: BoxDecoration(color: result.statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(30.r)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.stars_rounded, color: result.statusColor, size: 18), SizedBox(width: 8.w), Text(result.status.toUpperCase(), style: GoogleFonts.inter(color: result.statusColor, fontWeight: FontWeight.w900, fontSize: 14.sp))]),
              ),
              SizedBox(height: 25.h),
              ResultGauge(bmiValue: result.bmiValue),
            ],
          ),
        ),
        SizedBox(height: 15.h),
        _infoBox("Health Recommendation", result.recommendation, const Color(0xFFD1E4FF), const Color(0xFF1565C0), Icons.lightbulb_outline),
        SizedBox(height: 15.h),
        _infoBox("IDEAL WEIGHT RANGE", result.idealWeightRange, Colors.white, Colors.black87, Icons.monitor_weight_rounded, subtitle: true),
      ],
    );
  }

  Widget _infoBox(String title, String desc, Color bg, Color textCol, IconData icon, {bool subtitle = false}) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20.r),
        border: bg == Colors.white ? Border.all(color: Colors.grey.withOpacity(0.1)) : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: GoogleFonts.inter(fontSize: 10.sp, color: subtitle ? Colors.grey : textCol, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
            SizedBox(height: 4.h),
            Text(desc, style: GoogleFonts.inter(fontSize: subtitle ? 16.sp : 12.sp, fontWeight: subtitle ? FontWeight.bold : FontWeight.normal, color: textCol))
          ])),
          Icon(icon, color: const Color(0xFF1565C0), size: 22),
        ],
      ),
    );
  }
}