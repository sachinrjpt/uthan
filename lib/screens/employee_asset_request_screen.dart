import 'package:flutter/material.dart';
import '../models/employee_asset_request.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/asset_assignment_form_popup.dart'; // ya actual path, project ke hisab se

class EmployeeAssetRequestScreen extends StatefulWidget {
  const EmployeeAssetRequestScreen({super.key});

  @override
  State<EmployeeAssetRequestScreen> createState() =>
      _EmployeeAssetRequestScreenState();
}

class _EmployeeAssetRequestScreenState
    extends State<EmployeeAssetRequestScreen> {
  String selectedEmployee = 'All';
  String selectedStatus = 'All';
  String? userDesignation;
  TextEditingController searchController = TextEditingController();
  List<EmployeeAssetRequest> filteredAssetRequests = [];

  List<EmployeeAssetRequest> assetRequests = [];
  @override
  void initState() {
    super.initState();
    getLoggedInUserDesignation().then((value) {
      setState(() {
        userDesignation = value;
      });
    });
    fetchData();
  }

  Future<String?> getLoggedInUserDesignation() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('designation');
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1).toLowerCase();
  }

  void fetchData() async {
    try {
      final data = await ApiService().fetchEmployeeAssetRequests();
      setState(() {
        assetRequests = data;
        filteredAssetRequests = data;
      });
    } catch (e) {
      print("Error fetching data: $e");
      // Optionally show snackbar or error UI
    }
  }

  void showModifyDialog(Map<String, dynamic> data) {
    List<Map<String, dynamic>> assetEntries = [
      {
        "asset": _capitalize(data["asset"] ?? ""),
        "quantityController": TextEditingController(
          text: data["quantity"].toString(),
        ),
      },
    ];

    TextEditingController remarkController = TextEditingController(
      text: data["remark"],
    );
    String employeeName = data["employee"];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Modify Asset Request'),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Employee Name (non-editable)
                      TextFormField(
                        initialValue: employeeName,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Employee Name',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Dynamic asset fields
                      ...assetEntries.asMap().entries.map((entry) {
                        int index = entry.key;
                        var assetEntry = entry.value;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DropdownButtonFormField<String>(
                              value: assetEntry["asset"],
                              items:
                                  [
                                        "Bottle",
                                        "Mobile",
                                        "Chair",
                                        "Table",
                                        "Laptop",
                                      ]
                                      .map(
                                        (e) => DropdownMenuItem(
                                          value: e,
                                          child: Text(e),
                                        ),
                                      )
                                      .toList(),
                              onChanged: (value) {
                                setState(() {
                                  assetEntry["asset"] = value!;
                                });
                              },
                              decoration: const InputDecoration(
                                labelText: 'Select Asset',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: assetEntry["quantityController"],
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Quantity',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Remove button for multiple fields
                            if (assetEntries.length > 1)
                              Align(
                                alignment: Alignment.centerRight,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.remove_circle,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      assetEntries.removeAt(index);
                                    });
                                  },
                                ),
                              ),
                            const SizedBox(height: 10),
                          ],
                        );
                      }),

                      // Add another
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            assetEntries.add({
                              "asset": "Bottle",
                              "quantityController": TextEditingController(),
                            });
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: const Text("+ Add Another"),
                      ),
                      const SizedBox(height: 10),

                      // Remark field
                      TextFormField(
                        controller: remarkController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Remark',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                  child: const Text("Close"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Map<String, int> assetNameToId = {
                      "Bottle": 51,
                      "Mobile": 49,

                      "Table": 47,
                      "Laptop": 52,
                    };
                    List<Map<String, dynamic>> updatedAssets = assetEntries.map(
                      (entry) {
                        final assetName = entry["asset"];
                        final assetId =
                            assetNameToId[assetName]; // 👈 Get the correct ID

                        return {
                          "asset_type_ids": assetId,
                          "quantity": entry["quantityController"].text,
                        };
                      },
                    ).toList();

                    bool success = await ApiService().updateAssetRequest(
                      data["id"], // Make sure `id` is passed when calling showModifyDialog
                      updatedAssets,
                      remarkController.text,
                    );

                    if (success) {
                      Navigator.pop(context);
                      fetchData();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Asset request updated')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Update failed')),
                      );
                    }
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                  child: const Text("Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  TableRow buildTableRow(EmployeeAssetRequest data, int index) {
    return TableRow(
      children: [
        tableCell('${index + 1}'),
        tableCell(data.employeeName),
        tableCell(data.assets.join(", ")),
        tableCell(
          data.statusLabel,
          bgColor: Colors.orange.shade100,
          textColor: Colors.orange.shade800,
        ),
        tableCell(data.quantity.toString()),
        tableCell(
          data.remark ?? '',
          bgColor: Colors.yellow.shade100,
          textColor: Colors.brown,
        ),
        TableCell(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: buildActionButtons(data),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> buildActionButtons(EmployeeAssetRequest data) {
    List<Widget> buttons = [];

    const int hrDesignation =
        6; // You may pass this from logged-in user context
    int? currentUserDesignation = int.tryParse(userDesignation ?? '');
    // <-- Should come from user session/login
    // 👈 Replace with actual logged-in user designation

    // Case 1: If status is "Modified & Approved", show only Modified + No Action badge
    // Case 1: If status is "Modified & Approved", show icon + badge
    if (data.statusLabel == "Modified & Approved") {
      // Always show "View Modified"
      buttons.add(
        IconButton(
          icon: const Icon(Icons.edit_note, color: Colors.deepPurple),
          tooltip: "View Modified",
          onPressed: () {
            _showModifiedAssets(context, data.id);
          },
        ),
      );

      // Only Admin (NOT HR) can see "Assign Asset"
      if (currentUserDesignation != hrDesignation) {
        // Admin
        buttons.add(
          Tooltip(
            message: 'Assign Asset',
            child: IconButton(
              icon: const Icon(Icons.assignment_ind, color: Colors.blue),
              onPressed: () async {
                final result = await showDialog(
                  context: context,
                  builder: (context) => AssetAssignmentFormPopup(
                    employeeName: data.employeeName,
                    requestId: data.id,
                    employeeId: data.employeeId,
                  ),
                );

                if (result == true) {
                  fetchData(); // 🔁 Refresh the list (re-fetch updated requests)
                }
              },
            ),
          ),
        );
      } else {
        // HR only: show "No Action" badge next to "Modified" icon
        buttons.add(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              "No Action",
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }
      return buttons;
    }

    // Case 2: Normal action processing
    for (String action in data.allowedActions) {
      switch (action) {
        case 'assign':
          buttons.add(
            Tooltip(
              message: 'Assign Asset',
              child: IconButton(
                icon: const Icon(Icons.assignment_ind, color: Colors.blue),
                onPressed: () async {
                  final result = await showDialog(
                    context: context,
                    builder: (context) => AssetAssignmentFormPopup(
                      employeeName: data.employeeName,
                      requestId: data.id,
                      employeeId: data.employeeId,
                    ),
                  );

                  if (result == true) {
                    fetchData(); // 🔁 Refresh the list (re-fetch updated requests)
                  }
                },
              ),
            ),
          );
          break;

        case 'approve':
          buttons.add(
            IconButton(
              icon: const Icon(Icons.check_circle, color: Colors.green),
              tooltip: "Approve Request",
              onPressed: () async {
                bool success = await ApiService().approveAssetRequest(data.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success ? 'Request Approved' : 'Approval failed',
                    ),
                  ),
                );
                if (success) fetchData();
              },
            ),
          );
          break;

        case 'reject':
          buttons.add(
            IconButton(
              icon: const Icon(Icons.cancel, color: Colors.red),
              tooltip: "Reject Request",
              onPressed: () async {
                bool success = await ApiService().rejectAssetRequest(data.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success ? 'Request Rejected' : 'Rejection failed',
                    ),
                  ),
                );
                if (success) fetchData();
              },
            ),
          );
          break;

        case 'delete':
          buttons.add(
            IconButton(
              icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
              tooltip: "Delete Request",
              onPressed: () {
                // Handle delete
              },
            ),
          );
          break;

        case 'edit':
          buttons.add(
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.orange),
              tooltip: "Edit Request",
              onPressed: () {
                showModifyDialog({
                  "id": data.id,
                  "employee": data.employeeName,
                  "asset": data.assets.isNotEmpty ? data.assets[0] : '',
                  "quantity": data.quantity,
                  "remark": data.remark ?? '',
                });
              },
            ),
          );
          break;

        case 'view_assigned_assets':
          buttons.add(
            IconButton(
              icon: const Icon(Icons.visibility, color: Colors.indigo),
              tooltip: "View Assigned Asset",
              onPressed: () {
                showAssignedAssets(context, data.id); // Use actual requestId
              },
            ),
          );
          break;

        case 'view_modified':
          buttons.add(
            IconButton(
              icon: const Icon(Icons.edit_note, color: Colors.deepPurple),
              tooltip: "View Modified",
              onPressed: () {
                _showModifiedAssets(context, data.id);
              },
            ),
          );
          break;
      }
    }

    // Case 3: If HR and no actions were added, show "No Action"
    // Case 3: If HR and no actions were added, show "No Action" (except for "Modified")
    if (currentUserDesignation == hrDesignation &&
        buttons.isEmpty &&
        data.statusLabel != "Modified") {
      buttons.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            "No Action",
            style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return buttons;
  }

  Widget tableCell(
    String text, {
    Color? bgColor,
    Color textColor = Colors.black,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      color: bgColor ?? Colors.transparent,
      child: Text(
        text,
        style: TextStyle(color: textColor),
        textAlign: TextAlign.center,
      ),
    );
  }

  void _showModifiedAssets(BuildContext context, int requestId) async {
    final apiService = ApiService();
    final modifiedAssets = await apiService.fetchModifiedAssets(requestId);

    if (modifiedAssets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No modified assets found.')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Modified Assets',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('S/N')),
                  DataColumn(label: Text('Asset Type(s)')),
                  DataColumn(label: Text('Quantity')),
                  DataColumn(label: Text('Remark')),
                ],
                rows: List.generate(modifiedAssets.length, (index) {
                  final item = modifiedAssets[index];
                  final types = (item['asset_types'] as List).join(', ');
                  final quantity = item['quantity'].toString();
                  final remark = item['remark'] ?? '';

                  return DataRow(
                    cells: [
                      DataCell(Text('${index + 1}')),
                      DataCell(Text(types)),
                      DataCell(Text(quantity)),
                      DataCell(Text(remark)),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showAssignedAssets(BuildContext context, int requestId) async {
    final apiService = ApiService();
    final assignedAssets = await apiService.fetchAssignedAssets(requestId);

    if (assignedAssets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No assigned assets found.')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Assigned Assets',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 16,
                columns: const [
                  DataColumn(label: Text('S/N')),
                  DataColumn(label: Text('Employee Name')),
                  DataColumn(label: Text('Asset Type')),
                  DataColumn(label: Text('Asset ID')),
                  DataColumn(label: Text('Assign Date')),
                ],
                rows: List<DataRow>.generate(assignedAssets.length, (index) {
                  final item = assignedAssets[index];
                  final name = [
                    item['employee']['first_name'],
                    item['employee']['middle_name'],
                    item['employee']['last_name'],
                  ].where((e) => e != null && e.isNotEmpty).join(" ");

                  return DataRow(
                    cells: [
                      DataCell(Text('${index + 1}')),
                      DataCell(Text(name)),
                      DataCell(Text(item['asset_type_name'] ?? '')),
                      DataCell(Text(item['asset_id'] ?? '')),
                      DataCell(Text(item['assign_date'] ?? '')),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Employee Asset Request",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info, color: Colors.orange),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            "Once you confirm, the admin will verify the request...",
                            style: TextStyle(color: Colors.black87),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? (constraints.maxWidth - 36) / 3
                                  : constraints.maxWidth,
                              child: DropdownButtonFormField<String>(
                                value: selectedEmployee,
                                items: ['All', 'Sachin Mehra']
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    selectedEmployee = value!;
                                  });
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Select Employee',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? (constraints.maxWidth - 36) / 3
                                  : constraints.maxWidth,
                              child: DropdownButtonFormField<String>(
                                value: selectedStatus,
                                items: ['All', 'Employee Requested']
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    selectedStatus = value!;
                                  });
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Select Status',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                // Handle filter logic
                              },
                              child: const Text("Filter"),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                          ),
                          child: const Text("Copy"),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                          child: const Text("CSV"),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                          ),
                          child: const Text("Excel"),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text("PDF"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                labelText: "Search",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  filteredAssetRequests = assetRequests.where((item) {
                    final lower = value.toLowerCase();
                    return item.employeeName.toLowerCase().contains(lower) ||
                        item.assets.join(', ').toLowerCase().contains(lower) ||
                        item.statusLabel.toLowerCase().contains(lower) ||
                        (item.remark ?? '').toLowerCase().contains(lower) ||
                        item.quantity.toString().contains(lower);
                  }).toList();
                });
              },
            ),
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Table(
                    border: TableBorder.all(color: Colors.grey.shade400),
                    columnWidths: const {
                      0: FixedColumnWidth(40),
                      1: FixedColumnWidth(150),
                      2: FixedColumnWidth(100),
                      3: FixedColumnWidth(150),
                      4: FixedColumnWidth(80),
                      5: FixedColumnWidth(180),
                      6: FixedColumnWidth(140),
                    },
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    children: [
                      const TableRow(
                        decoration: BoxDecoration(color: Color(0xFFECECEC)),
                        children: [
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Text('S/N'),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Text('Employee Name'),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Text('Assets'),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Text('Status'),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Text('Quantity'),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Text('Remark'),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Text('Action'),
                            ),
                          ),
                        ],
                      ),
                      ...filteredAssetRequests.asMap().entries.map(
                        (entry) => buildTableRow(entry.value, entry.key),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
