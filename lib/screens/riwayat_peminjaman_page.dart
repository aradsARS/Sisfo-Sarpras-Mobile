import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/peminjaman.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class RiwayatPeminjamanPage extends StatefulWidget {
  const RiwayatPeminjamanPage({super.key});

  @override
  State<RiwayatPeminjamanPage> createState() => _RiwayatPeminjamanPageState();
}

class _RiwayatPeminjamanPageState extends State<RiwayatPeminjamanPage> {
  late ApiService apiService;
  List<Peminjaman> riwayatPeminjamanList = [];
  bool isLoadingRiwayat = true;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    apiService = authProvider.apiService;

    _fetchRiwayatPeminjaman();
  }

  Future<void> _fetchRiwayatPeminjaman() async {
    setState(() => isLoadingRiwayat = true);
    try {
      final data = await apiService.fetchRiwayatPeminjaman();
      setState(() {
        riwayatPeminjamanList = data;
        isLoadingRiwayat = false;
      });
    } catch (e) {
      setState(() => isLoadingRiwayat = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mengambil riwayat peminjaman: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Peminjaman'),
      ),
      body: isLoadingRiwayat
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchRiwayatPeminjaman, // Perbaiki typo di sini
              child: riwayatPeminjamanList.isEmpty
                  ? const Center(child: Text('Belum ada riwayat peminjaman'))
                  : ListView.builder(
                      itemCount: riwayatPeminjamanList.length,
                      itemBuilder: (context, index) {
                        final pinjam = riwayatPeminjamanList[index];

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
                                Text('Kode Barang: ${pinjam.idBarang}'),
                                Text('Jumlah: ${pinjam.jumlah}'),
                                Text('Tanggal Pinjam: ${pinjam.tanggalPinjam.toLocal().toString().split(' ')[0]}'),
                                Text('Tanggal Kembali: ${pinjam.tanggalKembali != null ? pinjam.tanggalKembali!.toLocal().toString().split(' ')[0] : '-'}'),
                                Text('Status: ${pinjam.status}'),
                                if (pinjam.keterangan != null && pinjam.keterangan!.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text('Keterangan: ${pinjam.keterangan}'),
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