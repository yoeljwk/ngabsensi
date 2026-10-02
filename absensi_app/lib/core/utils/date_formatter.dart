class DateFormatter {
  static const List<String> _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu'
  ];

  static const List<String> _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember'
  ];

  static String toIndonesianDate(DateTime dt) {
    return '${_days[dt.weekday - 1]}, ${dt.day} ${_months[dt.month - 1]} ${dt.year}';
  }

  static String formatTimeWithWib(DateTime dt) {
    final h = padZero(dt.hour);
    final m = padZero(dt.minute);
    final s = padZero(dt.second);
    return '$h:$m:$s WIB';
  }

  static String padZero(int n) => n.toString().padLeft(2, '0');
}
