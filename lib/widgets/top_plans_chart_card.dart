import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:utthan_login/utils/app_colors.dart'; // ✅ Updated import

class PieChartPainter extends CustomPainter {
  final double basicPercentage;
  final double premiumPercentage;
  final double enterprisePercentage;

  PieChartPainter({
    required this.basicPercentage,
    required this.premiumPercentage,
    required this.enterprisePercentage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final basicPaint = Paint()..color = AppColors.redDanger;
    final premiumPaint = Paint()..color = AppColors.amberWarning;
    final enterprisePaint = Paint()..color = AppColors.bluePrimary;

    double startAngle = -math.pi / 2;

    final basicSweep = 2 * math.pi * basicPercentage;
    final premiumSweep = 2 * math.pi * premiumPercentage;
    final enterpriseSweep = 2 * math.pi * enterprisePercentage;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      basicSweep,
      true,
      basicPaint,
    );

    startAngle += basicSweep;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      premiumSweep,
      true,
      premiumPaint,
    );

    startAngle += premiumSweep;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      enterpriseSweep,
      true,
      enterprisePaint,
    );

    // Inner white circle for donut effect
    final innerCircle = Paint()..color = Colors.white;
    canvas.drawCircle(center, radius * 0.6, innerCircle);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class TopPlansChartCard extends StatelessWidget {
  const TopPlansChartCard({super.key});

  @override
  Widget build(BuildContext context) {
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
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Top Plans',
                style: TextStyle(
                  color: AppColors.darkGray,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  debugPrint('This Month button tapped');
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
                label: const Text('This Month', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Donut Pie Chart
          Center(
            child: SizedBox(
              width: 150,
              height: 150,
              child: CustomPaint(
                painter: PieChartPainter(
                  basicPercentage: 0.6,
                  premiumPercentage: 0.2,
                  enterprisePercentage: 0.2,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Legend
          _buildPlanLegend('Basic', '60%', AppColors.redDanger),
          const SizedBox(height: 8),
          _buildPlanLegend('Premium', '20%', AppColors.amberWarning),
          const SizedBox(height: 8),
          _buildPlanLegend('Enterprise', '20%', AppColors.bluePrimary),
        ],
      ),
    );
  }

  Widget _buildPlanLegend(String label, String percentage, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: AppColors.darkGray, fontSize: 15),
        ),
        const Spacer(),
        Text(
          percentage,
          style: const TextStyle(
            color: AppColors.darkGray,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
