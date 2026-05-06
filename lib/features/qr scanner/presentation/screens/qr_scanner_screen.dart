import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import '../bloc/qr_bloc.dart';
import '../bloc/qr_event.dart';
import '../bloc/qr_state.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

// Added TickerProviderStateMixin for the scanning animation
class _QrScannerScreenState extends State<QrScannerScreen> with TickerProviderStateMixin {
  final MobileScannerController controller = MobileScannerController();
  final ImagePicker _picker = ImagePicker();
  bool isFlashOn = false;
  bool isScanning = true;

  // Animation controllers for the scanning line
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Setup scanning line animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    controller.dispose();
    super.dispose();
  }

  // --- SMART DATA EXTRACTION ---
  String _parseScannedData(String rawData) {
    if (rawData.toUpperCase().startsWith("WIFI:")) {
      final RegExp passRegExp = RegExp(r'P:(.*?);');
      final match = passRegExp.firstMatch(rawData);

      if (match != null && match.group(1) != null) {
        return match.group(1)!;
      }
    }
    return rawData;
  }

  // --- CLEANEST RESULT DISPLAY ---
  void _showResult(String code) {
    if (!isScanning) return;

    final String displayData = _parseScannedData(code);

    setState(() => isScanning = false);
    HapticFeedback.selectionClick();
    controller.stop();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40.w, height: 4.h, color: Colors.grey[200]),
            SizedBox(height: 30.h),
            SelectableText(
              displayData,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 20.sp,
                  color: const Color(0xFF1565C0),
                  fontWeight: FontWeight.w700
              ),
            ),
            if (code.toUpperCase().startsWith("WIFI:")) ...[
              SizedBox(height: 8.h),
              Text(
                "WiFi Password Detected",
                style: GoogleFonts.inter(fontSize: 10.sp, color: Colors.grey, fontWeight: FontWeight.w500),
              ),
            ],
            SizedBox(height: 35.h),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      backgroundColor: const Color(0xFFF1F4F9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: displayData));
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Copied!"), behavior: SnackBarBehavior.floating)
                      );
                    },
                    child: Text("Copy & Close", style: GoogleFonts.inter(color: const Color(0xFF1565C0), fontWeight: FontWeight.bold)),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text("Rescan", style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).then((_) {
      setState(() => isScanning = true);
      controller.start();
    });
  }

  Future<void> _scanFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final BarcodeCapture? capture = await controller.analyzeImage(image.path);
      if (capture != null && capture.barcodes.isNotEmpty) {
        final String code = capture.barcodes.first.rawValue ?? "";
        _showResult(code);
        if (mounted) context.read<QrBloc>().add(CodeDetected(code));
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("No QR code found"), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<QrBloc, QrState>(
      listener: (context, state) {
        if (state is QrScanSuccess) {
          _showResult(state.result);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: const Color(0xFF1565C0), size: 22.sp),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            "Scanner",
            style: GoogleFonts.inter(
              color: const Color(0xFF1565C0),
              fontWeight: FontWeight.w700,
              fontSize: 16.sp,
            ),
          ),
        ),
        body: Stack(
          children: [
            MobileScanner(
              controller: controller,
              onDetect: (capture) {
                final List<Barcode> barcodes = capture.barcodes;
                if (barcodes.isNotEmpty && isScanning) {
                  final String code = barcodes.first.rawValue ?? "";
                  context.read<QrBloc>().add(CodeDetected(code));
                  _showResult(code);
                }
              },
            ),

            // Overlay Shape
            Container(
              decoration: ShapeDecoration(
                shape: QrScannerOverlayShape(
                  borderColor: Colors.blueAccent,
                  borderRadius: 24.r,
                  borderLength: 35.w,
                  borderWidth: 6.w,
                  cutOutSize: 260.w,
                ),
              ),
            ),

            // --- ADDED: MOVING SCAN LINE ---
            if (isScanning)
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  double cutOutSize = 260.w;
                  // Center the line inside the cutout
                  double topOffset = (MediaQuery.of(context).size.height - cutOutSize) / 2;
                  // Fine tuning to align with AppBar height and screen center
                  topOffset -= 40.h;

                  return Positioned(
                    top: topOffset + (_animation.value * cutOutSize),
                    left: (MediaQuery.of(context).size.width - 230.w) / 2,
                    child: Container(
                      width: 230.w,
                      height: 3.h,
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blueAccent.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          )
                        ],
                        gradient: const LinearGradient(
                          colors: [Colors.transparent, Colors.blueAccent, Colors.transparent],
                        ),
                      ),
                    ),
                  );
                },
              ),

            Positioned(
              bottom: 80.h,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildCircleButton(
                    icon: isFlashOn ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded,
                    onTap: () {
                      controller.toggleTorch();
                      setState(() => isFlashOn = !isFlashOn);
                    },
                  ),
                  SizedBox(width: 40.w),
                  _buildCircleButton(
                    icon: Icons.photo_library_rounded,
                    onTap: _scanFromGallery,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60.r,
        width: 60.r,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24, width: 1),
        ),
        child: Icon(icon, color: Colors.white, size: 26.sp),
      ),
    );
  }
}

class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderWidth;
  final double borderLength;
  final double borderRadius;
  final double cutOutSize;

  const QrScannerOverlayShape({
    this.borderColor = Colors.white,
    this.borderWidth = 10,
    this.borderLength = 40,
    this.borderRadius = 0,
    this.cutOutSize = 250,
  });

  @override EdgeInsetsGeometry get dimensions => const EdgeInsets.all(10);
  @override Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path();
  @override Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()..addRect(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final center = rect.center;
    final cutOutRect = Rect.fromCenter(center: center, width: cutOutSize, height: cutOutSize);

    canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addRect(rect), Path()..addRRect(RRect.fromRectAndRadius(cutOutRect, Radius.circular(borderRadius)))),
      Paint()..color = Colors.black.withOpacity(0.7),
    );

    final borderPaint = Paint()..color = borderColor..style = PaintingStyle.stroke..strokeWidth = borderWidth..strokeCap = StrokeCap.round;
    final path = Path();

    path.moveTo(cutOutRect.left, cutOutRect.top + borderLength);
    path.lineTo(cutOutRect.left, cutOutRect.top);
    path.lineTo(cutOutRect.left + borderLength, cutOutRect.top);

    path.moveTo(cutOutRect.right - borderLength, cutOutRect.top);
    path.lineTo(cutOutRect.right, cutOutRect.top);
    path.lineTo(cutOutRect.right, cutOutRect.top + borderLength);

    path.moveTo(cutOutRect.left, cutOutRect.bottom - borderLength);
    path.lineTo(cutOutRect.left, cutOutRect.bottom);
    path.lineTo(cutOutRect.left + borderLength, cutOutRect.bottom);

    path.moveTo(cutOutRect.right - borderLength, cutOutRect.bottom);
    path.lineTo(cutOutRect.right, cutOutRect.bottom);
    path.lineTo(cutOutRect.right, cutOutRect.bottom - borderLength);

    canvas.drawPath(path, borderPaint);
  }
  @override ShapeBorder scale(double t) => this;
}