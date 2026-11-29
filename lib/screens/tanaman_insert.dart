import 'package:flutter/material.dart';
import '../model/tanaman.dart';
import '../services/tanaman_service.dart';
import '../theme/app_colors.dart';

class TanamanInsert extends StatefulWidget {
  final Tanaman? tanaman;

  const TanamanInsert({super.key, this.tanaman});

  @override
  State<TanamanInsert> createState() => _TanamanInsertState();
}

class _TanamanInsertState extends State<TanamanInsert> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _jenisController = TextEditingController();
  final TextEditingController _tanggalController = TextEditingController();
  final TextEditingController _umurController = TextEditingController();

  String _statusValue = 'Aktif';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Jika dalam mode edit (tanaman tidak null), isi controller dengan data lama
    if (widget.tanaman != null) {
      _namaController.text = widget.tanaman!.namaTanaman;
      _jenisController.text = widget.tanaman!.jenisTanaman;
      _tanggalController.text = widget.tanaman!.tanggalTanam;
      _umurController.text = widget.tanaman!.umurPanen.toString();
      _statusValue = widget.tanaman!.status;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _jenisController.dispose();
    _tanggalController.dispose();
    _umurController.dispose();
    super.dispose();
  }

  // Fungsi DatePicker untuk memilih tanggal tanam
  Future<void> _pilihTanggal(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        // Format DD/MM/YYYY sesuai slide 5
        _tanggalController.text =
            "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      });
    }
  }

  Future<void> _simpanData() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSaving = true;
      });

      final newTanaman = Tanaman(
        idTanaman: widget.tanaman?.idTanaman ?? '',
        namaTanaman: _namaController.text.trim(),
        jenisTanaman: _jenisController.text.trim(),
        tanggalTanam: _tanggalController.text.trim(),
        umurPanen: int.tryParse(_umurController.text.trim()) ?? 0,
        status: _statusValue,
      );

      try {
        if (widget.tanaman == null) {
          await TanamanService.insertTanaman(newTanaman);
        } else {
          await TanamanService.updateTanaman(newTanaman);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.tanaman == null
                    ? 'Tanaman "${newTanaman.namaTanaman}" berhasil ditambahkan!'
                    : 'Tanaman "${newTanaman.namaTanaman}" berhasil diperbarui!',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menyimpan: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Image.asset(
              'assets/logo.png',
              width: 28,
              height: 28,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.eco,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 8),
            // Dynamic Title sesuai Slide 11
            Text(
              widget.tanaman == null ? "Tambah Tanaman" : "Edit Tanaman",
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Field Nama Tanaman
              TextFormField(
                controller: _namaController,
                decoration: InputDecoration(
                  labelText: "Nama Tanaman",
                  hintText: "Contoh: Selada",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama tanaman tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field Jenis Tanaman
              TextFormField(
                controller: _jenisController,
                decoration: InputDecoration(
                  labelText: "Jenis Tanaman",
                  hintText: "Contoh: Sayuran Daun",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Jenis tanaman tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field Tanggal Tanam dengan DatePicker
              TextFormField(
                controller: _tanggalController,
                readOnly: true,
                onTap: () => _pilihTanggal(context),
                decoration: InputDecoration(
                  labelText: "Tanggal Tanam",
                  hintText: "DD/MM/YYYY",
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_month, color: AppColors.primary),
                    onPressed: () => _pilihTanggal(context),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Tanggal tanam harus dipilih';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field Umur Panen
              TextFormField(
                controller: _umurController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Umur Panen (Hari)",
                  hintText: "Contoh: 30",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Umur panen tidak boleh kosong';
                  }
                  if (int.tryParse(value.trim()) == null) {
                    return 'Umur panen harus berupa angka bulat';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Dropdown Status
              DropdownButtonFormField<String>(
                value: _statusValue,
                decoration: InputDecoration(
                  labelText: "Status",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'Aktif', child: Text('Aktif')),
                  DropdownMenuItem(value: 'Panen', child: Text('Panen')),
                  DropdownMenuItem(value: 'Gagal', child: Text('Gagal')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _statusValue = val;
                    });
                  }
                },
              ),
              const SizedBox(height: 28),

              // Tombol Simpan
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _isSaving ? null : _simpanData,
                  child: _isSaving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Simpan",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}