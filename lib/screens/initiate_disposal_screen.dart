import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/disposal_request.dart'; // adjust path if needed
import 'package:url_launcher/url_launcher.dart';
import 'dart:html' as html;
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:utthan_login/utils/url_helper.dart';
import 'package:file_picker/file_picker.dart';
import 'package:utthan_login/services/api_service.dart'; // Adjust the path as necessary
import 'package:utthan_login/screens/final_disposal_form_page.dart';

class InitiateDisposalScreen extends StatefulWidget {
  const InitiateDisposalScreen({super.key});

  @override
  State<InitiateDisposalScreen> createState() => _InitiateDisposalScreenState();
}

class _InitiateDisposalScreenState extends State<InitiateDisposalScreen> {
  final _formKey = GlobalKey<FormState>();

  String? selectedAssetType;
  String? selectedAssetId;
  String? selectedCondition;
  String? reason;
  String? remarks;
  String? selectedFileName; // Mobile file name
  String? selectedFilePath; // Mobile file path

  html.File? selectedFile;

  TextEditingController searchController = TextEditingController();
  List<DisposalRequest> disposalRequests = [];
  List<DisposalRequest> filteredRequests = [];
  bool isLoading = true;

  List<Map<String, dynamic>> assetIds = [];
  // 💡 This will store the fetched asset IDs
  bool isAssetIdLoading = false;

  List<Map<String, dynamic>> assetTypes = [];
  bool isLoadingAssetTypes = true;
  int? selectedModelId;

  List<Map<String, String>> filteredData = [];

  @override
  void initState() {
    super.initState();
    fetchDisposalRequests();
    fetchAssetTypes();
  }

