import 'package:flutter/material.dart';
import 'package:utthan_login/utils/app_colors.dart'; // ✅ Updated import

class ExpiredPlanItem extends StatelessWidget {
  final String companyIconText;
  final String companyName;
  final String expiryDate;
  final String planDetails;

  const ExpiredPlanItem({
    super.key,
    required this.companyIconText,
    required this.companyName,
    required this.expiryDate,
    required this.planDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Circular company avatar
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
                  'Expired: $expiryDate',
                  style: const TextStyle(
                    color: AppColors.mediumGray,
                    fontSize: 12,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    debugPrint('Send Reminder for $companyName');
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    alignment: Alignment.centerLeft,
                  ),
                  child: const Text(
                    'Send Reminder',
                    style: TextStyle(
                      color: AppColors.bluePrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  planDetails,
                  style: const TextStyle(
                    color: AppColors.mediumGray,
                    fontSize: 12,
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
