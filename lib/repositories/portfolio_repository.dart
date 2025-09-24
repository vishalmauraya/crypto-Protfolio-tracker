import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto_portfolio_tracker/models/portfolio_item.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'portfolio_repository.g.dart';

@riverpod
PortfolioRepository portfolioRepository(PortfolioRepositoryRef ref) {
  return PortfolioRepository();
}

class PortfolioRepository {
  static const String _portfolioKey = 'user_portfolio';

  Future<List<PortfolioItem>> loadPortfolio() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? portfolioString = prefs.getString(_portfolioKey);

      if (portfolioString != null) {
        List<dynamic> portfolioJson = json.decode(portfolioString);
        return portfolioJson.map((json) => PortfolioItem.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      throw Exception('Error loading portfolio from local storage: $e');
    }
  }

  Future<void> savePortfolio(List<PortfolioItem> portfolio) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String portfolioString = json.encode(portfolio.map((item) => item.toJson()).toList());
      await prefs.setString(_portfolioKey, portfolioString);
    } catch (e) {
      throw Exception('Error saving portfolio to local storage: $e');
    }
  }
}
