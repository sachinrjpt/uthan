import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:utthan_login/services/api_service.dart'; // adjust path if needed
import 'package:utthan_login/models/asset_type.dart'; // the model we created
import 'package:utthan_login/screens/asset_type_category_screen.dart';

class AssetTypeScreen extends StatefulWidget {
  @override
  State<AssetTypeScreen> createState() => _AssetTypeScreenState();
}

class EditAssetTypeDialog extends StatefulWidget {
  final AssetType asset;
  final VoidCallback onUpdate;

  const EditAssetTypeDialog({required this.asset, required this.onUpdate});

  @override
  _EditAssetTypeDialogState createState() => _EditAssetTypeDialogState();
}

class _EditAssetTypeDialogState extends State<EditAssetTypeDialog> {
  late TextEditingController nameController;
  late TextEditingController prefixController;
  String selectedCategory = '';
  String selectedStatus = '';
  String depreciationRate = '';

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.asset.name);
    prefixController = TextEditingController(text: widget.asset.prefix);
    selectedCategory = widget.asset.category;
    selectedStatus = widget.asset.status;
    depreciationRate = widget.asset.depreciationRate;
  }

  @override
  void dispose() {
    nameController.dispose();
    prefixController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit Asset'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Depreciation Rate : $depreciationRate%"),
            SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: InputDecoration(labelText: 'Select Category'),
              items: ['IT Accessories', 'Furniture', 'Electricals']
                  .map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
            ),
            TextFormField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'Asset Name'),
            ),
            TextFormField(
              controller: prefixController,
              decoration: InputDecoration(labelText: 'Prefix'),
            ),
            DropdownButtonFormField<String>(
              value: selectedStatus,
              decoration: InputDecoration(labelText: 'Status'),
              items: ['Active', 'Inactive']
                  .map(
                    (status) =>
                        DropdownMenuItem(value: status, child: Text(status)),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedStatus = value!;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            final apiService = ApiService();

            // Convert status to 'Y'/'N'
            String apiStatus = selectedStatus == 'Active' ? 'Y' : 'N';

            // Map category string to ID (example mapping - adjust as per your DB)
            Map<String, int> categoryMap = {
              'IT Accessories': 10,
              'Furniture': 11,
              'Electronics': 9,
            };

            int? categoryId = categoryMap[selectedCategory];

            if (categoryId == null) {
              Fluttertoast.showToast(msg: '❌ Invalid category selected.');
              return;
            }

            bool success = await apiService.editAssetType(
              id: widget.asset.id,
              name: nameController.text.trim(),
              status: apiStatus,
              categoryId: categoryId,
              prefix: prefixController.text.trim(),
            );

            if (success) {
              Fluttertoast.showToast(msg: '✅ Asset type updated successfully.');
              widget.onUpdate();
              Navigator.pop(context);
            } else {
              Fluttertoast.showToast(msg: '❌ Failed to update asset type.');
            }
          },
          child: Text('Save'),
        ),
      ],
    );
  }
}

class AddAssetTypeDialog extends StatefulWidget {
  final VoidCallback onSaved;

  const AddAssetTypeDialog({required this.onSaved});

  @override
  State<AddAssetTypeDialog> createState() => _AddAssetTypeDialogState();
}

class _AddAssetTypeDialogState extends State<AddAssetTypeDialog> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController prefixController = TextEditingController();

  String selectedCategory = 'Furniture';
  String selectedStatus = 'Active';
  bool isSaving = false;

  final Map<String, int> categoryMap = {
    'IT Accessories': 10,
    'Furniture': 11,
    'Electricals': 9,
  };

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add Asset Type'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: InputDecoration(labelText: 'Select Category *'),
              items: categoryMap.keys.map((category) {
                return DropdownMenuItem(value: category, child: Text(category));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
            ),
            TextFormField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'Asset Name *'),
            ),
            TextFormField(
              controller: prefixController,
              decoration: InputDecoration(labelText: 'Prefix *'),
            ),
            DropdownButtonFormField<String>(
              value: selectedStatus,
              decoration: InputDecoration(labelText: 'Status'),
              items: ['Active', 'Inactive'].map((status) {
                return DropdownMenuItem(value: status, child: Text(status));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedStatus = value!;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: isSaving ? null : _submitAssetType,
          child: isSaving
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text('Save'),
        ),
      ],
    );
  }

  Future<void> _submitAssetType() async {
    final apiService = ApiService();

    final name = nameController.text.trim();
    final prefix = prefixController.text.trim();
    final categoryId = categoryMap[selectedCategory];
    final status = selectedStatus == 'Active' ? 'Y' : 'N';

    if (name.isEmpty || prefix.isEmpty || categoryId == null) {
      Fluttertoast.showToast(msg: '❌ All fields are required');
      return;
    }

    setState(() => isSaving = true);

    final success = await apiService.addAssetType(
      name: name,
      prefix: prefix,
      category: categoryId,
      status: status,
    );

    setState(() => isSaving = false);

    if (success) {
      Fluttertoast.showToast(msg: '✅ Asset type added successfully');
      widget.onSaved(); // refresh list
      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(msg: '❌ Failed to add asset type');
    }
  }
}

