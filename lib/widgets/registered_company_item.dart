import 'package:flutter/material.dart';
import 'package:utthan_login/utils/app_colors.dart'; // ✅ Updated import

class RegisteredCompanyItem extends StatelessWidget {
  final String companyIconText;
  final String companyName;
  final String planType;
  final String usersCount;
  final String website;

  const RegisteredCompanyItem({
    super.key,
    required this.companyIconText,
    required this.companyName,
    required this.planType,
    required this.usersCount,
    required this.website,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar circle with letter
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.customGray200,
              borderRadius: BorderRadius.circular(20.0),
            ),
            child: Center(
              child: Text(
                companyIconText,
                style: const TextStyle(
                  color: AppColors.darkGray,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Company info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  companyName,
                  style: const TextStyle(
                    color: AppColors.darkGray,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  planType,
                  style: const TextStyle(
                    color: AppColors.mediumGray,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$usersCount Users',
                  style: const TextStyle(
                    color: AppColors.mediumGray,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  website,
                  style: const TextStyle(
                    color: AppColors.mediumGray,
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
