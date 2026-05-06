import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/currency_entity.dart';
import '../../domain/usecases/get_rates_usecase.dart';
import 'currency_event.dart';
import 'currency_state.dart';

class CurrencyBloc extends Bloc<CurrencyEvent, CurrencyState> {
  final GetRatesUseCase getRatesUseCase;

  // Constructor named parameter hi rakha hai kyunki injection container mein wahi set hai
  CurrencyBloc({required this.getRatesUseCase}) : super(CurrencyState.initial()) {

    on<FetchLiveRates>((event, emit) async {
      emit(state.copyWith(isLoading: true, errorMessage: null));
      try {
        final List<CurrencyEntity> currencies = await getRatesUseCase.call("USD");

        emit(state.copyWith(
          currencies: currencies,
          isLoading: false,
        ));

        // Rates aane ke baad initial calculation
        _calculateConversion(emit);
      } catch (e) {
        emit(state.copyWith(
            isLoading: false,
            errorMessage: "Rates loading failed. Please try again."
        ));
      }
    });

    on<ToggleKeypad>((event, emit) {
      emit(state.copyWith(isKeypadVisible: event.isVisible));
    });

    on<UpdateAmount>((event, emit) {
      String cleanAmount = event.amount;
      if (cleanAmount.isEmpty || cleanAmount == ".") {
        cleanAmount = "0";
      }
      emit(state.copyWith(amount: cleanAmount));
      _calculateConversion(emit);
    });

    on<CurrencySelected>((event, emit) {
      if (event.isFrom) {
        emit(state.copyWith(fromCurrency: event.code, fromFlag: event.flag));
      } else {
        emit(state.copyWith(toCurrency: event.code, toFlag: event.flag));
      }
      _calculateConversion(emit);
    });

    on<CurrenciesSwapped>((event, emit) {
      emit(state.copyWith(
        fromCurrency: state.toCurrency,
        fromFlag: state.toFlag,
        toCurrency: state.fromCurrency,
        toFlag: state.fromFlag,
      ));
      _calculateConversion(emit);
    });
  }

  void _calculateConversion(Emitter<CurrencyState> emit) {
    // Agar list khali hai toh calculation skip karein
    if (state.currencies.isEmpty) return;

    try {
      // Jahan currencies find kar rahe hain, wahan 'orElse' handle karna safe hai
      final fromData = state.currencies.firstWhere(
            (c) => c.code == state.fromCurrency,
        orElse: () => state.currencies.first,
      );
      final toData = state.currencies.firstWhere(
            (c) => c.code == state.toCurrency,
        orElse: () => state.currencies.last,
      );

      if (fromData.rate <= 0) return;

      final double input = double.tryParse(state.amount) ?? 0.0;

      // Base (USD) ke zariye conversion: (Input / FromRate) * ToRate
      final double amountInUsd = input / fromData.rate;
      final double finalResult = amountInUsd * toData.rate;

      // UI ke liye unit rate: 1 FromCurrency = Kitne ToCurrency
      final double unitRate = (1 / fromData.rate) * toData.rate;

      emit(state.copyWith(
        exchangeRate: unitRate,
        convertedAmount: finalResult.toStringAsFixed(2),
      ));
    } catch (e) {
      emit(state.copyWith(convertedAmount: "0.00"));
    }
  }
}