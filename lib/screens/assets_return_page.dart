import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AssetsReturnPage extends StatefulWidget {
  const AssetsReturnPage({super.key});

  @override
  State<AssetsReturnPage> createState() => _AssetsReturnPageState();
}

class _AssetsReturnPageState extends State<AssetsReturnPage> {
  List<Map<String, dynamic>> assetData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAssetsFromApi();
  }

  Future<void> fetchAssetsFromApi() async {
    try {
      final assets = await ApiService().fetchAssignedAssetsForReturn();

      if (!mounted) return;
      setState(() {
        assetData = assets
            .map<Map<String, dynamic>>(
              (item) => {
                'assetType': item['asset_type'] ?? '-',
                'assetId': item['asset_id'] ?? '-',
                'status': item['status'] ?? '-',
                'assignedDate': item['assigned_date'] ?? '-',
                'returnReason': item['return_reason'] ?? '-',
                'returnedRequestDate': item['returned_request_date'] ?? '-',
                'condition': item['condition'] ?? '-',
                'finalReturnedDate': item['final_returned_date'] ?? '-',
                'requestedBy':
                    item['requested_by'] ?? '-', // ✅ yeh line add karo
              },
            )
            .toList();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load asset data')),
      );
    }
  }

  void _showReturnDialog(String assetType, String assetId) {
    String? selectedReason;
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Return Asset'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: assetType,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Asset Type'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: assetId,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Asset ID'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Return Reason'),
                items: const [
                  DropdownMenuItem(
                    value: 'Exit/Resignation',
                    child: Text('Exit/Resignation'),
                  ),
                  DropdownMenuItem(
                    value: 'Asset Replacement',
                    child: Text('Asset Replacement'),
                  ),
                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                ],
                onChanged: (value) {
                  selectedReason = value;
                },
                validator: (value) =>
                    value == null ? 'Please select a return reason' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                bool success = await ApiService().submitAssetReturn(
                  assignId: int.tryParse(assetId) ?? 0,
                  reason: selectedReason!,
                );

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Return submitted successfully'
                          : 'Failed to submit return',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );

                if (success) {
                  fetchAssetsFromApi(); // Refresh data after return
                }
              }
            },
            child: const Text('Submit Return'),
          ),
        ],
      ),
    );
  }

  void _showMaintenanceDialog(
    String assetType,
    String assetId,
    String requestedBy,
  ) {
    final TextEditingController requestedByController = TextEditingController(
      text: requestedBy,
    );

    final TextEditingController issueDescriptionController =
        TextEditingController();
    final String requestDate = DateTime.now().toIso8601String().substring(
      0,
      10,
    ); // yyyy-MM-dd
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Asset Maintenance Request'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: assetType,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Asset Type'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  initialValue: assetId,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Asset ID'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: requestedByController,
                  decoration: const InputDecoration(labelText: 'Requested By'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter name'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  initialValue: requestDate,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Request Date'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: issueDescriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Issue Description',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please describe the issue'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                // Call API here to submit maintenance request if needed

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Maintenance request submitted'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Submit Maintenance'),
          ),
        ],
      ),
    );
  }

  final List<String> headers = [
    '#',
    'Asset Type',
    'Asset ID',
    'Status',
    'Assigned Date',
    'Return Reason',
    'Returned Request Date',
    'Condition',
    'Final Returned Date',
    'Action',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assets Return')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    _buildHeaderRow(),
                    if (assetData.isEmpty)
                      Container(
                        height: 80,
                        alignment: Alignment.center,
                        child: const Text('No asset data available.'),
                      )
                    else
                      ...List.generate(assetData.length, (index) {
                        final data = assetData[index];
                        return _buildDataRow(index, data);
                      }),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeaderRow() {
    return Container(
      color: Colors.grey[300],
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: headers
            .map(
              (h) => Container(
                width: h == 'Action' ? 250 : 140,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  h,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildDataRow(int index, Map<String, dynamic> data) {
    return Container(
      color: index % 2 == 0 ? Colors.white : Colors.grey[100],
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          _dataCell('${index + 1}'),
          _dataCell(data['assetType']),
          _dataCell(data['assetId'].toString()),
          _dataCell(data['status']),
          _dataCell(data['assignedDate']),
          _dataCell(data['returnReason'] ?? '-'),
          _dataCell(data['returnedRequestDate'] ?? '-'),
          _dataCell(data['condition'] ?? '-'),
          _dataCell(data['finalReturnedDate'] ?? '-'),
          _actionCell(data),
        ],
      ),
    );
  }

  Widget _dataCell(String text) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13),
      ),
    );
  }

  Widget _actionCell(Map<String, dynamic> data) {
    return SizedBox(
      width: 250,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            onPressed: () => _showReturnDialog(
              data['assetType'],
              data['assetId'].toString(),
            ),
            child: const Text('Return', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            onPressed: () {
              _showMaintenanceDialog(
                data['assetType'],
                data['assetId'].toString(),
                data['requestedBy'], // ✅ yeh add karo
              );
            },
            child: const Text('Maintenance', style: TextStyle(fontSize: 12)),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            onPressed: () {},
            child: const Text('No Action', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
