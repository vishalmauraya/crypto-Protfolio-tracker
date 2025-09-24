import 'package:flutter/material.dart';
import 'dart:async';
import 'package:crypto_portfolio_tracker/repositories/coin_repository.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:crypto_portfolio_tracker/viewmodels/portfolio_viewmodel.dart';
import 'package:crypto_portfolio_tracker/widgets/add_asset_bottom_sheet.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crypto Portfolio Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  final List<Color> colors = [Colors.blueAccent, Colors.purpleAccent]; // Define colors for gradient

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _animation = Tween<double>(begin: 0.0, end: 1.5).animate(_animationController);

    _animationController.forward();

    _initializeData();
  }

  Future<void> _initializeData() async {
    // Initialize CoinRepository here (it will fetch/cache coins)
    ref.read(coinRepositoryProvider.notifier);
    // Pre-load portfolio data to speed up PortfolioScreen
    ref.read(portfolioViewModelProvider);

    Timer(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (context, animation, secondaryAnimation) => const PortfolioScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Set Scaffold background to transparent
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors), // Apply gradient to Container
        ),
        child: Center(
          child: FadeTransition(
            opacity: _animation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: MediaQuery.of(context).size.height*0.4,),
                Image.asset(
                  'assets/app_logo.png',
                  width: 150,
                  height: 150,
                ),
                const SizedBox(height: 20),
                 Text(
                  'Crypto Tracker'.toUpperCase(),
                  style: GoogleFonts.aBeeZee(textStyle: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),)
                ),
                Spacer(),
                Text("#Big Boys Things",
                  style: GoogleFonts.aBeeZee(textStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),),),
                SizedBox(height: MediaQuery.of(context).size.height*0.04,),

              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portfolioAsyncValue = ref.watch(portfolioViewModelProvider);
    final portfolioViewModel = ref.read(portfolioViewModelProvider.notifier);
    final _currencyFormatter = NumberFormat.currency(locale: 'en_US', symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard',style: GoogleFonts.aBeeZee(textStyle: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),),
        centerTitle: true,
        backgroundColor: Colors.grey.shade400,
        leading: Icon(Icons.person),
        actions: [
          PopupMenuButton<SortCriteria>(
            onSelected: (criteria) {
              portfolioViewModel.setSortCriteria(criteria);
            },
            itemBuilder: (context) => <PopupMenuEntry<SortCriteria>>[
              const PopupMenuItem<SortCriteria>(
                value: SortCriteria.none,
                child: Text('No Sort'),
              ),
              const PopupMenuItem<SortCriteria>(
                value: SortCriteria.nameAsc,
                child: Text('Name (A-Z)'),
              ),
              const PopupMenuItem<SortCriteria>(
                value: SortCriteria.nameDesc,
                child: Text('Name (Z-A)'),
              ),
              const PopupMenuItem<SortCriteria>(
                value: SortCriteria.valueAsc,
                child: Text('Value (Low to High)'),
              ),
              const PopupMenuItem<SortCriteria>(
                value: SortCriteria.valueDesc,
                child: Text('Value (High to Low)'),
              ),
            ],
            icon: const Icon(Icons.menu), // Add a sort icon
          ),
        ],
      ),
      body: portfolioAsyncValue.when(
        data: (portfolio) {
          final totalPortfolioValue = portfolioViewModel.totalPortfolioValue;
          final coinPrices = portfolioViewModel.coinPrices;

          if (portfolio.isEmpty) {
            return RefreshIndicator(
              onRefresh: portfolioViewModel.fetchPrices,
              child: const Center(
                child: Text('Add some cryptocurrencies to your portfolio!'),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: portfolioViewModel.fetchPrices,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [

                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [ Colors.white,Colors.blueAccent,]),
                        ),
                        child: CircleAvatar(
                            radius: MediaQuery.of(context).size.height*0.09,
                            backgroundColor: Colors.transparent,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("Net Value", style:GoogleFonts.inter(textStyle:  TextStyle(fontSize: MediaQuery.of(context).size.height*0.02, fontWeight: FontWeight.bold, color: Colors.black),)),

                                Text("${_currencyFormatter.format(totalPortfolioValue)}", style:GoogleFonts.pacifico(textStyle:  TextStyle(fontSize: MediaQuery.of(context).size.height*0.03, fontWeight: FontWeight.bold, color: portfolioViewModel.getPortfolioValueColor()),)),

                              ],
                            ),
                        ),
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: portfolio.length,
                    itemBuilder: (context, index) {
                      final item = portfolio[index];
                      final coin = portfolioViewModel.getCoinById(item.coinId);
                      final price = coinPrices[item.coinId] ?? 0.0;
                      final holdingValue = item.quantity * price;
                      final holdingValueColor = portfolioViewModel.getHoldingValueColor(item.coinId);

                      if (coin == null) {
                        return const SizedBox.shrink();
                      }

                      return Dismissible(
                        key: ValueKey(item.coinId),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (direction) async {
                          await portfolioViewModel.removeAsset(index);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${coin.name} removed'),
                            ),
                          );
                        },
                        child: Card(
                          color: holdingValueColor.withOpacity(0.7),
                          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                if (coin.image != null)
                                  Image.network(
                                    coin.image!,
                                    width: 40,
                                    height: 40,
                                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.currency_bitcoin, size: 40),
                                  ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            '${coin.name} (${coin.symbol.toUpperCase()})',
                                            style: GoogleFonts.inclusiveSans(textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
                                          ),
                                          const SizedBox(width: 8),
                                          Builder(
                                            builder: (context) {
                                              final priceChange = portfolioViewModel.getPriceChange(item.coinId);
                                              if (priceChange > 0) {
                                                return const Icon(Icons.arrow_upward, color: Colors.green, size: 16);
                                              } else if (priceChange < 0) {
                                                return const Icon(Icons.arrow_downward, color: Colors.red, size: 16);
                                              } else {
                                                return const SizedBox.shrink();
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            children: [
                                              Text('Quantity ',style: GoogleFonts.padauk(textStyle: TextStyle(fontWeight: FontWeight.bold,fontSize:MediaQuery.of(context).size.height*0.018 ),)),
                                              Text("${item.quantity}",style: GoogleFonts.pacifico(textStyle: TextStyle(fontWeight: FontWeight.bold,fontSize:MediaQuery.of(context).size.height*0.018 ),)),
                                            ],
                                          ),
                                          Column(
                                            children: [
                                              Text('Current Price',style: GoogleFonts.padauk(textStyle: TextStyle(fontWeight: FontWeight.bold,fontSize:MediaQuery.of(context).size.height*0.018 ),)),
                                              Text("${_currencyFormatter.format(price)}",style: GoogleFonts.pacifico(textStyle: TextStyle(fontWeight: FontWeight.bold,fontSize:MediaQuery.of(context).size.height*0.018 ),)),
                                            ],
                                          ),
                                          Column(
                                            children: [
                                              Text('Holding Value',style: GoogleFonts.padauk(textStyle: TextStyle(fontWeight: FontWeight.bold,fontSize:MediaQuery.of(context).size.height*0.018 ),)),
                                              Text("${_currencyFormatter.format(holdingValue)}",style: GoogleFonts.pacifico(textStyle: TextStyle(fontWeight: FontWeight.bold,fontSize:MediaQuery.of(context).size.height*0.018 ),)),
                                            ],
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                ),

              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor:Colors.white,
        foregroundColor: Colors.blueAccent,
        elevation: 5,
        shape: CircleBorder(),
        onPressed: () {
          _showAddAssetBottomSheet(context, ref);
        },
        child: const Icon(Icons.add),

      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
      backgroundColor: Colors.white,
    );
  }

  void _showAddAssetBottomSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return AddAssetBottomSheet(
          onSave: (coinId, quantity) async {
            final portfolioViewModel = ref.read(portfolioViewModelProvider.notifier);
            await portfolioViewModel.addOrUpdateAsset(coinId, quantity);
          },
        );
      },
    );
  }
}
