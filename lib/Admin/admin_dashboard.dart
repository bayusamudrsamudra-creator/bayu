import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// Pastikan path import ini sesuai dengan struktur folder kamu
import '../login_page.dart' as login_page;
import 'barang_page.dart';

// ================= ADMIN DASHBOARD (MAIN ENTRY) =================
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    AdminHomePage(),
    BarangPage(),
    AdminProfilPage(), // Ini sekarang akan memanggil halaman profil yang baru
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF1A237E),
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          elevation: 0,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.grid_view_rounded), label: "Beranda"),
            BottomNavigationBarItem(
                icon: Icon(Icons.inventory_2_rounded), label: "Inventaris"),
            BottomNavigationBarItem(
                icon: Icon(Icons.account_circle_rounded), label: "Profil"),
          ],
        ),
      ),
    );
  }
}

// ================= 1. HOME ADMIN (DASHBOARD) =================
class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  Future<Map<String, dynamic>> _getStats() async {
    final supabase = Supabase.instance.client;
    try {
      final int alatCount =
          await supabase.from('alat').count(CountOption.exact);
      final pinjamRes =
          await supabase.from('peminjaman').select().eq('status', 'dipinjam');
      final pendingRes =
          await supabase.from('peminjaman').select().eq('status', 'pending');

      return {
        "Alat": alatCount,
        "Pinjam": (pinjamRes as List).length,
        "Pending": (pendingRes as List).length,
      };
    } catch (e) {
      return {"Alat": 0, "Pinjam": 0, "Pending": 0};
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text("ADMIN CONSOLE",
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: Colors.white)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [Color(0xFF1A237E), Color(0xFF3949AB)]),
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
                  const Text("Statistik Sistem",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  FutureBuilder<Map<String, dynamic>>(
                      future: _getStats(),
                      builder: (context, snapshot) {
                        final data = snapshot.data ??
                            {"Alat": 0, "Pinjam": 0, "Pending": 0};
                        return Row(
                          children: [
                            _buildStatCard("TOTAL ASSET", "${data['Alat']}",
                                Icons.inventory_2, Colors.blue),
                            const SizedBox(width: 10),
                            _buildStatCard("AKTIF", "${data['Pinjam']}",
                                Icons.sync_alt_rounded, Colors.orange),
                            const SizedBox(width: 10),
                            _buildStatCard("ANTRIAN", "${data['Pending']}",
                                Icons.pending_actions, Colors.red),
                          ],
                        );
                      }),
                  const SizedBox(height: 30),
                  const Text("Manajemen Cepat",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 15,
                    crossAxisSpacing: 15,
                    childAspectRatio: 1.3,
                    children: [
                      _buildMenuCard(
                          context,
                          "Data Barang",
                          Icons.category_rounded,
                          const BarangPage(),
                          Colors.indigo),
                      _buildMenuCard(
                          context,
                          "Persetujuan",
                          Icons.fact_check_rounded,
                          const PersetujuanPage(),
                          Colors.amber.shade800),
                      _buildMenuCard(
                          context,
                          "Atur Denda",
                          Icons.monetization_on_rounded,
                          const DendaPage(),
                          Colors.teal),
                      _buildMenuCard(
                          context,
                          "Laporan PDF",
                          Icons.picture_as_pdf_rounded,
                          const LaporanPage(),
                          Colors.deepOrange),
                    ],
                  ),
                ],
              ),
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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.1))),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            Text(value,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label,
                style: TextStyle(
                    fontSize: 8,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon,
      Widget page, Color color) {
    return InkWell(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Container(
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

// ================= 2. PERSETUJUAN PAGE (REAL DETAIL) =================
class PersetujuanPage extends StatelessWidget {
  const PersetujuanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final client = Supabase.instance.client;
    return Scaffold(
      appBar: AppBar(title: const Text("Persetujuan Pinjam")),
      body: StreamBuilder<List<Map<String, dynamic>>>(
          stream: client
              .from('peminjaman')
              .stream(primaryKey: ['id']).eq('status', 'pending'),
          builder: (context, snapshot) {
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());
            final list = snapshot.data!;
            if (list.isEmpty)
              return const Center(child: Text("Antrian Kosong"));

            return ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: list.length,
              itemBuilder: (_, i) => Card(
                child: ListTile(
                  title: Text(list[i]['nama_alat'] ?? 'Alat'),
                  subtitle: Text(
                      "Peminjam: ${list[i]['peminjam']}\nDurasi: ${list[i]['durasi'] ?? 0} Hari"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.check, color: Colors.green),
                          onPressed: () => client.from('peminjaman').update(
                              {'status': 'disetujui'}).eq('id', list[i]['id'])),
                      IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () => client.from('peminjaman').update(
                              {'status': 'ditolak'}).eq('id', list[i]['id'])),
                    ],
                  ),
                ),
              ),
            );
          }),
    );
  }
}

