import 'package:equatable/equatable.dart';

abstract class CurrencyEvent extends Equatable {
  const CurrencyEvent();

  @override
  List<Object?> get props => [];
}

// 1. Naya Event: Live data fetch karne ke liye
class FetchLiveRates extends CurrencyEvent {
  const FetchLiveRates();
}

// 2. Amount update karne ke liye (Keypad press par)
class UpdateAmount extends CurrencyEvent {
  final String amount;
  const UpdateAmount(this.amount);

  @override
  List<Object?> get props => [amount];
}

// 3. Currency convert trigger karne ke liye
class ConvertCurrency extends CurrencyEvent {
  const ConvertCurrency();
}

// 4. Jab user list se koi currency select kare
class CurrencySelected extends CurrencyEvent {
  final String code;
  final String flag;
  final bool isFrom;

  const CurrencySelected({
    required this.code,
    required this.flag,
    required this.isFrom,
  });

  @override
  List<Object?> get props => [code, flag, isFrom];
}

// 5. From aur To currencies ko aapas mein badalne ke liye
class CurrenciesSwapped extends CurrencyEvent {
  const CurrenciesSwapped();
}

// 6. Keypad ko hide/show karne ke liye
class ToggleKeypad extends CurrencyEvent {
  final bool isVisible;
  const ToggleKeypad(this.isVisible);

  @override
  List<Object?> get props => [isVisible];
}