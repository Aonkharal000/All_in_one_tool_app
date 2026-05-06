import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart'; // Naya import
import '../bloc/qr_bloc.dart';
import '../bloc/qr_event.dart';
import '../bloc/qr_state.dart';
import '../../data/repositories/qr_repository_impl.dart';

class QRGeneratorScreen extends StatefulWidget {
  const QRGeneratorScreen({super.key});

  @override
  State<QRGeneratorScreen> createState() => _QRGeneratorScreenState();
}

class _QRGeneratorScreenState extends State<QRGeneratorScreen> {
  // Controller for capturing the QR as an image
  final ScreenshotController screenshotController = ScreenshotController();
  final TextEditingController _controller = TextEditingController();

  String _getFormattedData(String input) {
    String data = input.trim();
    if (data.isEmpty) return "";

    if (RegExp(r'^[0-9]+$').hasMatch(data.replaceAll('+', ''))) {
      String cleanNumber = data.replaceAll('+', '');
      if (cleanNumber.startsWith('0')) {
        cleanNumber = '92${cleanNumber.substring(1)}';
      }
      return "https://wa.me/$cleanNumber";
    }

    if (data.toUpperCase().startsWith("WIFI:")) return data;

    if (data.startsWith('@')) {
      return "https://www.tiktok.com/$data";
    }

    return data;
  }

  @override
  Widget build(BuildContext context) {
    final qrRepo = QRRepositoryImpl();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Atmospheric Utility",
          style: GoogleFonts.inter(
              fontSize: 16.sp,
              color: const Color(0xFF1565C0),
              fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1565C0)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<QRBloc, QRState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10.h),
                Text(
                  "QR Generator",
                  style: GoogleFonts.inter(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                ),
                SizedBox(height: 25.h),

                // --- INPUT SECTION ---
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F4F9),
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            hintText: "Enter Link, WhatsApp No, or Text...",
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      ElevatedButton(
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          String finalData = _getFormattedData(_controller.text);
                          context.read<QRBloc>().add(GenerateQR(finalData));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D549B),
                          minimumSize: Size(double.infinity, 52.h),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r)),
                        ),
                        child: Text("Generate Smart QR",
                            style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                ),

                SizedBox(height: 25.h),

                // --- QR PREVIEW (With Screenshot Fix) ---
                Center(
                  child: state is QRSuccess
                      ? Screenshot(
                    controller: screenshotController,
                    child: Container(
                      padding: EdgeInsets.all(20.w), // QR ke charon taraf white space
                      decoration: BoxDecoration(
                        color: Colors.white, // Save karte waqt background white rahega
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: QrImageView(
                        data: state.qrData,
                        size: 180.w,
                        version: QrVersions.auto,
                        errorCorrectionLevel: QrErrorCorrectLevel.H,
                        gapless: true,
                        foregroundColor: const Color(0xFF0D549B),
                      ),
                    ),
                  )
                      : Container(
                    height: 220.h,
                    width: 220.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                    child: const Icon(Icons.qr_code_2, size: 60, color: Colors.grey),
                  ),
                ),

                SizedBox(height: 30.h),

                // --- EXPORT BUTTONS ---
                _buildActionButton(
                  title: "Save to Gallery",
                  icon: Icons.file_download_outlined,
                  onTap: state is QRSuccess
                      ? () async {
                    // Capture as Image Bytes
                    final imageBytes = await screenshotController.capture();
                    if (imageBytes != null) {
                      // Repository mein bytes save karne ka function call karein
                      final success = await qrRepo.saveQRCodeImage(imageBytes);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(success ? "Saved to Gallery!" : "Save Failed"),
                          backgroundColor: success ? Colors.green : Colors.red,
                        ),
                      );
                    }
                  }
                      : null,
                ),
                SizedBox(height: 12.h),
                _buildActionButton(
                  title: "Share QR Code",
                  icon: Icons.share,
                  onTap: state is QRSuccess
                      ? () async {
                    final imageBytes = await screenshotController.capture();
                    if (imageBytes != null) {
                      qrRepo.shareQRCodeImage(imageBytes);
                    }
                  }
                      : null,
                ),
                SizedBox(height: 40.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButton({required String title, required IconData icon, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Opacity(
        opacity: onTap != null ? 1.0 : 0.5,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFF1565C0)),
              SizedBox(width: 15.w),
              Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: const Color(0xFF1565C0))),
              const Spacer(),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}