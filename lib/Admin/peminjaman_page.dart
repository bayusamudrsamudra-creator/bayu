import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PeminjamanPage extends StatelessWidget {
  const PeminjamanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      appBar: AppBar(title: const Text("Peminjaman")),
      body: FutureBuilder(
        future: supabase.from('peminjaman').select(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();
          final data = snapshot.data!;
          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (_, i) {
              return Card(
                child: ListTile(
                  title: Text("Barang ID: ${data[i]['barang_id']}"),
                  subtitle: Text("Status: ${data[i]['status']}"),
                  trailing: ElevatedButton(
                    child: const Text("Setujui"),
                    onPressed: () async {
                      await supabase
                          .from('peminjaman')
                          .update({'status': 'disetujui'})
                          .eq('id', data[i]['id']);
                    },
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
