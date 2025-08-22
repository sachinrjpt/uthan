// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:utthan_login/screens/my_assets_page.dart'; // ✅ NEW: Import your MyAssetsPage
import 'package:utthan_login/screens/punch_in_out_screen.dart';
import 'package:utthan_login/screens/attendance_verify_screen.dart';
import 'package:utthan_login/utils/app_colors.dart';
import 'package:utthan_login/widgets/header_widget.dart'; // Your custom AppBar widget
import 'package:utthan_login/widgets/welcome_card.dart';
import 'package:utthan_login/widgets/summary_card.dart';
import 'package:utthan_login/widgets/companies_chart_card.dart';
import 'package:utthan_login/widgets/revenue_chart_card.dart';
import 'package:utthan_login/widgets/top_plans_chart_card.dart';
import 'package:utthan_login/widgets/transaction_item.dart';
import 'package:utthan_login/widgets/registered_company_item.dart';
import 'package:utthan_login/widgets/expired_plan_item.dart';
import 'package:utthan_login/screens/holiday_calendar_screen.dart';
import 'package:utthan_login/screens/compensatory_leaves_screen.dart';
import 'package:utthan_login/screens/pending_leaves_screen.dart';
import 'package:utthan_login/screens/assets_return_page.dart'; // ✅ Add this line
import 'package:utthan_login/screens/employee_asset_request_screen.dart';
import '../services/api_service.dart';
import '../models/menu_item.dart';
import '../widgets/sidebar_drawer.dart';
import 'package:utthan_login/screens/asset_type_screen.dart';
import 'package:utthan_login/screens/assets_return_maintainance_screen.dart';
import 'package:utthan_login/screens/initiate_disposal_screen.dart'; // adjust path
import 'package:utthan_login/screens/finalized_by_admin_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // State to manage the current page title displayed in the AppBar (if HeaderWidget allows)
  // and for highlighting the selected item in the drawer.
  String _currentPageTitle = 'Dashboard';

  // State to manage the actual widget displayed in the body of the Scaffold.
  late Widget _currentBodyWidget;

  @override
  void initState() {
    super.initState();
    // Initialize the body with your Dashboard content
    _currentBodyWidget = const _DashboardContent();
  }

  // Helper function to navigate to a new page and update the UI
  void _navigateToPage(Widget page, String title) {
    Navigator.pop(context); // Close the drawer first
    setState(() {
      _currentPageTitle = title;
      _currentBodyWidget = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGrayBackground,
      // Your custom AppBar widget, assumed to handle its own title or be static
      appBar: const HeaderWidget(),

      // Updated Drawer for left navigation menu
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            // Drawer header with Utthan logo (similar to AppBar)
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.white, // White background for header
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.shade200,
                  ), // Subtle bottom border
                ),
              ),
              child: Center(
                child: Image.asset(
                  'assets/124.png', // Your logo
                  height: 60, // Adjust size as needed for the drawer header
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Text(
                      'Utthan',
                      style: TextStyle(
                        color: AppColors.darkGray,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              ),
            ),
            // Dashboard List Item
            ListTile(
              leading: const FaIcon(
                FontAwesomeIcons.home,
                color: AppColors.darkGray,
              ),
              title: const Text(
                'Dashboard',
                style: TextStyle(
                  color: AppColors.darkGray,
                  fontWeight: FontWeight.w500,
                ),
              ),
              selected:
                  _currentPageTitle ==
                  'Dashboard', // Highlight if currently on dashboard
              selectedTileColor: AppColors.primaryOrange.withOpacity(
                0.1,
              ), // Subtle orange highlight
              onTap: () {
                _navigateToPage(const _DashboardContent(), 'Dashboard');
              },
            ),
            // Attendance Section with dropdown
            ExpansionTile(
              leading: const FaIcon(
                FontAwesomeIcons.clock,
                color: AppColors.darkGray,
              ),
              title: const Text(
                'Attendance',
                style: TextStyle(
                  color: AppColors.darkGray,
                  fontWeight: FontWeight.w500,
                ),
              ),
              initiallyExpanded: _currentPageTitle.contains(
                'Attendance',
              ), // Keep expanded if sub-item is active
              children: <Widget>[
                ListTile(
                  title: const Padding(
                    padding: EdgeInsets.only(left: 20.0), // Indent sub-items
                    child: Text(
                      'Punch (In , Out)',
                      style: TextStyle(color: AppColors.mediumGray),
                    ),
                  ),
                  selected: _currentPageTitle == 'Punch (In , Out)',
                  onTap: () {
                    _navigateToPage(
                      const PunchInOutScreen(),
                      'Punch (In , Out)',
                    );
                  },
                ),
                ListTile(
                  title: const Padding(
                    padding: EdgeInsets.only(left: 20.0),
                    child: Text(
                      'Attendance Verify',
                      style: TextStyle(color: AppColors.mediumGray),
                    ),
                  ),
                  selected: _currentPageTitle == 'Attendance Verify',
                  onTap: () {
                    _navigateToPage(
                      const AttendanceVerifyScreen(),
                      'Attendance Verify',
                    );
                  },
                ),
              ],
            ),
            // Assets Section with dropdown (NEWLY ADDED/MODIFIED)
            ExpansionTile(
              leading: const FaIcon(
                FontAwesomeIcons.thLarge,
                color: AppColors.darkGray,
              ),
              title: const Text(
                'Assets',
                style: TextStyle(
                  color: AppColors.darkGray,
                  fontWeight: FontWeight.w500,
                ),
              ),
              initiallyExpanded: _currentPageTitle.contains('Assets'),
              children: <Widget>[
                ListTile(
                  title: const Padding(
                    padding: EdgeInsets.only(left: 20.0),
                    child: Text(
                      'Assets Request',
                      style: TextStyle(color: AppColors.mediumGray),
                    ),
                  ),
                  selected: _currentPageTitle == 'Assets Request',
                  onTap: () {
                    _navigateToPage(const MyAssetsPage(), 'Assets Request');
                  },
                ),

                ListTile(
                  title: const Padding(
                    padding: EdgeInsets.only(left: 20.0),
                    child: Text(
                      'Assets Return',
                      style: TextStyle(color: AppColors.mediumGray),
                    ),
                  ),
                  selected: _currentPageTitle == 'Assets Return',
                  onTap: () {
                    _navigateToPage(const AssetsReturnPage(), 'Assets Return');
                  },
                ),
              ],
            ),

            // Holidays Section with dropdown
            ExpansionTile(
              leading: const FaIcon(
                FontAwesomeIcons.calendarDay,
                color: AppColors.darkGray,
              ),
              title: const Text(
                'Holidays',
                style: TextStyle(
                  color: AppColors.darkGray,
                  fontWeight: FontWeight.w500,
                ),
              ),
              initiallyExpanded: _currentPageTitle.contains(
                'Holiday',
              ), // Keep expanded if sub-item is active
              children: <Widget>[
                ListTile(
                  title: const Padding(
                    padding: EdgeInsets.only(left: 20.0),
                    child: Text(
                      'Holiday Calendar',
                      style: TextStyle(color: AppColors.mediumGray),
                    ),
                  ),
                  selected: _currentPageTitle == 'Holiday Calendar',
                  onTap: () {
                    // Placeholder for Holiday Calendar screen
                    _navigateToPage(
                      const HolidayCalendarScreen(),
                      'Holiday Calendar',
                    );
                  },
                ),
              ],
            ),
            // Leaves Section with dropdown
            ExpansionTile(
              leading: const FaIcon(
                FontAwesomeIcons
                    .planeDeparture, // Using planeDeparture for leaves
                color: AppColors.darkGray,
              ),
              title: const Text(
                'Leaves',
                style: TextStyle(
                  color: AppColors.darkGray,
                  fontWeight: FontWeight.w500,
                ),
              ),
              initiallyExpanded: _currentPageTitle.contains(
                'Leave',
              ), // Keep expanded if sub-item is active
              children: <Widget>[
                ListTile(
                  title: const Padding(
                    padding: EdgeInsets.only(left: 20.0),
                    child: Text(
                      'Compensatory Leave',
                      style: TextStyle(color: AppColors.mediumGray),
                    ),
                  ),
                  selected: _currentPageTitle == 'Compensatory Leave',
                  onTap: () {
                    _navigateToPage(
                      const CompensatoryLeavesScreen(),
                      'Compensatory Leave',
                    );
                  },
                ),
                ListTile(
                  title: const Padding(
                    padding: EdgeInsets.only(left: 20.0),
                    child: Text(
                      'Pending Leaves Request',
                      style: TextStyle(color: AppColors.mediumGray),
                    ),
                  ),
                  selected: _currentPageTitle == 'Pending Leaves Request',
                  onTap: () {
                    _navigateToPage(
                      const PendingLeavesScreen(),
                      'Pending Leaves Request',
                    );
                  },
                ),
              ],
            ),

            // Second Assets Section (for Employee Request)
            // New "Assets" section for Employee Request
            ExpansionTile(
              leading: const FaIcon(
                FontAwesomeIcons.thLarge,
                color: AppColors.darkGray,
              ),
              title: const Text(
                'Assets', // Same label, still allowed
                style: TextStyle(
                  color: AppColors.darkGray,
                  fontWeight: FontWeight.w500,
                ),
              ),
              initiallyExpanded: _currentPageTitle.contains('Employee Request'),
              children: <Widget>[
                ListTile(
                  title: const Padding(
                    padding: EdgeInsets.only(left: 20.0),
                    child: Text(
                      'Employee Request',
                      style: TextStyle(color: AppColors.mediumGray),
                    ),
                  ),
                  selected: _currentPageTitle == 'Employee Request',
                  onTap: () {
                    _navigateToPage(
                      const EmployeeAssetRequestScreen(),
                      'Employee Request',
                    );
                  },
                ),
              ],
            ),

            // You can add more ListTiles or ExpansionTiles here for other sections like "Settings", "Logout", etc.
          ],
        ),
      ),
      // The body of the Scaffold now dynamically displays the selected widget
      body: _currentBodyWidget,
    );
  }
}

