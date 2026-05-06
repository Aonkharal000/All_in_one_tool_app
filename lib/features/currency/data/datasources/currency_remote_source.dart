import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

abstract class CurrencyRemoteSource {
  Future<Map<String, double>> getExchangeRates(String baseCurrency);
}

class CurrencyRemoteSourceImpl implements CurrencyRemoteSource {
  final http.Client client;

  // 1. Base URL ko ExchangeRate-API ke mutabiq set kiya (Kyunki aapki key isi ki hai)
  static const String _baseUrl = 'https://v6.exchangerate-api.com/v6';

  // 2. Aapki mojudah key
  static const String _apiKey = '48cae9e27df1295fb4da1d12';

  CurrencyRemoteSourceImpl({required this.client});

  @override
  Future<Map<String, double>> getExchangeRates(String baseCurrency) async {
    try {
      // 3. ExchangeRate-API ka URL format: baseUrl/apiKey/latest/BASE
      final url = Uri.parse('$_baseUrl/$_apiKey/latest/$baseCurrency');

      print("Fetching rates from: $url");

      final response = await client.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // 4. Is API mein response 'conversion_rates' key ke andar hota hai
        final Map<String, dynamic>? rates = data['conversion_rates'];

        if (rates == null || rates.isEmpty) {
          throw Exception("API returned empty rates");
        }

        return rates.map((key, value) {
          // num use karne se int/double dono handle ho jate hain
          return MapEntry(key, (value as num).toDouble());
        });
      } else if (response.statusCode == 403 || response.statusCode == 401) {
        throw Exception("Invalid API Key ya Permission error.");
      } else {
        throw Exception('Server Error: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Internet connection error.');
    } catch (e) {
      print("RemoteSource Error: $e");
      throw Exception('Failed to fetch data: $e');
    }
  }
}