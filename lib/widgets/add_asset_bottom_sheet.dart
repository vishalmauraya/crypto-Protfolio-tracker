import 'package:flutter/material.dart';
import 'package:crypto_portfolio_tracker/models/coin.dart';
import 'package:crypto_portfolio_tracker/repositories/coin_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:crypto_portfolio_tracker/viewmodels/add_asset_viewmodel.dart';

class AddAssetBottomSheet extends ConsumerStatefulWidget {
  final Function(String coinId, double quantity) onSave;

  const AddAssetBottomSheet({
    super.key,
    required this.onSave,
  });

  @override
  ConsumerState<AddAssetBottomSheet> createState() => _AddAssetBottomSheetState();
}

class _AddAssetBottomSheetState extends ConsumerState<AddAssetBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  Coin? _selectedCoin;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    ref.read(addAssetViewModelProvider.notifier).searchCoins(_searchController.text);
  }

  void _selectCoin(Coin coin) {
    setState(() {
      _selectedCoin = coin;
      _searchController.text = coin.name;
      ref.read(addAssetViewModelProvider.notifier).searchCoins(''); // Clear search results after selection
    });
  }

  void _saveAsset() {
    if (_formKey.currentState!.validate()) {
      if (_selectedCoin == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a cryptocurrency.')),
        );
        return;
      }
      final double quantity = double.parse(_quantityController.text);
      widget.onSave(_selectedCoin!.id, quantity);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchResults = ref.watch(addAssetViewModelProvider);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Add New Asset',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _searchController,
                decoration: const InputDecoration(
                  labelText: 'Search Coin (e.g., Bitcoin, BTC)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.search),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a coin name or symbol.';
                  }
                  if (_selectedCoin == null || _selectedCoin!.name != value) {
                    return 'Please select a valid coin from the suggestions.';
                  }
                  return null;
                },
              ),
              if (searchResults.isNotEmpty && _selectedCoin?.name != _searchController.text)
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: searchResults.length,
                    itemBuilder: (context, index) {
                      final coin = searchResults[index];
                      return ListTile(
                        title: Text('${coin.name} (${coin.symbol.toUpperCase()})'),
                        onTap: () => _selectCoin(coin),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^[0-9]+(\.[0-9]+)?$|\.'))],
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a quantity.';
                  }
                  final double? quantity = double.tryParse(value);
                  if (quantity == null || quantity <= 0) {
                    return 'Please enter a valid positive number.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveAsset,
                  child: const Text('Add to Portfolio'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
