import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:utthan_login/utils/app_colors.dart'; // ✅ Corrected import

class CompaniesChartCard extends StatelessWidget {
  const CompaniesChartCard({super.key});

  @override
  Widget build(BuildContext context) {
    final List<double> barHeights = [0.5, 0.7, 0.3, 0.9, 0.6, 0.7, 0.65];
    final List<String> weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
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
          // ✅ Header fixed using Wrap to avoid overflow
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            spacing: 12,
            children: [
              const Text(
                'Companies',
                style: TextStyle(
                  color: AppColors.darkGray,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  debugPrint('This Week button tapped');
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.mediumGray,
                  side: const BorderSide(color: AppColors.borderGray),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                ),
                icon: const FaIcon(FontAwesomeIcons.solidCalendarAlt, size: 14),
                label: const Text('This Week', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ✅ Bar Chart
          SizedBox(
            height: 150,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(weekdays.length, (index) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 16,
                      height: barHeights[index] * 80,
                      decoration: BoxDecoration(
                        color: AppColors.darkGray,
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      weekdays[index],
                      style: const TextStyle(
                        color: AppColors.mediumGray,
                        fontSize: 12,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),

          const SizedBox(height: 16),

          // Footer stats
          const Row(
            children: [
              FaIcon(
                FontAwesomeIcons.caretUp,
                color: AppColors.greenSuccess,
                size: 14,
              ),
              SizedBox(width: 4),
              Text(
                '+6% 5 Companies from last month',
                style: TextStyle(
                  color: AppColors.greenSuccess,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
