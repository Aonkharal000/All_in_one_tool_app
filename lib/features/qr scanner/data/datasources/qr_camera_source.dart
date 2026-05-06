import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

abstract class QrCameraSource {
  /// Gallery se image pick karke QR code scan karne ke liye
  Future<String?> pickAndScan();
}

class QrCameraSourceImpl implements QrCameraSource {
  final ImagePicker _picker = ImagePicker();
  final MobileScannerController _scannerController = MobileScannerController();

  @override
  Future<String?> pickAndScan() async {
    try {
      // 1. Gallery se image select karein
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

      if (image == null) return null;

      // 2. Mobile Scanner ke zariye image se QR code extract karein
      final BarcodeCapture? capture = await _scannerController.analyzeImage(image.path);

      // 3. Agar koi code mila toh return karein warna null
      if (capture != null && capture.barcodes.isNotEmpty) {
        return capture.barcodes.first.rawValue;
      }

      return null;
    } catch (e) {
      // Error handling (e.g. permission issues)
      print("Error scanning from gallery: $e");
      return null;
    }
  }
}