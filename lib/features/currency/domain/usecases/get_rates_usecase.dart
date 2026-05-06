import '../entities/currency_entity.dart';
import '../repositories/currency_repository.dart';

class GetRatesUseCase {
  final CurrencyRepository repository;

  GetRatesUseCase(this.repository);

  Future<List<CurrencyEntity>> call(String baseCurrency) async {
    try {
      // 1. Repository se latest rates aur currency data fetch karein
      final List<CurrencyEntity> currencies = await repository.fetchLatestRates(baseCurrency);

      // 2. Extra Validation: Agar rates fetch nahi hue ya zero hain toh debug karein
      if (currencies.isEmpty) {
        print("UseCase Warning: Currencies list is empty.");
        return [];
      }

      // 3. Sorting logic (Alphabetical order: AED, EUR, GBP, PKR, USD...)
      // Isse UI mein list hamesha organized dikhegi
      currencies.sort((a, b) => a.code.compareTo(b.code));

      return currencies;
    } catch (e) {
      // Professional approach: Pura error context bhejien
      throw Exception("GetRatesUseCase Error: ${e.toString()}");
    }
  }
}