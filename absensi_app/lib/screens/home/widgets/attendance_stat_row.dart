import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Baris tiga kartu statistik: Masuk, Pulang, Durasi.
class AttendanceStatRow extends StatelessWidget {
  final String? checkInTime;
  final String? checkOutTime;
  final String elapsedDuration;

  const AttendanceStatRow({
    super.key,
    this.checkInTime,
    this.checkOutTime,
    required this.elapsedDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _StatCard(
            label: 'Masuk',
            value: checkInTime?.split(' ').first ?? '--:--',
          ),
          const SizedBox(width: 12),
          _StatCard(
            label: 'Pulang',
            value: checkOutTime?.split(' ').first ?? '--:--',
          ),
          const SizedBox(width: 12),
          _StatCard(
            label: 'Durasi',
            value: elapsedDuration,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSub,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.navyDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
