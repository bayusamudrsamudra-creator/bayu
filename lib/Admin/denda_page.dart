import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DendaPage extends StatelessWidget {
  const DendaPage({super.key});

  int hitungDenda(int hariTerlambat) {
    const dendaPerHari = 5000;
    return hariTerlambat * dendaPerHari;
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pengaturan Denda"),
      ),
      body: FutureBuilder(
        future: supabase.from('peminjaman').select(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data as List;

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final terlambat = data[index]['hari_terlambat'] ?? 0;
              final denda = hitungDenda(terlambat);

              return Card(
                child: ListTile(
                  title: Text(
                      "Peminjaman ID: ${data[index]['id']}"),
                  subtitle: Text(
                      "Terlambat: $terlambat hari\nDenda: Rp $denda"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
