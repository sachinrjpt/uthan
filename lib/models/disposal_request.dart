class DisposalRequest {
  final int id;
  final String assetId;
  final String assetName;
  final String conditionBeforeDisposal;
  final String? supportingDocuments;
  final String status;
  final String reasonForDisposal;
  final String remarks;
  final String disposalRequestedAt;
  final FinalAction finalAction;

  DisposalRequest({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.conditionBeforeDisposal,
    required this.supportingDocuments,
    required this.status,
    required this.reasonForDisposal,
    required this.remarks,
    required this.disposalRequestedAt,
    required this.finalAction,
  });

  factory DisposalRequest.fromJson(Map<String, dynamic> json) {
    return DisposalRequest(
      id: json['id'],
      assetId: json['asset_id'],
      assetName: json['asset_name'],
      conditionBeforeDisposal: json['condition_before_disposal'],
      supportingDocuments: json['supporting_documents'],
      status: json['status'],
      reasonForDisposal: json['reason_for_disposal'],
      remarks: json['remarks'],
      disposalRequestedAt: json['disposal_requested_at'],
      finalAction: FinalAction.fromJson(json['final_action']),
    );
  }
}

class FinalAction {
  final String label;
  final String? actionUrl;

  FinalAction({required this.label, required this.actionUrl});

  factory FinalAction.fromJson(Map<String, dynamic> json) {
    return FinalAction(label: json['label'], actionUrl: json['action_url']);
  }
}
