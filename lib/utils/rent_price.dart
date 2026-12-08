import 'dart:math' as math;

/// Bidang promo yang dipakai untuk menghitung harga sewa. Setiap model API punya
/// kelas `Promo` sendiri dengan bidang yang sama; semuanya memenuhi antarmuka ini.
abstract class PromoTerms {
  DateTime? get mulaiPromo;
  DateTime? get batasPromo;
  String? get tipe;
  int? get jumlah;
}

const int rupiahPerToken = 100;
const Duration _wibOffset = Duration(hours: 7);

/// Awal hari (00.00 WIB) dari [instant], dikembalikan sebagai waktu UTC.
DateTime _startOfWibDay(DateTime instant) {
  final wib = instant.toUtc().add(_wibOffset);
  return DateTime.utc(wib.year, wib.month, wib.day).subtract(_wibOffset);
}

/// Promo berlaku dari awal hari `mulaiPromo` sampai akhir hari `batasPromo` (WIB),
/// sama dengan server (`isPromoActive` di backend). Dulu lencana "Diskon" tampil
/// selama promo ada, walau masanya sudah lewat.
bool isPromoActive(PromoTerms? promo, {DateTime? now}) {
  if (promo == null) return false;
  final current = (now ?? DateTime.now()).toUtc();
  final start = promo.mulaiPromo;
  if (start != null && current.isBefore(_startOfWibDay(start))) return false;
  final end = promo.batasPromo;
  if (end != null &&
      !current.isBefore(_startOfWibDay(end).add(const Duration(days: 1)))) {
    return false;
  }
  return true;
}

/// Harga sewa dalam token, dengan rumus yang sama seperti server
/// (`rentPriceInTokens`): `hargaSewa` dalam rupiah, 1 token = Rp 100, promo
/// Nominal memotong `jumlah / 10` rupiah, promo Persen memotong persentase.
/// Hasilnya dibulatkan 2 desimal dan tidak pernah negatif. Dulu aplikasi
/// menampilkan `hargaSewa ~/ 100` (dibulatkan ke bawah, tanpa promo), sehingga
/// angka di layar bisa berbeda dari token yang dipotong.
double rentPriceInTokens(int? hargaSewa, PromoTerms? promo, {DateTime? now}) {
  var rupiah = (hargaSewa ?? 0).toDouble();
  if (isPromoActive(promo, now: now)) {
    final amount = (promo!.jumlah ?? 0).toDouble();
    if (promo.tipe == 'Nominal') rupiah -= amount / 10;
    if (promo.tipe == 'Persen') rupiah -= (amount / 100) * rupiah;
  }
  final tokens = math.max(0.0, rupiah) / rupiahPerToken;
  return (tokens * 100).round() / 100;
}

/// Jumlah token untuk tampilan: bilangan bulat tanpa desimal, pecahan memakai
/// koma (54 → "54", 54.5 → "54,5", 54.25 → "54,25").
String formatTokens(num tokens) {
  final rounded = (tokens * 100).round() / 100;
  if (rounded == rounded.truncateToDouble()) return rounded.toInt().toString();
  var text = rounded.toStringAsFixed(2);
  if (text.endsWith('0')) text = text.substring(0, text.length - 1);
  return text.replaceAll('.', ',');
}

/// Saldo token dari server berupa teks desimal ("45.50"); tampilkan dengan
/// [formatTokens] supaya pecahan dari sewa tidak hilang atau tampil "45.50".
String formatTokenBalance(String? balance) =>
    formatTokens(num.tryParse(balance ?? '') ?? 0);
