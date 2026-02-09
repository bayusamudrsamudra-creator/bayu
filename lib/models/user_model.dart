class UserModel {
  final String id;
  final String nama;
  final String email;
  final String role;

  UserModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
  });

  // Tambahkan factory ini agar bisa membaca data dari Supabase
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'].toString(),
      nama: map['nama'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'Peminjam',
    );
  }
}