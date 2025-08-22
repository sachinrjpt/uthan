import 'dart:io';
import 'package:flutter/material.dart';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as ex;
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:utthan_login/models/final_disposal.dart';
import 'package:utthan_login/services/api_service.dart';
import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:html' as html; // ✅ Only works in web

class FinalizedByAdminPage extends StatefulWidget {
  @override
  _FinalizedByAdminPageState createState() => _FinalizedByAdminPageState();
}

class _FinalizedByAdminPageState extends State<FinalizedByAdminPage> {
  TextEditingController searchController = TextEditingController();

  List<FinalDisposal> disposalData = [];
  List<FinalDisposal> filteredData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    final data = await ApiService().fetchFinalDisposals();
    setState(() {
      disposalData = data;
      filteredData = data;
      isLoading = false;
    });
  }

  Future<void> handleDownload(String filePath) async {
    if (filePath.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No file available")));
      return;
    }

    try {
      final String fileUrl;
      if (filePath.startsWith("http")) {
        fileUrl = filePath; // already full URL
      } else {
        fileUrl = "https://civilstudyiq.shop/$filePath"; // prepend base URL
      }

      if (kIsWeb) {
        // ✅ Web case → direct download in browser
        final anchor = html.AnchorElement(href: fileUrl)
          ..download = fileUrl.split('/').last
          ..target = "_blank";
        anchor.click();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Download started in browser")),
        );
      } else {
        // ✅ Mobile/Desktop case → save to local storage
        final dir = await getApplicationDocumentsDirectory();
        final fileName = fileUrl.split('/').last;
        final savePath = "${dir.path}/$fileName";

        Dio dio = Dio();
        await dio.download(fileUrl, savePath);

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Downloaded to $savePath")));

        await OpenFilex.open(savePath);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Download failed: $e")));
    }
  }

  void onSearch(String query) {
    setState(() {
      filteredData = disposalData.where((item) {
        return (item.recipientName ?? "").toLowerCase().contains(
              query.toLowerCase(),
            ) ||
            (item.disposalMethod ?? "").toLowerCase().contains(
              query.toLowerCase(),
            ) ||
            (item.status).toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "final approved":
        return Colors.green;
      case "rejected":
        return Colors.red;
      case "requested":
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Future<void> exportData(String type) async {
    Future<void> saveFileWeb(Uint8List bytes, String filename) async {
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..download = filename
        ..click();
      html.Url.revokeObjectUrl(url);
    }

    final dir = !kIsWeb ? await getApplicationDocumentsDirectory() : null;

    switch (type) {
      case "CSV":
        List<List<String>> csvData = [
          [
            "Date",
            "Method",
            "Recipient",
            "Email",
            "Amount",
            "Transfer",
            "Remarks",
            "Status",
          ],
          ...filteredData.map(
            (row) => [
              row.disposalDate ?? "",
              row.disposalMethod ?? "",
              row.recipientName ?? "",
              row.recipientContact ?? "",
              row.amountReceived?.toString() ?? "",
              row.modeOfTransfer ?? "",
              row.finalRemarks ?? "",
              row.status,
            ],
          ),
        ];
        String csv = const ListToCsvConverter().convert(csvData);
        final bytes = Uint8List.fromList(csv.codeUnits);

        if (kIsWeb) {
          await saveFileWeb(bytes, "finalized_data.csv");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("CSV downloaded in browser")),
          );
        } else {
          final file = File("${dir!.path}/finalized_data.csv");
          await file.writeAsBytes(bytes);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("CSV Exported to ${file.path}")),
          );
        }
        break;

      case "Excel":
        var excel = ex.Excel.createExcel();
        final sheet = excel['Sheet1'];
        final headers = [
          "Date",
          "Method",
          "Recipient",
          "Email",
          "Amount",
          "Transfer",
          "Remarks",
          "Status",
        ];

        for (int col = 0; col < headers.length; col++) {
          sheet
              .cell(
                ex.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0),
              )
              .value = ex.TextCellValue(
            headers[col],
          );
        }

        for (int row = 0; row < filteredData.length; row++) {
          final record = filteredData[row];
          sheet
              .cell(
                ex.CellIndex.indexByColumnRow(
                  columnIndex: 0,
                  rowIndex: row + 1,
                ),
              )
              .value = ex.TextCellValue(
            record.disposalDate ?? "",
          );
          sheet
              .cell(
                ex.CellIndex.indexByColumnRow(
                  columnIndex: 1,
                  rowIndex: row + 1,
                ),
              )
              .value = ex.TextCellValue(
            record.disposalMethod ?? "",
          );
          sheet
              .cell(
                ex.CellIndex.indexByColumnRow(
                  columnIndex: 2,
                  rowIndex: row + 1,
                ),
              )
              .value = ex.TextCellValue(
            record.recipientName ?? "",
          );
          sheet
              .cell(
                ex.CellIndex.indexByColumnRow(
                  columnIndex: 3,
                  rowIndex: row + 1,
                ),
              )
              .value = ex.TextCellValue(
            record.recipientContact ?? "",
          );

          if (record.amountReceived != null) {
            final amount = record.amountReceived;
            if (amount is int) {
              sheet
                  .cell(
                    ex.CellIndex.indexByColumnRow(
                      columnIndex: 4,
                      rowIndex: row + 1,
                    ),
                  )
                  .value = ex.IntCellValue(
                amount,
              );
            } else {
              sheet
                  .cell(
                    ex.CellIndex.indexByColumnRow(
                      columnIndex: 4,
                      rowIndex: row + 1,
                    ),
                  )
                  .value = ex.DoubleCellValue(
                amount!.toDouble(),
              );
            }
          }

          sheet
              .cell(
                ex.CellIndex.indexByColumnRow(
                  columnIndex: 5,
                  rowIndex: row + 1,
                ),
              )
              .value = ex.TextCellValue(
            record.modeOfTransfer ?? "",
          );
          sheet
              .cell(
                ex.CellIndex.indexByColumnRow(
                  columnIndex: 6,
                  rowIndex: row + 1,
                ),
              )
              .value = ex.TextCellValue(
            record.finalRemarks ?? "",
          );
          sheet
              .cell(
                ex.CellIndex.indexByColumnRow(
                  columnIndex: 7,
                  rowIndex: row + 1,
                ),
              )
              .value = ex.TextCellValue(
            record.status,
          );
        }

        final excelBytes = excel.encode()!;
        if (kIsWeb) {
          await saveFileWeb(
            Uint8List.fromList(excelBytes),
            "finalized_data.xlsx",
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Excel downloaded in browser")),
          );
        } else {
          final savePath =
              '${dir!.path}/finalized_data_${DateTime.now().millisecondsSinceEpoch}.xlsx';
          final file = File(savePath);
          await file.writeAsBytes(excelBytes);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Excel exported to $savePath")),
          );
        }
        break;

      case "PDF":
        final pdf = pw.Document();
        pdf.addPage(
          pw.Page(
            build: (pw.Context context) => pw.Table.fromTextArray(
              headers: [
                "Date",
                "Method",
                "Recipient",
                "Email",
                "Amount",
                "Transfer",
                "Remarks",
                "Status",
              ],
              data: filteredData.map((row) {
                return [
                  row.disposalDate ?? "",
                  row.disposalMethod ?? "",
                  row.recipientName ?? "",
                  row.recipientContact ?? "",
                  row.amountReceived?.toString() ?? "",
                  row.modeOfTransfer ?? "",
                  row.finalRemarks ?? "",
                  row.status,
                ];
              }).toList(),
            ),
          ),
        );

        final pdfBytes = await pdf.save();
        if (kIsWeb) {
          await saveFileWeb(Uint8List.fromList(pdfBytes), "finalized_data.pdf");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("PDF downloaded in browser")),
          );
        } else {
          final file = File("${dir!.path}/finalized_data.pdf");
          await file.writeAsBytes(pdfBytes);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("PDF Exported to ${file.path}")),
          );
        }
        break;

      case "Copy":
        String copyData = filteredData
            .map((row) {
              return "${row.disposalDate}, ${row.disposalMethod}, ${row.recipientName}, ${row.recipientContact}, ${row.amountReceived}, ${row.modeOfTransfer}, ${row.finalRemarks}, ${row.status}";
            })
            .join("\n");
        Clipboard.setData(ClipboardData(text: copyData));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data Copied to Clipboard")),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Finalized by Admin")),
      body: Column(
        children: [
          // 🔍 Search Bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: "Search...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: onSearch,
            ),
          ),

          // 📤 Export Buttons
          // 📤 Export Buttons
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.start, // left align like screenshot
              children: [
                ElevatedButton(
                  onPressed: () => exportData("Copy"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[700],
                  ),
                  child: Text("Copy"),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => exportData("CSV"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: Text("CSV"),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => exportData("Excel"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: Text("Excel"),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => exportData("PDF"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: Text("PDF"),
                ),
              ],
            ),
          ),

          // 📋 Table
          // 📋 Table
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text("S/N")), // ✅ Added S/N
                  DataColumn(label: Text("Date")),
                  DataColumn(label: Text("Method")),
                  DataColumn(label: Text("Recipient")),
                  DataColumn(label: Text("Email/Phone")),
                  DataColumn(label: Text("Amount")),
                  DataColumn(label: Text("Transfer")),
                  DataColumn(label: Text("Receipt")),
                  DataColumn(label: Text("Remarks")),
                  DataColumn(label: Text("Status")),
                  DataColumn(label: Text("Action")),
                ],
                rows: List.generate(filteredData.length, (index) {
                  final row = filteredData[index];
                  return DataRow(
                    cells: [
                      DataCell(Text("${index + 1}")),
                      DataCell(Text(row.disposalDate ?? "-")),
                      DataCell(Text(row.disposalMethod ?? "-")),
                      DataCell(Text(row.recipientName ?? "-")),
                      DataCell(Text(row.recipientContact ?? "-")),
                      DataCell(Text(row.amountReceived?.toString() ?? "-")),
                      DataCell(Text(row.modeOfTransfer ?? "-")),
                      DataCell(
                        ElevatedButton(
                          onPressed: () =>
                              handleDownload(row.supportingDocuments ?? ""),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.blue, // 🔵 Download button = Blue
                          ),
                          child: const Text("Download"),
                        ),
                      ),
                      DataCell(Text(row.finalRemarks ?? "-")),
                      DataCell(
                        Text(
                          row.status,
                          style: TextStyle(
                            color: getStatusColor(row.status),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      DataCell(
                        ElevatedButton(
                          onPressed: () {
                            // Action placeholder
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                          ),
                          child: Text(row.action),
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
    );
  }
}
