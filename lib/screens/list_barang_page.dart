import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/barang.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class ListBarangPage extends StatefulWidget {
  const ListBarangPage({super.key});

  @override
  State<ListBarangPage> createState() => _ListBarangPageState();
}

class _ListBarangPageState extends State<ListBarangPage> {
  late ApiService apiService;
  List<Barang> barangList = [];
  bool isLoadingBarang = true;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    apiService = authProvider.apiService;

    _fetchBarang();
  }

  Future<void> _fetchBarang() async {
    setState(() => isLoadingBarang = true);
    try {
      final data = await apiService.fetchBarang();
      setState(() {
        barangList = data;
        isLoadingBarang = false;
      });
    } catch (e) {
      setState(() => isLoadingBarang = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mengambil data barang: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Barang'),
      ),
      body: isLoadingBarang
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchBarang,
              child: ListView.builder(
                itemCount: barangList.length,
                itemBuilder: (context, index) {
                  final barang = barangList[index];
                  return ListTile(
                    leading: barang.gambar != null
                        ? Image.network(
                            barang.gambar!,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.inventory),
                    title: Text(barang.namaBarang),
                    subtitle: Text('${barang.kategori} - Tersedia: ${barang.tersedia}'),
                  );
                },
              ),
            ),
    );
  }
}