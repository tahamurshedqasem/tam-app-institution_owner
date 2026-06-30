class DashboardModel {
  final int totalCustomers;
  final int totalInstitutions;
  final double totalSavings;
  final double pendingCommissions;
  final double customersGrowth;
  final double institutionsGrowth;
  final double savingsGrowth;
  final double commissionsGrowth;

  DashboardModel({
    required this.totalCustomers,
    required this.totalInstitutions,
    required this.totalSavings,
    required this.pendingCommissions,
    this.customersGrowth = 0,
    this.institutionsGrowth = 0,
    this.savingsGrowth = 0,
    this.commissionsGrowth = 0,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      totalCustomers: json['total_customers'] ?? 0,
      totalInstitutions: json['total_institutions'] ?? 0,
      totalSavings: (json['total_savings'] ?? 0).toDouble(),
      pendingCommissions: (json['pending_commissions'] ?? 0).toDouble(),
      customersGrowth: (json['customers_growth'] ?? 0).toDouble(),
      institutionsGrowth: (json['institutions_growth'] ?? 0).toDouble(),
      savingsGrowth: (json['savings_growth'] ?? 0).toDouble(),
      commissionsGrowth: (json['commissions_growth'] ?? 0).toDouble(),
    );
  }
}
