// lib/screens/compensatory_leaves_screen.dart

import 'package:flutter/material.dart';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as ex;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:utthan_login/services/api_service.dart';

class CompensatoryLeavesScreen extends StatefulWidget {
  const CompensatoryLeavesScreen({super.key});

  @override
  State<CompensatoryLeavesScreen> createState() =>
      _CompensatoryLeavesScreenState();
}

class _CompensatoryLeavesScreenState extends State<CompensatoryLeavesScreen> {
  final List<Map<String, dynamic>> leaveData = [];
  final List<Map<String, dynamic>> approvedRejectedData = [];
  bool showApproved = false;

  DateTime? selectedDate;
  String? selectedDuration;
  final TextEditingController supervisorController = TextEditingController();
  final TextEditingController checkInController = TextEditingController();
  final TextEditingController checkOutController = TextEditingController();
  final TextEditingController reasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCompensatoryLeaves();
  }

  Future<void> _fetchDataForDate(DateTime date) async {
    try {
      final data = await ApiService().fetchCompensatoryLeaveData(
        DateFormat('yyyy-MM-dd').format(date),
      );
      if (data != null) {
        final durationValue = data['duration'].toString().trim();
        setState(() {
          checkInController.text = data['check_in'] ?? '';
          checkOutController.text = data['check_out'] ?? '';
          selectedDuration = durationValue;

          supervisorController.text = data['reporting_supervisor'] ?? '';
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No work data available for selected date.'),
        ),
      );
    }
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
              'Compensatory Leave',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Compensatory Leave List',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add New Request'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                DateTime? localSelectedDate;
                String? localSelectedDuration;
                final localSupervisorController = TextEditingController();
                final localCheckInController = TextEditingController();
                final localCheckOutController = TextEditingController();
                final localReasonController = TextEditingController();

                showDialog(
                  context: context,
                  builder: (_) => StatefulBuilder(
                    builder: (context, setInnerState) {
                      Future<void> fetchAndSet(DateTime date) async {
                        try {
                          final data = await ApiService()
                              .fetchCompensatoryLeaveData(
                                DateFormat('yyyy-MM-dd').format(date),
                              );

                          if (data != null) {
                            final durationValue = data['duration']
                                .toString()
                                .trim();
                            setInnerState(() {
                              localSelectedDate = date;
                              localCheckInController.text =
                                  data['check_in'] ?? '';
                              localCheckOutController.text =
                                  data['check_out'] ?? '';
                              localSelectedDuration = durationValue;
                              localSupervisorController.text =
                                  data['reporting_supervisor'] ?? '';
                            });
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'No work data available for selected date.',
                              ),
                            ),
                          );
                        }
                      }

                      return AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        title: const Text('Add Compensatory Leave Request'),
                        content: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextFormField(
                                readOnly: true,
                                decoration: InputDecoration(
                                  labelText: 'Date',
                                  hintText: 'dd-mm-yyyy',
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.calendar_today),
                                    onPressed: () async {
                                      DateTime? picked = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime(2000),
                                        lastDate: DateTime(2100),
                                      );
                                      if (picked != null) {
                                        await fetchAndSet(picked);
                                      }
                                    },
                                  ),
                                ),
                                controller: TextEditingController(
                                  text: localSelectedDate != null
                                      ? DateFormat(
                                          'dd-MM-yyyy',
                                        ).format(localSelectedDate!)
                                      : '',
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                readOnly: true,
                                controller: localSupervisorController,
                                decoration: const InputDecoration(
                                  labelText: 'Reporting Supervisor',
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                readOnly: true,
                                controller: localCheckInController,
                                decoration: const InputDecoration(
                                  labelText: 'Check In',
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                readOnly: true,
                                controller: localCheckOutController,
                                decoration: const InputDecoration(
                                  labelText: 'Check Out',
                                ),
                              ),
                              const SizedBox(height: 10),
                              DropdownButtonFormField<String>(
                                decoration: const InputDecoration(
                                  labelText: 'Duration',
                                ),
                                value: localSelectedDuration,
                                onChanged:
                                    (_) {}, // Makes it enabled but does nothing
                                // keep it read-only
                                items: const [
                                  DropdownMenuItem(
                                    value: '1.0',
                                    child: Text('1.0 Day'),
                                  ),
                                  DropdownMenuItem(
                                    value: '0.5',
                                    child: Text('0.5 Day (Half day)'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: localReasonController,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  labelText: 'Reason (Optional)',
                                ),
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            onPressed: () async {
                              if (localSelectedDate == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Please select a date.'),
                                  ),
                                );
                                return;
                              }

                              final success = await ApiService()
                                  .applyCompensatoryLeave(
                                    date: DateFormat(
                                      'yyyy-MM-dd',
                                    ).format(localSelectedDate!),
                                    reportingSupervisor:
                                        localSupervisorController.text,
                                    checkIn: localCheckInController.text,
                                    checkOut: localCheckOutController.text,
                                    duration: localSelectedDuration ?? '0.5',
                                    reason: localReasonController.text,
                                  );

                              if (success) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Leave request submitted successfully',
                                    ),
                                  ),
                                );
                                await _loadCompensatoryLeaves();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Failed to submit leave request',
                                    ),
                                  ),
                                );
                              }
                            },
                            child: const Text('Submit Request'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => showApproved = false),
                    child: Chip(
                      label: const Text('Compensatory Leave Requests'),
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
                    headingRowColor: WidgetStateColor.resolveWith(
                      (states) => Colors.blueGrey.shade100,
                    ),
                    dataRowColor: WidgetStateColor.resolveWith(
                      (states) => Colors.grey.shade50,
                    ),
                    headingTextStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    columns: showApproved
                        ? const [
                            DataColumn(label: Text('S/N')),
                            DataColumn(label: Text('Employee Name')),
                            DataColumn(label: Text('Date')),
                            DataColumn(label: Text('Check In')),
                            DataColumn(label: Text('Check Out')),
                            DataColumn(label: Text('Duration')),
                            DataColumn(label: Text('Reporting Supervisor')),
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
                          ],
                    rows: (showApproved ? approvedRejectedData : leaveData)
                        .asMap()
                        .entries
                        .map((entry) {
                          final index = entry.key + 1;
                          final item = entry.value;
                          return DataRow(
                            cells: showApproved
                                ? [
                                    DataCell(Text('$index')),
                                    DataCell(Text(item['employee_name'] ?? '')),
                                    DataCell(Text(item['date'] ?? '')),
                                    DataCell(Text(item['check_in'] ?? '')),
                                    DataCell(Text(item['check_out'] ?? '')),
                                    DataCell(Text('${item['duration'] ?? ''}')),
                                    DataCell(
                                      Text(item['reporting_supervisor'] ?? ''),
                                    ),
                                    DataCell(Text(item['status_date'] ?? '')),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: item['status'] == 'Approved'
                                              ? Colors.green
                                              : Colors.red,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          item['status'] ?? 'Pending',
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ]
                                : [
                                    DataCell(Text('$index')),
                                    DataCell(Text(item['employee_name'] ?? '')),
                                    DataCell(Text(item['date'] ?? '')),
                                    DataCell(Text(item['check_in'] ?? '')),
                                    DataCell(Text(item['check_out'] ?? '')),
                                    DataCell(Text('${item['duration'] ?? ''}')),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.yellow.shade700,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          item['status'] ?? 'Pending',
                                          style: const TextStyle(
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
    final data = showApproved ? approvedRejectedData : leaveData;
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
    final data = showApproved ? approvedRejectedData : leaveData;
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
              ];
      }),
    ];

    final csv = const ListToCsvConverter().convert(csvData);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/compensatory_leaves.csv');
    await file.writeAsString(csv);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('CSV exported to ${file.path}')));
  }

  void _exportExcel() async {
    final data = showApproved ? approvedRejectedData : leaveData;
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
    final file = File('${directory.path}/compensatory_leaves.xlsx');
    await file.writeAsBytes(fileBytes!);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Excel exported to ${file.path}')));
  }

  void _exportPDF() async {
    final data = showApproved ? approvedRejectedData : leaveData;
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
                  ];
          }).toList(),
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Future<void> _loadCompensatoryLeaves() async {
    final data = await ApiService().fetchCompensatoryLeaves();
    setState(() {
      leaveData.clear();
      approvedRejectedData.clear();
      for (var item in data) {
        if ((item['status'] ?? '').toLowerCase() == 'pending') {
          leaveData.add(item);
        } else {
          approvedRejectedData.add(item);
        }
      }
    });
  }
}
