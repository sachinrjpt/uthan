// final_disposal.dart
class FinalDisposal {
  final String assetId;
  final String assetName;
  final String? disposalDate;
  final String? disposalMethod;
  final String? recipientName;
  final String? recipientContact;
  final num? amountReceived;
  final String? modeOfTransfer;
  final String? supportingDocuments; // absolute ya raw path
  final String? finalRemarks;
  final String status;
  final String action;

  FinalDisposal({
    required this.assetId,
    required this.assetName,
    this.disposalDate,
    this.disposalMethod,
    this.recipientName,
    this.recipientContact,
    this.amountReceived,
    this.modeOfTransfer,
    this.supportingDocuments,
    this.finalRemarks,
    required this.status,
    required this.action,
  });

  factory FinalDisposal.fromJson(Map<String, dynamic> j) {
    return FinalDisposal(
      assetId: (j['asset_id'] ?? '').toString(),
      assetName: (j['asset_name'] ?? '').toString(),
      disposalDate: j['disposal_date'],
      disposalMethod: j['disposal_method'],
      recipientName: j['recipient_name'],
      recipientContact: j['recipient_contact'],
      amountReceived: j['amount_received'],
      modeOfTransfer: j['mode_of_transfer'],
      supportingDocuments: _absoluteFileUrl(j['supporting_documents']),
      finalRemarks: j['final_remarks'],
      status: (j['status'] ?? 'Unknown').toString(),
      action: (j['action'] ?? '').toString(),
    );
  }
}

/// Kuch responses me path `/uploads/...` hota hai, kuch me sirf file name.
/// Agar `/uploads` se start ho, host prepend kar do. Warna raw hi return karo.
String? _absoluteFileUrl(dynamic path) {
  if (path == null) return null;
  final p = path.toString();
  if (p.startsWith('http')) return p;
  if (p.startsWith('/uploads')) return 'https://civilstudyiq.shop$p';
  return p; // raw filename (UI me handle kar sakte ho)
}
