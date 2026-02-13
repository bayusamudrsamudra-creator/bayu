import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart'; // Pastikan package ini ada di pubspec.yaml

class PetugasDashboard extends StatefulWidget {
  const PetugasDashboard({super.key});

  @override
  State<PetugasDashboard> createState() => _PetugasDashboardState();
}

class _PetugasDashboardState extends State<PetugasDashboard> {
  int _currentIndex = 0;

  // --- [UPDATE 1] Tambahkan Halaman Baru ke List ---
  final List<Widget> _pages = const [
    PetugasHomePage(),
    StatusPeminjamanPage(),
    VerifikasiPengembalianPage(), // Halaman Baru (Index 2)
    DaftarAlatPage(),
    PetugasProfilPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF0D47A1),
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.pending_actions_rounded), label: "Permintaan"),
            BottomNavigationBarItem(
                icon: Icon(Icons.monitor_heart_rounded), label: "Pantau"),

            // --- [UPDATE 2] Tambahkan Icon Menu Baru ---
            BottomNavigationBarItem(
                icon: Icon(Icons.assignment_return_rounded), label: "Kembali"),

            BottomNavigationBarItem(
                icon: Icon(Icons.inventory_rounded), label: "Alat"),
            BottomNavigationBarItem(
                icon: Icon(Icons.account_circle_rounded), label: "Profil"),
          ],
        ),
      ),
    );
  }
}

// ================= 1. HALAMAN PERMINTAAN (TETAP SAMA) =================
class PetugasHomePage extends StatefulWidget {
  const PetugasHomePage({super.key});

  @override
  State<PetugasHomePage> createState() => _PetugasHomePageState();
}

class _PetugasHomePageState extends State<PetugasHomePage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> requests = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchRequests();
  }

  Future<void> fetchRequests() async {
    try {
      final res =
          await supabase.from('alat').select().order('id', ascending: false);
      setState(() {
        requests = List<Map<String, dynamic>>.from(res);
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  Future<void> setujuiPinjaman(int id, int currentStok) async {
    if (currentStok <= 0) return;
    await supabase.from('alat').update({
      'is_available': false,
      'stok': currentStok - 1,
    }).eq('id', id);
    fetchRequests();
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Akses Diberikan!"), backgroundColor: Colors.blue));
  }

  @override
  Widget build(BuildContext context) {
    int dipinjam = requests.where((x) => x['is_available'] == false).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 180,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text("PETUGAS",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2)),
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                            colors: [Color(0xFF0D47A1), Color(0xFF1976D2)]),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildStatCard("Total", "${requests.length}",
                                Icons.apps, Colors.indigo),
                            const SizedBox(width: 10),
                            _buildStatCard("Keluar", "$dipinjam", Icons.outbox,
                                Colors.orange),
                            const SizedBox(width: 10),
                            _buildStatCard(
                                "Ready",
                                "${requests.length - dipinjam}",
                                Icons.check_circle,
                                Colors.green),
                          ],
                        ),
                        const SizedBox(height: 25),
                        const Text("Antrian Validasi",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final r = requests[index];
                      final bool ready = r['is_available'] ?? true;
                      final String imageUrl = supabase.storage
                          .from('alat')
                          .getPublicUrl(r['foto'] ?? '');

                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 10)
                          ],
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(imageUrl,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (c, e, s) =>
                                        const Icon(Icons.image)),
                              ),
                              title: Text(r['nama'],
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Text("Stok: ${r['stok']} Unit"),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                    color: ready
                                        ? Colors.green.withOpacity(0.1)
                                        : Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8)),
                                child: Text(ready ? "READY" : "IN USE",
                                    style: TextStyle(
                                        color:
                                            ready ? Colors.green : Colors.red,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                  bottom: 12, right: 12, left: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                      onPressed: () {},
                                      icon: const Icon(Icons.print, size: 18),
                                      label: const Text("Struk")),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: ready
                                        ? () =>
                                            setujuiPinjaman(r['id'], r['stok'])
                                        : null,
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF0D47A1),
                                        foregroundColor: Colors.white,
                                        elevation: 0),
                                    child: const Text("Validasi"),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                    childCount: requests.length,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: color.withOpacity(0.2))),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// ================= 2. HALAMAN PANTAU (TETAP SAMA) =================
