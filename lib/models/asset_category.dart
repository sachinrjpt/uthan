class AssetCategory {
  final int id;
  final String name;
  final String depreciationRate;
  final String status;

  AssetCategory({
    required this.id,
    required this.name,
    required this.depreciationRate,
    required this.status,
  });

  factory AssetCategory.fromJson(Map<String, dynamic> json) {
    return AssetCategory(
      id: json['id'],
      name: json['name'],
      depreciationRate: json['depreciation_rate'].toString(),
      status: json['status'],
    );
  }
}
