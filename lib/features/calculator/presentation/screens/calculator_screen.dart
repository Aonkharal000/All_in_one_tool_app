import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bloc/calculator_bloc.dart';
import '../bloc/calculator_event.dart';
import '../bloc/calculator_state.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // Cursor sync ke liye controller
  final TextEditingController _equationController = TextEditingController();
  bool isScientific = false;

  final Color bgColor = Colors.white;
  final Color btnNumColor = const Color(0xFFF1F5F9);
  final Color btnOpColor = const Color(0xFF60A5FA);
  final Color btnActionColor = const Color(0xFFE2E8F0);
  final Color btnEqualColor = const Color(0xFF2563EB);
  final Color textDark = const Color(0xFF1E293B);
  final Color textSecondary = const Color(0xFF64748B);

  @override
  void dispose() {
    _equationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(child: _buildDisplayArea()),
            _buildKeypadArea(),
            SizedBox(height: 15.h),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
            child: Row(
              children: [
                Icon(Icons.arrow_back_ios_new, color: btnEqualColor, size: 18.sp),
                SizedBox(width: 8.w),
                Text("Calculator",
                    style: GoogleFonts.inter(
                        color: btnEqualColor,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              setState(() => isScientific = !isScientific);
              context.read<CalculatorBloc>().add(ToggleModeEvent());
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: isScientific ? btnActionColor : btnNumColor,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                children: [
                  Text(isScientific ? "Basic" : "Scientific",
                      style: GoogleFonts.inter(
                          color: btnEqualColor,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600)),
                  SizedBox(width: 8.w),
                  Icon(isScientific ? Icons.calculate : Icons.science_outlined,
                      color: btnEqualColor, size: 18.sp),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisplayArea() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
      child: BlocConsumer<CalculatorBloc, CalculatorState>(
        listener: (context, state) {
          // State change hone par controller aur cursor ko sync karna
          _equationController.text = state.equation;
          _equationController.selection = TextSelection.fromPosition(
            TextPosition(offset: state.cursorPosition),
          );
        },
        builder: (context, state) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // TextField for Cursor Support
              TextField(
                controller: _equationController,
                readOnly: true, // Custom keyboard use kar rahe hain
                showCursor: true,
                cursorColor: btnEqualColor,
                textAlign: TextAlign.right,
                style: GoogleFonts.inter(fontSize: 28.sp, color: textSecondary),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onTap: () {
                  // User ke manual tap par cursor position Bloc ko bhejna
                  context.read<CalculatorBloc>().add(
                    UpdateCursorPosition(_equationController.selection.baseOffset),
                  );
                },
              ),
              SizedBox(height: 12.h),
              FittedBox(
                child: Text(
                  state.result,
                  style: GoogleFonts.inter(
                    fontSize: 54.sp,
                    fontWeight: FontWeight.w600,
                    color: textDark,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildKeypadArea() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      child: Column(
        children: [
          if (isScientific) ...[
            _buildRow(["√", "π", "^", "!"]),
            _buildRow(["Deg", "sin", "cos", "tan"]),
            _buildRow(["Inv", "e", "ln", "log"]),
            SizedBox(height: 4.h),
          ],
          _buildRow(["AC", "( )", "%", "÷"]),
          _buildRow(["7", "8", "9", "×"]),
          _buildRow(["4", "5", "6", "-"]),
          _buildRow(["1", "2", "3", "+"]),
          _buildRow(["0", ".", "⌫", "="]),
        ],
      ),
    );
  }

  Widget _buildRow(List<String> labels) {
    return Padding(
      padding: EdgeInsets.only(bottom: isScientific ? 8.h : 12.h),
      child: Row(
        children: labels.map((label) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: CalcButton(
                text: label,
                color: _getButtonColor(label),
                textColor: _getTextColor(label),
                isSmall: isScientific,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getButtonColor(String label) {
    if (label == "=") return btnEqualColor;
    if (["AC", "( )", "%", "⌫"].contains(label)) return btnActionColor;
    if (["÷", "×", "-", "+"].contains(label)) return btnOpColor;
    return btnNumColor;
  }

  Color _getTextColor(String label) {
    if (label == "=" || ["÷", "×", "-", "+"].contains(label)) return Colors.white;
    if (["AC", "( )", "%", "⌫"].contains(label)) return const Color(0xFF2563EB);
    return textDark;
  }
}

class CalcButton extends StatefulWidget {
  final String text;
  final Color color;
  final Color textColor;
  final bool isSmall;

  const CalcButton({
    super.key,
    required this.text,
    required this.color,
    required this.textColor,
    required this.isSmall,
  });

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 60),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        HapticFeedback.selectionClick();
        context.read<CalculatorBloc>().add(CalculatorButtonPressed(widget.text));
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          height: widget.isSmall ? 44.h : 68.h,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: Center(
            child: widget.text == "⌫"
                ? Icon(Icons.backspace_outlined, color: widget.textColor, size: widget.isSmall ? 18.sp : 22.sp)
                : Text(
              widget.text,
              style: GoogleFonts.inter(
                fontSize: widget.isSmall ? 16.sp : 22.sp,
                fontWeight: FontWeight.w600,
                color: widget.textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}