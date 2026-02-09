class DummyDatabase {
  static int totalUser = 5;
  static int totalAlat = 10;
  static int dipinjam = 3;

  static List<String> users = [
    "Andi",
    "Budi",
    "Siti",
    "Rina",
    "Dewi",
  ];

  static List<Map<String, dynamic>> peminjaman = [
    {"barang": "Laptop", "user": "Andi"},
    {"barang": "Proyektor", "user": "Siti"},
  ];
}
