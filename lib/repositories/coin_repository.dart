import 'package:crypto_portfolio_tracker/models/coin.dart';
import 'package:crypto_portfolio_tracker/services/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'coin_repository.g.dart';

@riverpod
class CoinRepository extends _$CoinRepository {
  late final ApiClient _apiClient;
  Map<String, Coin> _coinsMap = {}; // For fast lookup by ID
  List<Coin> _coinsList = []; // For displaying a searchable list

  @override
  CoinRepository build() {
    _apiClient = ref.watch(apiClientProvider);
    _initializeCoins();
    return this;
  }

  List<Coin> get coinsList => _coinsList;

  Future<void> _initializeCoins() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? cachedCoins = prefs.getString('all_coins');

      if (cachedCoins != null) {
        List<dynamic> coinJson = json.decode(cachedCoins);
        _coinsList = coinJson.map((json) => Coin.fromJson(json)).toList();
        _buildCoinMap();
      } else {
        await fetchAndCacheCoins();
      }
    } catch (e) {
      throw Exception('Error initializing coins from local storage: $e');
    }
  }

  Future<void> fetchAndCacheCoins() async {
    try {
      _coinsList = await _apiClient.fetchCoinList();
      _buildCoinMap();

      final prefs = await SharedPreferences.getInstance();
      prefs.setString('all_coins', json.encode(_coinsList.map((coin) => coin.toJson()).toList()));
    } catch (e) {
      throw Exception('Error fetching or caching coin list: $e');
    }
  }

  void _buildCoinMap() {
    _coinsMap = {for (var coin in _coinsList) coin.id: coin};
  }

  Coin? getCoinById(String id) {
    return _coinsMap[id];
  }

  List<Coin> searchCoins(String query) {
    if (query.isEmpty) {
      return [];
    }
    final lowerCaseQuery = query.toLowerCase();
    return _coinsList.where((coin) =>
        coin.name.toLowerCase().contains(lowerCaseQuery) ||
        coin.symbol.toLowerCase().contains(lowerCaseQuery)).toList();
  }
}
