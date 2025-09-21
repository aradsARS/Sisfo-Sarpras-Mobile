import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/barang.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class FormPeminjamanPage extends StatefulWidget {
  const FormPeminjamanPage({super.key});

  @override
  State<FormPeminjamanPage> createState() => _FormPeminjamanPageState();
}

class _FormPeminjamanPageState extends State<FormPeminjamanPage> {
  final _formKey = GlobalKey<FormState>();
  List<Barang> barangList = [];
  Barang? selectedBarang;
  final _jumlahController = TextEditingController();
  final _keteranganController = TextEditingController();
  DateTime? tanggalPinjam;

  late ApiService apiService;
  bool isLoadingBarang = true;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    apiService = authProvider.apiService;
    _fetchBarang();
    tanggalPinjam = DateTime.now();
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    _keteranganController.dispose();
    super.dispose();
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
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengambil data barang: $e')));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedBarang == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Barang harus dipilih')));
      return;
    }

    setState(() => isSubmitting = true);

    // Kirim data peminjaman dengan status menunggu
    final body = {
      'id_barang': selectedBarang!.idBarang,
      'jumlah': int.parse(_jumlahController.text),
      'tanggal_pinjam': tanggalPinjam!.toIso8601String().split('T')[0],
      'keterangan': _keteranganController.text,
      'status': 'dipinjam',      // otomatis menunggu
      'label_status': 'menunggu' // otomatis menunggu
    };

    final success = await apiService.postPeminjamanCustom(body);

    setState(() => isSubmitting = false);

    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Peminjaman berhasil diajukan, tunggu persetujuan admin')));
      Navigator.pop(context);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengajukan peminjaman')));
    }
  }

  Future<void> _pickTanggalPinjam() async {
    final date = await showDatePicker(
      context: context,
      initialDate: tanggalPinjam ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        tanggalPinjam = date;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Form Peminjaman')),
      body: isLoadingBarang
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    DropdownButtonFormField<Barang>(
                      decoration: const InputDecoration(labelText: 'Pilih Barang'),
                      items: barangList
                          .map((b) => DropdownMenuItem(
                                value: b,
                                child: Text('${b.namaBarang} (Stok: ${b.tersedia})'),
                              ))
                          .toList(),
                      onChanged: (b) {
                        setState(() {
                          selectedBarang = b;
                        });
                      },
                      validator: (value) =>
                          value == null ? 'Barang harus dipilih' : null,
                    ),
                    TextFormField(
                      controller: _jumlahController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Jumlah'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Jumlah harus diisi';
                        }
                        if (int.tryParse(value) == null || int.parse(value) <= 0) {
                          return 'Jumlah tidak valid';
                        }
                        if (selectedBarang != null &&
                            int.parse(value) > selectedBarang!.tersedia) {
                          return 'Jumlah melebihi stok tersedia';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _keteranganController,
                      decoration: const InputDecoration(labelText: 'Keterangan'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: const Text('Tanggal Pinjam'),
                      subtitle: Text(tanggalPinjam != null
                          ? tanggalPinjam!.toLocal().toString().split(' ')[0]
                          : 'Pilih tanggal'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _pickTanggalPinjam,
                    ),
                    const SizedBox(height: 24),
                    isSubmitting
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(
                            onPressed: _submit,
                            child: const Text('Ajukan Peminjaman'),
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}
