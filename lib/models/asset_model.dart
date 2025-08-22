class Asset {
  final int sN;
  final String assets; // e.g. "Laptop, Mobile"
  final String status;
  final int? quantity;
  String? remark; // ✅ now it's mutable
  final int? availableQuantity; // 👈 NEW FIELD

  Asset({
    required this.sN,
    required this.assets,
    required this.status,
    this.quantity,
    this.remark,
    this.availableQuantity, // 👈 ADD THIS
  });

  factory Asset.fromJson(Map<String, dynamic> json) {
    // Join asset type names from array into a string
    final assetNames =
        (json['asset_type_names'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .join(', ') ??
        '';

    return Asset(
      sN: int.tryParse(json['id'].toString()) ?? 0,
      assets: assetNames,
      status: json['status']?.toString() ?? '',
      quantity: json['quantity'] != null
          ? int.tryParse(json['quantity'].toString())
          : null,
      remark: json['remark']?.toString(),
      availableQuantity: json['available_quantity'] != null
          ? int.tryParse(json['available_quantity'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      's_n': sN,
      'assets': assets,
      'status': status,
      'quantity': quantity,
      'remark': remark,
      'available_quantity': availableQuantity,
    };
  }
}
