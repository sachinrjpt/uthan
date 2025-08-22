import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utthan_login/utils/app_colors.dart';
import 'package:utthan_login/services/api_service.dart';
import 'package:utthan_login/screens/home_screen.dart';

class PunchInOutScreen extends StatefulWidget {
  const PunchInOutScreen({super.key});

  @override
  State<PunchInOutScreen> createState() => _PunchInOutScreenState();
}

class _PunchInOutScreenState extends State<PunchInOutScreen> {
  String _currentTime = '';
  Timer? _timer;
  String? _selectedLocation;
  final TextEditingController _remarkController = TextEditingController();
  bool _hasPunchedInToday = false;
  DateTime? _lastCheckInTime;

  final List<String> _locations = ['Office', 'Field', 'Work from Home'];
  final List<Map<String, String>> _attendanceRecords = [];
  final List<Map<String, String>> _missedAttendanceRecords = [];

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
    _loadInitialPunchData();
  }

  void _updateTime() {
    setState(() {
      _currentTime = DateFormat(
        'hh:mm:ss a, dd MMM yyyy',
      ).format(DateTime.now());
    });
  }

  Future<void> _loadInitialPunchData() async {
    final records = await ApiService().fetchTodayRecords();
    if (records.isNotEmpty) {
      setState(() {
        _attendanceRecords.clear();

        for (var record in records) {
          final checkInRaw = record['check_in'];
          final checkOutRaw = record['check_out'];
          final remark = record['remark'] ?? '';
          final statusApi = record['status'] ?? '';

          DateTime? checkInTime;
          DateTime? checkOutTime;
          try {
            if (checkInRaw != null) {
              checkInTime = DateTime.parse(checkInRaw).toLocal();
            }
            if (checkOutRaw != null) {
              checkOutTime = DateTime.parse(checkOutRaw).toLocal();
            }
          } catch (_) {}

          String checkInStr = checkInTime != null
              ? DateFormat('dd-MM-yyyy hh:mm:ss a').format(checkInTime)
              : 'N/A';
          String checkOutStr = checkOutTime != null
              ? DateFormat('dd-MM-yyyy hh:mm:ss a').format(checkOutTime)
              : 'Pending';

          String elapsedStr = 'N/A';
          if (checkInTime != null) {
            final diff = (checkOutTime ?? DateTime.now()).difference(
              checkInTime,
            );
            elapsedStr =
                "${diff.inHours.toString().padLeft(2, '0')} Hours ${diff.inMinutes.remainder(60).toString().padLeft(2, '0')} Minutes ${diff.inSeconds.remainder(60).toString().padLeft(2, '0')} Seconds";
          }

          String displayStatus;
          if (checkInTime != null && checkOutTime == null) {
            displayStatus = 'present';
          } else {
            displayStatus = statusApi;
          }

          _attendanceRecords.add({
            'checkInTime': checkInStr,
            'checkOutTime': checkOutStr,
            'elapsedTime': elapsedStr,
            'remark': remark,
            'status': displayStatus,
          });

          if (checkInTime != null && checkOutTime == null) {
            _hasPunchedInToday = true;
            _lastCheckInTime = checkInTime;

            _timer?.cancel();
            _timer = Timer.periodic(const Duration(seconds: 1), (_) {
              final diff = DateTime.now().difference(_lastCheckInTime!);
              setState(() {
                _attendanceRecords.last['elapsedTime'] =
                    "${diff.inHours.toString().padLeft(2, '0')} Hours ${diff.inMinutes.remainder(60).toString().padLeft(2, '0')} Minutes ${diff.inSeconds.remainder(60).toString().padLeft(2, '0')} Seconds";
              });
            });
          }
        }
      });
    }
  }

  Future<int?> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  Future<void> _handlePunchIn() async {
    final userId = await _getUserId();
    if (userId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User not found')));
      return;
    }
    if (_selectedLocation == null || _selectedLocation!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a location.')),
      );
      return;
    }

    final now = DateTime.now();
    final formatted = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    final response = await ApiService().punchInOrOut(
      type: 'in',
      location: _selectedLocation!,
      remark: _remarkController.text,
      fromCheckIn: formatted,
    );

    if (response) {
      setState(() {
        _hasPunchedInToday = true;
        _lastCheckInTime = now;

        _attendanceRecords.add({
          'checkInTime': DateFormat('hh:mm a').format(now),
          'checkOutTime': 'Pending',
          'elapsedTime': '00 Hours 00 Minutes 00 Seconds',
          'remark': _remarkController.text,
          'status': 'Present',
        });

        _remarkController.clear();
        _selectedLocation = null;

        _timer?.cancel();
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          final diff = DateTime.now().difference(_lastCheckInTime!);
          setState(() {
            _attendanceRecords.last['elapsedTime'] =
                "${diff.inHours.toString().padLeft(2, '0')} Hours ${diff.inMinutes.remainder(60).toString().padLeft(2, '0')} Minutes ${diff.inSeconds.remainder(60).toString().padLeft(2, '0')} Seconds";
          });
        });
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Punch In successful!')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Punch In failed.')));
    }
  }

  Future<void> _handlePunchOut() async {
    final userId = await _getUserId();
    if (userId == null || _lastCheckInTime == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Punch In data missing.')));
      return;
    }

    final now = DateTime.now();
    final formatted = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    final response = await ApiService().punchInOrOut(
      type: 'out',
      location: _selectedLocation ?? 'Office',
      remark: _remarkController.text,
      fromCheckOut: formatted,
    );

    if (response) {
      setState(() {
        _hasPunchedInToday = false;
        int lastIndex = _attendanceRecords.length - 1;
        if (lastIndex >= 0) {
          final diff = now.difference(_lastCheckInTime!);
          final formattedElapsed =
              "${diff.inHours.toString().padLeft(2, '0')} Hours ${diff.inMinutes.remainder(60).toString().padLeft(2, '0')} Minutes ${diff.inSeconds.remainder(60).toString().padLeft(2, '0')} Seconds";

          _attendanceRecords[lastIndex]['checkOutTime'] = DateFormat(
            'hh:mm a',
          ).format(now);
          _attendanceRecords[lastIndex]['elapsedTime'] = formattedElapsed;
        }
        _timer?.cancel();
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Punch Out successful!')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Punch Out failed.')));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _remarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBreadcrumbs(),
          const SizedBox(height: 24),
          _buildAttendanceCard(),
          const SizedBox(height: 24),
          _buildAttendanceRecords(),
          const SizedBox(height: 24),
          _buildMissedAttendanceRecords(),
        ],
      ),
    );
  }

  Widget _buildBreadcrumbs() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Punch In & Out',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGray,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const FaIcon(
              FontAwesomeIcons.home,
              size: 14,
              color: AppColors.mediumGray,
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              ),
              child: const Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.primaryOrange,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const Text(
              ' / Punch In & Out',
              style: TextStyle(fontSize: 13, color: AppColors.mediumGray),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAttendanceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        children: [
          const Text(
            'Attendance',
            style: TextStyle(color: AppColors.mediumGray, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            _currentTime,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGray,
            ),
          ),
          const SizedBox(height: 24),
          _buildClock(),
          const SizedBox(height: 24),
          _buildLocationDropdown(),
          const SizedBox(height: 12),
          _buildRemarkField(),
          const SizedBox(height: 12),
          _buildPunchButton(),
        ],
      ),
    );
  }

  Widget _buildClock() {
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primaryOrange, width: 6),
      ),
      child: Center(
        child: Text(
          _currentTime.substring(0, 8),
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryOrange,
          ),
        ),
      ),
    );
  }

  Widget _buildLocationDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedLocation,
      items: _locations
          .map((loc) => DropdownMenuItem(value: loc, child: Text(loc)))
          .toList(),
      decoration: const InputDecoration(labelText: 'Select Location'),
      onChanged: (val) => setState(() => _selectedLocation = val),
    );
  }

  Widget _buildRemarkField() {
    return TextField(
      controller: _remarkController,
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Remarks (optional)',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _buildPunchButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: _hasPunchedInToday ? _handlePunchOut : _handlePunchIn,
        style: ElevatedButton.styleFrom(
          backgroundColor: _hasPunchedInToday
              ? AppColors.redDanger
              : AppColors.greenSuccess,
        ),
        child: Text(_hasPunchedInToday ? 'Punch Out' : 'Punch In'),
      ),
    );
  }

  Widget _buildAttendanceRecords() {
    return _buildRecordTable(
      title: 'Attendance Records',
      records: _attendanceRecords,
      emptyMessage: 'No punch-ins today.',
    );
  }

  Widget _buildMissedAttendanceRecords() {
    return _buildRecordTable(
      title: '7 Days Missed Attendance Records',
      records: _missedAttendanceRecords,
      emptyMessage: 'No pending records in the last 7 days.',
    );
  }

  Widget _buildRecordTable({
    required String title,
    required List<Map<String, String>> records,
    required String emptyMessage,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
          ),
          child: Table(
            border: TableBorder.all(color: Colors.grey.shade300),
            columnWidths: const {
              0: FlexColumnWidth(1),
              1: FlexColumnWidth(2),
              2: FlexColumnWidth(2),
              3: FlexColumnWidth(2),
              4: FlexColumnWidth(3),
              5: FlexColumnWidth(2),
            },
            children: [
              const TableRow(
                decoration: BoxDecoration(color: AppColors.primaryOrange),
                children: [
                  _TableHeaderCell('#'),
                  _TableHeaderCell('Check-In'),
                  _TableHeaderCell('Check-Out'),
                  _TableHeaderCell('Elapsed'),
                  _TableHeaderCell('Remark'),
                  _TableHeaderCell('Status'),
                ],
              ),
              if (records.isEmpty)
                TableRow(
                  children: List.generate(6, (_) => const _TableDataCell('-')),
                )
              else
                ...records.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final item = entry.value;
                  return TableRow(
                    children: [
                      _TableDataCell((idx + 1).toString()),
                      _TableDataCell(item['checkInTime'] ?? ''),
                      _TableDataCell(item['checkOutTime'] ?? ''),
                      _TableDataCell(item['elapsedTime'] ?? ''),
                      _TableDataCell(item['remark'] ?? ''),
                      _TableDataCell(item['status'] ?? ''),
                    ],
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}

class _TableHeaderCell extends StatelessWidget {
  final String text;
  const _TableHeaderCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _TableDataCell extends StatelessWidget {
  final String text;
  const _TableDataCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.darkGray.withOpacity(0.8),
          fontSize: 11,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
