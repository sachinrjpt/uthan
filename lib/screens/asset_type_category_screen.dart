import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
import 'package:utthan_login/models/asset_category.dart';
import 'package:utthan_login/services/api_service.dart';

class AssetTypeCategoryScreen extends StatefulWidget {
  @override
  _AssetTypeCategoryScreenState createState() =>
      _AssetTypeCategoryScreenState();
}

class _AssetTypeCategoryScreenState extends State<AssetTypeCategoryScreen> {
  List<AssetCategory> categories = [];
  List<AssetCategory> filteredCategories = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    final data = await ApiService.fetchAssetCategories();
    setState(() {
      categories = data;
      filteredCategories = List.from(data);
    });
  }

  void filterSearch(String query) {
    setState(() {
      filteredCategories = categories
          .where(
            (item) => item.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  void handleExport(String type) async {
    if (type == "Copy") {
      Fluttertoast.showToast(msg: "Copied to clipboard");
    } else if (type == "CSV") {
      List<List<dynamic>> rows = [
        ["S/N", "Name", "Depreciation rate", "Status"],
      ];
      for (int i = 0; i < filteredCategories.length; i++) {
        final item = filteredCategories[i];
        rows.add([i + 1, item.name, item.depreciationRate, item.status]);
      }
      String csv = const ListToCsvConverter().convert(rows);
      final directory = await getApplicationDocumentsDirectory();
      final path = "${directory.path}/categories.csv";
      File(path).writeAsString(csv);
      Fluttertoast.showToast(msg: "CSV exported: $path");
    } else if (type == "Excel") {
      var excel = Excel.createExcel();
      Sheet sheet = excel['Sheet1'];

      sheet.appendRow([
        TextCellValue("S/N"),
        TextCellValue("Name"),
        TextCellValue("Depreciation rate"),
        TextCellValue("Status"),
      ]);

      for (int i = 0; i < filteredCategories.length; i++) {
        final item = filteredCategories[i];
        sheet.appendRow([
          IntCellValue(i + 1),
          TextCellValue(item.name),
          IntCellValue(int.tryParse(item.depreciationRate) ?? 0),
          TextCellValue(item.status),
        ]);
      }

      final directory = await getApplicationDocumentsDirectory();
      final path = "${directory.path}/categories.xlsx";
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync(excel.encode()!);
      Fluttertoast.showToast(msg: "Excel exported: $path");
    } else if (type == "PDF") {
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          build: (context) => pw.Table.fromTextArray(
            data: <List<String>>[
              ["S/N", "Name", "Depreciation rate", "Status"],
              ...filteredCategories.asMap().entries.map((entry) {
                final i = entry.key;
                final item = entry.value;
                return [
                  "${i + 1}",
                  item.name,
                  item.depreciationRate,
                  item.status,
                ];
              }),
            ],
          ),
        ),
      );
      final directory = await getApplicationDocumentsDirectory();
      final path = "${directory.path}/categories.pdf";
      final file = File(path);
      await file.writeAsBytes(await pdf.save());
      Fluttertoast.showToast(msg: "PDF exported: $path");
    }
  }

  void showAddCategoryDialog() {
    String categoryName = '';
    String depreciationRate = '';
    String status = 'Active';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add Category'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: InputDecoration(labelText: 'Category Name *'),
                  onChanged: (value) => categoryName = value,
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Depreciation Rate (%) *',
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) => depreciationRate = value,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: InputDecoration(labelText: 'Status'),
                  items: ['Active', 'Inactive'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (val) => status = val ?? 'Active',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (categoryName.isEmpty || depreciationRate.isEmpty) {
                  Fluttertoast.showToast(
                    msg: 'Please fill all required fields',
                  );
                  return;
                }

                final apiStatus = await ApiService().addAssetCategory(
                  name: categoryName,
                  status: status == 'Active' ? 'Y' : 'N',
                  depreciationRate: double.tryParse(depreciationRate) ?? 0,
                );

                if (apiStatus) {
                  Navigator.of(context).pop();
                  Fluttertoast.showToast(msg: '✅ Category added successfully!');
                  await loadCategories();
                  Navigator.of(context).pop(); // refresh after API call
                } else {
                  Fluttertoast.showToast(msg: '❌ Failed to add category!');
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void showEditCategoryDialog(AssetCategory category) {
    String updatedName = category.name;
    String updatedRate = category.depreciationRate;
    String updatedStatus = category.status == 'Y' ? 'Active' : 'Inactive';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Update Category'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: TextEditingController(text: updatedName),
                  decoration: InputDecoration(labelText: 'Category Name *'),
                  onChanged: (value) => updatedName = value,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: TextEditingController(text: updatedRate),
                  decoration: InputDecoration(
                    labelText: 'Depreciation Rate (%) *',
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) => updatedRate = value,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: updatedStatus,
                  decoration: InputDecoration(labelText: 'Status'),
                  items: ['Active', 'Inactive'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (val) => updatedStatus = val ?? 'Active',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (updatedName.isEmpty || updatedRate.isEmpty) {
                  Fluttertoast.showToast(
                    msg: 'Please fill all required fields',
                  );
                  return;
                }

                final updateSuccess = await ApiService().editAssetCategory(
                  id: category.id,
                  name: updatedName,
                  status: updatedStatus == 'Active' ? 'Y' : 'N',
                  depreciationRate: double.tryParse(updatedRate),
                );

                if (updateSuccess) {
                  Fluttertoast.showToast(msg: '✅ Category updated!');
                  Navigator.of(context).pop();
                  await loadCategories();
                  Navigator.of(context).pop(); // Refresh the table
                } else {
                  Fluttertoast.showToast(msg: '❌ Update failed!');
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget buildExportButtons() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ElevatedButton(
          onPressed: () => handleExport("Copy"),
          child: Text("Copy"),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
        ),
        ElevatedButton(
          onPressed: () => handleExport("CSV"),
          child: Text("CSV"),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
        ),
        ElevatedButton(
          onPressed: () => handleExport("Excel"),
          child: Text("Excel"),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
        ),
        ElevatedButton(
          onPressed: () => handleExport("PDF"),
          child: Text("PDF"),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
        ),
      ],
    );
  }

  Widget buildCategoryTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text("S/N")),
          DataColumn(label: Text("Name")),
          DataColumn(label: Text("Depreciation rate (%)")),
          DataColumn(label: Text("Status")),
          DataColumn(label: Text("Action")),
        ],
        rows: List.generate(filteredCategories.length, (index) {
          final item = filteredCategories[index];
          return DataRow(
            cells: [
              DataCell(Text("${index + 1}")),
              DataCell(Text(item.name)),
              DataCell(Text(item.depreciationRate)),
              DataCell(
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: item.status == "Active" ? Colors.green : Colors.grey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.status,
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
              DataCell(
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, color: Colors.blue),
                      onPressed: () {
                        showEditCategoryDialog(item);
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text('Confirm Deletion'),
                            content: Text(
                              'Are you sure you want to delete "${item.name}"?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                child: Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          final success = await ApiService()
                              .deleteAssetCategory(item.id);
                          if (success) {
                            Fluttertoast.showToast(
                              msg: '✅ Deleted successfully!',
                            );
                            await loadCategories();
                            // Refresh list
                          } else {
                            Fluttertoast.showToast(msg: '❌ Failed to delete!');
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Asset Type Categories")),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton.icon(
              onPressed: showAddCategoryDialog,
              icon: Icon(Icons.add),
              label: Text("New Category"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Categories",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    buildExportButtons(),
                    const SizedBox(height: 8),
                    TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: "Search...",
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: filterSearch,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(height: 300, child: buildCategoryTable()),
                    const SizedBox(height: 8),
                    Text(
                      "Showing ${filteredCategories.length} of ${categories.length} entries",
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
