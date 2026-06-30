class MarketerModel {
  final int rank;
  final String name;
  final int customersCount;
  final double commission;

  MarketerModel({
    required this.rank,
    required this.name,
    required this.customersCount,
    required this.commission,
  });

  factory MarketerModel.fromJson(Map<String, dynamic> json) {
    return MarketerModel(
      rank: json['rank'] ?? 0,
      name: json['name'] ?? '',
      customersCount: json['customers_count'] ?? 0,
      commission: (json['commission'] ?? 0).toDouble(),
    );
  }
}
