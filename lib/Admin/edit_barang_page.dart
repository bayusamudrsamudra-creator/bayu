import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditBarangPage extends StatelessWidget {
  final Map barang;

  const EditBarangPage({super.key, required this.barang});

  @override
  Widget build(BuildContext context) {
    final namaController =
        TextEditingController(text: barang['nama']);
    final stokController =
        TextEditingController(text: barang['stok'].toString());

    final supabase = Supabase.instance.client;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Barang"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                labelText: "Nama Barang",
              ),
            ),
            TextField(
              controller: stokController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Stok",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await supabase
                    .from('barang')
                    .update({
                      'nama': namaController.text,
                      'stok': int.parse(stokController.text),
                    })
                    .eq('id', barang['id']);

                Navigator.pop(context);
              },
              child: const Text("Simpan Perubahan"),
            ),
          ],
        ),
      ),
    );
  }
}
