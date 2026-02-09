import 'package:flutter/material.dart';

class PersetujuanPage extends StatelessWidget {
  const PersetujuanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Persetujuan Peminjaman")),
      body: const Center(child: Text("Setujui / Tolak")),
    );
  }
}
