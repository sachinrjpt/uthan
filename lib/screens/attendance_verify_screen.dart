import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:excel/excel.dart' as ex;
import 'package:utthan_login/utils/app_colors.dart';
import 'package:utthan_login/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AttendanceVerifyScreen extends StatefulWidget {
  const AttendanceVerifyScreen({super.key});

  @override
  State<AttendanceVerifyScreen> createState() => _AttendanceVerifyScreenState();
}

class _AttendanceVerifyScreenState extends State<AttendanceVerifyScreen> {
  DateTimeRange? _selectedDateRange;
  String? _selectedEmployee;
  String? _selectedStatus;
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _attendanceRecords = [];
  final List<String> _employeeList = [];
  final List<String> _statusList = [
    'Full Day',
    'Half Day',
    'Short Attendance',
    'Absent',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDateRange = DateTimeRange(
      start: DateTime(now.year, now.month, 1),
      end: now,
    );
    // _fetchEmployees();
    _fetchAttendance();
  }

  // Future<void> _fetchEmployees() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final token = prefs.getString('token');
  //   final userId = prefs.getInt('user_id');

  //   if (token != null && userId != null) {
  //     try {
  //       final response = await ApiService().getEmployeeDetails(userId);
  //       setState(() {
  //         _employeeList.clear();
  //         _employeeList.add(response['name'] ?? 'You');
  //         _selectedEmployee = _employeeList.first;
  //       });
  //     } catch (e) {
  //       setState(() {
  //         _employeeList.clear();
  //         _employeeList.add('You');
  //         _selectedEmployee = _employeeList.first;
  //       });
  //     }
  //   }
  // }

  Future<void> _fetchAttendance() async {
    try {
      final result = await ApiService().fetchAttendanceVerify();

      final records = result['records'] as List<Map<String, dynamic>>;
      final employees = result['employees'] as List<String>;

      if (mounted) {
        setState(() {
          _attendanceRecords = records;

          // Preserve existing selection if valid, otherwise default to 'All'
          final currentSelection = _selectedEmployee;

          // Remove duplicates and add 'All' at the start
          final uniqueEmployees = employees
              .toSet()
              .where((e) => e.trim().isNotEmpty)
              .toList();
          _employeeList.clear();
          _employeeList.addAll(uniqueEmployees);
          if (_selectedEmployee == null ||
              !_employeeList.contains(_selectedEmployee)) {
            _selectedEmployee = 'All';
          }

          if (currentSelection != null &&
              _employeeList.contains(currentSelection)) {
            _selectedEmployee = currentSelection;
          } else {
            _selectedEmployee = 'All';
          }
        });
      }

      print('✅ Attendance fetched: ${records.length}');
    } catch (e) {
      print('❌ Attendance fetch error: $e');
    }
  }

