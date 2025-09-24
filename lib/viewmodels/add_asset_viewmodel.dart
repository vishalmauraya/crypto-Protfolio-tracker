import 'package:crypto_portfolio_tracker/models/coin.dart';
import 'package:crypto_portfolio_tracker/repositories/coin_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'add_asset_viewmodel.g.dart';

@riverpod
class AddAssetViewModel extends _$AddAssetViewModel {
  late final CoinRepository _coinRepository;

  @override
  List<Coin> build() {
    _coinRepository = ref.watch(coinRepositoryProvider.notifier);
    return [];
  }

  void searchCoins(String query) {
    if (query.isEmpty) {
      state = [];
      return;
    }
    state = _coinRepository.searchCoins(query);
  }
}
