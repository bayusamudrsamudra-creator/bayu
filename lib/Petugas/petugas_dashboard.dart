import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PetugasDashboard extends StatefulWidget {
  const PetugasDashboard({super.key});

  @override
  State<PetugasDashboard> createState() => _PetugasDashboardState();
}

class _PetugasDashboardState extends State<PetugasDashboard> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    PetugasHomePage(),
    StatusPeminjamanPage(),
    DaftarAlatPage(),
    PetugasProfilPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: "Permintaan"),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: "Status"),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: "Alat"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
        ],
      ),
    );
  }
}

// ================= PERMINTAAN PEMINJAMAN =================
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
      final res = await supabase
          .from('alat') 
          .select()
          .order('id', ascending: false);

      setState(() {
        requests = List<Map<String, dynamic>>.from(res);
        loading = false;
      });
    } catch (e) {
      debugPrint("Error Fetch: $e");
      setState(() => loading = false);
    }
  }

  // FUNGSI MENGUBAH STATUS (Disetujui/Ditolak)
  Future<void> updateStatus(int id, bool status) async {
    await supabase
        .from('alat')
        .update({'is_available': status})
        .eq('id', id);
    fetchRequests();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Permintaan Peminjaman")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: requests.length,
              itemBuilder: (_, i) {
                final r = requests[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    title: Text("Barang: ${r['nama']}"),
                    subtitle: Text("Stok: ${r['stok']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.check, color: Colors.green),
                          onPressed: () => updateStatus(r['id'], false), // Setujui (is_available = false)
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () => updateStatus(r['id'], true), // Tolak/Kembali (is_available = true)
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

// ================= STATUS & PENGEMBALIAN =================
class StatusPeminjamanPage extends StatelessWidget {
  const StatusPeminjamanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    // FUNGSI MENGEMBALIKAN ALAT
    Future<void> kembalikan(int id, int currentStok) async {
      await supabase.from('alat').update({
        'stok': currentStok + 1,
        'is_available': true
      }).eq('id', id);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Alat Berhasil Dikembalikan")));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Status Peminjaman")),
      body: FutureBuilder(
        future: supabase.from('alat').select(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final data = snapshot.data as List;
          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (_, i) {
              final item = data[i];
              return ListTile(
                leading: const Icon(Icons.history),
                title: Text(item['nama']),
                subtitle: Text("Status: ${item['is_available'] == false ? 'Sedang Dipinjam' : 'Tersedia'}"),
                trailing: item['is_available'] == false 
                  ? ElevatedButton(
                      onPressed: () => kembalikan(item['id'], item['stok']),
                      child: const Text("Kembalikan"),
                    )
                  : null,
              );
            },
          );
        },
      ),
    );
  }
}

// ================= DAFTAR ALAT & AJUKAN PINJAM =================
class DaftarAlatPage extends StatelessWidget {
  const DaftarAlatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    Future<void> ajukanPinjam(int id, int currentStok) async {
      if (currentStok <= 0) return;
      await supabase.from('alat').update({
        'stok': currentStok - 1,
        'is_available': (currentStok - 1) > 0 ? true : false
      }).eq('id', id);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Peminjaman Berhasil Diajukan")));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Daftar Alat")),
      body: FutureBuilder(
        future: supabase.from('alat').select(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final data = snapshot.data as List;
          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (_, i) {
              final item = data[i];
              
              // TAMBAHKAN INI: Pengaman agar jika stok NULL di database, dianggap 0
              final int stok = item['stok'] ?? 0; 

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(Icons.inventory),
                  title: Text(item['nama'] ?? "Tanpa Nama"),
                  subtitle: Text("Stok: $stok"),
                  trailing: ElevatedButton(
                    // Menggunakan variabel 'stok' yang sudah aman dari NULL
                    onPressed: stok > 0 ? () => ajukanPinjam(item['id'], stok) : null,
                    child: Text(stok > 0 ? "Pinjam" : "Habis"),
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
// ================= PROFIL PETUGAS =================
class PetugasProfilPage extends StatelessWidget {
  const PetugasProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profil Petugas")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 50,
              child: Icon(Icons.person, size: 50),
            ),
            const SizedBox(height: 20),
            const Text("Petugas Inventaris", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text("Logout"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}