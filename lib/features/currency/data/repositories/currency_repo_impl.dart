import '../../domain/entities/currency_entity.dart';
import '../../domain/repositories/currency_repository.dart';
import '../datasources/currency_remote_source.dart';
import '../models/currency_model.dart';

class CurrencyRepoImpl implements CurrencyRepository {
  final CurrencyRemoteSource remoteDataSource;

  CurrencyRepoImpl({required this.remoteDataSource});

  @override
  Future<List<CurrencyEntity>> fetchLatestRates(String baseCurrency) async {
    try {
      // 1. Live Data Fetch karein
      final Map<String, double> ratesMap = await remoteDataSource.getExchangeRates(baseCurrency);

      // 2. Available currencies (fallback list) lein
      final List<CurrencyEntity> available = await getAvailableCurrencies();

      // 3. Mapping logic with high reliability
      final List<CurrencyEntity> updatedList = available.map((currency) {
        final String code = currency.code.toUpperCase().trim();

        // Check karein ke API map mein ye key mojood hai ya nahi
        if (ratesMap.containsKey(code)) {
          final double liveRate = (ratesMap[code] as num).toDouble();

          return CurrencyModel(
            code: currency.code,
            name: currency.name,
            flag: currency.flag,
            rate: liveRate > 0 ? liveRate : currency.rate, // 0.0 se bachne ke liye
          );
        }

        // Agar API mein wo currency nahi mili (jaise PKR log mein missing thi)
        // Toh default hardcoded rate return karein (0.0 nahi)
        return currency;
      }).toList();

      print("DEBUG: Successfully mapped ${updatedList.length} currencies");
      return updatedList;

    } catch (e) {
      print("DEBUG: Repository Error: $e");
      return await getAvailableCurrencies();
    }
  }

  @override
  Future<List<CurrencyEntity>> getAvailableCurrencies() async {
    // In rates ko realistic fallback values dein taake error ki surat mein 0 na dikhe
    return [
      const CurrencyModel(code: 'USD', name: 'United States Dollar', flag: '🇺🇸', rate: 1.0),
      const CurrencyModel(code: 'PKR', name: 'Pakistani Rupee', flag: '🇵🇰', rate: 278.50),
      const CurrencyModel(code: 'EUR', name: 'Euro', flag: '🇪🇺', rate: 0.92),
      const CurrencyModel(code: 'GBP', name: 'British Pound Sterling', flag: '🇬🇧', rate: 0.79),
      const CurrencyModel(code: 'INR', name: 'Indian Rupee', flag: '🇮🇳', rate: 83.30),
      const CurrencyModel(code: 'AED', name: 'UAE Dirham', flag: '🇦🇪', rate: 3.67),
      const CurrencyModel(code: 'SAR', name: 'Saudi Riyal', flag: '🇸🇦', rate: 3.75),
      const CurrencyModel(code: 'JPY', name: 'Japanese Yen', flag: '🇯🇵', rate: 151.0),
    ];
  }

  @override
  double convert(double amount, double fromRate, double toRate) {
    if (amount <= 0 || fromRate <= 0) return 0.0;
    // Calculation: (Amount / FromRate) * ToRate
    return (amount / fromRate) * toRate;
  }
}