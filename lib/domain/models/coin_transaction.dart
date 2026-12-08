/// Satu catatan perubahan koin (FR-TKO-05).
class CoinTransaction {
  const CoinTransaction({
    required this.hour,
    required this.amount,
    required this.description,
  });

  factory CoinTransaction.fromJson(Map<String, dynamic> json) =>
      CoinTransaction(
        hour: json['hour'] as int,
        amount: json['amount'] as int,
        description: json['description'] as String,
      );

  final int hour;
  final int amount;
  final String description;

  CoinTransaction copyWith({int? hour, int? amount, String? description}) =>
      CoinTransaction(
        hour: hour ?? this.hour,
        amount: amount ?? this.amount,
        description: description ?? this.description,
      );

  Map<String, dynamic> toJson() =>
      {'hour': hour, 'amount': amount, 'description': description};
}
