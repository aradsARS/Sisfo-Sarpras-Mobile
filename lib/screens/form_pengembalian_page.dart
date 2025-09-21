import 'package:flutter/material.dart';
import '../models/peminjaman.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'package:provider/provider.dart';

class FormPengembalianPage extends StatefulWidget {
  final Peminjaman peminjaman;

  const FormPengembalianPage({Key? key, required this.peminjaman}) : super(key: key);

  @override
  State<FormPengembalianPage> createState() => _FormPengembalianPageState();
}

class _FormPengembalianPageState extends State<FormPengembalianPage> {
  final _formKey = GlobalKey<FormState>();
  final _keteranganController = TextEditingController();
  final _jumlahController = TextEditingController();

  bool isSubmitting = false;
  DateTime? tanggalKembali;

  late ApiService apiService;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    apiService = authProvider.apiService;

    // Isi otomatis jumlah dan tanggal kembali default hari ini
    _jumlahController.text = widget.peminjaman.jumlah.toString();
    tanggalKembali = DateTime.now();
  }

  @override
  void dispose() {
    _keteranganController.dispose();
    _jumlahController.dispose();
    super.dispose();
  }

  Future<void> _pickTanggalKembali() async {
    final date = await showDatePicker(
      context: context,
      initialDate: tanggalKembali ?? DateTime.now(),
      firstDate: widget.peminjaman.tanggalPinjam,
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

  setState(() => isSubmitting = true);

  try {
    final body = {
      'id_peminjaman': widget.peminjaman.idPeminjaman,
      'tanggal_kembali': tanggalKembali!.toIso8601String().split('T')[0],
      'keterangan': _keteranganController.text,
    };

    print('Request Body: $body'); // Debugging

    bool success = await apiService.postPengembalianCustom(body);

    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengembalian berhasil diproses')),
      );
      Navigator.pop(context);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memproses pengembalian')),
      );
    }
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: ${e.toString()}')),
    );
  } finally {
    if (mounted) {
      setState(() => isSubmitting = false);
    }
  }
}

  @override
  Widget build(BuildContext context) {
    final pinjam = widget.peminjaman;

    return Scaffold(
      appBar: AppBar(title: const Text('Form Pengembalian')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text('Barang: ${pinjam.namaBarang ?? "Tidak diketahui"}',
                  style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 12),
              Text('Jumlah dipinjam: ${pinjam.jumlah}'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _jumlahController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Jumlah Dikembalikan'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Jumlah harus diisi';
                  }
                  final intValue = int.tryParse(value);
                  if (intValue == null || intValue <= 0) {
                    return 'Jumlah tidak valid';
                  }
                  if (intValue > pinjam.jumlah) {
                    return 'Jumlah tidak boleh lebih dari jumlah dipinjam';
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
                decoration: const InputDecoration(labelText: 'Keterangan (opsional)'),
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
