import 'package:flutter/material.dart';
import 'package:utthan_login/utils/app_colors.dart'; // ✅ Updated import

class TransactionItem extends StatelessWidget {
  final String companyIconText;
  final String companyName;
  final String transactionId;
  final String date;
  final String amount;
  final String planType;

  const TransactionItem({
    super.key,
    required this.companyIconText,
    required this.companyName,
    required this.transactionId,
    required this.date,
    required this.amount,
    required this.planType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        children: [
          // Avatar circle with icon text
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

          // Company and transaction details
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
                  '$transactionId • $date',
                  style: const TextStyle(
                    color: AppColors.mediumGray,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Amount and plan type
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: const TextStyle(
                  color: AppColors.greenSuccess,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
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
            ],
          ),
        ],
      ),
    );
  }
}
