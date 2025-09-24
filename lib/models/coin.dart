class Coin {
  final String id;
  final String symbol;
  final String name;
  final String? image; // Added for coin logo

  Coin({
    required this.id,
    required this.symbol,
    required this.name,
    this.image,
  });

  factory Coin.fromJson(Map<String, dynamic> json) {
    return Coin(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      image: json['image'] as String?, // Image URL is now available
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'name': name,
    };
  }
}
