class ReturnAsset {
  final int assignId; // This is json['id']
  final int requestId;
  final String employeeName;
  final String assetType;
  final String assetId;
  final String status;
  final String rawStatus;
  final String assignedDate;
  final String returnReason;
  final String returnedAt;
  final bool actionAvailable;

  ReturnAsset({
    required this.assignId,
    required this.requestId,
    required this.employeeName,
    required this.assetType,
    required this.assetId,
    required this.status,
    required this.rawStatus,
    required this.assignedDate,
    required this.returnReason,
    required this.returnedAt,
    required this.actionAvailable,
  });

  factory ReturnAsset.fromJson(Map<String, dynamic> json) {
    return ReturnAsset(
      assignId: json['id'], // This is used in final-return POST API
      requestId: json['request_id'],
      employeeName: json['employee_name'],
      assetType: json['asset_type'],
      assetId: json['asset_id'],
      status: json['status'],
      rawStatus: json['raw_status'],
      assignedDate: json['assigned_date'],
      returnReason: json['return_reason'],
      returnedAt: json['returned_at'],
      actionAvailable: json['action_available'],
    );
  }
}
