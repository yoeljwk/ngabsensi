import 'package:flutter/material.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';

/// Bottom sheet Verifikasi Lokasi yang muncul sebelum konfirmasi absen.
///
/// Menampilkan peta simulasi, info jarak/radius/akurasi GPS,
/// dan tombol konfirmasi Clock In / Clock Out.
class LocationVerificationSheet extends StatelessWidget {
  final LocationResult locationResult;
  final bool isCheckIn;
  final VoidCallback onConfirm;

  const LocationVerificationSheet({
    super.key,
    required this.locationResult,
    required this.isCheckIn,
    required this.onConfirm,
  });

  /// Tampilkan sheet dan kembalikan [true] jika pengguna konfirmasi.
  static Future<bool> show({
    required BuildContext context,
    required LocationResult locationResult,
    required bool isCheckIn,
    required VoidCallback onConfirm,
  }) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LocationVerificationSheet(
        locationResult: locationResult,
        isCheckIn: isCheckIn,
        onConfirm: onConfirm,
      ),
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final distance = LocationResult.officeDistanceMeters.toInt();
    final radius = LocationResult.officeRadiusMeters.toInt();
    final isInside = locationResult.isWithinOffice;

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // ── Handle ─────────────────────────────────────────────────────
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textSub.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 4),

            // ── App bar area ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text(
                    'Verifikasi Lokasi',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navyDark,
                    ),
                  ),
                ],
              ),
            ),

            // ── Konten utama ────────────────────────────────────────────────
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  _buildMapPreview(isInside),
                  const SizedBox(height: 16),
                  _buildOfficeInfo(isInside),
                  const SizedBox(height: 12),
                  _buildStatRow(distance, radius),
                ],
              ),
            ),

            // ── Tombol konfirmasi ───────────────────────────────────────────
            _buildConfirmButton(context, isInside),
          ],
        ),
      ),
    );
  }

  // ── Map Preview ─────────────────────────────────────────────────────────────
  Widget _buildMapPreview(bool isInside) {
    return Container(
      height: 260,
      decoration: BoxDecoration(
        color: const Color(0xFFD6E4EF),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.hardEdge,
      child: CustomPaint(
        painter: _MapPainter(isInside: isInside),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isInside ? '📍 Dalam radius kantor' : '⚠️ Di luar radius kantor',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isInside ? AppColors.success : AppColors.danger,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Office Info Card ────────────────────────────────────────────────────────
  Widget _buildOfficeInfo(bool isInside) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.clockInRing.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.location_on_rounded,
              color: AppColors.navyDark,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kantor Pusat',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.navyDark,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Jl. [Alamat Kantor], [Kota]',
                  style: TextStyle(fontSize: 12, color: AppColors.textSub),
                ),
              ],
            ),
          ),
          _buildBadge(isInside),
        ],
      ),
    );
  }

  Widget _buildBadge(bool isInside) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: (isInside ? AppColors.success : AppColors.danger)
            .withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isInside ? 'Dalam area' : 'Luar area',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isInside ? AppColors.success : AppColors.danger,
        ),
      ),
    );
  }

  // ── Stat Row ────────────────────────────────────────────────────────────────
  Widget _buildStatRow(int distance, int radius) {
    return Row(
      children: [
        _InfoCard(label: 'Jarak', value: '$distance m'),
        const SizedBox(width: 10),
        _InfoCard(label: 'Radius', value: '$radius m'),
        const SizedBox(width: 10),
        _InfoCard(label: 'Akurasi GPS', value: locationResult.accuracyLabel),
      ],
    );
  }

  // ── Confirm Button ──────────────────────────────────────────────────────────
  Widget _buildConfirmButton(BuildContext context, bool isInside) {
    final label = isCheckIn ? 'Konfirmasi Absen Masuk' : 'Konfirmasi Absen Pulang';

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.navyDark,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Info Card ─────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;

  const _InfoCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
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
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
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

// ── Map Painter ───────────────────────────────────────────────────────────────

class _MapPainter extends CustomPainter {
  final bool isInside;
  const _MapPainter({required this.isInside});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // ── Blok-blok bangunan simulasi ───────────────────────────────────────
    final buildingPaint = Paint()..color = const Color(0xFFB8CDD9);
    final roads = [
      Rect.fromLTWH(0, cy - 6, size.width, 12),
      Rect.fromLTWH(cx - 6, 0, 12, size.height),
    ];
    final buildings = [
      Rect.fromLTWH(20, 20, 80, 70),
      Rect.fromLTWH(size.width - 110, 20, 90, 60),
      Rect.fromLTWH(20, size.height - 90, 70, 70),
      Rect.fromLTWH(size.width - 90, size.height - 80, 80, 60),
    ];

    // Gambar jalan (lebih terang)
    final roadPaint = Paint()..color = Colors.white.withValues(alpha: 0.6);
    for (final r in roads) {
      canvas.drawRect(r, roadPaint);
    }

    // Gambar bangunan
    for (final b in buildings) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(b, const Radius.circular(6)),
        buildingPaint,
      );
    }

    // ── Radius circle (dashed) ─────────────────────────────────────────────
    final circleRadius = size.width * 0.32;
    _drawDashedCircle(
      canvas: canvas,
      center: Offset(cx, cy),
      radius: circleRadius,
      color: isInside ? AppColors.success : AppColors.danger,
    );

    // ── Fill transparan ────────────────────────────────────────────────────
    canvas.drawCircle(
      Offset(cx, cy),
      circleRadius,
      Paint()
        ..color = (isInside ? AppColors.success : AppColors.danger)
            .withValues(alpha: 0.08),
    );

    // ── Titik posisi pengguna ──────────────────────────────────────────────
    canvas.drawCircle(
      Offset(cx, cy),
      14,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(cx, cy),
      10,
      Paint()..color = AppColors.navyDark,
    );
  }

  void _drawDashedCircle({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required Color color,
    double dashLength = 8,
    double gapLength = 5,
  }) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final circumference = 2 * 3.14159 * radius;
    final dashCount = (circumference / (dashLength + gapLength)).floor();
    final dashAngle = (dashLength / circumference) * 2 * 3.14159;
    final gapAngle = (gapLength / circumference) * 2 * 3.14159;

    double startAngle = -3.14159 / 2;
    for (int i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        dashAngle,
        false,
        paint,
      );
      startAngle += dashAngle + gapAngle;
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.isInside != isInside;
}
