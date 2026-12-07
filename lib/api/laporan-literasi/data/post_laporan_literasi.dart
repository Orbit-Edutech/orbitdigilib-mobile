import '../../api_client.dart';
import '../../api_path.dart';

Future<APIResponse<dynamic>> postLaporanLiterasi({
  required String? bukuId,
  required int halaman,
  required int durasi,
  required DateTime waktuMembaca,
}) async {
  final payload = {
    "bukuId": bukuId,
    "durasiHalaman": [
      {
        "halaman": halaman,
        "durasi": durasi,
        // Kirim dalam UTC (berakhiran Z). Jam lokal tanpa zona dibaca server
        // sebagai WIB, sehingga sesi baca di WITA/WIT bergeser 1–2 jam di laporan.
        "waktuMembaca": waktuMembaca.toUtc().toIso8601String(),
      }
    ]
  };
  final param = APIParam(
    path: APIPath.laporanLiterasi,
    fromJson: (e) => e,
    data: payload,
  );
  final response = await apiClient.post(param);
  return response;
}
