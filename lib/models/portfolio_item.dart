class PortfolioItem {
  final String coinId;
  final double quantity;

  PortfolioItem({
    required this.coinId,
    required this.quantity,
  });

  factory PortfolioItem.fromJson(Map<String, dynamic> json) {
    return PortfolioItem(
      coinId: json['coinId'],
      quantity: json['quantity'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coinId': coinId,
      'quantity': quantity,
    };
  }

  PortfolioItem copyWith({String? coinId, double? quantity}) {
    return PortfolioItem(
      coinId: coinId ?? this.coinId,
      quantity: quantity ?? this.quantity,
    );
  }
}
