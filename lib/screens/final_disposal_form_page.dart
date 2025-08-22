import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:html' as html;
import 'dart:convert';
import 'package:utthan_login/services/api_service.dart';
import 'package:utthan_login/models/asset_type.dart';

class FinalDisposalFormPage extends StatefulWidget {
  final String inventoryId;
  final String assetId; // e.g. UT-tbl-0030
  final String assetName; // e.g. table
  final Function onFormSubmitted; // Add the callback function

  const FinalDisposalFormPage({
    super.key,
    required this.inventoryId,
    required this.assetId,
    required this.assetName,
    required this.onFormSubmitted, // Accept the callback
  });

  @override
  State<FinalDisposalFormPage> createState() => _FinalDisposalFormPageState();
}

class _FinalDisposalFormPageState extends State<FinalDisposalFormPage> {
  final _formKey = GlobalKey<FormState>();

  String? _disposalMethod;
  String? _modeOfTransfer;
  String? recipientName;
  String? recipientContact;
  String? amountReceived;
  String? finalRemarks;
  DateTime? disposalDate = DateTime.now();

  File? mobileFile;
  html.File? webFile;

  String? dynamicAssetId; // asset_code (UT-tbl-0030)
  String? dynamicAssetName; // human name ("table")
  String? assetTypeId; // numeric ID (e.g. "47")

  final disposalMethods = [
    'sold',
    'donated',
    'scrapped',
    'recycled',
    'destroyed',
    'return to vendor',
  ];

  final modeOfTransfer = [
    'physical',
    'courier',
    'bank',
    'cash',
    'upi',
    'internal shift',
  ];

  // Fetch asset types and find the numeric assetTypeId
  Future<void> fetchAssetDetails() async {
    try {
      List<AssetType> assets = await ApiService().fetchAssetTypes();

      print("Fetched Assets from API:");
      for (var asset in assets) {
        print("AssetType ID: ${asset.id}, Name: ${asset.name}");
      }

      // Match by asset name (case insensitive)
      var matches = assets.where(
        (a) => a.name.toLowerCase() == widget.assetName.toLowerCase(),
      );

      if (matches.isNotEmpty) {
        AssetType asset = matches.first;
        setState(() {
          dynamicAssetId = widget.assetId; // keep asset code (UT-tbl-0030)
          dynamicAssetName = asset.name; // show name in UI
          assetTypeId = asset.id.toString(); // numeric type ID for backend
        });
        print("Matched Asset Type ID: $assetTypeId for ${widget.assetName}");
      } else {
        setState(() {
          dynamicAssetId = widget.assetId;
          dynamicAssetName = "Not found";
          assetTypeId = null;
        });
        print("No matching asset type found for ${widget.assetName}");
        Fluttertoast.showToast(msg: "Asset type not found.");
      }
    } catch (e) {
      print('Error fetching asset details: $e');
      Fluttertoast.showToast(msg: 'Failed to fetch assets.');
    }
  }

  @override
  void initState() {
    super.initState();
    dynamicAssetName = widget.assetName;
    fetchAssetDetails();
  }

  Future<void> _pickFile() async {
    if (kIsWeb) {
      final uploadInput = html.FileUploadInputElement();
      uploadInput.accept = '.pdf,.jpg,.jpeg,.png';
      uploadInput.click();
      uploadInput.onChange.listen((event) {
        if (uploadInput.files != null && uploadInput.files!.isNotEmpty) {
          setState(() => webFile = uploadInput.files!.first);
        }
      });
    } else {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (result != null && result.files.single.path != null) {
        setState(() => mobileFile = File(result.files.single.path!));
      }
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      Fluttertoast.showToast(msg: "Submitting Disposal Request...");

      if (_disposalMethod == null ||
          _modeOfTransfer == null ||
          recipientName == null ||
          recipientContact == null ||
          amountReceived == null ||
          disposalDate == null) {
        Fluttertoast.showToast(msg: "Please fill all required fields.");
        return;
      }

      if (assetTypeId == null) {
        Fluttertoast.showToast(msg: "Asset type ID is missing. Cannot submit.");
        return;
      }

      dynamic supportingDocument;
      if (mobileFile != null) {
        supportingDocument = mobileFile!.path;
      } else if (webFile != null) {
        final reader = html.FileReader();
        reader.readAsArrayBuffer(webFile!);
        await reader.onLoadEnd.first;
        final List<int> fileBytes = reader.result as List<int>;
        supportingDocument = base64Encode(fileBytes);
      }

      if (dynamicAssetId == null) {
        Fluttertoast.showToast(msg: "Please select a valid asset.");
        return;
      }

      Map<String, dynamic> response = await ApiService()
          .submitFinalDisposalRequest(
            inventoryId: widget.inventoryId,
            assetId: dynamicAssetId!, // UT-tbl-0030
            assetName: assetTypeId!, // numeric ID ("47")
            disposalMethod: _disposalMethod!,
            modeOfTransfer: _modeOfTransfer!,
            recipientName: recipientName!,
            recipientContact: recipientContact!,
            amountReceived: double.parse(amountReceived!),
            disposalDate: disposalDate!.toIso8601String(),
            finalRemarks: finalRemarks,
            supportingDocument: supportingDocument,
          );

      if (response['status'] == 'success') {
        Fluttertoast.showToast(
          msg: "Final Disposal Request Submitted Successfully",
        );
        widget.onFormSubmitted(); // Trigger callback
        Navigator.pop(context);
      } else {
        Fluttertoast.showToast(msg: "Failed to submit the request");
        print('⚠️ Errors: ${response['errors']}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Final Disposal Form")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: widget.assetId,
                decoration: const InputDecoration(labelText: "Asset ID *"),
                enabled: false,
              ),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: dynamicAssetName ?? "Loading...",
                decoration: const InputDecoration(labelText: "Asset Name *"),
                enabled: false,
              ),
              const SizedBox(height: 10),

              ListTile(
                title: const Text("Disposal Date *"),
                subtitle: Text(
                  "${disposalDate!.day}-${disposalDate!.month}-${disposalDate!.year}",
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: disposalDate ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => disposalDate = picked);
                  }
                },
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Disposal Method *',
                ),
                value: _disposalMethod,
                items: disposalMethods
                    .map(
                      (d) => DropdownMenuItem(
                        value: d,
                        child: Text(d.toUpperCase()),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => _disposalMethod = val),
                validator: (val) => val == null ? 'Required' : null,
              ),
              const SizedBox(height: 10),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Recipient Name *',
                ),
                onChanged: (val) => recipientName = val,
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Recipient Contact *',
                ),
                onChanged: (val) => recipientContact = val,
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Amount Received *',
                ),
                keyboardType: TextInputType.number,
                onChanged: (val) => amountReceived = val,
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Mode of Transfer *',
                ),
                value: _modeOfTransfer,
                items: modeOfTransfer
                    .map(
                      (m) => DropdownMenuItem(
                        value: m,
                        child: Text(m.toUpperCase()),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => _modeOfTransfer = val),
                validator: (val) => val == null ? 'Required' : null,
              ),
              const SizedBox(height: 10),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ElevatedButton(
                      onPressed: _pickFile,
                      child: const Text("Choose File"),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      kIsWeb
                          ? (webFile?.name ?? 'No file chosen')
                          : (mobileFile?.path.split('/').last ??
                                'No file chosen'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Final Remarks'),
                onChanged: (val) => finalRemarks = val,
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _submitForm,
                child: const Text("Submit Disposal Request"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
