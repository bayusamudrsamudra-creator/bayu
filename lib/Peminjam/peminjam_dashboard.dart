import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart'; // Pastikan sudah menambahkan intl: ^0.18.0 di pubspec.yaml

class PeminjamDashboard extends StatefulWidget {
  const PeminjamDashboard({super.key});

  @override
  State<PeminjamDashboard> createState() => _PeminjamDashboardState();
}

class _PeminjamDashboardState extends State<PeminjamDashboard> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> items = [];
  bool isLoading = true;
  String selectedKategori = "Semua"; // Status kategori yang dipilih

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  // Fungsi untuk mengambil data dengan filter kategori
  Future<void> refreshData() async {
    setState(() => isLoading = true);
    try {
      var query = supabase.from('alat').select('*');

      // Filter berdasarkan kategori jika bukan "Semua"
      if (selectedKategori != "Semua") {
        query = query.eq('kategori', selectedKategori);
      }

      final res = await query.order('nama');
      setState(() {
        items = List<Map<String, dynamic>>.from(res);
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error Load Data: $e");
      setState(() => isLoading = false);
    }
  }

  // --- [TAMBAHAN] Fungsi Dialog untuk Meminjam Barang (Agar data masuk ke tabel peminjaman) ---
  void _showPinjamDialog(Map<String, dynamic> item) {
    String namaPeminjam = '';
    String durasi = '1';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Pinjam ${item['nama']}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: "Nama Peminjam"),
              onChanged: (val) => namaPeminjam = val,
            ),
            TextField(
              decoration: const InputDecoration(labelText: "Durasi (Hari)"),
              keyboardType: TextInputType.number,
              onChanged: (val) => durasi = val,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              if (namaPeminjam.isNotEmpty) {
                // 1. Simpan ke tabel peminjaman
                await supabase.from('peminjaman').insert({
                  'barang_id': item['id'],
                  'nama_alat': item['nama'],
                  'peminjam': namaPeminjam,
                  'durasi': int.parse(durasi),
                  'status': 'disetujui', // Langsung disetujui untuk tes
                  'denda': 0
                });
                // 2. Update status alat
                await supabase
                    .from('alat')
                    .update({'is_available': false}).eq('id', item['id']);

                if (mounted) {
                  Navigator.pop(context);
                  refreshData();
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Berhasil meminjam!")));
                }
              }
            },
            child: const Text("Pinjam"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Hitung statistik dari data yang ada
    final dipinjamCount = items.where((x) => x['is_available'] == false).length;
    final tersediaCount = items.where((x) => x['is_available'] == true).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: isLoading && items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // --- 1. HEADER GRADIENT DENGAN SEARCH ---
                SliverAppBar(
                  expandedHeight: 200.0,
                  floating: false,
                  pinned: true,
                  elevation: 0,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 20, top: 70),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Halo, Peminjam!",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold)),
                            const Text("Cari alat yang kamu butuhkan hari ini.",
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 14)),
                            const SizedBox(height: 20),
                            Padding(
                              padding: const EdgeInsets.only(right: 20),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 15),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const TextField(
                                  style: TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    icon:
                                        Icon(Icons.search, color: Colors.white),
                                    hintText: "Cari alat...",
                                    hintStyle: TextStyle(color: Colors.white60),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  actions: [
                    // --- [TAMBAHAN] TOMBOL MENUJU HALAMAN PENGEMBALIAN ---
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const PengembalianPage()),
                        ).then((_) =>
                            refreshData()); // Refresh dashboard saat kembali
                      },
                      icon: const Icon(Icons.assignment_return,
                          color: Colors.white),
                      tooltip: "Pengembalian",
                    ),
                    // -----------------------------------------------------
                    IconButton(
                        onPressed: refreshData,
                        icon: const Icon(Icons.refresh, color: Colors.white))
                  ],
                ),

                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // --- 2. STATS CARD ---
                      Row(
                        children: [
                          _buildStatCard("Total", "${items.length}",
                              Icons.inventory_2, Colors.blue),
                          const SizedBox(width: 12),
                          _buildStatCard("Ready", "$tersediaCount",
                              Icons.check_circle, Colors.green),
                          const SizedBox(width: 12),
                          _buildStatCard("Out", "$dipinjamCount", Icons.timer,
                              Colors.orange),
                        ],
                      ),
                      const SizedBox(height: 30),

                      // --- 3. HORIZONTAL CATEGORY FILTER ---
                      const Text("Kategori Alat",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: [
                            _buildCategoryChip(
                                "Semua", Icons.grid_view_rounded),
                            _buildCategoryChip(
                                "Kamera", Icons.camera_alt_rounded),
                            _buildCategoryChip(
                                "Laptop", Icons.laptop_mac_rounded),
                            _buildCategoryChip(
                                "Audio", Icons.mic_external_on_rounded),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),

                      // --- 4. KATALOG TITLE ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Katalog $selectedKategori",
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          Text("${items.length} ditemukan",
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 15),
                    ]),
                  ),
                ),

                // --- 5. GRID KATALOG ---
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: 0.75,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildToolCard(items[index]),
                      childCount: items.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 30)),
              ],
            ),
    );
  }

  // Widget Kartu Statistik
  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(value,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }

  // Widget Tombol Kategori (Pill Style)
  Widget _buildCategoryChip(String label, IconData icon) {
    bool isActive = selectedKategori == label;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: () {
          setState(() => selectedKategori = label);
          refreshData();
        },
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF1A237E) : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
                color: isActive ? Colors.transparent : Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Icon(icon,
                  size: 18, color: isActive ? Colors.white : Colors.indigo),
              const SizedBox(width: 8),
              Text(label,
                  style: TextStyle(
                      color: isActive ? Colors.white : Colors.black87,
                      fontWeight:
                          isActive ? FontWeight.bold : FontWeight.normal)),
            ],
          ),
        ),
      ),
    );
  }

  // Widget Kartu Barang
  Widget _buildToolCard(Map<String, dynamic> item) {
    // Ambil URL Gambar dari Bucket 'alat'
    final String imageUrl =
        supabase.storage.from('alat').getPublicUrl(item['foto'] ?? '');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.image_not_supported,
                          color: Colors.grey),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: item['is_available'] == true
                          ? Colors.green
                          : Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item['is_available'] == true ? "READY" : "OUT",
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['nama'] ?? '-',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(item['kategori'] ?? 'Alat',
                    style:
                        TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 35,
                  child: ElevatedButton(
                    // --- [UPDATE] Tambahkan aksi dialog saat diklik ---
                    onPressed: item['is_available'] == true
                        ? () => _showPinjamDialog(item)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A237E),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: const Text("Pinjam", style: TextStyle(fontSize: 12)),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

// ==========================================
// [BARU] HALAMAN PENGEMBALIAN & DENDA
// ==========================================

class PengembalianPage extends StatefulWidget {
  const PengembalianPage({super.key});

  @override
  State<PengembalianPage> createState() => _PengembalianPageState();
}

class _PengembalianPageState extends State<PengembalianPage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> borrowedItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBorrowedItems();
  }

  // Ambil data peminjaman yang statusnya 'disetujui' (sedang dipinjam)
  Future<void> fetchBorrowedItems() async {
    setState(() => isLoading = true);
    try {
      final res = await supabase
          .from('peminjaman')
          .select('*')
          .eq('status', 'disetujui')
          .order('created_at');

      setState(() {
        borrowedItems = List<Map<String, dynamic>>.from(res);
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error Fetch Peminjaman: $e");
      setState(() => isLoading = false);
    }
  }

  // Fungsi Proses Pengembalian ke Database
  Future<void> prosesKembali(Map<String, dynamic> item, int denda) async {
    try {
      // 1. Update status peminjaman jadi selesai
      await supabase.from('peminjaman').update({
        'status': 'selesai',
        'denda': denda,
      }).eq('id', item['id']);

      // 2. Update stok barang jadi tersedia lagi
      // Menggunakan item['barang_id'] yang tersimpan di tabel peminjaman
      if (item['barang_id'] != null) {
        await supabase.from('alat').update({
          'is_available': true,
        }).eq('id', item['barang_id']);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Berhasil dikembalikan. Denda: Rp $denda"),
          backgroundColor: Colors.green,
        ));
        fetchBorrowedItems(); // Refresh list agar barang hilang dari daftar
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Gagal: $e"),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  // Dialog Konfirmasi
  void showConfirmDialog(Map<String, dynamic> item, int hariTelat, int denda) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Pengembalian"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Alat: ${item['nama_alat'] ?? '-'}"),
            const SizedBox(height: 10),
            Text(
                "Status: ${hariTelat > 0 ? 'Telat $hariTelat hari' : 'Tepat Waktu'}",
                style: TextStyle(
                    color: hariTelat > 0 ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold)),
            const Divider(),
            Text(
                "Total Denda: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(denda)}",
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              prosesKembali(item, denda);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A237E)),
            child: const Text("Ya, Kembalikan",
                style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        title: const Text("Pengembalian Alat"),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : borrowedItems.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline,
                          size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 10),
                      Text("Tidak ada barang yang dipinjam",
                          style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: borrowedItems.length,
                  itemBuilder: (context, index) {
                    final item = borrowedItems[index];

                    // --- LOGIKA HITUNG DENDA ---
                    // Mengambil tanggal pinjam (created_at)
                    final DateTime tglPinjam =
                        DateTime.parse(item['created_at']);
                    final int durasi = item['durasi'] ?? 1;

                    // Tenggat = Tgl Pinjam + Durasi
                    final DateTime tenggat =
                        tglPinjam.add(Duration(days: durasi));
                    final DateTime now = DateTime.now();

                    // Hitung selisih hari jika sekarang melewati tenggat
                    int hariTelat = 0;
                    if (now.isAfter(tenggat)) {
                      hariTelat = now.difference(tenggat).inDays;
                      if (hariTelat == 0)
                        hariTelat = 1; // Telat jam dihitung 1 hari
                    }

                    // Rumus Denda: Rp 50.000 per hari
                    final int denda = hariTelat > 0 ? hariTelat * 50000 : 0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: Colors.indigo.shade50,
                          child: const Icon(Icons.camera_alt,
                              color: Colors.indigo),
                        ),
                        title: Text(item['nama_alat'] ?? 'Alat',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Peminjam: ${item['peminjam']}"),
                            Text(
                              hariTelat > 0
                                  ? "Telat: $hariTelat Hari"
                                  : "Status: Aman",
                              style: TextStyle(
                                  color:
                                      hariTelat > 0 ? Colors.red : Colors.green,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text("Denda",
                                style: TextStyle(
                                    fontSize: 10, color: Colors.grey.shade600)),
                            Text(
                                NumberFormat.currency(
                                        locale: 'id_ID',
                                        symbol: 'Rp ',
                                        decimalDigits: 0)
                                    .format(denda),
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color:
                                        denda > 0 ? Colors.red : Colors.black)),
                          ],
                        ),
                        onTap: () => showConfirmDialog(item, hariTelat, denda),
                      ),
                    );
                  },
                ),
    );
  }
}
