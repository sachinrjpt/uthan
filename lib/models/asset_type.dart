class AssetType {
  final int id;
  final String name;
  final String category;
  final String depreciationRate;
  final String prefix;
  final String status;

  AssetType({
    required this.id,
    required this.name,
    required this.category,
    required this.depreciationRate,
    required this.prefix,
    required this.status,
  });

  factory AssetType.fromJson(Map<String, dynamic> json) {
    return AssetType(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      depreciationRate: json['depreciation_rate'],
      prefix: json['prefix'],
      status: json['status'],
    );
  }
}
