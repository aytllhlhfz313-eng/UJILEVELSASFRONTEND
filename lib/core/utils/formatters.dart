/// Memformat angka rupiah tanpa pemisah desimal: 15000 -> "15.000".
String formatRupiah(num value) {
  final whole = value.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write('.');
    buffer.write(whole[i]);
  }
  return 'Rp ${buffer.toString()}';
}

/// "2026-11-30T08:42:00.000Z" -> "30 Nov 2026, 15.42" (waktu lokal perangkat).
String formatTanggal(String? iso) {
  if (iso == null || iso.isEmpty) return '-';
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return iso;
  final local = parsed.toLocal();
  const bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  final jam = local.hour.toString().padLeft(2, '0');
  final menit = local.minute.toString().padLeft(2, '0');
  return '${local.day} ${bulan[local.month - 1]} ${local.year}, $jam.$menit';
}
