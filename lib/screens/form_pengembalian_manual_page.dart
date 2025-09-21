import 'package:flutter/material.dart';
import '../models/barang.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'package:provider/provider.dart';

class FormPengembalianManualPage extends StatefulWidget {
  const FormPengembalianManualPage({Key? key}) : super(key: key);

  @override
  State<FormPengembalianManualPage> createState() =>
      _FormPengembalianManualPageState();
}

class _FormPengembalianManualPageState extends State<FormPengembalianManualPage> {
  final _formKey = GlobalKey<FormState>();

  List<Barang> barangList = [];
  Barang? selectedBarang;
  final _jumlahController = TextEditingController();
  final _keteranganController = TextEditingController();
  DateTime? tanggalKembali;

  late ApiService apiService;
  bool isLoadingBarang = true;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    apiService = authProvider.apiService;
    _fetchBarangDipinjam();
    tanggalKembali = DateTime.now();
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _fetchBarangDipinjam() async {
    setState(() => isLoadingBarang = true);
    try {
      final data = await apiService.fetchBarangDipinjam();
      setState(() {
        barangList = data;
        isLoadingBarang = false;
      });
    } catch (e) {
      setState(() => isLoadingBarang = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal mengambil data barang: $e')));
    }
  }

  Future<void> _pickTanggalKembali() async {
    final date = await showDatePicker(
      context: context,
      initialDate: tanggalKembali ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        tanggalKembali = date;
      });
    }
  }

  Future<void> _submitPengembalian() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedBarang == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Barang harus dipilih')));
      return;
    }

    setState(() => isSubmitting = true);

    final body = {
      'id_barang': selectedBarang!.idBarang,
      'jumlah': int.parse(_jumlahController.text),
      'tanggal_kembali': tanggalKembali!.toIso8601String().split('T')[0],
      'keterangan': _keteranganController.text,
    };

    bool success = await apiService.postPengembalianCustom(body);

    setState(() => isSubmitting = false);

    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengembalian berhasil diproses')));
      Navigator.pop(context);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memproses pengembalian')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Form Pengembalian Manual')),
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
                                child: Text('${b.namaBarang} (Jumlah Pinjam: ${b.jumlah})'),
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
                      decoration:
                          const InputDecoration(labelText: 'Jumlah Dikembalikan'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Jumlah harus diisi';
                        }
                        if (int.tryParse(value) == null || int.parse(value) <= 0) {
                          return 'Jumlah tidak valid';
                        }
                        if (selectedBarang != null &&
                            int.parse(value) > selectedBarang!.jumlah) {
                          return 'Jumlah melebihi jumlah pinjam';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: const Text('Tanggal Kembali'),
                      subtitle: Text(tanggalKembali != null
                          ? tanggalKembali!.toLocal().toString().split(' ')[0]
                          : 'Pilih tanggal'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _pickTanggalKembali,
                    ),
                    TextFormField(
                      controller: _keteranganController,
                      decoration:
                          const InputDecoration(labelText: 'Keterangan (opsional)'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    isSubmitting
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(
                            onPressed: _submitPengembalian,
                            child: const Text('Ajukan Pengembalian'),
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}
