import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class LaporanPage extends StatelessWidget {
  const LaporanPage({super.key});

  // --- FUNGSI GENERATE PDF ---
  Future<void> _printPdf(List<dynamic> data) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("LAPORAN TRANSAKSI PEMINJAMAN",
                  style: pw.TextStyle(
                      fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text(
                  "Tanggal Cetak: ${DateTime.now().toString().substring(0, 16)}"),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headers: ['ID Barang', 'Peminjam', 'Denda', 'Status'],
                data: data
                    .map((e) => [
                          e['barang_id']?.toString() ?? '-',
                          e['peminjam']?.toString() ?? '-',
                          "Rp ${e['denda'] ?? 0}",
                          e['status']?.toString() ?? '-'
                        ])
                    .toList(),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Laporan Transaksi"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      // Menggunakan FutureBuilder untuk menampilkan list di layar
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: supabase.from('peminjaman').select(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return const Center(child: Text("Tidak ada data transaksi"));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final e = data[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 5),
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long,
                            color: Colors.indigo),
                        title: Text("Barang ID: ${e['barang_id']}"),
                        subtitle: Text(
                            "Peminjam: ${e['peminjam']}\nDenda: Rp ${e['denda']}"),
                        trailing: Text(e['status'] ?? '-',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue)),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      // TOMBOL UNTUK CETAK
      floatingActionButton: FutureBuilder<List<Map<String, dynamic>>>(
        future: supabase.from('peminjaman').select(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return FloatingActionButton.extended(
              onPressed: () => _printPdf(snapshot.data!),
              label: const Text("Cetak PDF"),
              icon: const Icon(Icons.picture_as_pdf),
              backgroundColor: Colors.redAccent,
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
