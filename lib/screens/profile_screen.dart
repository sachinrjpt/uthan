import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Profile Page',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const ProfileScreen(),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int? _expandedTileIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            // Handle back button press
          },
        ),
        title: Text(
          'Your Information',
          style: GoogleFonts.inter(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {
              // Handle more options
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: 16),
            _buildInfoCard(
              title: 'Basic Information',
              children: [
                _buildInfoRow(Icons.email, 'Email', 'user@example.com'),
                _buildInfoRow(Icons.phone, 'Phone', '+91 9876543210'),
                _buildInfoRow(Icons.contact_phone, 'Emergency Contact', 'N/A'),
                _buildInfoRow(Icons.location_on, 'Country', 'India'),
                _buildInfoRow(Icons.location_city, 'State', 'Uttar Pradesh'),
                _buildInfoRow(Icons.location_on, 'District', 'Ghaziabad'),
                _buildInfoRow(Icons.location_on, 'Zip Code', '201001'),
                _buildInfoRow(
                  Icons.access_time,
                  'Attendance Time',
                  'Field offices(10:00 - 18:00)',
                ),
                _buildInfoRow(Icons.badge, 'Employee Type', 'Permanent'),
              ],
            ),
            const SizedBox(height: 16),
            _buildCollapsibleInfoCard(
              title: 'Bank Information',
              children: [
                _buildInfoRow(null, 'Bank Name', 'State Bank of India'),
                _buildInfoRow(null, 'Bank Account No', 'XXXXXXXXXXXXXX'),
                _buildInfoRow(null, 'IFSC Code', 'SBIN0000123'),
                _buildInfoRow(null, 'Branch', 'Main Branch'),
                _buildInfoRow(null, 'Account Holder\'s Name', 'Ummeay Aiman'),
                _buildInfoRow(null, 'Type of Account', 'Savings'),
              ],
              index: 0,
            ),
            const SizedBox(height: 16),
            _buildCollapsibleInfoCard(
              title: 'Salary Information',
              children: [
                _buildInfoRow(null, 'Salary Type', 'N/A'),
                _buildInfoRow(null, 'Probation Start Date', 'N/A'),
                _buildInfoRow(null, 'Probation End Date', 'N/A'),
                _buildInfoRow(null, 'Start Date', '23-07-2025'),
                _buildInfoRow(null, 'End Date', 'N/A'),
                _buildInfoRow(null, 'Monthly Consultancy (INR)', 'N/A'),
                _buildInfoRow(null, 'Increment (INR)', 'N/A'),
                _buildInfoRow(null, 'Staff Loan Installment', 'N/A'),
              ],
              index: 1,
            ),
            const SizedBox(height: 16),
            _buildCollapsibleInfoCard(
              title: 'Positional Information',
              children: [
                _buildInfoRow(null, 'Portfolio', 'N/A'),
                _buildInfoRow(null, 'Designation', 'HR Associate'),
                _buildInfoRow(null, 'Project Affiliation', 'EG'),
                _buildInfoRow(null, 'Hire Date', '23-07-2025'),
                _buildInfoRow(null, 'Joining Date', '23-07-2025'),
                _buildInfoRow(null, 'Exit Date', 'N/A'),
                _buildInfoRow(null, 'Tenure of Work (Days)', '0 Days'),
                _buildInfoRow(null, 'Leaving Reason', 'N/A'),
                _buildInfoRow(null, 'Voluntary Leaving', 'N/A'),
                _buildInfoRow(null, 'Primary Supervisor', 'Monal'),
                _buildInfoRow(null, 'Branch', 'Gujrat'),
                _buildInfoRow(null, 'Secondary Supervisor', 'Monal KKKK'),
                _buildInfoRow(null, 'HR', 'N/A'),
              ],
              index: 2,
            ),
            const SizedBox(height: 16),
            _buildCollapsibleInfoCard(
              title: 'Personal Information',
              children: [
                _buildInfoRow(
                  null,
                  'Do you have a personal mediclaim policy?',
                  'Yes',
                ),
                _buildInfoRow(null, 'Next of Kin', 'N/A'),
                _buildInfoRow(null, 'No. of Adult Dependants', 'N/A'),
                _buildInfoRow(null, 'No. of Minor Dependants', 'N/A'),
                _buildInfoRow(null, 'Highest Education Qualification', 'N/A'),
                _buildInfoRow(null, 'Major Subject', 'N/A'),
              ],
              index: 3,
            ),
            const SizedBox(height: 16),
            _buildCollapsibleInfoCard(
              title: 'Biographical Information',
              children: [
                _buildInfoRow(null, 'Date of Birth', 'N/A'),
                _buildInfoRow(null, 'Gender', 'Female'),
                _buildInfoRow(null, 'Marital Status', 'Single'),
                _buildInfoRow(null, 'Social Category', 'N/A'),
                _buildInfoRow(null, 'Name (as per PAN Card)', 'N/A'),
                _buildInfoRow(null, 'PAN Card No.', 'N/A'),
                _buildInfoRow(null, 'Name (as per Aadhar Card)', 'N/A'),
                _buildInfoRow(null, 'Aadhar Card No.', 'N/A'),
                _buildInfoRow(null, 'Permanent Address', 'N/A'),
                _buildInfoRow(null, 'Current Address', 'N/A'),
                _buildInfoRow(null, 'Address proof', 'N/A'),
                _buildInfoRow(null, 'Blood Group', 'N/A'),
                _buildInfoRow(null, 'Religion', 'N/A'),
                _buildInfoRow(null, 'Work Permit', 'Yes'),
              ],
              index: 4,
            ),
            const SizedBox(height: 16),
            _buildCollapsibleInfoCard(
              title: 'Emergency Contact',
              children: [
                _buildInfoRow(null, 'Emergency Contact Person', 'N/A'),
                _buildInfoRow(null, 'Emergency Contact Relationship', 'N/A'),
                _buildInfoRow(null, 'Emergency Contact', 'N/A'),
              ],
              index: 5,
            ),
            const SizedBox(height: 16),
            _buildCollapsibleInfoCard(
              title: 'Accident Policy',
              children: [
                _buildInfoRow(null, 'Accident Policy', '', isHeader: true),
                _buildInfoRow(null, 'Policy No.', 'N/A'),
                _buildInfoRow(null, 'Policy Name', 'N/A'),
                _buildInfoRow(null, 'Cover Note No.', 'N/A'),
                _buildInfoRow(null, 'Cover Note Date', 'N/A'),
                _buildInfoRow(null, 'Insured\'s Code', 'N/A'),
                _buildInfoRow(null, 'Insured\'s Name', 'N/A'),
                _buildInfoRow(null, 'Insured\'s Address', 'N/A'),
                _buildInfoRow(null, 'Issue Office Name', 'N/A'),
                _buildInfoRow(null, 'Issue Office Address', 'N/A'),
                _buildInfoRow(null, 'Issue Office Code', 'N/A'),
                _buildInfoRow(null, 'Accident Policy', '', isHeader: true),
                _buildInfoRow(null, 'Dev Office Code', 'N/A'),
                _buildInfoRow(null, 'Agent/Broker\'s Name', 'N/A'),
                _buildInfoRow(null, 'Agent/Broker\'s Mobile Number', 'N/A'),
                _buildInfoRow(null, 'Agent/Broker\'s Address', 'N/A'),
                _buildInfoRow(null, 'Agent/Broker\'s Email ID', 'N/A'),
                _buildInfoRow(null, 'Policy Start Date', 'N/A'),
                _buildInfoRow(null, 'Policy End Date', 'N/A'),
                _buildInfoRow(null, 'Sum Insured', 'N/A'),
                _buildInfoRow(null, 'Additional Covers', 'N/A'),
                _buildInfoRow(null, 'Gross Premium', 'N/A'),
                _buildInfoRow(null, 'Co-Insurance Details', 'N/A'),
                _buildInfoRow(
                  null,
                  'Details of Insured Persons',
                  '',
                  isHeader: true,
                ),
                _buildInfoRow(null, 'Name', 'N/A'),
                _buildInfoRow(null, 'Relationship with Insured', 'N/A'),
                _buildInfoRow(null, 'Age', 'N/A'),
                _buildInfoRow(null, 'Sex', 'Male'),
                _buildInfoRow(null, 'Section', 'N/A'),
                _buildInfoRow(null, 'Sum Insured', 'N/A'),
                _buildInfoRow(null, 'Additional Covers', 'N/A'),
                _buildInfoRow(
                  null,
                  'Additional Details of Insured Persons',
                  '',
                  isHeader: true,
                ),
                _buildInfoRow(null, 'Name', 'N/A'),
                _buildInfoRow(null, 'Occupation', 'N/A'),
                _buildInfoRow(null, 'Pre-existing Disabilities', 'N/A'),
                _buildInfoRow(null, 'Risk Group', 'N/A'),
                _buildInfoRow(null, 'Assignee Name', 'N/A'),
                _buildInfoRow(null, 'Share (%)', 'N/A'),
                _buildInfoRow(null, 'Assignee Relationship', 'N/A'),
              ],
              index: 6,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          height: 150,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            image: DecorationImage(
              image: NetworkImage(
                'https://placehold.co/600x150/FFA500/FFFFFF?text=Background',
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 100.0),
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 2,
                          blurRadius: 7,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      image: const DecorationImage(
                        image: NetworkImage(
                          'https://placehold.co/90x90/CCCCCC/FFFFFF?text=User',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'ummeay aiman',
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(Icons.verified, color: Colors.green[400], size: 20),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.business_center,
                          size: 16,
                          color: Colors.grey[700],
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'HR Associate',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildDetailColumn(Icons.badge, 'Employee ID', '000017'),
                      _buildDetailColumn(
                        Icons.calendar_today,
                        'Date of Join',
                        '08-05-2025',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailColumn(IconData icon, String label, String value) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.grey[600], size: 20),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const Divider(height: 20, thickness: 1, color: Colors.grey),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildCollapsibleInfoCard({
    required String title,
    required List<Widget> children,
    required int index,
  }) {
    final bool isExpanded = _expandedTileIndex == index;

    return StatefulBuilder(
      builder: (context, setInnerState) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: ExpansionTile(
            key: Key('tile_$index-${isExpanded.toString()}'),
            title: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            childrenPadding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            initiallyExpanded: isExpanded,
            onExpansionChanged: (expanded) {
              setState(() {
                _expandedTileIndex = expanded ? index : null;
              });
            },
            children: children,
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(
    IconData? icon,
    String label,
    String value, {
    bool isHeader = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.grey[600], size: 20),
            const SizedBox(width: 10),
          ] else if (!isHeader) ...[
            const SizedBox(width: 30),
          ],
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: isHeader ? Colors.green[700] : Colors.grey[700],
                fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value.isEmpty ? 'N/A' : value,
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: isHeader ? Colors.green[700] : Colors.black87,
                fontWeight: isHeader ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownInfoRow(
    IconData? icon,
    String label,
    List<String> options,
    String? selectedValue,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.grey[600], size: 20),
            const SizedBox(width: 10),
          ] else ...[
            const SizedBox(width: 30),
          ],
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: GoogleFonts.inter(fontSize: 16, color: Colors.grey[700]),
            ),
          ),
          Expanded(
            flex: 3,
            child: DropdownButtonFormField<String>(
              value: selectedValue,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 0,
                  vertical: 0,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              hint: Text(
                'Select',
                textAlign: TextAlign.right,
                style: GoogleFonts.inter(),
              ),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.black54),
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
              alignment: Alignment.centerRight,
              isExpanded: true,
              items: options.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value, style: GoogleFonts.inter()),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