  void onSearch(String query) {
    setState(() {
      filteredRequests = disposalRequests.where((item) {
        return item.assetName.toLowerCase().contains(query.toLowerCase()) ||
            item.assetId.toLowerCase().contains(query.toLowerCase()) ||
            item.status.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  void showDisposalRequestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              scrollable: true,
              title: const Text('New Request'),
              content: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Asset Type Dropdown
                    DropdownButtonFormField<int>(
                      value: selectedModelId,
                      decoration: const InputDecoration(
                        labelText: 'Asset Type *',
                      ),
                      items: assetTypes.map((type) {
                        return DropdownMenuItem<int>(
                          value: type['id'],
                          child: Text(type['name']),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setStateDialog(() {
                            selectedModelId = value;
                            selectedAssetId = null;
                            assetIds = [];
                            isAssetIdLoading = true;
                          });
                          fetchAssetIdsForDialog(value, setStateDialog);
                        }
                      },
                    ),

                    const SizedBox(height: 10),

                    // Asset ID Dropdown
                    DropdownButtonFormField<Map<String, dynamic>>(
                      decoration: const InputDecoration(
                        labelText: 'Asset ID *',
                      ),
                      value:
                          selectedAssetId != null && selectedAssetId!.isNotEmpty
                          ? assetIds.firstWhere(
                              (element) =>
                                  element['asset_id'] == selectedAssetId,
                              orElse: () => {},
                            )
                          : null,
                      items: isAssetIdLoading
                          ? [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('Loading...'),
                              ),
                            ]
                          : assetIds.isEmpty
                          ? [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('No Asset IDs available'),
                              ),
                            ]
                          : assetIds.map((asset) {
                              final assetId = asset['asset_id'] ?? '';
                              final status = (asset['status'] ?? '')
                                  .toString()
                                  .toLowerCase();

                              bool isDisposed = status == 'disposed';
                              bool isDisabled = false;
                              String displayText = assetId;
                              TextStyle style = const TextStyle(
                                color: Colors.black,
                              );

                              if (isDisposed) {
                                style = const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                );
                                displayText = '$assetId (Disposed)';
                                isDisabled = true;
                              } else if (status == 'admin_confirmed') {
                                style = const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                );
                                displayText = '$assetId (Approved)';
                              } else if (status == 'admin_rejected') {
                                style = const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                );
                                displayText = '$assetId (Rejected)';
                              } else if (status == 'requested') {
                                style = const TextStyle(
                                  color: Colors.grey,
                                  fontStyle: FontStyle.italic,
                                );
                                displayText = '$assetId (Requested)';
                                isDisabled = true;
                              }

                              return DropdownMenuItem<Map<String, dynamic>>(
                                value: isDisabled ? null : asset,
                                enabled: !isDisabled,
                                child: Text(displayText, style: style),
                              );
                            }).toList(),

                      onChanged: isAssetIdLoading || assetIds.isEmpty
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() {
                                  selectedAssetId = value['asset_id'];
                                });
                              }
                            },
                    ),

                    const SizedBox(height: 10),

                    // Condition Before Disposal (Dropdown)
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Condition Before Disposal *',
                      ),
                      value: selectedCondition,
                      items:
                          [
                            'Working',
                            'Damaged',
                            'Obsolete',
                            'Lost',
                            'Stolen',
                          ].map((condition) {
                            return DropdownMenuItem<String>(
                              value: condition,
                              child: Text(condition),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setStateDialog(() {
                          selectedCondition = value;
                        });
                      },
                      validator: (value) => value == null || value.isEmpty
                          ? 'Required field'
                          : null,
                    ),

                    const SizedBox(height: 10),

                    // Supporting Document Picker
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Supporting Documents *',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 5),
                        ElevatedButton(
                          onPressed: _pickSupportingDocument,
                          child: const Text('Choose File'),
                        ),
                        // Conditional rendering for file name based on platform
                        if (kIsWeb && selectedFile != null) // Web file name
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(selectedFile!.name),
                          )
                        else if (!kIsWeb &&
                            selectedFileName != null) // Mobile file name
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(selectedFileName!),
                          ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Reason for Disposal
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Reason for Disposal *',
                      ),
                      onChanged: (val) => reason = val,
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Required field'
                          : null,
                    ),

                    const SizedBox(height: 10),

                    // Remarks
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Remarks *'),
                      onChanged: (val) => remarks = val,
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Required field'
                          : null,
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
                  onPressed: _submitDisposalRequest,
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Helper to check duplicates
  Future<bool> checkDisposalExists(String assetId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return false;

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/disposal/check?asset_id=$assetId',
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
        final data = jsonDecode(response.body);
        return data['exists'] == true;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error checking disposal: $e');
    }
    return false;
  }

  Color getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.brown;
      case 'requested':
        return Colors.orange;
      case 'disposed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color getActionColor(String? action) {
    if (action?.toLowerCase().contains('disposed') == true) {
      return Colors.orange;
    }
    return Colors.deepOrange;
  }

  Future<void> exportData(String type) async {
    switch (type) {
      case 'CSV':
        List<List<String>> csvData = [
          [
            'S/N',
            'Asset Name',
            'Assets Id',
            'Initiate Date',
            'Condition',
            'Supporting Documents',
            'Status',
            'Reason For Disposal',
            'Remark',
            'Final Action',
          ],
          ...filteredData.asMap().entries.map((entry) {
            int index = entry.key;
            var data = entry.value;
            return [
              '${index + 1}',
              data['assetName'] ?? '',
              data['assetsId'] ?? '',
              data['initiateDate'] ?? '',
              data['condition'] ?? '',
              data['supportDocs'] ?? '',
              data['status'] ?? '',
              data['reason'] ?? '',
              data['remark'] ?? '',
              data['finalAction'] ?? '',
            ];
          }),
        ];
        String csv = const ListToCsvConverter().convert(csvData);
        final directory = await getApplicationDocumentsDirectory();
        final path = '${directory.path}/assets_disposal.csv';
        final file = File(path);
        await file.writeAsString(csv);
        Fluttertoast.showToast(msg: 'CSV exported to $path');
        break;

      case 'Excel':
        var excel = Excel.createExcel();
        Sheet sheetObject = excel['Sheet1'];

        sheetObject.appendRow([
          TextCellValue('S/N'),
          TextCellValue('Asset Name'),
          TextCellValue('Assets Id'),
          TextCellValue('Initiate Date'),
          TextCellValue('Condition'),
          TextCellValue('Supporting Documents'),
          TextCellValue('Status'),
          TextCellValue('Reason For Disposal'),
          TextCellValue('Remark'),
          TextCellValue('Final Action'),
        ]);

        for (int i = 0; i < filteredData.length; i++) {
          var data = filteredData[i];
          sheetObject.appendRow([
            IntCellValue(i + 1),
            TextCellValue(data['assetName'] ?? ''),
            TextCellValue(data['assetsId'] ?? ''),
            TextCellValue(data['initiateDate'] ?? ''),
            TextCellValue(data['condition'] ?? ''),
            TextCellValue(data['supportDocs'] ?? ''),
            TextCellValue(data['status'] ?? ''),
            TextCellValue(data['reason'] ?? ''),
            TextCellValue(data['remark'] ?? ''),
            TextCellValue(data['finalAction'] ?? ''),
          ]);
        }

        final directory = await getApplicationDocumentsDirectory();
        final path = '${directory.path}/assets_disposal.xlsx';
        final file = File(path)
          ..createSync(recursive: true)
          ..writeAsBytesSync(excel.encode()!);

        Fluttertoast.showToast(msg: 'Excel exported to $path');
        break;

      case 'PDF':
        final pdf = pw.Document();
        pdf.addPage(
          pw.Page(
            build: (pw.Context context) => pw.Table.fromTextArray(
              headers: [
                'S/N',
                'Asset Name',
                'Assets Id',
                'Initiate Date',
                'Condition',
                'Supporting Documents',
                'Status',
                'Reason For Disposal',
                'Remark',
                'Final Action',
              ],
              data: List.generate(filteredData.length, (index) {
                final data = filteredData[index];
                return [
                  '${index + 1}',
                  data['assetName'] ?? '',
                  data['assetsId'] ?? '',
                  data['initiateDate'] ?? '',
                  data['condition'] ?? '',
                  data['supportDocs'] ?? '',
                  data['status'] ?? '',
                  data['reason'] ?? '',
                  data['remark'] ?? '',
                  data['finalAction'] ?? '',
                ];
              }),
            ),
          ),
        );
        final directory = await getApplicationDocumentsDirectory();
        final path = '${directory.path}/assets_disposal.pdf';
        final file = File(path);
        await file.writeAsBytes(await pdf.save());
        Fluttertoast.showToast(msg: 'PDF exported to $path');
        break;

      case 'Copy':
        Fluttertoast.showToast(msg: 'Copied to clipboard');
        break;
    }
  }

  Future<void> _pickSupportingDocument() async {
    if (kIsWeb) {
      // Web: Use the html.FileUploadInputElement
      final uploadInput = html.FileUploadInputElement();
      uploadInput.accept = '.pdf,.jpg,.jpeg,.png';
      uploadInput.click();
      uploadInput.onChange.listen((e) {
        if (uploadInput.files != null && uploadInput.files!.isNotEmpty) {
          setState(() {
            selectedFile = uploadInput.files!.first; // Store web file object
            selectedFilePath =
                null; // Clear mobile file path to avoid confusion
            selectedFileName = selectedFile?.name; // Save file name for web
          });
        }
      });
    } else {
      // Mobile: Use FilePicker
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          selectedFilePath =
              result.files.single.path; // Save local file path for mobile
          selectedFile = null; // Clear web file reference
          selectedFileName = result.files.single.name; // Save mobile file name
        });
      }
    }
  }

  Future<void> _refreshTable() async {
    setState(() {
      // Reload the data or trigger the update logic
      // For example, re-fetching the table data from an API
      fetchDisposalRequests();
    });
  }

  Future<void> _submitDisposalRequest() async {
    // Form का Validation चेक करें
    if (!_formKey.currentState!.validate()) return;

    // Asset ID Select चेक
    if (selectedAssetId == null) {
      Fluttertoast.showToast(msg: 'Please select an Asset ID');
      return;
    }

    // Condition Select चेक
    if (selectedCondition == null) {
      Fluttertoast.showToast(msg: 'Please select a condition');
      return;
    }

    // Reason और Remarks null/empty चेक
    if (reason == null || reason!.trim().isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter reason for disposal');
      return;
    }

    if (remarks == null || remarks!.trim().isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter remarks');
      return;
    }

    // File Select चेक (Web + Mobile)
    if ((kIsWeb && selectedFile == null) ||
        (!kIsWeb && selectedFilePath == null)) {
      Fluttertoast.showToast(msg: 'Please attach a supporting document');
      return;
    }

    // Loader ऑन करना
    setState(() {
      isLoading = true;
    });

    try {
      // Select किए गए Asset की Detail निकालना
      final selectedAsset = assetIds.firstWhere(
        (asset) => asset['asset_id'] == selectedAssetId,
        orElse: () => {},
      );

      final assetName = selectedAsset['asset_name'] ?? 'Unknown Asset';

      // MultipartFile तैयार करना (Web/Mobile के लिए अलग-अलग)
      http.MultipartFile? multipartFile;

      if (kIsWeb) {
        final reader = html.FileReader();
        reader.readAsArrayBuffer(selectedFile!);
        await reader.onLoad.first;

        final data = reader.result as Uint8List;
        multipartFile = http.MultipartFile.fromBytes(
          'supporting_documents', // Field name for API
          data,
          filename: selectedFile!.name,
        );
      } else {
        multipartFile = await http.MultipartFile.fromPath(
          'supporting_documents', // Field name for API
          selectedFilePath!,
        );
      }

      // API Call
      final response = await ApiService.submitDisposalRequest(
        assetId: selectedAssetId!,
        assetName: assetName,
        conditionBeforeDisposal: selectedCondition!,
        reasonForDisposal: reason ?? '',
        remarks: remarks ?? '',
        supportingDocument: multipartFile,
      );

      // Response Handling
      if (response['status'] == 'success') {
        Fluttertoast.showToast(msg: 'Disposal request submitted successfully');
        fetchDisposalRequests(); // Data Refresh
      } else {
        Fluttertoast.showToast(msg: 'Error: ${response['message']}');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    } finally {
      // Loader ऑफ करना
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> fetchAssetTypes() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      Fluttertoast.showToast(msg: 'Token not found');
      return;
    }

    final url = Uri.parse('https://civilstudyiq.shop/api/asset-types');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        setState(() {
          assetTypes = List<Map<String, dynamic>>.from(data['data']);
          isLoadingAssetTypes = false;
        });
      } else {
        throw Exception(data['message']);
      }
    } catch (e) {
      print('Error fetching asset types: $e');
      setState(() {
        isLoadingAssetTypes = false;
      });
    }
  }

  Future<void> fetchDisposalRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      Fluttertoast.showToast(msg: 'Token not found');
      setState(() => isLoading = false);
      return;
    }

    final url = Uri.parse('https://civilstudyiq.shop/api/disposal/requests');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final data = (jsonData['data'] as List)
            .map((e) => DisposalRequest.fromJson(e))
            .toList();

        setState(() {
          disposalRequests = data;
          filteredRequests = data;
          isLoading = false;
        });
      } else {
        Fluttertoast.showToast(msg: 'Failed to load data');
        setState(() => isLoading = false);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchAssetIds(int modelId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      Fluttertoast.showToast(msg: 'Token not found');
      return;
    }

    final url = Uri.parse('https://civilstudyiq.shop/api/asset/prefix-ids');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'model_id': modelId}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true && data['asset_ids'] is List) {
          // Convert each item to a map with asset_id and status
          final List<Map<String, dynamic>> ids =
              List<Map<String, dynamic>>.from(
                data['asset_ids'].map(
                  (e) => {
                    'asset_id': e['asset_id'],
                    'status': e.containsKey('status') ? e['status'] : 'unknown',
                  },
                ),
              );

          setState(() {
            assetIds = ids; // ✅ correct type
            selectedAssetId = null; // reset selection
            isAssetIdLoading = false;
          });
        } else {
          setState(() {
            assetIds = [];
            selectedAssetId = null;
            isAssetIdLoading = false;
          });
          Fluttertoast.showToast(msg: 'No Asset IDs found');
        }
      } else {
        setState(() {
          assetIds = [];
          selectedAssetId = null;
          isAssetIdLoading = false;
        });
        Fluttertoast.showToast(msg: 'Failed to load Asset IDs');
      }
    } catch (e) {
      setState(() {
        assetIds = [];
        selectedAssetId = null;
        isAssetIdLoading = false;
      });
      Fluttertoast.showToast(msg: 'Error: $e');
    }
  }

  Future<void> fetchAssetIdsForDialog(
    int modelId,
    void Function(void Function()) setStateDialog,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) return;

    final url = Uri.parse('https://civilstudyiq.shop/api/asset/prefix-ids');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'model_id': modelId}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == true && data['asset_ids'] is List) {
        // map each entry to a Map with 'asset_id' and 'status'
        final List<Map<String, dynamic>> fetchedAssetIds =
            List<Map<String, dynamic>>.from(
              data['asset_ids'].map(
                (e) => {
                  'asset_id': e['asset_id'],
                  'status': e.containsKey('status') ? e['status'] : 'unknown',
                },
              ),
            );

        setStateDialog(() {
          assetIds = fetchedAssetIds; // ✅ Correct type assigned
          selectedAssetId = null;
          isAssetIdLoading = false;
        });
      } else {
        setStateDialog(() {
          assetIds = [];
          isAssetIdLoading = false;
        });
      }
    } else {
      setStateDialog(() {
        assetIds = [];
        isAssetIdLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Initiate Disposal")),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("New Request"),
              onPressed: () => showDisposalRequestDialog(context),

              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            ),

            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                  onPressed: () => exportData("Copy"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                  ),
                  child: const Text("Copy"),
                ),
                ElevatedButton(
                  onPressed: () => exportData("CSV"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text("CSV"),
                ),
                ElevatedButton(
                  onPressed: () => exportData("Excel"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text("Excel"),
                ),
                ElevatedButton(
                  onPressed: () => exportData("PDF"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text("PDF"),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                labelText: 'Search',
                border: OutlineInputBorder(),
              ),
              onChanged: onSearch,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text("S/N")),
                    DataColumn(label: Text("Asset Name")),
                    DataColumn(label: Text("Assets Id")),
                    DataColumn(label: Text("Initiate Date")),
                    DataColumn(label: Text("Condition")),
                    DataColumn(label: Text("Supporting Documents")),
                    DataColumn(label: Text("Status")),
                    DataColumn(label: Text("Reason For Disposal")),
                    DataColumn(label: Text("Remark")),
                    DataColumn(label: Text("Final Action")),
                  ],
                  rows: filteredRequests.isEmpty
                      ? [
                          DataRow(
                            cells: [
                              const DataCell(
                                Text("No data available in table"),
                              ),
                              ...List.generate(
                                9,
                                (_) => const DataCell(Text("")),
                              ),
                            ],
                          ),
                        ]
                      : List.generate(filteredRequests.length, (index) {
                          final data = filteredRequests[index];
                          return DataRow(
                            cells: [
                              DataCell(Text('${index + 1}')),
                              DataCell(Text(data.assetName)),
                              DataCell(Text(data.assetId)),
                              DataCell(Text(data.disposalRequestedAt)),
                              DataCell(Text(data.conditionBeforeDisposal)),
                              DataCell(
                                ElevatedButton(
                                  onPressed: () {
                                    final fullUrl =
                                        'https://civilstudyiq.shop${data.supportingDocuments}';
                                    openUrl(fullUrl);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                  ),
                                  child: const Text(
                                    "Download",
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: getStatusColor(data.status),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    data.status,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(Text(data.reasonForDisposal)),
                              DataCell(Text(data.remarks)),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: getActionColor(
                                      data.finalAction.label,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        data.finalAction.label,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                      if (data.finalAction.label ==
                                          "Final Disposed")
                                        IconButton(
                                          icon: Icon(
                                            Icons.arrow_forward,
                                            color: Colors.white,
                                          ),
                                          onPressed: () {
                                            // Get the assetId and assetName from your data object
                                            String assetId = data
                                                .assetId; // Ensure data.assetId exists
                                            String assetName = data
                                                .assetName; // Ensure data.assetName exists

                                            // Navigate to FinalDisposalFormPage and pass assetId and assetName
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    FinalDisposalFormPage(
                                                      inventoryId: data.id
                                                          .toString(),
                                                      assetId: assetId,
                                                      assetName: assetName,
                                                      onFormSubmitted:
                                                          _refreshTable,
                                                    ),
                                              ),
                                            );
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