class _AssetTypeScreenState extends State<AssetTypeScreen> {
  List<AssetType> allAssets = [];

  List<AssetType> filteredAssets = [];
  bool isLoading = true;

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchData();
    searchController.addListener(_onSearchChanged);
  }

  Future<void> fetchData() async {
    final apiService = ApiService();
    final result = await apiService.fetchAssetTypes();

    setState(() {
      allAssets = result;
      filteredAssets = result;
      isLoading = false;
    });
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredAssets = allAssets.where((asset) {
        return asset.id.toString().contains(query) ||
            asset.name.toLowerCase().contains(query) ||
            asset.category.toLowerCase().contains(query) ||
            asset.depreciationRate.toString().contains(query) ||
            asset.prefix.toLowerCase().contains(query) ||
            asset.status.toLowerCase().contains(query);
      }).toList();
    });
  }

  List<List<String>> get assetData => [
    [
      'S/N',
      'Asset Name',
      'Asset Category',
      'Depreciation (%)',
      'Prefix',
      'Status',
    ],
    ...filteredAssets.map(
      (e) => [
        e.id.toString(),

        e.name,
        e.category,
        e.depreciationRate,
        e.prefix,
        e.status,
      ],
    ),
  ];

  void exportToCsv(BuildContext context) async {
    /* ... (same as before) ... */
  }
  void exportToExcel(BuildContext context) async {
    /* ... (same as before) ... */
  }
  void exportToPdf(BuildContext context) async {
    /* ... (same as before) ... */
  }
  void copyToClipboard(BuildContext context) {
    /* ... (same as before) ... */
  }

  void _confirmDelete(BuildContext context, int assetId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete Asset Type"),
        content: Text("Are you sure you want to delete this asset type?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Close the dialog
              final success = await ApiService().deleteAssetType(assetId);

              if (success) {
                Fluttertoast.showToast(msg: "✅ Asset type deleted.");
                fetchData(); // Refresh list
              } else {
                Fluttertoast.showToast(msg: "❌ Failed to delete asset type.");
              }
            },
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ❌ Removed AppBar with "Asset Type"
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Top Heading (replacing AppBar)
            Text(
              "Asset Type",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 20),

            // Top Buttons
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AssetTypeCategoryScreen(),
                      ),
                    );
                  },
                  icon: Icon(Icons.category),
                  label: Text("Categories"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                ),
                SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AddAssetTypeDialog(
                        onSaved: fetchData, // refresh asset list on success
                      ),
                    );
                  },

                  icon: Icon(Icons.add),
                  label: Text("Add Asset Type"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),

            // Card with Export, Search, Table
            Card(
              elevation: 0,
              color: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    // Export Buttons
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ElevatedButton(
                            onPressed: () => copyToClipboard(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                            ),
                            child: Text("Copy"),
                          ),
                          SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => exportToCsv(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            child: Text("CSV"),
                          ),
                          SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => exportToExcel(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                            ),
                            child: Text("Excel"),
                          ),
                          SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => exportToPdf(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: Text("PDF"),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16),

                    // Search bar
                    TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        labelText: 'Search',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    SizedBox(height: 16),

                    // DataTable
                    isLoading
                        ? SizedBox(
                            height: 200,
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('S/N')),
                                DataColumn(label: Text('Asset Name')),
                                DataColumn(label: Text('Asset Category')),
                                DataColumn(label: Text('Depreciation (%)')),
                                DataColumn(label: Text('Prefix')),
                                DataColumn(label: Text('Status')),
                                DataColumn(label: Text('Action')),
                              ],
                              rows: filteredAssets
                                  .map(
                                    (asset) => DataRow(
                                      cells: [
                                        DataCell(
                                          Text(
                                            (filteredAssets.indexOf(asset) + 1)
                                                .toString(),
                                          ),
                                        ),

                                        DataCell(Text(asset.name)),
                                        DataCell(Text(asset.category)),
                                        DataCell(Text(asset.depreciationRate)),
                                        DataCell(Text(asset.prefix)),
                                        DataCell(
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: asset.status == 'Active'
                                                  ? Colors.green
                                                  : Colors.grey,

                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              asset.status,
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Row(
                                            children: [
                                              IconButton(
                                                icon: Icon(
                                                  Icons.edit,
                                                  color: Colors.blue,
                                                ),
                                                onPressed: () {
                                                  showDialog(
                                                    context: context,
                                                    builder: (context) =>
                                                        EditAssetTypeDialog(
                                                          asset: asset,
                                                          onUpdate: fetchData,
                                                        ),
                                                  );
                                                },
                                              ),
                                              IconButton(
                                                icon: Icon(
                                                  Icons.delete,
                                                  color: Colors.red,
                                                ),
                                                onPressed: () {
                                                  _confirmDelete(
                                                    context,
                                                    asset.id,
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // ✅ No FloatingActionButton
    );
  }
}
