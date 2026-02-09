import 'peminjaman_model.dart';

class PengembalianModel {
  final int id;
  final PeminjamanModel peminjaman;
  final DateTime tanggalDikembalikan;
  final int denda;
  final String kondisiBarang;

  PengembalianModel({
    required this.id,
    required this.peminjaman,
    required this.tanggalDikembalikan,
    required this.denda,
    required this.kondisiBarang,
  });
}
