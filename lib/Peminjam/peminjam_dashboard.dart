import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PeminjamDashboard extends StatefulWidget {
  const PeminjamDashboard({super.key});

  @override
  State<PeminjamDashboard> createState() => _PeminjamDashboardState();
}

class _PeminjamDashboardState extends State<PeminjamDashboard> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> items = [];
  List<Map<String, dynamic>> borrowings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  Future<void> refreshData() async {
    setState(() => isLoading = true);
    try {
      final resItems = await supabase.from('alat').select('*').order('nama');
      final resBorrow = await supabase.from('alat').select('*').eq('is_available', false);
      
      setState(() {
        items = List<Map<String, dynamic>>.from(resItems);
        borrowings = List<Map<String, dynamic>>.from(resBorrow);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD), // Warna latar belakang modern
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text("Inventory App", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(onPressed: refreshData, icon: const Icon(Icons.refresh, color: Colors.blue)),
        ],
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SECTION: PEMINJAMAN AKTIF (Warna Soft Orange)
                const Text("Peminjaman Aktif", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (borrowings.isEmpty) 
                  _buildEmptyCard("Belum ada alat yang dipinjam")
                else 
                  ...borrowings.map((b) => _buildActiveCard(b)),

                const SizedBox(height: 30),

                // SECTION: ALAT TERSEDIA (Grid View - Warna Soft Green)
                const Text("Alat Tersedia", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, 
                    crossAxisSpacing: 15, 
                    mainAxisSpacing: 15,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) => _buildGridItem(items[index]),
                ),
              
                const SizedBox(height: 30),
              
                // SECTION: MENU (Tetap Sesuai Permintaan)
                const Text("Menu Pengelolaan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _menuItem(Icons.check_circle, "Setujui", Colors.green),
                    const SizedBox(width: 10),
                    _menuItem(Icons.history, "Pantau", Colors.orange),
                    const SizedBox(width: 10),
                    _menuItem(Icons.print, "Laporan", Colors.blue),
                  ],
                ),
              ],
            ),
          ),
    );
  }

  // Widget untuk Card Peminjaman Aktif
  Widget _buildActiveCard(Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1EB), // Soft Orange pastel
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(Icons.alarm, color: Colors.orange),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['nama'] ?? 'Alat', style: const TextStyle(fontWeight: FontWeight.bold)),
                const Text("Status: Sedang Dipinjam", style: TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _kembalikan(data),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: StadiumBorder()),
            child: const Text("Kembalikan", style: TextStyle(fontSize: 11, color: Colors.white)),
          )
        ],
      ),
    );
  }

  // Widget untuk Grid Item Alat
  Widget _buildGridItem(Map<String, dynamic> item) {
    bool ada = (item['stok'] ?? 0) > 0;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: ada ? const Color(0xFFE8F5E9) : const Color(0xFFF1F1F1), // Hijau pastel jika ada
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.inventory_2_outlined, color: Colors.black26, size: 30),
          const Spacer(),
          Text(item['nama'] ?? "Alat", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          Text("Stok: ${item['stok']}", style: const TextStyle(fontSize: 12, color: Colors.black45)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: ada ? () => _pinjam(item) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white, 
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(ada ? "Pinjam" : "Habis", style: const TextStyle(fontSize: 12)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildEmptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Text(text, style: const TextStyle(color: Colors.grey)),
    );
  }

  Widget _menuItem(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 5),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  // LOGIKA PEMINJAMAN
  Future<void> _pinjam(Map<String, dynamic> item) async {
    int s = item['stok'] ?? 0;
    await supabase.from('alat').update({'stok': s - 1, 'is_available': (s - 1) > 0}).eq('id', item['id']);
    refreshData();
  }

  // LOGIKA PENGEMBALIAN
  Future<void> _kembalikan(Map<String, dynamic> item) async {
    int s = item['stok'] ?? 0;
    await supabase.from('alat').update({'stok': s + 1, 'is_available': true}).eq('id', item['id']);
    refreshData();
  }
}