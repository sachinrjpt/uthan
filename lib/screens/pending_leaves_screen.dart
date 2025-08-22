import 'package:flutter/material.dart';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as ex;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../../services/api_service.dart';

class PendingLeavesScreen extends StatefulWidget {
  const PendingLeavesScreen({super.key});

  @override
  State<PendingLeavesScreen> createState() => _PendingLeavesScreenState();
}

class _PendingLeavesScreenState extends State<PendingLeavesScreen> {
  List<Map<String, dynamic>> pendingData = [];
  List<Map<String, dynamic>> approvedRejectedData = [];
  bool showApproved = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchLeaveRequests();
  }

  Future<void> _fetchLeaveRequests() async {
    setState(() => isLoading = true);
    final data = await ApiService().fetchCompensatoryLeaveRequests();
    setState(() {
      pendingData = data.where((e) => e['status'] == 'Pending').toList();
      approvedRejectedData = data
          .where((e) => e['status'] != 'Pending')
          .toList();
      isLoading = false;
    });
  }

  Future<void> _updateLeaveStatus(int id, String status) async {
    setState(() => isLoading = true);
    final success = await ApiService().updateCompensatoryLeaveStatus(
      leaveId: id,
      status: status,
    );
    setState(() => isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Status updated' : 'Failed to update')),
    );
    if (success) _fetchLeaveRequests();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pending Compensatory Leave',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Pending Compensatory Leave List',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchLeaveRequests,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => showApproved = false),
                          child: Chip(
                            label: const Text('Pending Requests'),
                            backgroundColor: showApproved
                                ? Colors.blue
                                : Colors.orange,
                            labelStyle: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => setState(() => showApproved = true),
                          child: Chip(
                            label: const Text('Approved / Rejected'),
                            backgroundColor: showApproved
                                ? Colors.orange
                                : Colors.blue,
                            labelStyle: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      children: [
                        _exportButton('Copy', Colors.grey, _copyData),
                        _exportButton('CSV', Colors.green, _exportCSV),
                        _exportButton('Excel', Colors.blue, _exportExcel),
                        _exportButton('PDF', Colors.red, _exportPDF),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const TextField(
                      decoration: InputDecoration(
                        labelText: 'Search:',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.15),
                              blurRadius: 10,
                              spreadRadius: 2,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(10),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(
                              Colors.blueGrey.shade100,
                            ),
                            headingTextStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                            border: TableBorder.all(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                            columns: showApproved
                                ? const [
                                    DataColumn(label: Text('S/N')),
                                    DataColumn(label: Text('Employee Name')),
                                    DataColumn(label: Text('Date')),
                                    DataColumn(label: Text('Check In')),
                                    DataColumn(label: Text('Check Out')),
                                    DataColumn(label: Text('Duration')),
                                    DataColumn(
                                      label: Text('Reporting Supervisor'),
                                    ),
                                    DataColumn(label: Text('Status Date')),
                                    DataColumn(label: Text('Status')),
                                  ]
                                : const [
                                    DataColumn(label: Text('S/N')),
                                    DataColumn(label: Text('Employee Name')),
                                    DataColumn(label: Text('Date')),
                                    DataColumn(label: Text('Check In')),
                                    DataColumn(label: Text('Check Out')),
                                    DataColumn(label: Text('Duration')),
                                    DataColumn(label: Text('Status')),
                                    DataColumn(label: Text('Action')),
                                  ],
                            rows: (showApproved ? approvedRejectedData : pendingData)
                                .asMap()
                                .entries
                                .map((entry) {
                                  final index = entry.key + 1;
                                  final item = entry.value;
                                  final isEven = index % 2 == 0;
                                  return DataRow(
                                    color: WidgetStateProperty.all(
                                      isEven ? Colors.black26 : Colors.white,
                                    ),
                                    cells: showApproved
                                        ? [
                                            DataCell(Text('$index')),
                                            DataCell(
                                              Text(item['employee_name'] ?? ''),
                                            ),
                                            DataCell(Text(item['date'] ?? '')),
                                            DataCell(
                                              Text(item['check_in'] ?? ''),
                                            ),
                                            DataCell(
                                              Text(item['check_out'] ?? ''),
                                            ),
                                            DataCell(
                                              Text('${item['duration'] ?? ''}'),
                                            ),
                                            DataCell(
                                              Text(
                                                item['reporting_supervisor_name'] ??
                                                    '',
                                              ),
                                            ),
                                            DataCell(
                                              Text(item['status_date'] ?? ''),
                                            ),
                                            DataCell(
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      (item['status'] ==
                                                          'Approved')
                                                      ? Colors.green
                                                      : Colors.red,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  item['status'] ?? '',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ]
                                        : [
                                            DataCell(Text('$index')),
                                            DataCell(
                                              Text(item['employee_name'] ?? ''),
                                            ),
                                            DataCell(Text(item['date'] ?? '')),
                                            DataCell(
                                              Text(item['check_in'] ?? ''),
                                            ),
                                            DataCell(
                                              Text(item['check_out'] ?? ''),
                                            ),
                                            DataCell(
                                              Text('${item['duration'] ?? ''}'),
                                            ),
                                            DataCell(
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.yellow.shade700,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: const Text(
                                                  'Pending',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            DataCell(
                                              item['action_available'] == true
                                                  ? Row(
                                                      children: [
                                                        IconButton(
                                                          icon: const Icon(
                                                            Icons.check,
                                                            color: Colors.green,
                                                          ),
                                                          onPressed: () =>
                                                              _updateLeaveStatus(
                                                                item['id'],
                                                                'Approved',
                                                              ),
                                                        ),
                                                        IconButton(
                                                          icon: const Icon(
                                                            Icons.close,
                                                            color: Colors.red,
                                                          ),
                                                          onPressed: () =>
                                                              _updateLeaveStatus(
                                                                item['id'],
                                                                'Rejected',
                                                              ),
                                                        ),
                                                      ],
                                                    )
                                                  : Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 4,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.blueGrey,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              4,
                                                            ),
                                                      ),
                                                      child: const Text(
                                                        'No Action',
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                            ),
                                          ],
                                  );
                                })
                                .toList(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _exportButton(String label, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(backgroundColor: color),
      child: Text(label),
    );
  }

  void _copyData() async {
    final data = showApproved ? approvedRejectedData : pendingData;
    final headers = showApproved
        ? [
            'S/N',
            'Employee Name',
            'Date',
            'Check In',
            'Check Out',
            'Duration',
            'Reporting Supervisor',
            'Status Date',
            'Status',
          ]
        : [
            'S/N',
            'Employee Name',
            'Date',
            'Check In',
            'Check Out',
            'Duration',
            'Status',
            'Action',
          ];

    final rows = [
      headers,
      ...data.asMap().entries.map((entry) {
        final item = entry.value;
        return showApproved
            ? [
                '${entry.key + 1}',
                item['employee_name'] ?? '',
                item['date'] ?? '',
                item['check_in'] ?? '',
                item['check_out'] ?? '',
                '${item['duration'] ?? ''}',
                item['reporting_supervisor'] ?? '',
                item['status_date'] ?? '',
                item['status'] ?? '',
              ]
            : [
                '${entry.key + 1}',
                item['employee_name'] ?? '',
                item['date'] ?? '',
                item['check_in'] ?? '',
                item['check_out'] ?? '',
                '${item['duration'] ?? ''}',
                item['status'] ?? '',
                'No Action',
              ];
      }),
    ];

    final csv = const ListToCsvConverter().convert(rows);
    await Clipboard.setData(ClipboardData(text: csv));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Copied to clipboard!')));
  }

  void _exportCSV() async {
    final data = showApproved ? approvedRejectedData : pendingData;
    final headers = showApproved
        ? [
            'S/N',
            'Employee Name',
            'Date',
            'Check In',
            'Check Out',
            'Duration',
            'Reporting Supervisor',
            'Status Date',
            'Status',
          ]
        : [
            'S/N',
            'Employee Name',
            'Date',
            'Check In',
            'Check Out',
            'Duration',
            'Status',
            'Action',
          ];

    List<List<String>> csvData = [
      headers,
      ...data.asMap().entries.map((entry) {
        final item = entry.value;
        return showApproved
            ? [
                '${entry.key + 1}',
                item['employee_name'] ?? '',
                item['date'] ?? '',
                item['check_in'] ?? '',
                item['check_out'] ?? '',
                '${item['duration'] ?? ''}',
                item['reporting_supervisor'] ?? '',
                item['status_date'] ?? '',
                item['status'] ?? '',
              ]
            : [
                '${entry.key + 1}',
                item['employee_name'] ?? '',
                item['date'] ?? '',
                item['check_in'] ?? '',
                item['check_out'] ?? '',
                '${item['duration'] ?? ''}',
                item['status'] ?? '',
                'No Action',
              ];
      }),
    ];

    final csv = const ListToCsvConverter().convert(csvData);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/pending_leaves.csv');
    await file.writeAsString(csv);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('CSV exported to ${file.path}')));
  }

  void _exportExcel() async {
    final data = showApproved ? approvedRejectedData : pendingData;
    final headers = showApproved
        ? [
            'S/N',
            'Employee Name',
            'Date',
            'Check In',
            'Check Out',
            'Duration',
            'Reporting Supervisor',
            'Status Date',
            'Status',
          ]
        : [
            'S/N',
            'Employee Name',
            'Date',
            'Check In',
            'Check Out',
            'Duration',
            'Status',
            'Action',
          ];

    var excel = ex.Excel.createExcel();
    ex.Sheet sheet = excel['Leaves'];

    for (int i = 0; i < headers.length; i++) {
      sheet
          .cell(ex.CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
          .value = ex.TextCellValue(
        headers[i],
      );
    }

    for (int i = 0; i < data.length; i++) {
      final item = data[i];
      final values = showApproved
          ? [
              '${i + 1}',
              item['employee_name'] ?? '',
              item['date'] ?? '',
              item['check_in'] ?? '',
              item['check_out'] ?? '',
              '${item['duration'] ?? ''}',
              item['reporting_supervisor'] ?? '',
              item['status_date'] ?? '',
              item['status'] ?? '',
            ]
          : [
              '${i + 1}',
              item['employee_name'] ?? '',
              item['date'] ?? '',
              item['check_in'] ?? '',
              item['check_out'] ?? '',
              '${item['duration'] ?? ''}',
              item['status'] ?? '',
              'No Action',
            ];

      for (int j = 0; j < values.length; j++) {
        sheet
            .cell(
              ex.CellIndex.indexByColumnRow(columnIndex: j, rowIndex: i + 1),
            )
            .value = ex.TextCellValue(
          values[j],
        );
      }
    }

    final fileBytes = excel.encode();
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/pending_leaves.xlsx');
    await file.writeAsBytes(fileBytes!);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Excel exported to ${file.path}')));
  }

  void _exportPDF() async {
    final data = showApproved ? approvedRejectedData : pendingData;
    final headers = showApproved
        ? [
            'S/N',
            'Employee Name',
            'Date',
            'Check In',
            'Check Out',
            'Duration',
            'Reporting Supervisor',
            'Status Date',
            'Status',
          ]
        : [
            'S/N',
            'Employee Name',
            'Date',
            'Check In',
            'Check Out',
            'Duration',
            'Status',
            'Action',
          ];

    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Table.fromTextArray(
          headers: headers,
          data: data.asMap().entries.map((entry) {
            final item = entry.value;
            return showApproved
                ? [
                    '${entry.key + 1}',
                    item['employee_name'] ?? '',
                    item['date'] ?? '',
                    item['check_in'] ?? '',
                    item['check_out'] ?? '',
                    '${item['duration'] ?? ''}',
                    item['reporting_supervisor'] ?? '',
                    item['status_date'] ?? '',
                    item['status'] ?? '',
                  ]
                : [
                    '${entry.key + 1}',
                    item['employee_name'] ?? '',
                    item['date'] ?? '',
                    item['check_in'] ?? '',
                    item['check_out'] ?? '',
                    '${item['duration'] ?? ''}',
                    item['status'] ?? '',
                    'No Action',
                  ];
          }).toList(),
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}
