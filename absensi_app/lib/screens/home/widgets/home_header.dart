import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';

/// Header navy gelap: greeting, nama pengguna, jam besar, dan tanggal.
class HomeHeader extends StatelessWidget {
  final DateTime currentTime;
  final bool isCheckedIn;
  final String userName;
  final String userInitials;

  const HomeHeader({
    super.key,
    required this.currentTime,
    required this.isCheckedIn,
    required this.userName,
    required this.userInitials,
  });

  String get _greeting {
    final h = currentTime.hour;
    if (h < 12) return 'Selamat pagi,';
    if (h < 15) return 'Selamat siang,';
    if (h < 18) return 'Selamat sore,';
    return 'Selamat malam,';
  }

  @override
  Widget build(BuildContext context) {
    final hour = DateFormatter.padZero(currentTime.hour);
    final minute = DateFormatter.padZero(currentTime.minute);
    final dateStr = DateFormatter.toIndonesianDate(currentTime);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
      color: AppColors.navyDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildUserRow(hour, minute),
          const SizedBox(height: 20),
          _buildClock(hour, minute),
          const SizedBox(height: 4),
          Text(
            dateStr,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserRow(String hour, String minute) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isCheckedIn ? 'Anda sedang bekerja' : _greeting,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 13,
              ),
            ),
            Text(
              userName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.navyMid,
          child: Text(
            userInitials,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildClock(String hour, String minute) {
    return Text(
      '$hour:$minute',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 56,
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
        height: 1,
      ),
    );
  }
}
