import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utthan_login/services/api_service.dart';
import 'package:utthan_login/models/request_asset.dart'; // agar aapne separate file banayi hai toh

class AssetAssignmentFormPopup extends StatefulWidget {
  final String employeeName;
  final int requestId;
  final int employeeId;
  const AssetAssignmentFormPopup({
    Key? key,
    required this.employeeName,
    required this.requestId,
    required this.employeeId,
  }) : super(key: key);

  @override
  State<AssetAssignmentFormPopup> createState() =>
      _AssetAssignmentFormPopupState();
}

Map<String, int> assetTypeMap = {
  'Chair': 48,
  'Table': 47,
  'Mobile': 49,
  'Bottle': 51,
  'Laptop': 52,
};

List<String> assetTypes = ['Chair', 'Table', 'Mobile', 'Bottle', 'Laptop'];

class _AssetAssignmentFormPopupState extends State<AssetAssignmentFormPopup> {
  @override
  void initState() {
    super.initState();
    fetchRequestSummary();
  }

  List<Map<String, String>> assetRows = [
    {'type': '', 'id': ''},
  ];

  Future<void> fetchRequestSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final requestId = widget.requestId;

    if (token == null) {
      print('❌ No auth token found');
      throw Exception('No auth token');
    }

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/get-request-summary/$requestId',
    );

    print('➡️ Hitting API: $url');
    print('➡️ Using token: $token');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final original = List<Map<String, dynamic>>.from(data['original']);
        final modified = List<Map<String, dynamic>>.from(data['modified']);

        setState(() {
          originalRequest = original
              .map(
                (e) => {
                  'type': e['type'].toString(),
                  'quantity': e['quantity'].toString(),
                },
              )
              .toList();

          modifiedRequest = modified
              .map(
                (e) => {
                  'type': e['type'].toString(),
                  'quantity': e['quantity'].toString(),
                },
              )
              .toList();

          isLoading = false;
        });
      } else {
        throw Exception("Failed to load summary: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Error in fetchRequestSummary: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> fetchAssetIdsByType(String typeName, int rowIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return;

    final typeId = assetTypeMap[typeName];
    if (typeId == null) return;

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/get-asset-ids-by-type/$typeId',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          assetIdOptions[rowIndex] = List<Map<String, dynamic>>.from(
            data,
          ); // Store full objects
          assetRows[rowIndex]['id'] = ''; // Reset asset ID selection
        });
      } else {
        print("❌ Failed to fetch asset IDs: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Exception while fetching asset IDs: $e");
    }
  }

  TextEditingController remarksController = TextEditingController();

  List<Map<String, String>> originalRequest = [];
  List<Map<String, String>> modifiedRequest = [];
  bool isLoading = true; // for loading indicator

  List<String> assetTypes = ['Chair', 'Table', 'Mobile', 'Bottle', 'Laptop'];
  List<List<Map<String, dynamic>>> assetIdOptions = [
    [],
  ]; // holds options per row

  void addRow() {
    setState(() {
      assetRows.add({'type': '', 'id': ''});
      assetIdOptions.add([]);
    });
  }

  void removeRow(int index) {
    setState(() {
      assetRows.removeAt(index);
      assetIdOptions.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const AlertDialog(
        content: SizedBox(
          height: 100,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            // <-- isko add kiya hai
            child: Text(
              'Asset Assignment Form',
              overflow: TextOverflow.ellipsis, // ye overflow handle karta hai
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),

      content: SizedBox(
        width: 450,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Table
              // --- REPLACE the above Table+Container code with THIS block below ---
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade100,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(
                          label: Row(
                            children: [
                              Icon(
                                Icons.list_alt,
                                color: Colors.blue,
                                size: 18,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Original Request',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'Quantity',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataColumn(
                          label: Row(
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                color: Colors.orange,
                                size: 18,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Modified Request',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'Quantity',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                      rows: List.generate(
                        modifiedRequest.length > originalRequest.length
                            ? modifiedRequest.length
                            : originalRequest.length,
                        (i) => DataRow(
                          cells: [
                            DataCell(
                              Text(
                                originalRequest.length > i
                                    ? originalRequest[i]['type'] ?? ''
                                    : '',
                              ),
                            ),
                            DataCell(
                              Text(
                                originalRequest.length > i
                                    ? originalRequest[i]['quantity'] ?? ''
                                    : '',
                              ),
                            ),
                            DataCell(
                              Text(
                                modifiedRequest.length > i
                                    ? modifiedRequest[i]['type'] ?? ''
                                    : '',
                              ),
                            ),
                            DataCell(
                              Text(
                                modifiedRequest.length > i
                                    ? modifiedRequest[i]['quantity'] ?? ''
                                    : '',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              // Employee Name
              TextFormField(
                initialValue: widget.employeeName,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Employee Name'),
              ),
              const SizedBox(height: 10),
              // Dynamic Asset Rows
              ...assetRows.asMap().entries.map((entry) {
                int index = entry.key;
                return Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isDense: true, // <-- ye add karo
                        decoration: const InputDecoration(
                          labelText: 'Asset Type *',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ), // <-- ye add karo
                        ),
                        value: assetRows[index]['type']!.isEmpty
                            ? null
                            : assetRows[index]['type'],
                        items: assetTypes
                            .map(
                              (type) => DropdownMenuItem(
                                value: type,
                                child: Text(type),
                              ),
                            )
                            .toList(),
                        onChanged: (val) async {
                          setState(() {
                            assetRows[index]['type'] = val!;
                          });
                          await fetchAssetIdsByType(val!, index);
                        },
                      ),
                    ),

                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: assetRows[index]['id']!.isEmpty
                            ? null
                            : assetRows[index]['id'],
                        decoration: const InputDecoration(
                          labelText: 'Asset ID *',
                        ),
                        items:
                            (assetIdOptions.length > index
                                    ? assetIdOptions[index]
                                    : [])
                                .map((idMap) {
                                  final isAssigned = idMap['label']
                                      .toString()
                                      .contains('(Assigned)');
                                  final assetId = idMap['asset_id'].toString();
                                  final label = idMap['label'].toString();

                                  return DropdownMenuItem<String>(
                                    value: isAssigned ? null : assetId,
                                    enabled: !isAssigned,
                                    child: Container(
                                      color: isAssigned
                                          ? Colors.grey.shade300
                                          : Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                        horizontal: 8,
                                      ),
                                      child: Text(
                                        label,
                                        style: TextStyle(
                                          color: isAssigned
                                              ? Colors.grey.shade700
                                              : Colors.black,
                                        ),
                                      ),
                                    ),
                                  );
                                })
                                .toList(),

                        onChanged: (val) {
                          setState(() {
                            assetRows[index]['id'] = val!;
                          });
                        },
                      ),
                    ),

                    const SizedBox(width: 10),
                    if (assetRows.length > 1)
                      TextButton(
                        onPressed: () => removeRow(index),
                        child: const Text(
                          'Remove',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                );
              }),

              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton(
                  onPressed: addRow,
                  child: const Text('Add Another'),
                ),
              ),
              const SizedBox(height: 10),
              // Remarks
              TextFormField(
                controller: remarksController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Remarks'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () async {
            final validRows = assetRows
                .where(
                  (row) => row['type']!.isNotEmpty && row['id']!.isNotEmpty,
                )
                .toList();

            if (validRows.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Please select at least one asset."),
                ),
              );
              return;
            }

            final assetIds = validRows.map((e) => e['id']).toList();
            final duplicates = assetIds.toSet().length != assetIds.length;
            if (duplicates) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Duplicate asset IDs found. Please fix."),
                ),
              );
              return;
            }

            final success = await ApiService().submitAssetAssignment(
              requestId: widget.requestId,

              employeeId: widget.employeeId,
              remarks: remarksController.text,
              assets: validRows.map((row) {
                final typeName = row['type']!;
                final typeId = assetTypeMap[typeName]; // get correct ID
                return {
                  'asset_type_id': typeId, // ✅ Correct key
                  'asset_id': row['id']!,
                };
              }).toList(),
            );

            if (success) {
              Navigator.pop(context, true);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("✅ Asset assigned successfully.")),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("❌ Failed to assign assets.")),
              );
            }
          },

          child: const Text('Submit'),
        ),
      ],
    );
  }
}
