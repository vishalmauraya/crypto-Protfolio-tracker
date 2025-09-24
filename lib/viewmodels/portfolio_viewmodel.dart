import 'package:crypto_portfolio_tracker/models/coin.dart';
import 'package:crypto_portfolio_tracker/models/portfolio_item.dart';
import 'package:crypto_portfolio_tracker/repositories/coin_repository.dart';
import 'package:crypto_portfolio_tracker/repositories/portfolio_repository.dart';
import 'package:crypto_portfolio_tracker/services/api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'dart:async';
import 'package:flutter/material.dart';

part 'portfolio_viewmodel.g.dart';

enum SortCriteria {
  none, // Default, no specific sorting
  nameAsc, // Sort by name ascending
  nameDesc, // Sort by name descending
  valueAsc, // Sort by holding value ascending
  valueDesc, // Sort by holding value descending
}

@riverpod
class PortfolioViewModel extends _$PortfolioViewModel {
  late final CoinRepository _coinRepository;
  late final PortfolioRepository _portfolioRepository;
  late final ApiClient _apiClient;
  Timer? _refreshTimer;
  SortCriteria _sortCriteria = SortCriteria.none;
  Map<String, double> _previousCoinPrices = {}; // To track price changes

  static const int _refreshIntervalMinutes = 5; // Refresh every 5 minutes

  @override
  Future<List<PortfolioItem>> build() async {
    _coinRepository = ref.watch(coinRepositoryProvider.notifier);
    _portfolioRepository = ref.watch(portfolioRepositoryProvider);
    _apiClient = ref.watch(apiClientProvider.notifier);

    try {
      // _coinRepository is initialized and fetches coins in its build method
      final portfolio = await _portfolioRepository.loadPortfolio();
      state = AsyncValue.data(portfolio);
      await fetchPrices();
      _startPeriodicRefresh();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }

    ref.onDispose(() {
      _refreshTimer?.cancel();
    });

    return state.value!;
  }

  Map<String, double> _coinPrices = {};
  Map<String, double> get coinPrices => _coinPrices;
  SortCriteria get sortCriteria => _sortCriteria;
  double _previousTotalPortfolioValue = 0.0;
  double get previousTotalPortfolioValue => _previousTotalPortfolioValue;

  void setSortCriteria(SortCriteria newCriteria) {
    _sortCriteria = newCriteria;
    _sortPortfolio();
  }

  void _sortPortfolio() {
    if (state.value == null) return;

    List<PortfolioItem> sortedList = List.from(state.value!); // Create a mutable copy

    sortedList.sort((a, b) {
      final coinA = _coinRepository.getCoinById(a.coinId);
      final coinB = _coinRepository.getCoinById(b.coinId);

      if (coinA == null || coinB == null) return 0; // Should not happen

      switch (_sortCriteria) {
        case SortCriteria.nameAsc:
          return coinA.name.compareTo(coinB.name);
        case SortCriteria.nameDesc:
          return coinB.name.compareTo(coinA.name);
        case SortCriteria.valueAsc:
          final valueA = a.quantity * (_coinPrices[a.coinId] ?? 0.0);
          final valueB = b.quantity * (_coinPrices[b.coinId] ?? 0.0);
          return valueA.compareTo(valueB);
        case SortCriteria.valueDesc:
          final valueA = a.quantity * (_coinPrices[a.coinId] ?? 0.0);
          final valueB = b.quantity * (_coinPrices[b.coinId] ?? 0.0);
          return valueB.compareTo(valueA);
        case SortCriteria.none:
        default:
          return 0; // No sorting
      }
    });
    state = AsyncValue.data(sortedList);
  }

  double get totalPortfolioValue {
    double total = 0.0;
    if (state.value != null) {
      for (var item in state.value!) {
        final price = _coinPrices[item.coinId] ?? 0.0;
        total += item.quantity * price;
      }
    }
    return total;
  }

  Coin? getCoinById(String id) {
    return _coinRepository.getCoinById(id);
  }

  void _startPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(minutes: _refreshIntervalMinutes), (timer) {
      fetchPrices();
    });
  }

  Future<void> fetchPrices() async {
    if (state.value == null || state.value!.isEmpty) {
      _coinPrices = {};
      _previousCoinPrices = {};
      _previousTotalPortfolioValue = 0.0;
      return;
    }

    final List<String> coinIds = state.value!.map((item) => item.coinId).toList();
    try {
      _previousCoinPrices = Map.from(_coinPrices);
      _previousTotalPortfolioValue = totalPortfolioValue; // Store current total value before fetching new prices
      _coinPrices = await _apiClient.fetchCoinPrices(coinIds);
      _sortPortfolio();
      state = AsyncValue.data(state.value!); // Trigger rebuild with new prices
    } catch (e) {
      print('Error fetching prices: $e');
      _coinPrices = {};
      _previousCoinPrices = {};
      _previousTotalPortfolioValue = 0.0;
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  double getPriceChange(String coinId) {
    final currentPrice = _coinPrices[coinId];
    final previousPrice = _previousCoinPrices[coinId];

    if (currentPrice != null && previousPrice != null && previousPrice != 0) {
      return (currentPrice - previousPrice) / previousPrice;
    }
    return 0.0;
  }

  double getTotalPortfolioValueChangePercentage() {
    if (_previousTotalPortfolioValue == 0.0 || totalPortfolioValue == 0.0) {
      return 0.0;
    }
    return (totalPortfolioValue - _previousTotalPortfolioValue) / _previousTotalPortfolioValue;
  }

  Color getPortfolioValueColor() {
    final change = getTotalPortfolioValueChangePercentage();
    if (change > 0) {
      return Colors.green;
    } else if (change < 0) {
      return Colors.red;
    } else {
      return Colors.grey;
    }
  }

  Color getHoldingValueColor(String coinId) {
    final change = getPriceChange(coinId);
    if (change > 0) {
      return Colors.green;
    } else if (change < 0) {
      return Colors.red;
    } else {
      return Colors.grey;
    }
  }

  Future<void> addOrUpdateAsset(String coinId, double quantity) async {
    state = AsyncValue.loading();
    try {
      final currentPortfolio = state.value ?? [];
      final existingItemIndex = currentPortfolio.indexWhere((item) => item.coinId == coinId);

      if (existingItemIndex != -1) {
        final updatedItem = currentPortfolio[existingItemIndex].copyWith(quantity: currentPortfolio[existingItemIndex].quantity + quantity);
        currentPortfolio[existingItemIndex] = updatedItem;
      } else {
        currentPortfolio.add(PortfolioItem(coinId: coinId, quantity: quantity));
      }
      await _portfolioRepository.savePortfolio(currentPortfolio);
      state = AsyncValue.data(currentPortfolio);
      await fetchPrices(); // Fetch new prices after modification
      _sortPortfolio();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> removeAsset(int index) async {
    state = AsyncValue.loading();
    try {
      final currentPortfolio = state.value ?? [];
      // final removedCoinName = _coinRepository.getCoinById(currentPortfolio[index].coinId)?.name ?? 'Asset';
      currentPortfolio.removeAt(index);
      await _portfolioRepository.savePortfolio(currentPortfolio);
      state = AsyncValue.data(currentPortfolio);
      await fetchPrices(); // Fetch new prices after modification
      _sortPortfolio();
      // Instead of showing a snackbar here, the UI should react to state changes
      // For example, by watching portfolioAsyncValue and showing a snackbar there.
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
