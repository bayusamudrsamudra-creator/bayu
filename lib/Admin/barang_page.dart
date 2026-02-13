import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'YOUR_SUPABASE_URL',
    anonKey: 'YOUR_SUPABASE_ANON_KEY',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Admin Dashboard',
      home: const AdminDashboard(),
    );
  }
}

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
    BarangPage(),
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
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard), label: "Dashboard"),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.indigo,
      ),
      body: const Center(
        child: Text("Selamat datang di Admin Dashboard"),
      ),
    );
  }
}

//
// ================= BARANG PAGE =================
//
class BarangPage extends StatefulWidget {
  const BarangPage({super.key});

  @override
  State<BarangPage> createState() => _BarangPageState();
}

class _BarangPageState extends State<BarangPage> {
  final supabase = Supabase.instance.client;

  Future<List> getBarang() async {
    final response = await supabase.from('barang').select();
    return response;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Data Barang"),
        backgroundColor: Colors.indigo,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TambahBarangPage()),
          ).then((_) => setState(() {}));
        },
      ),
      body: FutureBuilder(
        future: getBarang(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada data barang"));
          }

          final data = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: data.length,
            itemBuilder: (_, i) {
              final barang = data[i];
              final tersedia = barang['stok'] > 0;
              final fotoUrl = barang['foto'];

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo.shade50,
                    backgroundImage:
                        fotoUrl != null ? NetworkImage(fotoUrl) : null,
                    child: fotoUrl == null
                        ? const Icon(Icons.inventory, color: Colors.indigo)
                        : null,
                  ),
                  title: Text(barang['nama'],
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle:
                      Text(tersedia ? "Tersedia: ${barang['stok']}" : "Habis"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

//
// ================= TAMBAH BARANG PAGE =================
//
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
  bool isLoading = false;

  Future<void> pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      pickedImage = await pickedFile.readAsBytes();
      setState(() {});
    }
  }

  Future<void> tambahBarang() async {
    if (namaController.text.isEmpty || stokController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nama dan stok harus diisi")),
      );
      return;
    }

    setState(() => isLoading = true);
    String? fotoUrl;

    if (pickedImage != null) {
      final fileName = "${DateTime.now().millisecondsSinceEpoch}.png";
      try {
        await supabase.storage
            .from('alat')
            .uploadBinary('images/$fileName', pickedImage!);
        fotoUrl =
            supabase.storage.from('alat').getPublicUrl('images/$fileName');
      } catch (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Upload gagal: $e")));
        setState(() => isLoading = false);
        return;
      }
    }

    await supabase.from('barang').insert({
      'nama': namaController.text,
      'stok': int.tryParse(stokController.text) ?? 0,
      'foto': fotoUrl,
    });

    setState(() => isLoading = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Tambah Barang"), backgroundColor: Colors.indigo),
      body: SingleChildScrollView(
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
                : const SizedBox(
                    height: 120, child: Center(child: Text("Belum ada foto"))),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.add_a_photo),
              label: const Text("Pilih Foto"),
              onPressed: pickImage,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Simpan"),
              onPressed: tambahBarang,
            ),
          ],
        ),
      ),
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
      MaterialPageRoute(builder: (_) => const LoginPage()),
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

//
// ================= LOGIN PAGE =================
//
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text("Halaman Login (buat sendiri sesuai kebutuhan)"),
      ),
    );
  }
}
