class RequestAsset {
  final String type;
  final int quantity;

  RequestAsset({required this.type, required this.quantity});

  factory RequestAsset.fromJson(Map<String, dynamic> json) {
    return RequestAsset(
      type: json['type'].toString(),
      quantity: int.tryParse(json['quantity'].toString()) ?? 0,
    );
  }
}
