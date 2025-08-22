import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/app_colors.dart';

class HolidayCalendarScreen extends StatefulWidget {
  const HolidayCalendarScreen({super.key});

  @override
  State<HolidayCalendarScreen> createState() => _HolidayCalendarScreenState();
}

class _HolidayCalendarScreenState extends State<HolidayCalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  final Map<DateTime, List<String>> _holidayEvents = {};

  @override
  void initState() {
    super.initState();
    _fetchHolidays();
  }

  Future<void> _fetchHolidays() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) return;

      final response = await http.get(
        Uri.parse('https://civilstudyiq.shop/api/holidays/list'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final holidays = data['holidays'] as List;

        setState(() {
          _holidayEvents.clear();
          for (var holiday in holidays) {
            final date = DateTime.parse(holiday['date']);
            final title = holiday['title'];
            final type = holiday['type'];
            final description = holiday['description'] ?? '';

            // 👉 Add (Weekly Off) to title if it is a weekend or off-day
            String displayTitle = title;
            if (type == 'off' &&
                (title.toLowerCase().contains('saturday') ||
                    title.toLowerCase().contains('sunday'))) {
              displayTitle = '$title (Weekly Off)';
            }

            final key = DateTime.utc(date.year, date.month, date.day);

            if (_holidayEvents.containsKey(key)) {
              _holidayEvents[key]!.add(displayTitle);
            } else {
              _holidayEvents[key] = [displayTitle];
            }
          }
        });
      } else {
        debugPrint('Failed to load holidays: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching holidays: $e');
    }
  }

  List<String> _getEventsForDay(DateTime day) {
    return _holidayEvents[DateTime.utc(day.year, day.month, day.day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawerEnableOpenDragGesture: false,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderRow(),
              const SizedBox(height: 12),
              _buildMonthHeader(),
              const SizedBox(height: 12),
              _buildCalendar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderRow() {
    return const Row(
      children: [
        Icon(Icons.calendar_today, color: Colors.black, size: 20),
        SizedBox(width: 8),
        Text(
          'Holiday & Event Calendar',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          DateFormat('MMMM yyyy').format(_focusedDay),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGray,
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 16),
              onPressed: () {
                setState(() {
                  _focusedDay = DateTime(
                    _focusedDay.year,
                    _focusedDay.month - 1,
                  );
                });
              },
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _focusedDay = DateTime.now();
                  _selectedDay = null;
                });
              },
              child: const Text('Today'),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 16),
              onPressed: () {
                setState(() {
                  _focusedDay = DateTime(
                    _focusedDay.year,
                    _focusedDay.month + 1,
                  );
                });
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCalendar() {
    return TableCalendar<String>(
      firstDay: DateTime.utc(2020, 1, 1),
      lastDay: DateTime.utc(2030, 12, 31),
      focusedDay: _focusedDay,
      calendarFormat: _calendarFormat,
      eventLoader: _getEventsForDay,
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      onDaySelected: (selectedDay, focusedDay) {
        setState(() {
          _selectedDay = selectedDay;
          _focusedDay = focusedDay;
        });

        final events = _getEventsForDay(selectedDay);
        if (events.isNotEmpty) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Events'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: events.map((e) => Text('• $e')).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      },
      onFormatChanged: (format) {
        setState(() {
          _calendarFormat = format;
        });
      },
      onPageChanged: (focusedDay) {
        _focusedDay = focusedDay;
      },
      calendarStyle: CalendarStyle(
        todayDecoration: BoxDecoration(
          color: Colors.grey.shade300,
          shape: BoxShape.circle,
        ),
        selectedDecoration: const BoxDecoration(
          color: AppColors.darkGray,
          shape: BoxShape.circle,
        ),
        weekendTextStyle: const TextStyle(color: Colors.redAccent),
      ),
      headerVisible: false,
    );
  }
}
