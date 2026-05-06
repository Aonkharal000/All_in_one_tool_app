import 'package:flutter_bloc/flutter_bloc.dart';
import 'qr_event.dart';
import 'qr_state.dart';
import '../../domain/usecases/scan_from_gallery.dart';

class QrBloc extends Bloc<QrEvent, QrState> {
  final ScanFromGallery scanFromGalleryUsecase;

  QrBloc({required this.scanFromGalleryUsecase})
      : super(QrInitial(isFlashOn: false)) {

    // 1. Code Detected
    on<CodeDetected>((event, emit) {
      if (event.code.isNotEmpty) {
        emit(QrScanSuccess(result: event.code, isFlashOn: state.isFlashOn));
      }
    });

    // 2. Flashlight Toggle (Improved Logic)
    on<ToggleFlashlight>((event, emit) {
      final bool newFlashStatus = !state.isFlashOn;
      final currentState = state;

      if (currentState is QrScanSuccess) {
        emit(QrScanSuccess(
            result: currentState.result,
            isFlashOn: newFlashStatus
        ));
      } else if (currentState is QrScanFailure) {
        emit(QrScanFailure(
            error: currentState.error,
            isFlashOn: newFlashStatus
        ));
      } else {
        emit(QrInitial(isFlashOn: newFlashStatus));
      }
    });

    // 3. Gallery Scanning
    on<ScanFromGalleryRequested>((event, emit) async {
      final bool currentFlash = state.isFlashOn;
      emit(QrScanning(isFlashOn: currentFlash));

      try {
        final result = await scanFromGalleryUsecase();
        if (result != null && result.code.isNotEmpty) {
          emit(QrScanSuccess(result: result.code, isFlashOn: currentFlash));
        } else {
          // User ne agar image pick nahi ki ya cancel kar dia
          emit(QrInitial(isFlashOn: currentFlash));
        }
      } catch (e) {
        emit(QrScanFailure(error: "Failed to scan image", isFlashOn: currentFlash));
      }
    });

    // 4. Reset
    on<ResetScanner>((event, emit) {
      emit(QrInitial(isFlashOn: state.isFlashOn));
    });

    // 5. Start
    on<StartScanning>((event, emit) {
      emit(QrInitial(isFlashOn: state.isFlashOn));
    });
  }
}