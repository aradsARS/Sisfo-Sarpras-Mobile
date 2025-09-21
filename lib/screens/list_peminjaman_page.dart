import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/peminjaman.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'form_pengembalian_page.dart';

class ListPeminjamanPage extends StatefulWidget {
  const ListPeminjamanPage({super.key});

  @override
  State<ListPeminjamanPage> createState() => _ListPeminjamanPageState();
}

class _ListPeminjamanPageState extends State<ListPeminjamanPage> {
  late ApiService apiService;
  List<Peminjaman> peminjamanList = [];
  bool isLoadingPeminjaman = true;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    apiService = authProvider.apiService;

    _fetchPeminjaman();
  }

  Future<void> _fetchPeminjaman() async {
    setState(() => isLoadingPeminjaman = true);
    try {
      final data = await apiService.fetchPeminjaman();
      setState(() {
        peminjamanList = data;
        isLoadingPeminjaman = false;
      });
    } catch (e) {
      setState(() => isLoadingPeminjaman = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mengambil data peminjaman: $e')));
    }
  }

  void _navigateToPengembalian(Peminjaman peminjaman) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormPengembalianPage(peminjaman: peminjaman),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Peminjaman'),
      ),
      body: isLoadingPeminjaman
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchPeminjaman,
              child: peminjamanList.isEmpty
                  ? const Center(child: Text('Belum ada data peminjaman'))
                  : ListView.builder(
                      itemCount: peminjamanList.length,
                      itemBuilder: (context, index) {
                        final pinjam = peminjamanList[index];

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pinjam.namaBarang ?? 'Barang tidak diketahui',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text('Jumlah: ${pinjam.jumlah}'),
                                Text('Tanggal Pinjam: ${pinjam.tanggalPinjam.toLocal().toString().split(' ')[0]}'),
                                Text('Tanggal Kembali: ${pinjam.tanggalKembali != null ? pinjam.tanggalKembali!.toLocal().toString().split(' ')[0] : '-'}'),
                                Text('Status: ${pinjam.status}'),
                                if (pinjam.keterangan != null && pinjam.keterangan!.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text('Keterangan: ${pinjam.keterangan}'),
                                  ),
                                if (pinjam.status == 'dipinjam')
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      icon: const Icon(Icons.assignment_return),
                                      label: const Text('Kembalikan'),
                                      onPressed: () => _navigateToPengembalian(pinjam),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}