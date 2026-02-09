import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';

class TambahBarangPage extends StatefulWidget {
  const TambahBarangPage({super.key});

  @override
  State<TambahBarangPage> createState() => _TambahBarangPageState();
}

class _TambahBarangPageState extends State<TambahBarangPage> {
  final supabase = Supabase.instance.client;
  final picker = ImagePicker();

  final TextEditingController namaController = TextEditingController();
  final TextEditingController stokController = TextEditingController();
  Uint8List? pickedImage;

  // Pilih gambar dari gallery
  Future<void> pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      pickedImage = await pickedFile.readAsBytes();
      setState(() {});
    }
  }

  // Simpan barang
  Future<void> tambahBarang() async {
    String? fotoUrl;

    if (pickedImage != null) {
      final fileName = "${DateTime.now().millisecondsSinceEpoch}.png";

      try {
        // Upload foto ke Supabase Storage
        await supabase.storage.from('barang').uploadBinary('images/$fileName', pickedImage!);

        // Dapatkan URL publik (versi terbaru Supabase)
        fotoUrl = supabase.storage.from('barang').getPublicUrl('images/$fileName');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Upload foto gagal: $e")),
        );
        return;
      }
    }

    // Simpan data barang ke tabel 'barang'
    await supabase.from('barang').insert({
      'nama': namaController.text,
      'stok': int.tryParse(stokController.text) ?? 0,
      'foto': fotoUrl,
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Barang"), backgroundColor: Colors.indigo),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: namaController,
              decoration: const InputDecoration(labelText: "Nama Barang"),
            ),
            TextField(
              controller: stokController,
              decoration: const InputDecoration(labelText: "Stok"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            pickedImage != null
                ? Image.memory(pickedImage!, height: 120)
                : const SizedBox(height: 120, child: Center(child: Text("Belum ada foto"))),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.add_a_photo),
              label: const Text("Pilih Foto"),
              onPressed: pickImage,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text("Simpan"),
              onPressed: tambahBarang,
            ),
          ],
        ),
      ),
    );
  }
}
