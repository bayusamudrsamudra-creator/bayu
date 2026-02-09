import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/dummy_database.dart';
import '../login_page.dart' as login_page; 
import 'barang_page.dart';

//
// ================= ADMIN DASHBOARD =================
//
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    AdminHomePage(),
    TotalAlatPage(),
    AdminProfilPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.indigo,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Dashboard"),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: "Alat"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
        ],
      ),
    );
  }
}

//
// ================= HOME ADMIN =================
//
class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  // Dummy counts untuk tiap menu (nanti bisa diganti dari database)
  final Map<String, int> dummyCounts = const {
    "Alat": 12,
    "Peminjaman": 5,
    "Persetujuan": 2,
    "Laporan": 8,
    "Denda": 0,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Halo, Admin!", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              "Total Alat: ${dummyCounts['Alat']} | Peminjaman aktif: ${dummyCounts['Peminjaman']}",
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _menu(context, "Alat", Icons.inventory, const BarangPage(), count: dummyCounts['Alat']),
                  _menu(context, "Peminjaman", Icons.assignment, const PeminjamanPage(), count: dummyCounts['Peminjaman']),
                  _menu(context, "Persetujuan", Icons.check_circle, const PersetujuanPage(), count: dummyCounts['Persetujuan']),
                  _menu(context, "Laporan", Icons.bar_chart, const LaporanPage(), count: dummyCounts['Laporan']),
                  _menu(context, "Denda", Icons.money, const DendaPage(), count: dummyCounts['Denda']),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menu(BuildContext context, String title, IconData icon, Widget page, {int? count}) {
    return InkWell(
      onTap: () => Navigator.of(context).push(PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
      )),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.indigo.shade50,
              child: Icon(icon, size: 32, color: Colors.indigo),
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            if (count != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text("$count item", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }
}

//
// ================= PEMINJAMAN =================
//
class PeminjamanPage extends StatelessWidget {
  const PeminjamanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = DummyDatabase.peminjaman;

    return Scaffold(
      appBar: AppBar(title: const Text("Daftar Peminjaman")),
      body: ListView.builder(
        itemCount: data.length,
        itemBuilder: (_, i) {
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              leading: const Icon(Icons.inventory),
              title: Text(data[i]['barang'] ?? "-"),
              subtitle: Text("Peminjam: ${data[i]['user'] ?? "-"}"),
            ),
          );
        },
      ),
    );
  }
}

//
// ================= PERSETUJUAN =================
//
class PersetujuanPage extends StatelessWidget {
  const PersetujuanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = DummyDatabase.peminjaman;

    return Scaffold(
      appBar: AppBar(title: const Text("Persetujuan Peminjaman")),
      body: ListView.builder(
        itemCount: data.length,
        itemBuilder: (_, i) {
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(data[i]['barang'] ?? "-"),
              subtitle: Text("Peminjam: ${data[i]['user'] ?? "-"}"),
              trailing: ElevatedButton(
                onPressed: () {},
                child: const Text("Setujui"),
              ),
            ),
          );
        },
      ),
    );
  }
}

//
// ================= LAPORAN + CETAK STRUK =================
//
class LaporanPage extends StatelessWidget {
  const LaporanPage({super.key});

  void cetakStruk(BuildContext context, Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Struk Peminjaman"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row("Barang", data['barang'] ?? "-"),
            _row("Peminjam", data['user'] ?? "-"),
            _row("Status", data['status'] ?? "-"),
            _row("Denda", "Rp ${data['denda'] ?? '0'}"),
            const Divider(),
            const Text(
              "Terima kasih telah menggunakan layanan kami",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Tutup")),
          ElevatedButton.icon(
            icon: const Icon(Icons.print),
            label: const Text("Cetak"),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Struk berhasil dicetak 🧾")),
              );
            },
          )
        ],
      ),
    );
  }

  Widget _row(String a, String b) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(a, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(b),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final laporan = [
      {"barang": "Laptop", "user": "Andi", "status": "Dikembalikan", "denda": "0"},
      {"barang": "Proyektor", "user": "Budi", "status": "Terlambat", "denda": "20000"},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Laporan Transaksi")),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: laporan.length,
        itemBuilder: (_, i) {
          final data = laporan[i];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long, color: Colors.indigo),
              title: Text(data['barang'] ?? "-"),
              subtitle: Text("Peminjam: ${data['user'] ?? "-"}"),
              trailing: ElevatedButton(
                child: const Text("Cetak"),
                onPressed: () => cetakStruk(context, data),
              ),
            ),
          );
        },
      ),
    );
  }
}

//
// ================= DENDA =================
//
class DendaPage extends StatelessWidget {
  const DendaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pengaturan Denda")),
      body: const ListTile(
        leading: Icon(Icons.money),
        title: Text("Denda per hari"),
        subtitle: Text("Rp 10.000"),
      ),
    );
  }
}

//
// ================= TOTAL ALAT =================
//
class TotalAlatPage extends StatelessWidget {
  const TotalAlatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text("Data alat tampil di sini")),
    );
  }
}

//
// ================= PROFIL ADMIN =================
//
class AdminProfilPage extends StatelessWidget {
  const AdminProfilPage({super.key});

  Future<void> logout(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const login_page.LoginPage()), // ✅ pakai alias
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profil Admin")),
      body: Center(
        child: ElevatedButton.icon(
          icon: const Icon(Icons.logout),
          label: const Text("Logout"),
          onPressed: () => logout(context),
        ),
      ),
    );
  }
}
