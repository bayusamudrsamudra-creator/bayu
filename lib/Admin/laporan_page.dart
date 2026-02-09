import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


class LaporanPage extends StatelessWidget {
  const LaporanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      appBar: AppBar(title: const Text("Laporan Transaksi")),
      body: FutureBuilder(
        future: supabase.from('peminjaman').select(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();
          final data = snapshot.data!;
          return ListView(
            children: data.map<Widget>((e) {
              return ListTile(
                title: Text("Barang: ${e['barang_id']}"),
                subtitle: Text("Denda: Rp ${e['denda']}"),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