class StatusPeminjamanPage extends StatelessWidget {
  const StatusPeminjamanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar:
          AppBar(title: const Text("Monitoring Pengembalian"), elevation: 0),
      body: StreamBuilder(
        stream: supabase.from('alat').stream(primaryKey: ['id']),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final borrowed = (snapshot.data as List)
              .where((x) => x['is_available'] == false)
              .toList();

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: borrowed.length,
            itemBuilder: (_, i) {
              final item = borrowed[i];
              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: Colors.orange.shade100)),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFF3E0),
                      child: Icon(Icons.history, color: Colors.orange)),
                  title: Text(item['nama'],
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text("Status: Belum Dikembalikan"),
                  trailing: ElevatedButton(
                    onPressed: () async {
                      await supabase.from('alat').update({
                        'is_available': true,
                        'stok': (item['stok'] ?? 0) + 1
                      }).eq('id', item['id']);
                    },
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text("Terima",
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ================= 3. HALAMAN DAFTAR ALAT (TETAP SAMA) =================
class DaftarAlatPage extends StatelessWidget {
  const DaftarAlatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(title: const Text("Katalog Inventaris"), elevation: 0),
      body: FutureBuilder(
        future: supabase.from('alat').select(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final data = snapshot.data as List;
          return GridView.builder(
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.9,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
            ),
            itemCount: data.length,
            itemBuilder: (_, i) => Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.blue.shade50)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.settings_suggest_rounded,
                      size: 40, color: Color(0xFF0D47A1)),
                  const SizedBox(height: 12),
                  Text(data[i]['nama'],
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text("Stok: ${data[i]['stok']}",
                        style:
                            const TextStyle(fontSize: 10, color: Colors.white)),
                    backgroundColor: const Color(0xFF1976D2),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ================= 4. HALAMAN PROFIL (TETAP SAMA) =================
class PetugasProfilPage extends StatelessWidget {
  const PetugasProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            height: 250,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFF0D47A1), Color(0xFF1976D2)]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child:
                        Icon(Icons.person, size: 50, color: Color(0xFF0D47A1))),
                const SizedBox(height: 15),
                const Text("OFFICER COMPET",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                Text("officer@compet.com",
                    style: TextStyle(color: Colors.white.withOpacity(0.8))),
              ],
            ),
          ),
          const SizedBox(height: 50),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              children: [
                _profileItem(Icons.security, "Role", "Petugas Inventaris"),
                _profileItem(Icons.location_on, "Lokasi", "Gudang Utama"),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15))),
                    icon: const Icon(Icons.logout),
                    label: const Text("Logout System"),
                    onPressed: () => Navigator.pop(context),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _profileItem(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.indigo),
      title:
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      subtitle: Text(value,
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87)),
    );
  }
}

// ================= 5. [BARU] HALAMAN VERIFIKASI PENGEMBALIAN =================
class VerifikasiPengembalianPage extends StatefulWidget {
  const VerifikasiPengembalianPage({super.key});

  @override
  State<VerifikasiPengembalianPage> createState() =>
      _VerifikasiPengembalianPageState();
}

