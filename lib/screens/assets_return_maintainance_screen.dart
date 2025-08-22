import 'dart:io';
import 'package:flutter/material.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:excel/excel.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';
import 'package:utthan_login/services/api_service.dart';
import 'package:utthan_login/models/return_asset.dart';
import 'package:utthan_login/models/maintenance_asset_request.dart';

class AssetsReturnMaintainanceScreen extends StatefulWidget {
  const AssetsReturnMaintainanceScreen({super.key});

  @override
  State<AssetsReturnMaintainanceScreen> createState() =>
      _AssetsReturnMaintainanceScreenState();
}

class _AssetsReturnMaintainanceScreenState
    extends State<AssetsReturnMaintainanceScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedTabIndex = 0;

  List<Map<String, String>> allData = [];
  bool _isLoading = true;

  List<Map<String, String>> maintenanceData = [];

  List<Map<String, String>> filteredData = [];

  @override
  void initState() {
    super.initState();
    _fetchAllData();
    _searchController.addListener(_filterData);
  }

  void _updateFilteredData() {
    List<Map<String, String>> sourceData = _selectedTabIndex == 0
        ? allData
        : maintenanceData;
    String query = _searchController.text.toLowerCase();

    setState(() {
      filteredData = sourceData
          .where(
            (row) =>
                row.values.any((value) => value.toLowerCase().contains(query)),
          )
          .toList();
    });
  }

  void _filterData() {
    _updateFilteredData();
  }

  void _showFinalReturnDialog(
    String assetType,
    String assetId,
    String assignId,
  ) {
    String? selectedCondition;
    final TextEditingController commentsController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Return Asset"),
          content: SingleChildScrollView(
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
                  decoration: const InputDecoration(labelText: 'Condition'),
                  value: selectedCondition,
                  items: ['Good', 'Damaged', 'Missing']
                      .map(
                        (condition) => DropdownMenuItem(
                          value: condition,
                          child: Text(condition),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    selectedCondition = value!;
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: commentsController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Comments',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (selectedCondition == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please select condition")),
                  );
                  return;
                }

                // Show loading
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) =>
                      const Center(child: CircularProgressIndicator()),
                );

                // Call API
                final success = await ApiService().submitFinalReturnRequest(
                  assignId: int.tryParse(assignId) ?? 0,
                  condition: selectedCondition!,
                  comments: commentsController.text,
                );

                Navigator.pop(context); // Close loading spinner

                if (success) {
                  Navigator.pop(context); // Close the dialog

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Return Submitted Successfully"),
                    ),
                  );

                  // 👉 Delay a bit to ensure dialog is closed first
                  Future.delayed(Duration(milliseconds: 100), () {
                    _fetchAllData(); // ⏳ Refresh table
                  });
                } else {
                  Navigator.pop(context); // Close the dialog

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Failed to submit return")),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text("Submit Return"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _exportCSV() async {
    List<Map<String, String>> currentData = _selectedTabIndex == 0
        ? allData
        : maintenanceData;
    List<String> headers = currentData.first.keys
        .where((key) => key != "Assign ID")
        .toList();

    List<List<String>> csvData = [
      headers,
      ...filteredData.map(
        (row) => headers.map((key) => row[key] ?? '').toList(),
      ),
    ];

    String csv = const ListToCsvConverter().convert(csvData);
    final directory = await getApplicationDocumentsDirectory();
    final path = "${directory.path}/assets_return.csv";
    final file = File(path);
    await file.writeAsString(csv);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("CSV exported to $path")));
  }

  Future<void> _exportExcel() async {
    List<Map<String, String>> currentData = _selectedTabIndex == 0
        ? allData
        : maintenanceData;
    final excel = Excel.createExcel();
    final sheet = excel['Sheet1'];

    final headers = currentData.first.keys
        .where((key) => key != "Assign ID")
        .toList();

    sheet.appendRow(headers.map((key) => TextCellValue(key)).toList());

    for (var row in filteredData) {
      sheet.appendRow(
        headers.map((key) => TextCellValue(row[key] ?? '')).toList(),
      );
    }

    final directory = await getApplicationDocumentsDirectory();
    final path = "${directory.path}/assets_return.xlsx";
    final file = File(path);
    await file.writeAsBytes(excel.encode()!);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Excel exported to $path")));
  }

  Future<void> _exportPDF() async {
    List<Map<String, String>> currentData = _selectedTabIndex == 0
        ? allData
        : maintenanceData;
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Table.fromTextArray(
            headers: currentData.isNotEmpty
                ? currentData.first.keys.toList()
                : [],
            data: filteredData.map((row) => row.values.toList()).toList(),
          );
        },
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final path = "${directory.path}/assets_return.pdf";
    final file = File(path);
    await file.writeAsBytes(await pdf.save());

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("PDF exported to $path")));
  }

  Future<void> _fetchReturnRequests() async {
    final apiService = ApiService();
    final List<ReturnAsset> apiData = await apiService
        .fetchReturnAssetRequests();

    setState(() {
      allData = apiData.asMap().entries.map((entry) {
        final index = entry.key + 1;
        final asset = entry.value;

        return {
          "#": "$index",
          "Request Id": "${asset.requestId}",
          "Employee": asset.employeeName,
          "Asset Type": asset.assetType,
          "Asset ID": asset.assetId,
          "Status": asset.status,
          "Assigned Date": asset.assignedDate,
          "Return Reason": asset.returnReason,
          "Returned Request Date": asset.returnedAt,
          "Action": asset.actionAvailable
              ? "Final Return Request"
              : "No Action",
        };
      }).toList();

      _updateFilteredData();
      _isLoading = false;
    });
  }

  Future<void> _fetchAllData() async {
    setState(() => _isLoading = true);

    final apiService = ApiService();

    // Fetch Return Assets
    final List<ReturnAsset> returnAssets = await apiService
        .fetchReturnAssetRequests();
    allData = returnAssets.asMap().entries.map((entry) {
      final index = entry.key + 1;
      final asset = entry.value;
      return {
        "#": index.toString(),
        "Request Id": asset.requestId.toString(),
        "Employee": asset.employeeName.toString(),
        "Asset Type": asset.assetType.toString(),
        "Asset ID": asset.assetId.toString(),
        "Assign ID": asset.assignId.toString(),
        "Status": asset.status.toString(),
        "Assigned Date": asset.assignedDate.toString(),
        "Return Reason": asset.returnReason.toString(),
        "Returned Request Date": asset.returnedAt.toString(),
        "Action": asset.actionAvailable ? "Final Return Request" : "No Action",
      };
    }).toList();

    // Fetch Maintenance Requests
    final List<MaintenanceAssetRequest> maintenanceAssets = await apiService
        .fetchMaintenanceAssetRequests();
    maintenanceData = maintenanceAssets.asMap().entries.map((entry) {
      final index = entry.key + 1;
      final item = entry.value;
      return {
        "#": index.toString(),
        "Request ID": item.requestId.toString(),
        "Asset Type": item.assetType.toString(),
        "Asset ID": item.assetId.toString(),
        "Requested By": item.requestedBy.toString(),
        "Request Date": item.requestDate.toString(),
        "Issue Description": item.issueDescription.toString(),
        "Status": item.status.toString(),
        "Action": "No Action",
      };
    }).toList();

    _updateFilteredData();
    setState(() => _isLoading = false);
  }

  void _copyData() {
    List<Map<String, String>> currentData = _selectedTabIndex == 0
        ? allData
        : maintenanceData;
    String text =
        "${currentData.first.keys.join('\t')}\n" +
        filteredData.map((row) => row.values.join('\t')).join('\n');

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Data copied to clipboard")));
  }

  @override
  Widget build(BuildContext context) {
    List<String> columns = [];

    if (_selectedTabIndex == 0 && allData.isNotEmpty) {
      // Exclude "Assign ID" from visible columns
      columns = allData.first.keys.where((key) => key != "Assign ID").toList();
    } else if (_selectedTabIndex == 1 && maintenanceData.isNotEmpty) {
      columns = maintenanceData.first.keys.toList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Assets Return/Maintenance Request")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ToggleButtons(
                      isSelected: [
                        _selectedTabIndex == 0,
                        _selectedTabIndex == 1,
                      ],
                      onPressed: (index) {
                        setState(() {
                          _selectedTabIndex = index;
                          _updateFilteredData();
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      selectedColor: Colors.white,
                      color: Colors.black,
                      fillColor: Colors.deepPurple,
                      children: const [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text("Assets Return Requests"),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text("Assets Maintenance Requests"),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _selectedTabIndex == 0
                        ? "Assets Return Requests"
                        : "Assets Maintenance Requests",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: filteredData.isEmpty ? null : _copyData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        child: const Text("Copy"),
                      ),
                      ElevatedButton(
                        onPressed: filteredData.isEmpty ? null : _exportCSV,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: const Text("CSV"),
                      ),
                      ElevatedButton(
                        onPressed: filteredData.isEmpty ? null : _exportExcel,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                        child: const Text("Excel"),
                      ),
                      ElevatedButton(
                        onPressed: filteredData.isEmpty ? null : _exportPDF,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text("PDF"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      labelText: "Search",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: columns.isNotEmpty
                        ? SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: columns
                                  .map((key) => DataColumn(label: Text(key)))
                                  .toList(),
                              rows: filteredData.map((row) {
                                return DataRow(
                                  cells: columns.map((key) {
                                    if (key == "Status") {
                                      return DataCell(
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: row[key] == "Completed"
                                                ? Colors.green.shade100
                                                : Colors.amber.shade100,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Text(
                                            row[key] ?? "",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: row[key] == "Completed"
                                                  ? Colors.green
                                                  : Colors.orange,
                                            ),
                                          ),
                                        ),
                                      );
                                    } else if (key == "Action") {
                                      return DataCell(
                                        ElevatedButton(
                                          onPressed: row[key] == "No Action"
                                              ? null
                                              : () {
                                                  _showFinalReturnDialog(
                                                    row["Asset Type"]!,
                                                    row["Asset ID"]!,
                                                    row["Assign ID"]!,
                                                  );
                                                },

                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                row[key] == "No Action"
                                                ? Colors.grey
                                                : Colors.red,
                                          ),
                                          child: Text(row[key]!),
                                        ),
                                      );
                                    } else {
                                      return DataCell(Text(row[key]!));
                                    }
                                  }).toList(),
                                );
                              }).toList(),
                            ),
                          )
                        : const Center(
                            child: Text(
                              "No data available for selected request type",
                            ),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
