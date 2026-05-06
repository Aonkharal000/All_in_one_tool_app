abstract class QrEvent {}

// 1. Scanner shuru karne ke liye
class StartScanning extends QrEvent {}

// 2. Flashlight on/off karne ke liye
class ToggleFlashlight extends QrEvent {}

// 3. Gallery se photo uthane ke liye
class ScanFromGalleryRequested extends QrEvent {}

// 4. Jab QR detect ho jaye (Is mein data pass hoga)
class CodeDetected extends QrEvent {
  final String code;
  CodeDetected(this.code);
}

// 5. ISAY ADD KAREIN: Scanner ko dobara ready karne ke liye 👈
// Jab user popup band karke 'Rescan' dabaye ga tab ye kaam aaye ga.
class ResetScanner extends QrEvent {}