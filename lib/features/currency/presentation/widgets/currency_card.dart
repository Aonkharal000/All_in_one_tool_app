import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class CurrencyCard extends StatelessWidget {
  final String label;
  final String currencyCode;
  final String currencyName;
  final String flag;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool showCursor;
  final VoidCallback onCurrencyTap;
  final VoidCallback onAmountTap;

  const CurrencyCard({
    super.key,
    required this.label,
    required this.currencyCode,
    required this.currencyName,
    required this.flag,
    required this.controller,
    required this.focusNode,
    required this.showCursor,
    required this.onCurrencyTap,
    required this.onAmountTap,
  });

  // Cursor offset calculation ko optimize kiya hai
  double _getCursorOffset(String text, TextStyle style) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    return textPainter.size.width;
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle amountStyle = GoogleFonts.inter(
      fontSize: 28.sp, // Thoda optimize kiya size taake screen par fit aaye
      fontWeight: FontWeight.w700,
      color: const Color(0xFF0D47A1),
      letterSpacing: -0.5,
    );

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LABEL SECTION
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label.toUpperCase(),
                style: GoogleFonts.inter(
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w800,
                  fontSize: 10.sp,
                  letterSpacing: 1.2,
                ),
              ),
              // Indicator for active input
              if (showCursor)
                Container(
                  width: 8.r,
                  height: 8.r,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1565C0),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),

          SizedBox(height: 12.h),

          // CURRENCY SELECTOR ROW
          InkWell(
            onTap: onCurrencyTap,
            borderRadius: BorderRadius.circular(12.r),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18.r,
                  backgroundColor: const Color(0xFFF1F5F9),
                  child: Text(flag, style: TextStyle(fontSize: 18.sp)),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            currencyCode,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                          Icon(Icons.keyboard_arrow_down_rounded,
                              color: const Color(0xFF1565C0), size: 20.sp),
                        ],
                      ),
                      Text(
                        currencyName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          color: const Color(0xFF94A3B8),
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ),
                ),

                // AMOUNT DISPLAY AREA
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: onAmountTap,
                    behavior: HitTestBehavior.opaque,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        physics: const ClampingScrollPhysics(),
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(right: showCursor ? 4.w : 0),
                              child: Text(
                                controller.text.isEmpty ? "0" : controller.text,
                                style: amountStyle.copyWith(
                                  color: controller.text.isEmpty || controller.text == "0"
                                      ? const Color(0xFFCBD5E1)
                                      : const Color(0xFF0D47A1),
                                ),
                              ),
                            ),

                            // Cursor placement logic
                            if (showCursor)
                              Positioned(
                                left: _getCursorOffset(
                                    controller.text.isEmpty ? "0" : controller.text,
                                    amountStyle
                                ),
                                child: const _BlinkingCursor(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BlinkingCursor extends StatefulWidget {
  const _BlinkingCursor();

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500)
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 2.w,
        height: 24.h,
        decoration: BoxDecoration(
          color: const Color(0xFF1565C0),
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}