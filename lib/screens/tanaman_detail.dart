import 'package:flutter/material.dart';
import '../model/tanaman.dart';
import '../services/tanaman_service.dart';
import '../theme/app_colors.dart';
import 'tanaman_insert.dart';

class TanamanDetail extends StatefulWidget {
  final Tanaman tanaman;

  const TanamanDetail({super.key, required this.tanaman});

  @override
  State<TanamanDetail> createState() => _TanamanDetailState();
}

class _TanamanDetailState extends State<TanamanDetail> {
  bool _isDeleting = false;

  void _konfirmasiHapus(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Tanaman"),
        content: Text(
            "Apakah Anda yakin ingin menghapus ${widget.tanaman.namaTanaman}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context); // Tutup dialog
              _prosesHapus();
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }

  Future<void> _prosesHapus() async {
    setState(() {
      _isDeleting = true;
    });

    try {
      await TanamanService.deleteTanaman(widget.tanaman.idTanaman);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Tanaman "${widget.tanaman.namaTanaman}" berhasil dihapus!'),
            backgroundColor: AppColors.error,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus tanaman: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tanaman = widget.tanaman;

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
            const Text(
              "Detail Tanaman",
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          // Tombol Edit
          IconButton(
            icon: const Icon(Icons.edit, color: AppColors.primary),
            tooltip: 'Edit Tanaman',
            onPressed: _isDeleting
                ? null
                : () async {
                    final hasil = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TanamanInsert(tanaman: tanaman),
                      ),
                    );

                    if (hasil == true && context.mounted) {
                      Navigator.pop(context, true);
                    }
                  },
          ),
          // Tombol Hapus
          IconButton(
            icon: _isDeleting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.error,
                    ),
                  )
                : const Icon(Icons.delete, color: AppColors.error),
            tooltip: 'Hapus Tanaman',
            onPressed: _isDeleting ? null : () => _konfirmasiHapus(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              color: const Color(0xFFF9FBFB),
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.eco,
                            color: AppColors.primary,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tanaman.namaTanaman,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tanaman.jenisTanaman,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32),
                    _buildDetailRow("ID Tanaman", tanaman.idTanaman),
                    const SizedBox(height: 12),
                    _buildDetailRow("Tanggal Tanam", tanaman.tanggalTanam),
                    const SizedBox(height: 12),
                    _buildDetailRow("Umur Panen", "${tanaman.umurPanen} Hari"),
                    const SizedBox(height: 12),
                    _buildDetailRow("Status", tanaman.status, isStatus: true),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isStatus = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (isStatus)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: value.toLowerCase() == 'aktif'
                  ? const Color(0xFFE8F5E9)
                  : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: value.toLowerCase() == 'aktif'
                    ? AppColors.primary
                    : Colors.black54,
              ),
            ),
          )
        else
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
      ],
    );
  }
}
