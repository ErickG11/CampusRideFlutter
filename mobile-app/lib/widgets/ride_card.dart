import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'ui_kit.dart';

class RideCard extends StatelessWidget {
  final String from;
  final String to;
  final String timeText;
  final int seatsLeft;
  final String status;
  final VoidCallback? onJoin;
  final bool showJoin;

  const RideCard({
    super.key,
    required this.from,
    required this.to,
    required this.timeText,
    required this.seatsLeft,
    required this.status,
    this.onJoin,
    this.showJoin = false,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = status == "OPEN" ? AppColors.success : AppColors.textMuted;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // header row
            Row(
              children: [
                Expanded(
                  child: Text(
                    "$from → $to",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppColors.text,
                    ),
                  ),
                ),
                NeonBadge(text: status, color: statusColor),
              ],
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Text(timeText, style: const TextStyle(color: AppColors.textMuted)),
                const Spacer(),
                NeonBadge(
                  text: "$seatsLeft seats",
                  color: seatsLeft > 0 ? AppColors.primary : AppColors.danger,
                ),
              ],
            ),

            if (showJoin) ...[
              const SizedBox(height: 14),
              GradientButton(
                text: seatsLeft > 0 ? "Join ride" : "Full",
                icon: Icons.directions_car,
                onPressed: seatsLeft > 0 ? onJoin : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
