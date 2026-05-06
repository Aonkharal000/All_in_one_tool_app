import 'package:equatable/equatable.dart';
import '../../domain/entities/currency_entity.dart';

class CurrencyState extends Equatable {
  final List<CurrencyEntity> currencies; // 👈 API se aayi hui currencies ki list
  final String fromCurrency;
  final String toCurrency;
  final String fromFlag;
  final String toFlag;
  final String amount;
  final String convertedAmount;
  final double exchangeRate;
  final bool isLoading;
  final bool isKeypadVisible;
  final String? errorMessage; // 👈 Error handle karne ke liye

  const CurrencyState({
    required this.currencies,
    required this.fromCurrency,
    required this.toCurrency,
    required this.fromFlag,
    required this.toFlag,
    required this.amount,
    required this.convertedAmount,
    required this.exchangeRate,
    required this.isLoading,
    required this.isKeypadVisible,
    this.errorMessage,
  });

  // Initial state jab app pehli baar khulegi
  factory CurrencyState.initial() => const CurrencyState(
    currencies: [],
    fromCurrency: 'USD',
    toCurrency: 'PKR',
    fromFlag: '🇺🇸',
    toFlag: '🇵🇰',
    amount: '1',
    convertedAmount: '0.00',
    exchangeRate: 0.0,
    isLoading: false,
    isKeypadVisible: false,
    errorMessage: null,
  );

  CurrencyState copyWith({
    List<CurrencyEntity>? currencies,
    String? fromCurrency,
    String? toCurrency,
    String? fromFlag,
    String? toFlag,
    String? amount,
    String? convertedAmount,
    double? exchangeRate,
    bool? isLoading,
    bool? isKeypadVisible,
    String? errorMessage,
  }) {
    return CurrencyState(
      currencies: currencies ?? this.currencies,
      fromCurrency: fromCurrency ?? this.fromCurrency,
      toCurrency: toCurrency ?? this.toCurrency,
      fromFlag: fromFlag ?? this.fromFlag,
      toFlag: toFlag ?? this.toFlag,
      amount: amount ?? this.amount,
      convertedAmount: convertedAmount ?? this.convertedAmount,
      exchangeRate: exchangeRate ?? this.exchangeRate,
      isLoading: isLoading ?? this.isLoading,
      isKeypadVisible: isKeypadVisible ?? this.isKeypadVisible,
      errorMessage: errorMessage, // Note: Hum error ko reset karne ke liye null pass kar sakte hain
    );
  }

  // Equatable props taake Bloc unnecessary rebuild na kare
  @override
  List<Object?> get props => [
    currencies,
    fromCurrency,
    toCurrency,
    fromFlag,
    toFlag,
    amount,
    convertedAmount,
    exchangeRate,
    isLoading,
    isKeypadVisible,
    errorMessage,
  ];
}