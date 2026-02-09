class PeminjamanModel {
  final String id;
  final String userId;
  final String alatId;
  final DateTime tanggalPinjam;
  final DateTime? tanggalKembali;
  final String status;

  PeminjamanModel({
    required this.id,
    required this.userId,
    required this.alatId,
    required this.tanggalPinjam,
    this.tanggalKembali,
    required this.status,
  });

  factory PeminjamanModel.fromMap(Map<String, dynamic> map) {
    return PeminjamanModel(
      id: map['id'],
      userId: map['user_id'],
      alatId: map['alat_id'],
      tanggalPinjam: DateTime.parse(map['tanggal_pinjam']),
      tanggalKembali: map['tanggal_kembali'] != null
          ? DateTime.parse(map['tanggal_kembali'])
          : null,
      status: map['status'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'alat_id': alatId,
      'tanggal_pinjam': tanggalPinjam.toIso8601String(),
      'tanggal_kembali': tanggalKembali?.toIso8601String(),
      'status': status,
    };
  }
}