// ================= 3. LAPORAN PAGE (FIXED & CETAK PDF) =================
class LaporanPage extends StatelessWidget {
  const LaporanPage({super.key});

  Future<void> _generateAndPrintPdf(List<dynamic> data) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("LAPORAN TRANSAKSI PEMINJAMAN",
                  style: pw.TextStyle(
                      fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text(
                  "Dicetak pada: ${DateTime.now().toString().substring(0, 16)}"),
              pw.Divider(),
              pw.TableHelper.fromTextArray(
                headers: ['Barang ID', 'Peminjam', 'Denda', 'Status'],
                data: data
                    .map((e) => [
                          e['barang_id']?.toString() ?? '-',
                          e['peminjam']?.toString() ?? '-',
                          "Rp ${e['denda'] ?? 0}",
                          e['status'] ?? '-'
                        ])
                    .toList(),
              ),
            ],
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    return Scaffold(
      appBar: AppBar(
          title: const Text("Laporan Transaksi"),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: supabase.from('peminjaman').select(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          final data = snapshot.data ?? [];
          if (data.isEmpty) return const Center(child: Text("Tidak ada data"));

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final e = data[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 5),
                      child: ListTile(
                        leading:
                            const Icon(Icons.picture_as_pdf, color: Colors.red),
                        title: Text("Barang ID: ${e['barang_id']}"),
                        subtitle: Text(
                            "Peminjam: ${e['peminjam']}\nDenda: Rp ${e['denda']}"),
                        trailing: Text(e['status'] ?? '-',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue)),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () => _generateAndPrintPdf(data),
                    icon: const Icon(Icons.print, color: Colors.white),
                    label: const Text("CETAK SEMUA KE PDF",
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              )
            ],
          );
        },
      ),
    );
  }
}

// ================= 4. PROFIL ADMIN (DIPERBARUI DENGAN DESAIN BARU) =================
class AdminProfilPage extends StatelessWidget {
  const AdminProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Mengambil email user yang sedang login (jika ada)
    final user = Supabase.instance.client.auth.currentUser;
    final userEmail = user?.email ?? "admin@sistem.com";

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD), // Background abu-abu muda
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            children: [
              // --- HEADER PROFIL ---
              const SizedBox(height: 10),
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.indigo, width: 2),
                      ),
                      child: const CircleAvatar(
                        radius: 50,
                        backgroundColor: Color(0xFF1A237E),
                        child:
                            Icon(Icons.person, size: 50, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "Super Administrator",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                    Text(
                      userEmail,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // --- KARTU INFORMASI ---
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    _buildInfoTile(Icons.email_outlined, "Email", userEmail),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Divider(height: 1),
                    ),
                    _buildInfoTile(
                        Icons.verified_user_outlined, "Role", "Admin Utama"),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Divider(height: 1),
                    ),
                    _buildInfoTile(Icons.store_mall_directory_outlined,
                        "Cabang", "Pusat Jakarta"),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // --- MENU PENGATURAN ---
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    _buildMenuTile(
                        context, Icons.lock_reset, "Ubah Password", () {}),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Divider(height: 1),
                    ),
                    _buildMenuTile(context, Icons.notifications_none_rounded,
                        "Notifikasi", () {}),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Divider(height: 1),
                    ),
                    _buildMenuTile(context, Icons.help_outline_rounded,
                        "Pusat Bantuan", () {}),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // --- TOMBOL LOGOUT ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade50, // Merah muda lembut
                    foregroundColor: Colors.red, // Teks merah
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    // Logika Logout
                    await Supabase.instance.client.auth.signOut();

                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const login_page.LoginPage()),
                          (r) => false);
                    }
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text(
                    "KELUAR APLIKASI",
                    style: TextStyle(
                        fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              Center(
                child: Text(
                  "Versi Aplikasi 1.0.0",
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget Helper untuk Baris Info (Email, Role, dll)
  Widget _buildInfoTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.indigo.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.indigo, size: 20),
      ),
      title:
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      subtitle: Text(value,
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.black87)),
    );
  }

  // Widget Helper untuk Menu (Ubah Password, dll)
  Widget _buildMenuTile(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: Colors.grey[700]),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
    );
  }
}

// ================= 5. DENDA PAGE =================
class DendaPage extends StatefulWidget {
  const DendaPage({super.key});
  @override
  State<DendaPage> createState() => _DendaPageState();
}

class _DendaPageState extends State<DendaPage> {
  double currentDenda = 15000;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Atur Denda")),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text("Rp ${currentDenda.toInt()}",
              style:
                  const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
          Slider(
              value: currentDenda,
              min: 0,
              max: 50000,
              onChanged: (v) => setState(() => currentDenda = v)),
        ]),
      ),
    );
  }
}
