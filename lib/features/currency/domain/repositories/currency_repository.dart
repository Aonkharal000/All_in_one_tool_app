import '../entities/currency_entity.dart';

abstract class CurrencyRepository {


  Future<List<CurrencyEntity>> fetchLatestRates(String baseCurrency);
  Future<List<CurrencyEntity>> getAvailableCurrencies();


  double convert(double amount, double fromRate, double toRate);
}