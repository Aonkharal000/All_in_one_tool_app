import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class UnitInputField extends StatefulWidget {
  final String label;
  final String selectedUnit;
  final String value;
  final VoidCallback onUnitTap;
  final Function(String)? onChanged;
  final bool isInput;
  final FocusNode? focusNode;
  final VoidCallback? onTap;

  const UnitInputField({
    super.key,
    required this.label,
    required this.selectedUnit,
    required this.value,
    required this.onUnitTap,
    this.onChanged,
    this.isInput = false,
    this.focusNode,
    this.onTap,
  });

  @override
  State<UnitInputField> createState() => _UnitInputFieldState();
}

class _UnitInputFieldState extends State<UnitInputField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);

    // Focus change par UI update karne ke liye listener
    widget.focusNode?.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant UnitInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.text = widget.value;

      // FIX: 'TextPosition' (offset) logic for cursor
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
    }
  }

  @override
  void dispose() {
    widget.focusNode?.removeListener(_onFocusChange);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Focus status check for styling
    final bool isFocused = widget.focusNode?.hasFocus ?? false;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8FF),
        borderRadius: BorderRadius.circular(24.r),
        // Active border jab field select ho
        border: widget.isInput && isFocused
            ? Border.all(color: const Color(0xFF1565C0), width: 1.5)
            : Border.all(color: Colors.transparent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: widget.onUnitTap,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.selectedUnit,
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2D3142),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(Icons.keyboard_arrow_down,
                          size: 18.sp,
                          color: const Color(0xFF1565C0)),
                    ],
                  ),
                ),
              ),
              Text(
                widget.label.toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black38,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: _controller,
            focusNode: widget.focusNode,
            readOnly: true, // System keyboard blocked
            showCursor: widget.isInput,
            enableInteractiveSelection: false, // Copy-Paste menu disabled
            onTap: widget.onTap,
            style: GoogleFonts.inter(
              fontSize: 26.sp,
              fontWeight: FontWeight.bold,
              color: widget.isInput ? const Color(0xFF1565C0) : Colors.black87,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: "0",
              hintStyle: TextStyle(color: Colors.grey.shade400),
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}