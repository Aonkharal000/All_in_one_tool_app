import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/qr_entity.dart';
import '../../domain/usecases/generate_qr_usecase.dart';
import 'qr_event.dart';
import 'qr_state.dart';

class QRBloc extends Bloc<QREvent, QRState> {
  final GenerateQRUseCase generateQRUseCase;

  // Positional constructor: injection_container mein sl(sl()) use hoga
  QRBloc(this.generateQRUseCase) : super(QRInitial()) {

    on<GenerateQR>((event, emit) async {
      final String trimmedText = event.text.trim();

      // 1. Input Validation
      if (trimmedText.isEmpty) {
        emit(QRInitial());
        return;
      }

      // 2. Loading State
      emit(QRLoading());

      try {
        // 3. Domain Logic Execution
        final qrEntity = QREntity(content: trimmedText);
        final result = await generateQRUseCase.execute(qrEntity);

        // 4. Success State
        emit(QRSuccess(result));
      } catch (e) {
        // 5. Error State
        emit(QRError("QR Code generate error: ${e.toString()}"));
      }
    });

    // Reset Logic: Jab input field empty ho jaye
    on<QREvent>((event, emit) {
      if (event is GenerateQR && event.text.trim().isEmpty) {
        emit(QRInitial());
      }
    });
  }
}