  Future<void> _exportToCSV() async {
    if (await _requestPermission()) {
      final csvData = [
        [
          "S/N",
          "Employee",
          "From Check In",
          "Check In",
          "From Check Out",
          "Check Out",
          "Elapsed Time",
          "Remark",
          "Status",
        ],
        ..._attendanceRecords.asMap().entries.map(
          (entry) => [
            entry.key + 1,
            entry.value['employee'] ?? '',
            entry.value['from_check_in'] ?? '',
            entry.value['check_in'] ?? '',
            entry.value['from_check_out'] ?? '',
            entry.value['check_out'] ?? '',
            entry.value['elapsed_time'] ?? '',
            entry.value['remark'] ?? '',
            entry.value['status'] ?? '',
          ],
        ),
      ];
      final csv = const ListToCsvConverter().convert(csvData);
      final dir = await getExternalStorageDirectory();
      final path =
          '${dir!.path}/attendance_${DateTime.now().millisecondsSinceEpoch}.csv';
      final file = File(path);
      await file.writeAsString(csv);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("CSV exported to $path")));
    }
  }

  Future<void> _exportToPDF() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Table.fromTextArray(
          border: pw.TableBorder.all(width: 1),
          headers: [
            "S/N",
            "Employee",
            "From Check In",
            "Check In",
            "From Check Out",
            "Check Out",
            "Elapsed Time",
            "Remark",
            "Status",
          ],
          data: _attendanceRecords
              .asMap()
              .entries
              .map(
                (entry) => [
                  entry.key + 1,
                  entry.value['employee'] ?? '',
                  entry.value['from_check_in'] ?? '',
                  entry.value['check_in'] ?? '',
                  entry.value['from_check_out'] ?? '',
                  entry.value['check_out'] ?? '',
                  entry.value['elapsed_time'] ?? '',
                  entry.value['remark'] ?? '',
                  entry.value['status'] ?? '',
                ],
              )
              .toList(),
        ),
      ),
    );
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Future<void> _exportToExcel() async {
    if (await _requestPermission()) {
      final excel = ex.Excel.createExcel();
      final sheet = excel['Sheet1'];
      final headers = [
        "S/N",
        "Employee",
        "From Check In",
        "Check In",
        "From Check Out",
        "Check Out",
        "Elapsed Time",
        "Remark",
        "Status",
      ];
      for (int col = 0; col < headers.length; col++) {
        sheet
            .cell(ex.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
            .value = ex.TextCellValue(
          headers[col],
        );
      }

      for (int row = 0; row < _attendanceRecords.length; row++) {
        final record = _attendanceRecords[row];
        sheet
            .cell(
              ex.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row + 1),
            )
            .value = ex.TextCellValue(
          (row + 1).toString(),
        );
        sheet
            .cell(
              ex.CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row + 1),
            )
            .value = ex.TextCellValue(
          record['employee'] ?? '',
        );
        sheet
            .cell(
              ex.CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row + 1),
            )
            .value = ex.TextCellValue(
          record['from_check_in'] ?? '',
        );
        sheet
            .cell(
              ex.CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row + 1),
            )
            .value = ex.TextCellValue(
          record['check_in'] ?? '',
        );
        sheet
            .cell(
              ex.CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row + 1),
            )
            .value = ex.TextCellValue(
          record['from_check_out'] ?? '',
        );
        sheet
            .cell(
              ex.CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: row + 1),
            )
            .value = ex.TextCellValue(
          record['check_out'] ?? '',
        );
        sheet
            .cell(
              ex.CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: row + 1),
            )
            .value = ex.TextCellValue(
          record['elapsed_time'] ?? '',
        );
        sheet
            .cell(
              ex.CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: row + 1),
            )
            .value = ex.TextCellValue(
          record['remark'] ?? '',
        );
        sheet
            .cell(
              ex.CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: row + 1),
            )
            .value = ex.TextCellValue(
          record['status'] ?? '',
        );
      }

      final dir = await getExternalStorageDirectory();
      final path =
          '${dir!.path}/attendance_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final bytes = excel.encode();
      if (bytes != null) {
        final file = File(path);
        await file.writeAsBytes(bytes);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Excel file saved at $path")));
      }
    }
  }

  Future<bool> _requestPermission() async {
    final status = await Permission.storage.request();
    return status.isGranted;
  }

  String _formatDateRange(DateTimeRange? range) {
    if (range == null) return 'Select date range';
    final formatter = DateFormat('dd/MM/yyyy');
    return '${formatter.format(range.start)} - ${formatter.format(range.end)}';
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialDateRange: _selectedDateRange,
    );
    if (picked != null && picked != _selectedDateRange) {
      setState(() => _selectedDateRange = picked);
    }
  }

  Widget _buildExportButton(String type, Color color) {
    return ElevatedButton(
      onPressed: () async {
        if (_attendanceRecords.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("No records to export.")),
          );
          return;
        }
        switch (type) {
          case 'CSV':
            await _exportToCSV();
            break;
          case 'PDF':
            await _exportToPDF();
            break;
          case 'Excel':
            await _exportToExcel();
            break;
          case 'Copy':
            final rows = [
              [
                "S/N",
                "Employee",
                "From Check In",
                "Check In",
                "From Check Out",
                "Check Out",
                "Elapsed Time",
                "Remark",
                "Status",
              ],
              ..._attendanceRecords.asMap().entries.map(
                (entry) => [
                  entry.key + 1,
                  entry.value['employee'] ?? '',
                  entry.value['from_check_in'] ?? '',
                  entry.value['check_in'] ?? '',
                  entry.value['from_check_out'] ?? '',
                  entry.value['check_out'] ?? '',
                  entry.value['elapsed_time'] ?? '',
                  entry.value['remark'] ?? '',
                  entry.value['status'] ?? '',
                ],
              ),
            ];
            final text = const ListToCsvConverter().convert(rows);
            await Clipboard.setData(ClipboardData(text: text));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Copied to clipboard!")),
            );
            break;
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      ),
      child: Text(type, style: const TextStyle(color: Colors.white)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGrayBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text("Attendance Records"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _selectDateRange(context),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_formatDateRange(_selectedDateRange)),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value:
                  (_employeeList.contains(_selectedEmployee) ||
                      _selectedEmployee == 'All')
                  ? _selectedEmployee
                  : null,
              items: [
                'All',
                ..._employeeList.toSet(),
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _selectedEmployee = val),
              decoration: const InputDecoration(
                hintText: 'Select Employee',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              items: _statusList
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedStatus = val),
              decoration: const InputDecoration(
                hintText: 'Select Status',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search records...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              children: [
                _buildExportButton('Copy', Colors.grey),
                _buildExportButton('CSV', AppColors.greenSuccess),
                _buildExportButton('Excel', AppColors.bluePrimary),
                _buildExportButton('PDF', AppColors.redDanger),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('S/N')),
                    DataColumn(label: Text('Employee')),
                    DataColumn(label: Text('From Check In')),
                    DataColumn(label: Text('Check In')),
                    DataColumn(label: Text('From Check Out')),
                    DataColumn(label: Text('Check Out')),
                    DataColumn(label: Text('Elapsed Time')),
                    DataColumn(label: Text('Remark')),
                    DataColumn(label: Text('Status')),
                  ],
                  rows: _attendanceRecords
                      .where(
                        (item) =>
                            ((_selectedEmployee == null ||
                                _selectedEmployee == 'All' ||
                                item['employee'] == _selectedEmployee) &&
                            (_selectedStatus == null ||
                                item['status'] == _selectedStatus) &&
                            (_searchController.text.isEmpty ||
                                (item['employee'] ?? '').toLowerCase().contains(
                                  _searchController.text.toLowerCase(),
                                ))),
                      )
                      .toList()
                      .asMap()
                      .entries
                      .map((entry) {
                        final index = entry.key + 1;
                        final item = entry.value;
                        return DataRow(
                          cells: [
                            DataCell(Text(index.toString())),
                            DataCell(Text(item['employee'] ?? '')),
                            DataCell(Text(item['from_check_in'] ?? '')),
                            DataCell(Text(item['check_in'] ?? '')),
                            DataCell(Text(item['from_check_out'] ?? '')),
                            DataCell(Text(item['check_out'] ?? '')),
                            DataCell(Text(item['elapsed_time'] ?? '')),
                            DataCell(Text(item['remark'] ?? '')),
                            DataCell(Text(item['status'] ?? '')),
                          ],
                        );
                      })
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
