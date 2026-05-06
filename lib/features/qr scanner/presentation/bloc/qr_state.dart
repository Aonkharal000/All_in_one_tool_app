abstract class QrState {
  final bool isFlashOn;
  final bool isLoading;

  QrState({required this.isFlashOn, this.isLoading = false});
}

// 1. Initial State
class QrInitial extends QrState {
  QrInitial({bool isFlashOn = false}) : super(isFlashOn: isFlashOn);
}

// 2. Scanning State (Jab process ho raha ho)
class QrScanning extends QrState {
  QrScanning({required bool isFlashOn}) : super(isFlashOn: isFlashOn, isLoading: true);
}

// 3. SUCCESS STATE (Ye UI ke errors fix karega) 👈
class QrScanSuccess extends QrState {
  final String result; // UI isi 'result' ko dhoond raha hai

  QrScanSuccess({required this.result, required bool isFlashOn})
      : super(isFlashOn: isFlashOn, isLoading: false);
}

// 4. Failure State
class QrScanFailure extends QrState {
  final String error;
  QrScanFailure({required this.error, required bool isFlashOn})
      : super(isFlashOn: isFlashOn);
}