import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class AttendanceRecord {
  final String date;
  final String checkIn;
  final String checkOut;
  final String status;
  final Color statusColor;

  const AttendanceRecord({
    required this.date,
    required this.checkIn,
    required this.checkOut,
    required this.status,
    required this.statusColor,
  });

  factory AttendanceRecord.createToday({
    required String date,
    required String checkIn,
    required String checkOut,
  }) {
    return AttendanceRecord(
      date: date,
      checkIn: checkIn,
      checkOut: checkOut,
      status: 'Tepat Waktu',
      statusColor: AppColors.success,
    );
  }

  static List<AttendanceRecord> getDummyHistory() {
    return const [
      AttendanceRecord(
        date: 'Rabu, 30 September 2026',
        checkIn: '07:55 WIB',
        checkOut: '17:05 WIB',
        status: 'Tepat Waktu',
        statusColor: AppColors.success,
      ),
      AttendanceRecord(
        date: 'Selasa, 29 September 2026',
        checkIn: '08:12 WIB',
        checkOut: '17:00 WIB',
        status: 'Terlambat',
        statusColor: AppColors.warning,
      ),
      AttendanceRecord(
        date: 'Senin, 28 September 2026',
        checkIn: '07:48 WIB',
        checkOut: '17:15 WIB',
        status: 'Tepat Waktu',
        statusColor: AppColors.success,
      ),
    ];
  }
}
