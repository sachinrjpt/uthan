import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/asset_model.dart';
import '../models/employee_asset_request.dart';
import '../models/menu_item.dart';
import 'package:utthan_login/models/request_asset.dart';
import 'package:utthan_login/models/asset_type.dart';
import 'package:utthan_login/models/asset_category.dart';
import 'package:utthan_login/models/return_asset.dart';
import 'package:utthan_login/models/maintenance_asset_request.dart';
import 'package:utthan_login/models/disposal_request.dart';
import 'package:path/path.dart';
import 'dart:io'; // For File
import 'dart:html' as html;
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart'; // For MediaType
import 'package:utthan_login/models/final_disposal.dart';

class ApiService {
  static const String _baseUrl = 'https://civilstudyiq.shop/api';

  /// ✅ Punch In/Out API
  Future<bool> punchInOrOut({
    required String type, // 'in' or 'out'
    required String location,
    required String remark,
    String? fromCheckIn,
    String? fromCheckOut,
  }) async {
    final url = Uri.parse('$_baseUrl/attendence/in-out');

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');
      final token = prefs.getString('token');
      if (userId == null || token == null) return false;

      final Map<String, dynamic> body = {
        'user_id': userId.toString(),
        'remark': remark,
      };

      if (type == 'in') {
        if (fromCheckIn == null || fromCheckIn.isEmpty) return false;
        body['from_check_in'] = location;
      } else if (type == 'out') {
        if (fromCheckOut == null || fromCheckOut.isEmpty) return false;
        body['from_check_out'] = location;
      }

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('❌ Punch API error: $e');
      return false;
    }
  }

  /// ✅ Fetch today's punch records (array of entries)
  Future<List<Map<String, dynamic>>> fetchTodayRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final name = prefs.getString('employee_name') ?? '';
    if (token == null) return [];

    final url = Uri.parse('$_baseUrl/attendence/today-records');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == 'success' && jsonData['data'] is List) {
          List<Map<String, dynamic>> finalList = [];

          for (var item in jsonData['data']) {
            finalList.add({
              'employee': item['user']?['name'] ?? '',
              'from_check_in': item['from_check_in'] ?? '',
              'check_in': item['check_in'] ?? '',
              'from_check_out': item['from_check_out'] ?? '',
              'check_out': item['check_out'] ?? '',
              'remark': item['remark'] ?? '',
              'status': item['status'] ?? '',
              'elapsed_time': item['elapsed_time'] ?? '',
            });
          }

          return finalList;
        }
      } else {
        print('❌ Failed to load today records: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error in fetchTodayRecords(): $e');
    }

    return [];
  }

  /// ✅ Fetch supervised employee attendance records (Attendance Verify)
  /// ✅ Fetch supervised employee attendance records (Attendance Verify)
  Future<Map<String, dynamic>> fetchAttendanceVerify() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) return {'records': [], 'employees': []};

    final url = Uri.parse('$_baseUrl/attendence/attendance-varify');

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
        if (jsonData['status'] == 'success' && jsonData['data'] is List) {
          final records = <Map<String, dynamic>>[];
          final employeeSet = <String>{};

          for (var item in jsonData['data']) {
            final empName = item['employee_name'] ?? '';
            employeeSet.add(empName);

            records.add({
              'employee': empName,
              'from_check_in': item['from_check_in'] ?? '',
              'check_in': item['check_in'] ?? '',
              'from_check_out': item['from_check_out'] ?? '',
              'check_out': item['check_out'] ?? '',
              'elapsed_time': item['duration'] ?? '',
              'remark': item['remark'] ?? '',
              'status': item['status'] ?? '',
            });
          }

          return {'records': records, 'employees': employeeSet.toList()};
        }
      } else {
        print('❌ fetchAttendanceVerify error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Exception in fetchAttendanceVerify: $e');
    }

    return {'records': [], 'employees': []};
  }

  /// ✅ Fetch holiday list from Laravel API
  Future<List<Map<String, dynamic>>> fetchHolidays() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return [];

    final url = Uri.parse('$_baseUrl/holidays/list');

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
        if (jsonData['status'] == 'success' && jsonData['holidays'] is List) {
          final List<Map<String, dynamic>> holidays = [];

          for (var item in jsonData['holidays']) {
            holidays.add({
              'title': item['title'] ?? '',
              'date': item['date'] ?? '',
              'type': item['type'] ?? '',
              'description': item['description'] ?? '',
            });
          }

          return holidays;
        }
      } else {
        print('❌ Holiday fetch failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error in fetchHolidays(): $e');
    }

    return [];
  }

  /// ✅ Fetch Asset Requests from Laravel API
  Future<List<Asset>> fetchAssets() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return [];

    final url = Uri.parse('$_baseUrl/assets-requests');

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

        if (jsonData['status'] == 'success' && jsonData['data'] is List) {
          return (jsonData['data'] as List)
              .map((item) => Asset.fromJson(item))
              .toList();
        }
      } else {
        print('❌ Asset API failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching assets: $e');
    }

    return [];
  }

  /// ✅ Submit new asset request to Laravel API
  /// ✅ Submit new asset request to Laravel API (with quantity check)
  Future<bool> submitAssetRequest({
    required int assetId,
    required int quantity,
    String? remark,
  }) async {
    // ✅ Prevent bad quantity from being submitted
    // if (quantity < 1) {
    //   print(
    //     '⚠️ Invalid quantity: $quantity for asset $assetId — skipping submission.',
    //   );
    //   return false;

    // }

    // Removed check, allow submitting 0 quantity
    print('📦 Submitting asset: $assetId with quantity: $quantity');

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return false;

    final url = Uri.parse('$_baseUrl/assets-requests');

    final Map<String, dynamic> body = {
      "assets": [assetId],
      "quantities": [quantity],
      "remark": remark ?? '',
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Asset request submitted: AssetID=$assetId, Qty=$quantity');
        return true;
      } else {
        print(
          '❌ Asset request failed: ${response.statusCode} ${response.body}',
        );
        return false;
      }
    } catch (e) {
      print('❌ Exception while submitting asset: $e');
      return false;
    }
  }

  /// ✅ Fetch full attendance history from Laravel API
  Future<List<Map<String, dynamic>>> fetchAttendanceHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.get(
      Uri.parse('https://civilstudyiq.shop/api/attendence/today-records'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List records = data['data'];
      return records.map<Map<String, dynamic>>((record) {
        return {
          'employee': record['employee_name'] ?? '',
          'from_check_in': record['from_check_in'] ?? '',
          'check_in': record['check_in'] ?? '',
          'from_check_out': record['from_check_out'] ?? '',
          'check_out': record['check_out'] ?? '',
          'elapsed_time': record['elapsed_time'] ?? '',
          'remark': record['remark'] ?? '',
          'status': record['status'] ?? '',
        };
      }).toList();
    } else {
      throw Exception('Failed to load attendance history');
    }
  }

  /// ✅ Get employee details by ID [NEW METHOD]
  Future<Map<String, dynamic>> getEmployeeDetails(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) throw Exception('No auth token');

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/employees/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed with status ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching employee details: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> checkAssetAvailability(
    List<Map<String, dynamic>> assets,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) throw Exception('No auth token');

    final url = Uri.parse('$_baseUrl/assets-availability-check');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'assets': assets}),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == 'success' && jsonData['assets'] is List) {
          return List<Map<String, dynamic>>.from(jsonData['assets']);
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        print(
          '❌ Availability check failed: ${response.statusCode} ${response.body}',
        );
        throw Exception('Failed to check asset availability');
      }
    } catch (e) {
      print('❌ Exception in checkAssetAvailability: $e');
      rethrow;
    }
  }

  /// ✅ Submit Asset Return Request
  Future<bool> submitAssetReturn({
    required int assignId,
    required String reason,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return false;

    final url = Uri.parse('$_baseUrl/assets/return');

    final Map<String, dynamic> body = {
      "assign_id": assignId,
      "return_reason": reason,
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Asset return submitted successfully');
        return true;
      } else {
        print('❌ Asset return failed: ${response.statusCode} ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Exception in submitAssetReturn(): $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchAssignedAssetsForReturn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return [];

    final url = Uri.parse('$_baseUrl/assets/return');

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
        if (jsonData['assets'] is List) {
          return List<Map<String, dynamic>>.from(jsonData['assets']);
        }
      } else {
        print('❌ Error fetching assets to return: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Exception in fetchAssignedAssetsForReturn: $e');
    }

    return [];
  }

  /// ✅ Apply Compensatory Leave (POST)
  Future<bool> applyCompensatoryLeave({
    required String date,
    required String reportingSupervisor,
    required String checkIn,
    required String checkOut,
    required String duration,
    required String reason,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return false;

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/leave/compensatory/apply',
    );

    final Map<String, dynamic> body = {
      "date": date,
      "reporting_supervisor": reportingSupervisor,
      "check_in": checkIn,
      "check_out": checkOut,
      "duration": duration,
      "reason": reason,
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('❌ Error applying compensatory leave: $e');
      return false;
    }
  }

  /// ✅ Fetch All Compensatory Leaves (GET)
  Future<List<Map<String, dynamic>>> fetchCompensatoryLeaves() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return [];

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/leave/compensatory/list',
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
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == 'success' && jsonData['data'] is List) {
          return List<Map<String, dynamic>>.from(jsonData['data']);
        }
      }
    } catch (e) {
      print('❌ Error fetching compensatory leaves: $e');
    }

    return [];
  }

  /// ✅ Auto-Fetch Data for Selected Date (Check-In, Check-Out, Duration, Supervisor)
  Future<Map<String, dynamic>?> fetchCompensatoryLeaveData(String date) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return null;

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/leave/compensatory/fetch-data',
    );

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'date': date}),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == 'success' && jsonData['data'] != null) {
          return Map<String, dynamic>.from(jsonData['data']);
        }
      } else {
        print('❌ Failed to fetch auto-fill data: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error in fetchCompensatoryLeaveData(): $e');
    }

    return null;
  }

  /// ✅ Fetch Compensatory Leave Requests for Approval (GET)
  Future<List<Map<String, dynamic>>> fetchCompensatoryLeaveRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return [];

    final url = Uri.parse('$_baseUrl/get-compensatory-leave-requests');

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
        if (jsonData['data'] is List) {
          return List<Map<String, dynamic>>.from(jsonData['data']);
        }
      } else {
        print('❌ Failed to fetch leave requests: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Exception in fetchCompensatoryLeaveRequests: $e');
    }

    return [];
  }

  /// ✅ Update Compensatory Leave Status (Approve/Reject)
  Future<bool> updateCompensatoryLeaveStatus({
    required int leaveId,
    required String status, // 'Approved' or 'Rejected'
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return false;

    final url = Uri.parse('$_baseUrl/update-compensatory-leave-status');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'id': leaveId, 'status': status}),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print('❌ Failed to update leave status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Exception in updateCompensatoryLeaveStatus: $e');
      return false;
    }
  }

  Future<List<EmployeeAssetRequest>> fetchEmployeeAssetRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return [];

    final url = Uri.parse('$_baseUrl/employee-asset-requests');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = json.decode(response.body);

        if (jsonBody['success'] == true && jsonBody['data'] is List) {
          return (jsonBody['data'] as List)
              .map((item) => EmployeeAssetRequest.fromJson(item))
              .toList();
        } else {
          print('⚠️ Invalid response format: $jsonBody');
        }
      } else {
        print('❌ Failed to fetch asset requests: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error in fetchEmployeeAssetRequests(): $e');
    }

    return [];
  }

  Future<http.Response> postAuth(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception('No token found');
    }

    final url = Uri.parse('$_baseUrl$endpoint');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(body),
    );

    return response;
  }

  Future<bool> approveAssetRequest(int requestId) async {
    final response = await postAuth('/asset-request/action/$requestId', {
      'status': 'approved',
    });
    return response.statusCode == 200;
  }

  Future<bool> rejectAssetRequest(int requestId) async {
    final response = await postAuth('/asset-request/action/$requestId', {
      'status': 'decline',
    });
    return response.statusCode == 200;
  }

  Future<bool> updateAssetRequest(
    int requestId,
    List<Map<String, dynamic>> assets,
    String remark,
  ) async {
    final formattedAssets = assets.map((asset) {
      return {
        'asset_type_ids': asset['asset_type_ids'], // ✅ MUST be this key
        'quantity': asset['quantity'] is int
            ? asset['quantity']
            : int.tryParse(asset['quantity'].toString()) ?? 0,
      };
    }).toList();

    final body = {'assets': formattedAssets, 'remark': remark};

    print('🚀 Sending update payload: ${jsonEncode(body)}');

    final response = await postAuth('/asset-request/edit/$requestId', body);

    print('📡 Status Code: ${response.statusCode}');
    print('📨 Response: ${response.body}');

    return response.statusCode == 200;
  }

  /// ✅ Fetch role-based sidebar menu from Laravel API
  Future<List<MenuItem>> fetchSidebarMenu() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) throw Exception('Auth token missing');

    final url = Uri.parse('https://civilstudyiq.shop/api/sidebar');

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
        final List<dynamic> menuData = jsonData['menu'];
        return menuData.map((item) => MenuItem.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load sidebar: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching sidebar: $e');
      return [];
    }
  }

  /// ✅ Fetch sidebar menu from alternate endpoint
  static Future<List<MenuItem>> fetchMenuItems(String token) async {
    final url = Uri.parse(
      'https://civilstudyiq.shop/api/sidebar',
    ); // 👈 actual endpoint

    try {
      print('📡 Hitting menu API...');
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('📥 Response status: ${response.statusCode}');
      print('📦 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final menuList = (data['menu'] as List)
            .map((item) => MenuItem.fromJson(item))
            .toList();
        return menuList;
      } else {
        throw Exception('Failed to load sidebar menu');
      }
    } catch (e) {
      print('❌ Error in API call: $e');
      throw Exception('Failed to load sidebar menu');
    }
  }

  /// ✅ Fetch modified asset request data by request ID
  Future<List<Map<String, dynamic>>> fetchModifiedAssets(int requestId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return [];

    final url = Uri.parse('$_baseUrl/asset-request/$requestId/modifications');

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

        if (jsonData['status'] == 'success' && jsonData['data'] is List) {
          return List<Map<String, dynamic>>.from(jsonData['data']);
        }
      } else {
        print('❌ Failed to fetch modified assets: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Exception in fetchModifiedAssets(): $e');
    }

    return [];
  }

  Future<List<dynamic>> fetchAssignedAssets(int requestId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) throw Exception('Auth token is missing');

      final url = Uri.parse(
        'https://civilstudyiq.shop/api/assigned-assets/$requestId',
      );

      print('📡 GET: $url');

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('🔢 Status Code: ${response.statusCode}');
      print('📨 Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return jsonData['data'];
      } else {
        throw Exception(
          '❌ Failed to load assigned assets: ${response.statusCode}',
        );
      }
    } catch (e, stacktrace) {
      print('🛑 Exception in fetchAssignedAssets: $e');
      print('🧵 Stacktrace: $stacktrace');
      return [];
    }
  }

  Future<Map<String, dynamic>> fetchRequestSummary(int requestId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) throw Exception('No auth token');

    final url = Uri.parse('$_baseUrl/get-request-summary/$requestId');

    print('➡️ Hitting API: $url');
    print('➡️ Using token: $token');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
          'Failed to fetch request summary: ${response.statusCode}\n${response.body}',
        );
      }
    } catch (e) {
      print('❌ Error in fetchRequestSummary(): $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> fetchAssetIdsByType(int typeId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return [];

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/get-asset-ids-by-type/$typeId',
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
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        }
      } else {
        print('❌ Failed to fetch asset IDs: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Exception in fetchAssetIdsByType(): $e');
    }

    return [];
  }

  Future<bool> submitAssetAssignment({
    required int requestId,
    required int employeeId,
    required String remarks,
    required List<Map<String, dynamic>> assets,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final employeeId = prefs.getInt('employee_id');

    final token = prefs.getString('token');

    if (token == null) {
      print('❌ No auth token found.');
      return false;
    }

    final url = Uri.parse('$_baseUrl/assign-asset/$requestId');

    // ✅ Separate formattedAssets
    final formattedAssets = assets.map((asset) {
      return {
        'asset_type_id': asset['asset_type_id'],
        'asset_id': asset['asset_id'],
      };
    }).toList();

    // ✅ Debug prints
    print('📌 employeeId: $employeeId');
    print('📌 Formatted assets: $formattedAssets');

    final body = {
      'request_id': requestId,
      'employee_id': employeeId,
      'remarks': remarks,
      'assets': formattedAssets,
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      print('📡 Asset Assignment Status: ${response.statusCode}');
      print('📨 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return true;
      } else {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded.containsKey('messages')) {
          print('⚠️ Validation Errors: ${decoded['messages']}');
        }
        return false;
      }
    } catch (e) {
      print('❌ Exception in submitAssetAssignment: $e');
      return false;
    }
  }

  Future<List<AssetType>> fetchAssetTypes() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) throw Exception('No auth token found');

    final url = Uri.parse('https://civilstudyiq.shop/api/asset-types');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('📡 GET /asset-types → ${response.statusCode}');
      print('📨 Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> assetList = data['data'];

        return assetList.map((json) => AssetType.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch asset types: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Exception in fetchAssetTypes(): $e');
      return [];
    }
  }

  Future<bool> editAssetType({
    required int id,
    required String name,
    required String status, // 'Y' or 'N'
    required int categoryId,
    required String prefix,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) return false;

    final url = Uri.parse('https://civilstudyiq.shop/api/asset-types/$id/edit');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: {
          'name': name,
          'status': status,
          'category': categoryId.toString(),
          'prefix': prefix,
        },
      );

      print('📤 Sending Edit Asset Type Request:');
      print('➡️ URL: $url');
      print(
        '➡️ Body: name=$name, status=$status, category=$categoryId, prefix=$prefix',
      );
      print('⬅️ Status Code: ${response.statusCode}');
      print('⬅️ Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print('❌ Exception in editAssetType(): $e');
      return false;
    }
  }

  Future<bool> deleteAssetType(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ No token found');
      return false;
    }

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/asset-types/$id/delete',
    );

    try {
      final response = await http.delete(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('📡 DELETE /asset-types/$id/delete → ${response.statusCode}');
      print('📨 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return true;
      } else {
        print('❌ Failed to delete asset type');
        return false;
      }
    } catch (e) {
      print('❌ Exception in deleteAssetType(): $e');
      return false;
    }
  }

  Future<bool> addAssetType({
    required String name,
    required String prefix,
    required int category,
    required String status,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ No token found');
      return false;
    }

    final url = Uri.parse('https://civilstudyiq.shop/api/asset-types/store');

    final body = jsonEncode({
      'name': name,
      'prefix': prefix,
      'category': category,
      'status': status,
    });

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      );

      print('📤 POST /asset-types/store');
      print('➡️ Body: $body');
      print('⬅️ Status Code: ${response.statusCode}');
      print('⬅️ Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return true;
      } else {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded.containsKey('errors')) {
          print('⚠️ Validation Errors: ${decoded['errors']}');
        }
        return false;
      }
    } catch (e) {
      print('❌ Exception in addAssetType(): $e');
      return false;
    }
  }

  static Future<List<AssetCategory>> fetchAssetCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ No token found');
      return [];
    }

    final url = Uri.parse('https://civilstudyiq.shop/api/asset-categories');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('📡 GET /asset-categories → ${response.statusCode}');
      print('📨 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final List<dynamic> data = jsonData['data'];

        return data.map((item) => AssetCategory.fromJson(item)).toList();
      } else {
        print('❌ Failed to fetch categories');
        return [];
      }
    } catch (e) {
      print('❌ Exception in fetchAssetCategories(): $e');
      return [];
    }
  }

  Future<bool> addAssetCategory({
    required String name,
    required String status,
    required double depreciationRate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ No token found');
      return false;
    }

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/asset-categories/store',
    );

    final body = jsonEncode({
      'name': name,
      'status': status,
      'depreciation_rate': depreciationRate,
    });

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      );

      print('📤 POST /asset-categories/store');
      print('➡️ Body: $body');
      print('⬅️ Status Code: ${response.statusCode}');
      print('⬅️ Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return true;
      } else {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded.containsKey('errors')) {
          print('⚠️ Validation Errors: ${decoded['errors']}');
        }
        return false;
      }
    } catch (e) {
      print('❌ Exception in addAssetCategory(): $e');
      return false;
    }
  }

  Future<bool> editAssetCategory({
    required int id,
    required String name,
    required String status,
    double? depreciationRate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ No token found');
      return false;
    }

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/asset-categories/$id/edit',
    );

    final Map<String, dynamic> body = {'name': name, 'status': status};

    if (depreciationRate != null) {
      body['depreciation_rate'] = depreciationRate;
    }

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      print('📤 POST /asset-categories/$id/edit');
      print('➡️ Body: $body');
      print('⬅️ Status Code: ${response.statusCode}');
      print('⬅️ Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return true;
      } else {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded.containsKey('errors')) {
          print('⚠️ Validation Errors: ${decoded['errors']}');
        }
        return false;
      }
    } catch (e) {
      print('❌ Exception in editAssetCategory(): $e');
      return false;
    }
  }

  Future<bool> deleteAssetCategory(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ No token found');
      return false;
    }

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/asset-categories/$id/delete',
    );

    try {
      final response = await http.delete(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('📡 DELETE /asset-categories/$id/delete → ${response.statusCode}');
      print('📨 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Asset category deleted successfully.');
        return true;
      } else if (response.statusCode == 404) {
        print('⚠️ Asset category not found.');
        return false;
      } else {
        print('❌ Failed to delete asset category');
        return false;
      }
    } catch (e) {
      print('❌ Exception in deleteAssetCategory(): $e');
      return false;
    }
  }

  Future<List<ReturnAsset>> fetchReturnAssetRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ Token not found');
      return [];
    }

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/return-assets-request',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('📡 GET /return-assets-request → ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true && jsonData['data'] is List) {
          return (jsonData['data'] as List)
              .map((item) => ReturnAsset.fromJson(item))
              .toList();
        } else {
          print('⚠️ Unexpected data format: $jsonData');
          return [];
        }
      } else {
        print('❌ Failed: ${response.statusCode} → ${response.body}');
        return [];
      }
    } catch (e) {
      print('❌ Exception in fetchReturnAssetRequests(): $e');
      return [];
    }
  }

  Future<List<MaintenanceAssetRequest>> fetchMaintenanceAssetRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ Token not found');
      return [];
    }

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/maintenance-assets-request',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('📡 GET /maintenance-assets-request → ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['data'] is List) {
          final list = jsonData['data'] as List;
          return list
              .map((item) => MaintenanceAssetRequest.fromJson(item))
              .toList();
        }
      } else {
        print('❌ Failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Exception in fetchMaintenanceAssetRequests: $e');
    }

    return [];
  }

  Future<bool> submitFinalReturnRequest({
    required int assignId,
    required String condition,
    String? comments,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ No token found');
      return false;
    }

    final url = Uri.parse('https://civilstudyiq.shop/api/assets/final-return');

    final body = jsonEncode({
      'assign_id': assignId,
      'condition': condition,
      'comments': comments,
    });

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      );

      print('📤 POST /assets/final-return');
      print('➡️ Body: $body');
      print('⬅️ Status Code: ${response.statusCode}');
      print('⬅️ Response Body: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 && decoded['status'] == 'success') {
        print('✅ Final return request submitted successfully');
        return true;
      } else {
        print('⚠️ Failed to submit return: ${decoded['message']}');
        return false;
      }
    } catch (e) {
      print('❌ Exception in submitFinalReturnRequest: $e');
      return false;
    }
  }

  Future<List<DisposalRequest>> fetchDisposalRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ Token not found');
      return [];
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

      print('📡 GET /disposal/requests → ${response.statusCode}');
      print('📨 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['data'] is List) {
          return (jsonData['data'] as List)
              .map((item) => DisposalRequest.fromJson(item))
              .toList();
        }
      } else {
        print('❌ Failed to fetch disposal requests: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Exception in fetchDisposalRequests(): $e');
    }

    return [];
  }

  Future<List<Map<String, dynamic>>> fetchAssetIdsByModelId(int modelId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ No auth token found.');
      return [];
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

      print('📡 POST /asset/prefix-ids → ${response.statusCode}');
      print('📨 Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true && data['asset_ids'] is List) {
          return List<Map<String, dynamic>>.from(data['asset_ids']);
        }
      } else {
        print('❌ Failed to fetch asset IDs: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Exception in fetchAssetIdsByModelId(): $e');
    }

    return [];
  }

  // Submit Disposal Request with supporting document
  static Future<Map<String, dynamic>> submitDisposalRequest({
    required String assetId,
    required String assetName,
    required String conditionBeforeDisposal,
    required String reasonForDisposal,
    required String remarks,
    required http.MultipartFile? supportingDocument,
    // nullable File
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ No token found');
      return {'status': 'error', 'message': 'Token not found.'};
    }

    // Corrected URL
    final url = Uri.parse('https://civilstudyiq.shop/api/disposal-request');

    try {
      var request = http.MultipartRequest('POST', url);
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      // Add all fields
      request.fields['asset_id'] = assetId;
      request.fields['asset_name'] = assetName;
      request.fields['condition_before_disposal'] = conditionBeforeDisposal;
      request.fields['reason_for_disposal'] = reasonForDisposal;
      request.fields['remarks'] = remarks;

      // Add supporting document if available
      if (supportingDocument != null) {
        request.files.add(supportingDocument);
      }

      print('Headers: ${request.headers}');
      print('Fields: ${request.fields}');
      print('Files: ${request.files}');

      final response = await request.send();

      final responseBody = await response.stream.bytesToString();
      print('📡 Response Status: ${response.statusCode}');
      print('📨 Response Body: $responseBody');

      if (response.statusCode == 200) {
        final responseData = json.decode(responseBody);
        return {
          'status': 'success',
          'message': 'Disposal request submitted successfully.',
          'data': responseData['data'],
        };
      } else {
        final decoded = jsonDecode(responseBody);
        if (decoded is Map && decoded.containsKey('errors')) {
          print('⚠️ Validation Errors: ${decoded['errors']}');
        }
        return {
          'status': 'error',
          'message': 'Failed to submit disposal request.',
          'errors': decoded,
        };
      }
    } catch (e) {
      print('❌ Exception in submitDisposalRequest: $e');
      return {
        'status': 'error',
        'message': 'An error occurred. Please try again later.',
      };
    }
  }

  Future<Map<String, dynamic>> submitFinalDisposalRequest({
    required String inventoryId,
    required String assetId,
    required String assetName,
    required String disposalDate,
    required String disposalMethod,
    required String recipientName,
    required String recipientContact,
    required double amountReceived,
    required String modeOfTransfer,
    dynamic supportingDocument, // Support file as base64 or file path
    String? finalRemarks,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ No token found');
      return {'status': 'error', 'message': 'Token not found.'};
    }

    final url = Uri.parse(
      'https://civilstudyiq.shop/api/asset/final-disposal/$inventoryId',
    );

    try {
      var request = http.MultipartRequest('POST', url);
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      // Add all fields
      request.fields['asset_id'] = assetId;
      request.fields['asset_name'] = assetName;
      request.fields['disposal_date'] = disposalDate;
      request.fields['disposal_method'] = disposalMethod;
      request.fields['recipient_name'] = recipientName;
      request.fields['recipient_contact'] = recipientContact;
      request.fields['amount_received'] = amountReceived.toString();
      request.fields['mode_of_transfer'] = modeOfTransfer;
      if (finalRemarks != null) {
        request.fields['final_remarks'] = finalRemarks;
      }

      // Add supporting document if available
      if (supportingDocument != null) {
        if (supportingDocument is String) {
          // Agar yeh Base64 string hai (web ke liye)
          if (supportingDocument.startsWith('data:')) {
            final fileBytes = base64Decode(supportingDocument.split(',').last);

            // File size check (2MB se zyada nahi hona chahiye)
            if (fileBytes.length > 2 * 1024 * 1024) {
              return {'status': 'error', 'message': 'File size exceeds 2MB.'};
            }

            request.files.add(
              http.MultipartFile.fromBytes(
                'supporting_documents',
                fileBytes,
                filename:
                    'supporting_document.pdf', // Update file name as needed
                contentType: MediaType(
                  'application',
                  'pdf',
                ), // Adjust based on file type
              ),
            );
          }
        } else if (supportingDocument is String) {
          // Agar yeh file path hai (mobile ke liye)
          final file = File(supportingDocument);
          final fileBytes = await file.readAsBytes();

          // File size check (2MB se zyada nahi hona chahiye)
          if (fileBytes.length > 2 * 1024 * 1024) {
            return {'status': 'error', 'message': 'File size exceeds 2MB.'};
          }

          request.files.add(
            http.MultipartFile.fromBytes(
              'supporting_documents',
              fileBytes,
              filename: basename(
                supportingDocument,
              ), // Dynamically use file name
              contentType: MediaType(
                'application',
                'pdf',
              ), // Adjust based on file type
            ),
          );
        }
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print('📡 Response Status: ${response.statusCode}');
      print('📨 Response Body: $responseBody');

      if (response.statusCode == 200) {
        final responseData = json.decode(responseBody);
        return {
          'status': 'success',
          'message': 'Final disposal request submitted successfully.',
          'data': responseData['data'],
        };
      } else {
        final decoded = jsonDecode(responseBody);
        if (decoded is Map && decoded.containsKey('errors')) {
          print('⚠️ Validation Errors: ${decoded['errors']}');
        }
        return {
          'status': 'error',
          'message': 'Failed to submit final disposal request.',
          'errors': decoded,
        };
      }
    } catch (e) {
      print('❌ Exception in submitFinalDisposalRequest: $e');
      return {
        'status': 'error',
        'message': 'An error occurred. Please try again later.',
      };
    }
  }

  // ApiService class ke andar yeh method add karo:
  Future<List<FinalDisposal>> fetchFinalDisposals() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      print('❌ Token not found');
      return [];
    }

    final url = Uri.parse('https://civilstudyiq.shop/api/final-disposals');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('📡 GET /final-disposals → ${response.statusCode}');
      // Optional: debug body
      // print('📨 Response: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        // Is endpoint me "status": "success" (string) aa raha hai
        final ok =
            (decoded['status'] == 'success') || (decoded['success'] == true);

        if (ok && decoded['data'] is List) {
          final list = (decoded['data'] as List)
              .map((e) => FinalDisposal.fromJson(e as Map<String, dynamic>))
              .toList();
          return list;
        } else {
          print('⚠️ Unexpected data format: $decoded');
          return [];
        }
      } else {
        print('❌ Failed: ${response.statusCode} → ${response.body}');
        return [];
      }
    } catch (e) {
      print('❌ Exception in fetchFinalDisposals(): $e');
      return [];
    }
  }
}
