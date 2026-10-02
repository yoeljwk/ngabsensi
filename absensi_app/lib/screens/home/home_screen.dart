import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/services/location_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import 'widgets/attendance_dialogs.dart';
import 'widgets/attendance_stat_row.dart';
import 'widgets/location_verification_sheet.dart';
import 'widgets/clock_button.dart';
import 'widgets/home_bottom_nav.dart';
import 'widgets/home_header.dart';
import 'widgets/location_card.dart';

/// Layar utama aplikasi Attendify.
///
/// Bertanggung jawab atas state manajemen absensi (check-in / check-out)
/// dan mendelegasikan semua UI ke widget terpisah.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ── Timer & waktu ─────────────────────────────────────────────────────────
  late final Timer _timer;
  late DateTime _currentTime;

  // ── State absensi ─────────────────────────────────────────────────────────
  bool _isLoading = false;
  String? _checkInTime;
  String? _checkOutTime;
  DateTime? _checkInDateTime;
  String _elapsedDuration = '0j 0m';

  // ── Navigasi bawah ────────────────────────────────────────────────────────
  int _navIndex = 0;

  // ── Computed getters ──────────────────────────────────────────────────────
  bool get _hasCheckedIn => _checkInTime != null;
  bool get _hasCheckedOut => _checkOutTime != null;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(_tick);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  // ── Private methods ───────────────────────────────────────────────────────

  void _tick() {
    _currentTime = DateTime.now();
    _updateElapsed();
  }

  void _updateElapsed() {
    if (_checkInDateTime == null) return;
    final diff = _currentTime.difference(_checkInDateTime!);
    _elapsedDuration = '${diff.inHours}j ${diff.inMinutes.remainder(60)}m';
  }

  Future<void> _handleAttendance() async {
    if (_hasCheckedOut) return;

    final isCheckIn = !_hasCheckedIn;

    // 1. Ambil lokasi GPS (tampil loading di tombol)
    setState(() => _isLoading = true);
    final result = await LocationService.getCurrentLocation();
    setState(() => _isLoading = false);

    if (!mounted) return;

    if (!result.isSuccess) {
      AttendanceDialogs.showError(context: context, message: result.message);
      return;
    }

    // 2. Tampilkan sheet verifikasi lokasi
    await LocationVerificationSheet.show(
      context: context,
      locationResult: result,
      isCheckIn: isCheckIn,
      // 3. Konfirmasi → simpan absen
      onConfirm: () => _recordAttendance(isCheckIn: isCheckIn, result: result),
    );
  }

  void _recordAttendance({
    required bool isCheckIn,
    required LocationResult result,
  }) {
    final formattedTime = DateFormatter.formatTimeWithWib(_currentTime);

    if (isCheckIn) {
      setState(() {
        _checkInTime = formattedTime;
        _checkInDateTime = DateTime.now();
        _updateElapsed();
      });
      AttendanceDialogs.showSuccess(
        context: context,
        title: 'Absen Masuk Berhasil',
        time: formattedTime,
        location: result.coordinatesText,
        themeColor: AppColors.navyDark,
      );
    } else {
      setState(() {
        _checkOutTime = formattedTime;
        _updateElapsed();
      });
      AttendanceDialogs.showSuccess(
        context: context,
        title: 'Absen Pulang Berhasil',
        time: formattedTime,
        location: result.coordinatesText,
        themeColor: AppColors.clockOutColor,
      );
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          HomeHeader(
            currentTime: _currentTime,
            isCheckedIn: _hasCheckedIn,
            userName: 'Yoel Ginting',
            userInitials: 'YG',
          ),
          Expanded(child: _buildScrollableBody()),
          HomeBottomNav(
            selectedIndex: _navIndex,
            onTap: (i) => setState(() => _navIndex = i),
          ),
        ],
      ),
    );
  }

  Widget _buildScrollableBody() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          const SizedBox(height: 16),
          LocationCard(
            isCheckedIn: _hasCheckedIn,
            checkInTime: _checkInTime,
          ),
          const SizedBox(height: 40),
          ClockButton(
            hasCheckedIn: _hasCheckedIn,
            hasCheckedOut: _hasCheckedOut,
            isLoading: _isLoading,
            onPressed: _handleAttendance,
          ),
          const SizedBox(height: 16),
          _buildHint(),
          const SizedBox(height: 32),
          AttendanceStatRow(
            checkInTime: _checkInTime,
            checkOutTime: _checkOutTime,
            elapsedDuration: _elapsedDuration,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHint() {
    final hint = _hasCheckedOut
        ? 'Absensi hari ini selesai ✓'
        : _hasCheckedIn
            ? 'Ketuk untuk absen pulang'
            : 'Ketuk untuk absen masuk';

    return Text(
      hint,
      style: const TextStyle(
        fontSize: 14,
        color: AppColors.textSub,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
