class MaintenanceAssetRequest {
  final int id;
  final String requestId;
  final String assetType;
  final String assetId;
  final String requestedBy;
  final String requestDate;
  final String issueDescription;
  final String status;

  MaintenanceAssetRequest({
    required this.id,
    required this.requestId,
    required this.assetType,
    required this.assetId,
    required this.requestedBy,
    required this.requestDate,
    required this.issueDescription,
    required this.status,
  });

  factory MaintenanceAssetRequest.fromJson(Map<String, dynamic> json) {
    return MaintenanceAssetRequest(
      id: json['id'] ?? 0,
      requestId: json['request_id'] ?? '',
      assetType: json['asset_type'] ?? '',
      assetId: json['asset_id'] ?? '',
      requestedBy: json['requested_by'] ?? '',
      requestDate: json['request_date'] ?? '',
      issueDescription: json['issue_description'] ?? '',
      status: json['status'] ?? '',
    );
  }
}