class _VerifikasiPengembalianPageState
    extends State<VerifikasiPengembalianPage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> activeLoans = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchActiveLoans();
  }

  // Ambil data peminjaman yang statusnya 'disetujui' (Barang belum kembali)
  Future<void> fetchActiveLoans() async {
    setState(() => isLoading = true);
    try {
      final res = await supabase
          .from('peminjaman')
          .select('*')
          .eq('status', 'disetujui')
          .order('created_at');

      setState(() {
        activeLoans = List<Map<String, dynamic>>.from(res);
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => isLoading = false);
    }
  }

  // Fungsi Proses Pengembalian (Update Stok & Status Transaksi)
  Future<void> prosesKembali(Map<String, dynamic> loan, int denda) async {
    try {
      // 1. Update status peminjaman jadi 'selesai'
      await supabase.from('peminjaman').update({
        'status': 'selesai',
        'denda': denda,
      }).eq('id', loan['id']);

      // 2. Update stok alat di tabel 'alat'
      if (loan['barang_id'] != null) {
        // Ambil stok saat ini dulu
        final alatData = await supabase
            .from('alat')
            .select('stok')
            .eq('id', loan['barang_id'])
            .single();
        int currentStok = alatData['stok'] ?? 0;

        await supabase.from('alat').update({
          'is_available': true, // Set jadi ready
          'stok': currentStok + 1 // Tambah stok
        }).eq('id', loan['barang_id']);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Pengembalian Berhasil Diproses!"),
          backgroundColor: Colors.green,
        ));
        fetchActiveLoans(); // Refresh list
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Gagal: $e"),
        backgroundColor: Colors.red,
      ));
    }
  }

  // Dialog Konfirmasi Denda
  void showProcessDialog(Map<String, dynamic> loan, int hariTelat, int denda) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Konfirmasi Penerimaan",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              _rowDetail("Peminjam", loan['peminjam'] ?? '-'),
              _rowDetail("Alat", loan['nama_alat'] ?? '-'),
              const Divider(),
              _rowDetail("Status Waktu",
                  hariTelat > 0 ? "Telat $hariTelat Hari" : "Tepat Waktu",
                  isBold: true,
                  color: hariTelat > 0 ? Colors.red : Colors.green),
              const SizedBox(height: 10),
              // Format Currency
              _rowDetail(
                  "Total Denda",
                  NumberFormat.currency(
                          locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
                      .format(denda),
                  isBold: true,
                  color: Colors.black,
                  size: 18),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D47A1)),
                  onPressed: () {
                    Navigator.pop(context);
                    prosesKembali(loan, denda);
                  },
                  child: const Text("Terima Barang & Selesai",
                      style: TextStyle(color: Colors.white)),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _rowDetail(String label, String value,
      {bool isBold = false, Color? color, double size = 14}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color: color,
                  fontSize: size)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        title: const Text("Verifikasi Pengembalian"),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : activeLoans.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 10),
                      Text("Tidak ada peminjaman aktif",
                          style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: activeLoans.length,
                  itemBuilder: (context, index) {
                    final loan = activeLoans[index];

                    // LOGIKA HITUNG DENDA
                    final DateTime tglPinjam =
                        DateTime.parse(loan['created_at']);
                    final int durasi = loan['durasi'] ?? 1;
                    final DateTime tenggat =
                        tglPinjam.add(Duration(days: durasi));
                    final DateTime now = DateTime.now();

                    int hariTelat = 0;
                    if (now.isAfter(tenggat)) {
                      hariTelat = now.difference(tenggat).inDays;
                      if (hariTelat == 0) hariTelat = 1;
                    }
                    final int denda = hariTelat > 0
                        ? hariTelat * 50000
                        : 0; // Denda Rp 50.000/hari

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: hariTelat > 0
                              ? Colors.red.shade50
                              : Colors.green.shade50,
                          child: Icon(Icons.assignment_return,
                              color: hariTelat > 0 ? Colors.red : Colors.green),
                        ),
                        title: Text(loan['nama_alat'] ?? 'Unknown',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Peminjam: ${loan['peminjam']}"),
                            Text(
                              hariTelat > 0
                                  ? "Telat $hariTelat Hari"
                                  : "Masa Pinjam Aktif",
                              style: TextStyle(
                                  color:
                                      hariTelat > 0 ? Colors.red : Colors.green,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        trailing: ElevatedButton(
                          onPressed: () =>
                              showProcessDialog(loan, hariTelat, denda),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF0D47A1),
                            side: const BorderSide(color: Color(0xFF0D47A1)),
                            elevation: 0,
                          ),
                          child: const Text("Proses"),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
