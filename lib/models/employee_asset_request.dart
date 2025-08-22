class EmployeeAssetRequest {
  final int id;
  final int employeeId;
  final String employeeName;
  final String status;
  final String statusLabel;
  final List<String> assets;
  final int quantity;
  final String? remark;
  final List<String> allowedActions;

  EmployeeAssetRequest({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.status,
    required this.statusLabel,
    required this.assets,
    required this.quantity,
    required this.remark,
    required this.allowedActions,
  });

  factory EmployeeAssetRequest.fromJson(Map<String, dynamic> json) {
    return EmployeeAssetRequest(
      id: json['id'],
      employeeId: json['employee_id'] ?? 0,
      employeeName: json['employee_name'] ?? '',
      status: json['status'] ?? '',
      statusLabel: json['status_label'] ?? '',
      assets: List<String>.from(json['assets'] ?? []),
      quantity: json['quantity'] is int
          ? json['quantity']
          : int.tryParse(json['quantity'].toString()) ?? 0,
      remark: json['remark'],
      allowedActions: List<String>.from(json['allowed_actions'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'employee_name': employeeName,
      'status': status,
      'status_label': statusLabel,
      'assets': assets,
      'quantity': quantity,
      'remark': remark,
      'allowed_actions': allowedActions,
    };
  }
}
