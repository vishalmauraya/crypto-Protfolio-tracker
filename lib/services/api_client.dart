import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:crypto_portfolio_tracker/models/coin.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_client.g.dart';

@riverpod
class ApiClient extends _$ApiClient {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3';

  @override
  ApiClient build() => ApiClient();

  Future<List<Coin>> fetchCoinList() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=250&page=1&sparkline=false'));

      if (response.statusCode == 200) {
        List<dynamic> coinJson = json.decode(response.body);
        return coinJson.map((json) => Coin.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load coin list: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error while fetching coin list: $e');
    }
  }

  Future<Map<String, double>> fetchCoinPrices(List<String> coinIds) async {
    if (coinIds.isEmpty) {
      return {};
    }
    final String ids = coinIds.join(',');
    try {
      final response = await http.get(Uri.parse('$_baseUrl/simple/price?ids=$ids&vs_currencies=usd'));

      if (response.statusCode == 200) {
        Map<String, dynamic> pricesJson = json.decode(response.body);
        return pricesJson.map((key, value) => MapEntry(key, value['usd'].toDouble()));
      } else {
        throw Exception('Failed to load coin prices: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error while fetching coin prices: $e');
    }
  }
}