// -----------------------------------------------------------------------------
// NEW WIDGET: _DashboardContent - Holds your original HomeScreen body content
// -----------------------------------------------------------------------------
class _DashboardContent extends StatefulWidget {
  const _DashboardContent();

  @override
  State<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<_DashboardContent> {
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDateRange = DateTimeRange(
      start: DateTime(now.year, now.month, 1),
      end: now,
    );
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialDateRange: _selectedDateRange,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: AppColors.primaryOrange,
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryOrange,
              onPrimary: Colors.white,
              onSurface: AppColors.darkGray,
            ),
            dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDateRange) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  String _formatDateRange(DateTimeRange? range) {
    if (range == null) {
      return 'Select Date Range';
    }
    final DateFormat formatter = DateFormat('dd/MM/yyyy');
    final String start = formatter.format(range.start);
    final String end = formatter.format(range.end);
    return '$start - $end';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24.0),
        child: Column(
          children: [
            // Dashboard Header Section
            Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 8.0,
              ),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    spreadRadius: 1,
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dashboard',
                    style: TextStyle(
                      color: AppColors.darkGray,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Access granted via DB relation.',
                    style: TextStyle(color: AppColors.mediumGray, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const FaIcon(
                        FontAwesomeIcons.home,
                        size: 14,
                        color: AppColors.mediumGray,
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Superadmin',
                        style: TextStyle(
                          color: AppColors.mediumGray,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        '/',
                        style: TextStyle(
                          color: AppColors.mediumGray,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Dashboard',
                        style: TextStyle(
                          color: AppColors.darkGray.withOpacity(0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _selectDateRange(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.mediumGray,
                        side: const BorderSide(color: AppColors.borderGray),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: const FaIcon(
                        FontAwesomeIcons.solidCalendarAlt,
                        size: 18,
                      ),
                      label: Text(
                        _formatDateRange(_selectedDateRange),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const WelcomeCard(),
            const SizedBox(height: 16),

            // Summary Section (rest of the dashboard content)
            const SummaryCard(
              icon: FontAwesomeIcons.building,
              value: '150',
              label: 'Total Companies',
              percentage: '+5%',
              percentageColor: AppColors.greenSuccess,
              sparklineData: ' ▂▃▄▅▆▇█',
            ),
            const SizedBox(height: 16),
            const SummaryCard(
              icon: FontAwesomeIcons.desktop,
              value: '4598',
              label: 'Active Companies',
              percentage: '-12%',
              percentageColor: AppColors.redDanger,
              sparklineData: '5,3,7,6,3,10,5',
            ),
            const SizedBox(height: 16),
            const SummaryCard(
              icon: FontAwesomeIcons.users,
              value: '3698',
              label: 'Total Subscribers',
              percentage: '+6%',
              percentageColor: AppColors.greenSuccess,
              sparklineData: '8,10,10,8,8,10,8',
            ),
            const SizedBox(height: 16),
            const SummaryCard(
              icon: FontAwesomeIcons.dollarSign,
              value: '\$89,878,58',
              label: 'Total Earnings',
              percentage: '-16%',
              percentageColor: AppColors.redDanger,
              sparklineData: '5,10,7,5,10,7,5',
            ),
            const SizedBox(height: 24),

            // Companies & Revenue Charts
            const CompaniesChartCard(),
            const SizedBox(height: 16),
            const RevenueChartCard(),
            const SizedBox(height: 16),
            const TopPlansChartCard(),
            const SizedBox(height: 24),

            // Recent Transactions Heading
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Recent Transactions',
                  style: TextStyle(
                    color: AppColors.darkGray,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Transaction Item Container (wrapping the list)
            Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    spreadRadius: 1,
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Column(
                children: [
                  TransactionItem(
                    companyIconText: 'S',
                    companyName: 'Stellar Dynamics',
                    transactionId: '#12457',
                    date: '14 Jan 2025',
                    amount: '+\$245',
                    planType: 'Basic (Monthly)',
                  ),
                  Divider(color: AppColors.borderGray),
                  TransactionItem(
                    companyIconText: 'Q',
                    companyName: 'Quantum Nexus',
                    transactionId: '#65974',
                    date: '14 Jan 2025',
                    amount: '+\$395',
                    planType: 'Enterprise (Yearly)',
                  ),
                  Divider(color: AppColors.borderGray),
                  TransactionItem(
                    companyIconText: 'A',
                    companyName: 'Aurora Technologies',
                    transactionId: '#22457',
                    date: '14 Jan 2025',
                    amount: '+\$145',
                    planType: 'Advanced (Monthly)',
                  ),
                  Divider(color: AppColors.borderGray),
                  TransactionItem(
                    companyIconText: 'T',
                    companyName: 'TerraFusion Energy',
                    transactionId: '#43412',
                    date: '14 Jan 2025',
                    amount: '+\$145',
                    planType: 'Enterprise (Monthly)',
                  ),
                  Divider(color: AppColors.borderGray),
                  TransactionItem(
                    companyIconText: 'E',
                    companyName: 'Epicurean Delights',
                    transactionId: '#43567',
                    date: '14 Jan 2025',
                    amount: '+\$977',
                    planType: 'Premium (Yearly)',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // New Registrations Heading
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Recently Registered',
                  style: TextStyle(
                    color: AppColors.darkGray,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Registered Company Container (wrapping the list)
            Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    spreadRadius: 1,
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Column(
                children: [
                  RegisteredCompanyItem(
                    companyIconText: 'P',
                    companyName: 'Pitch',
                    planType: 'Basic (Monthly)',
                    usersCount: '150',
                    website: 'pitch.example.com',
                  ),
                  Divider(color: AppColors.borderGray),
                  RegisteredCompanyItem(
                    companyIconText: 'I',
                    companyName: 'Initech',
                    planType: 'Enterprise (Yearly)',
                    usersCount: '200',
                    website: 'initech.example.com',
                  ),
                  Divider(color: AppColors.borderGray),
                  RegisteredCompanyItem(
                    companyIconText: 'U',
                    companyName: 'Umbrella Corp',
                    planType: 'Advanced (Monthly)',
                    usersCount: '129',
                    website: 'umbcorp.example.com',
                  ),
                  Divider(color: AppColors.borderGray),
                  RegisteredCompanyItem(
                    companyIconText: 'C',
                    companyName: 'Capital Partners',
                    planType: 'Enterprise (Monthly)',
                    usersCount: '103',
                    website: 'capitalpart.example.com',
                  ),
                  Divider(color: AppColors.borderGray),
                  RegisteredCompanyItem(
                    companyIconText: 'M',
                    companyName: 'Massive Dynamic',
                    planType: 'Premium (Yearly)',
                    usersCount: '108',
                    website: 'msdynamic.example.com',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Expired Plans Heading
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Recent Plan Expired',
                  style: TextStyle(
                    color: AppColors.darkGray,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Expired Plan Container (wrapping the list)
            Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    spreadRadius: 1,
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Dropdown for filtering expired/upcoming plans
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      DropdownButton<String>(
                        value:
                            'Expired', // You might want to manage this with state
                        icon: const FaIcon(
                          FontAwesomeIcons.chevronDown,
                          size: 14,
                          color: AppColors.mediumGray,
                        ),
                        underline: const SizedBox.shrink(),
                        onChanged: (String? newValue) {
                          print('Dropdown changed to: $newValue');
                          // TODO: Implement logic to filter expired/upcoming plans
                        },
                        items: <String>['Expired', 'Upcoming']
                            .map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(
                                  value,
                                  style: const TextStyle(
                                    color: AppColors.mediumGray,
                                    fontSize: 14,
                                  ),
                                ),
                              );
                            })
                            .toList(),
                      ),
                    ],
                  ),
                  const ExpiredPlanItem(
                    companyIconText: 'S',
                    companyName: 'Silicon Corp',
                    expiryDate: '10 Apr 2025',
                    planDetails: 'Basic (Monthly)',
                  ),
                  const Divider(color: AppColors.borderGray),
                  const ExpiredPlanItem(
                    companyIconText: 'H',
                    companyName: 'Hubspot',
                    expiryDate: '12 Jun 2025',
                    planDetails: 'Enterprise (Yearly)',
                  ),
                  const Divider(color: AppColors.borderGray),
                  const ExpiredPlanItem(
                    companyIconText: 'L',
                    companyName: 'Licon Industries',
                    expiryDate: '16 Jun 2025',
                    planDetails: 'Advanced (Monthly)',
                  ),
                  const Divider(color: AppColors.borderGray),
                  const ExpiredPlanItem(
                    companyIconText: 'T',
                    companyName: 'TerraFusion Energy',
                    expiryDate: '12 May 2025',
                    planDetails: 'Enterprise (Monthly)',
                  ),
                  const Divider(color: AppColors.borderGray),
                  const ExpiredPlanItem(
                    companyIconText: 'E',
                    companyName: 'Epicurean Delights',
                    expiryDate: '15 May 2025',
                    planDetails: 'Premium (Yearly)',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Footer Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              color: AppColors.lightGrayBackground,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '2025 © Makemybiz.',
                    style: TextStyle(
                      color: AppColors.mediumGray.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                  RichText(
                    text: TextSpan(
                      text: 'Designed & Developed By ',
                      style: TextStyle(
                        color: AppColors.mediumGray.withOpacity(0.7),
                        fontSize: 12,
                      ),
                      children: const <TextSpan>[
                        TextSpan(
                          text: 'Makemybiz',
                          style: TextStyle(
                            color: AppColors.primaryOrange,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ✅ PASTE THIS AT THE END OF home_screen.dart

class DynamicSidebarHomeScreen extends StatefulWidget {
  final String token;
  const DynamicSidebarHomeScreen({Key? key, required this.token})
    : super(key: key);

  @override
  State<DynamicSidebarHomeScreen> createState() =>
      _DynamicSidebarHomeScreenState();
}

class _DynamicSidebarHomeScreenState extends State<DynamicSidebarHomeScreen> {
  List<MenuItem> sidebarItems = [];

  String _currentPageTitle = 'Dashboard';
  Widget _currentBodyWidget = const _DashboardContent();

  String _getTitleForRoute(String route) {
    switch (route) {
      case '/user/dashboard':
        return 'Dashboard'; // <-- Add this line

      case 'attendence/punch-in-out':
        return 'Punch (In , Out)';
      case 'attendence/attendance_varify':
        return 'Attendance Verify';
      case 'assets/requests':
        return 'Assets Request';
      case 'assets/return':
        return 'Assets Return';
      case '/user/holidays/calendar':
        return 'Holiday Calendar';
      case '/leaves/compensatory_leave':
        return 'Compensatory Leave';
      case '/leaves/pending_request':
        return 'Pending Leaves Request';
      case 'asset/employee-requests':
        return 'Employee Asset Request';
      case 'asset/type':
        return 'Asset Types';
      case 'asset/return_assets_request':
        return 'Assets Return/Maintenance Request';
      case '/user/disposal/initiateddisposal':
        return 'Initiate Disposal';
      case '/user/disposal/final_disposal':
        return 'Final Disposed';

      // add more as needed
      default:
        return 'Page not found';
    }
  }

  Widget _buildPageContent(String route) {
    switch (route) {
      case '/user/dashboard':
        return const _DashboardContent(); // <-- Add this line
      case 'attendence/punch-in-out':
        return const PunchInOutScreen();
      case 'attendence/attendance_varify':
        return const AttendanceVerifyScreen();
      case 'assets/requests':
        return const MyAssetsPage();
      case 'assets/return':
        return const AssetsReturnPage();
      case '/user/holidays/calendar':
        return const HolidayCalendarScreen();
      case '/leaves/compensatory_leave':
        return const CompensatoryLeavesScreen();
      case '/leaves/pending_request':
        return const PendingLeavesScreen();
      case 'asset/employee-requests':
        return const EmployeeAssetRequestScreen();
      case 'asset/type':
        return AssetTypeScreen();
      case 'asset/return_assets_request':
        return const AssetsReturnMaintainanceScreen();
      case '/user/disposal/initiateddisposal':
        return const InitiateDisposalScreen();
      case '/user/disposal/final_disposal':
        return FinalizedByAdminPage(); // <-- आपकी नई screen

      // <- Make sure this page is imported

      // add more as needed
      default:
        return const Center(child: Text("Page not found"));
    }
  }

  @override
  void initState() {
    super.initState();
    loadSidebarMenu();
  }

  Future<void> loadSidebarMenu() async {
    try {
      print("🚀 Calling API to fetch sidebar..."); // ✅ Debug 1
      final items = await ApiService.fetchMenuItems(widget.token);

      print("🎯 Menu received: ${items.length}"); // ✅ Debug 2
      items.forEach((item) {
        print("➡️ ${item.title}   route: ${item.route}");
        item.children.forEach((child) {
          print("   ↪️ ${child.title}   route: ${child.route}");
          child.children.forEach((subChild) {
            print("      ↪️ ${subChild.title}   route: ${subChild.route}");
          });
        });
      });
      // ✅ Debug 3

      setState(() {
        sidebarItems = items;
      });
    } catch (e) {
      print('Failed to load sidebar: $e');
    }
  }

  void _onMenuItemTap(String route) {
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_currentPageTitle)),
      drawer: SidebarDrawer(
        menuItems: sidebarItems,
        onItemTap: (route) {
          Navigator.pop(context);
          setState(() {
            _currentPageTitle = _getTitleForRoute(route);
            _currentBodyWidget = _buildPageContent(route);
          });
        },
      ),
      body: _currentBodyWidget,
    );
  }
}
