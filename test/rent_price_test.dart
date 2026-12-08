import 'package:digilib/utils/rent_price.dart';
import 'package:flutter_test/flutter_test.dart';

class _Promo implements PromoTerms {
  _Promo(this.tipe, this.jumlah, String mulai, String batas)
      : mulaiPromo = DateTime.parse(mulai),
        batasPromo = DateTime.parse(batas);

  @override
  final String? tipe;
  @override
  final int? jumlah;
  @override
  final DateTime? mulaiPromo;
  @override
  final DateTime? batasPromo;
}

// Kasus yang sama dengan harga-sewa.spec.ts di backend.
void main() {
  final now = DateTime.parse('2026-12-08T05:00:00.000Z'); // 12.00 WIB

  test('tanpa promo: hargaSewa rupiah dibagi 100, pecahan tetap', () {
    expect(rentPriceInTokens(5400, null, now: now), 54);
    expect(rentPriceInTokens(5450, null, now: now), 54.5);
    expect(rentPriceInTokens(null, null, now: now), 0);
  });

  test('promo persen dan nominal aktif memotong harga', () {
    final persen = _Promo('Persen', 50, '2026-12-01T00:00:00+07:00', '2026-12-31T00:00:00+07:00');
    final nominal = _Promo('Nominal', 10000, '2026-12-01T00:00:00+07:00', '2026-12-31T00:00:00+07:00');
    expect(rentPriceInTokens(5400, persen, now: now), 27);
    expect(rentPriceInTokens(5400, nominal, now: now), 44);
  });

  test('promo yang sudah berakhir atau belum mulai tidak berlaku', () {
    final habis = _Promo('Persen', 50, '2026-10-01T00:00:00+07:00', '2026-11-08T00:00:00+07:00');
    final belum = _Promo('Persen', 50, '2026-12-10T00:00:00+07:00', '2026-12-31T00:00:00+07:00');
    expect(isPromoActive(habis, now: now), isFalse);
    expect(isPromoActive(belum, now: now), isFalse);
    expect(rentPriceInTokens(5400, habis, now: now), 54);
    expect(rentPriceInTokens(5400, belum, now: now), 54);
  });

  test('hari batas promo berlaku sampai akhir hari WIB', () {
    final p = _Promo('Persen', 50, '2026-12-01T00:00:00+07:00', '2026-12-08T00:00:00+07:00');
    expect(isPromoActive(p, now: DateTime.parse('2026-12-08T16:59:00.000Z')), isTrue);
    expect(isPromoActive(p, now: DateTime.parse('2026-12-08T17:00:01.000Z')), isFalse);
    // Hari mulai berlaku sejak 00.00 WIB, bukan 07.00.
    expect(isPromoActive(p, now: DateTime.parse('2026-11-30T17:00:00.000Z')), isTrue);
    expect(isPromoActive(p, now: DateTime.parse('2026-11-30T16:59:59.000Z')), isFalse);
  });

  test('harga tidak pernah negatif', () {
    final p = _Promo('Nominal', 999999, '2026-12-01T00:00:00+07:00', '2026-12-31T00:00:00+07:00');
    expect(rentPriceInTokens(5400, p, now: now), 0);
  });

  test('format token dan saldo', () {
    expect(formatTokens(54), '54');
    expect(formatTokens(54.5), '54,5');
    expect(formatTokens(54.25), '54,25');
    expect(formatTokens(0), '0');
    expect(formatTokenBalance('45.50'), '45,5');
    expect(formatTokenBalance('120.00'), '120');
    expect(formatTokenBalance(null), '0');
  });
}
