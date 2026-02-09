class AlatModel {
  final String id;
  final String nama;
  final String lokasi;
  final String foto;
  final bool tersedia;
  final String kategoriId;

  AlatModel({
    required this.id,
    required this.nama,
    required this.lokasi,
    required this.foto,
    required this.tersedia,
    required this.kategoriId,
  });

  factory AlatModel.fromMap(Map<String, dynamic> map) {
    return AlatModel(
      id: map['id'],
      nama: map['nama'],
      lokasi: map['lokasi'],
      foto: map['foto'],
      tersedia: map['tersedia'],
      kategoriId: map['kategori_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'lokasi': lokasi,
      'foto': foto,
      'tersedia': tersedia,
      'kategori_id': kategoriId,
    };
  }
}
