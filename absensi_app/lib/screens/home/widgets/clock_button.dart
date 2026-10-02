import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Tombol absen bulat besar di tengah layar.
///
/// Menampilkan state Clock In → Clock Out → Selesai secara otomatis
/// berdasarkan [hasCheckedIn] dan [hasCheckedOut].
class ClockButton extends StatelessWidget {
  final bool hasCheckedIn;
  final bool hasCheckedOut;
  final bool isLoading;
  final VoidCallback onPressed;

  const ClockButton({
    super.key,
    required this.hasCheckedIn,
    required this.hasCheckedOut,
    required this.isLoading,
    required this.onPressed,
  });

  bool get _isClockIn => !hasCheckedIn;
  bool get _isDone => hasCheckedOut;

  Color get _ringColor =>
      _isClockIn ? AppColors.clockInRing : AppColors.clockOutRing;

  Color get _buttonColor =>
      _isDone ? Colors.grey.shade400 : (_isClockIn ? AppColors.navyDark : AppColors.clockOutColor);



  String get _label {
    if (_isDone) return 'Selesai';
    return _isClockIn ? 'Absen Masuk' : 'Absen Pulang';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (!isLoading && !_isDone) ? onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 160,
        height: 160,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _ringColor,
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: _buildInnerCircle(),
        ),
      ),
    );
  }

  Widget _buildInnerCircle() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _buttonColor,
        boxShadow: [
          BoxShadow(
            color: _buttonColor.withValues(alpha: _isDone ? 0 : 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: isLoading ? _buildLoader() : _buildContent(),
    );
  }

  Widget _buildLoader() {
    return const Center(
      child: SizedBox(
        width: 30,
        height: 30,
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 3,
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
