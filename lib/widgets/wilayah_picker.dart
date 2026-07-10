import 'package:flutter/material.dart';

import '../models/wilayah.dart';
import '../services/signup_lookup_service.dart';
import '../theme/app_theme.dart';

/// Buka bottom sheet pemilihan wilayah untuk sebuah koperasi (endpoint
/// publik `GET /api/v1/auth/koperasi/{ref}/wilayah`). Mengembalikan `null`
/// bila dibatalkan.
Future<Wilayah?> pilihWilayah(BuildContext context, String koperasiRef) {
  return showModalBottomSheet<Wilayah>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _WilayahPickerSheet(koperasiRef: koperasiRef),
  );
}

class _WilayahPickerSheet extends StatefulWidget {
  const _WilayahPickerSheet({required this.koperasiRef});

  final String koperasiRef;

  @override
  State<_WilayahPickerSheet> createState() => _WilayahPickerSheetState();
}

class _WilayahPickerSheetState extends State<_WilayahPickerSheet> {
  List<Wilayah>? _semua;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final hasil = await SignupLookupService.instance.listWilayah(
        widget.koperasiRef,
      );
      if (mounted) setState(() => _semua = hasil);
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal memuat daftar wilayah');
    }
  }

  List<Wilayah> get _tersaring {
    final semua = _semua ?? const <Wilayah>[];
    if (_query.trim().isEmpty) return semua;
    final q = _query.toLowerCase();
    return semua.where((w) => w.label.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Pilih Wilayah',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Cari desa/kecamatan...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(child: _buildBody(scrollController)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(ScrollController scrollController) {
    if (_error != null) {
      return Center(
        child: Text(_error!, style: const TextStyle(color: AppTheme.merah)),
      );
    }
    if (_semua == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final tersaring = _tersaring;
    if (tersaring.isEmpty) {
      return const Center(
        child: Text(
          'Wilayah tidak ditemukan',
          style: TextStyle(color: AppTheme.abu),
        ),
      );
    }
    return ListView.separated(
      controller: scrollController,
      itemCount: tersaring.length,
      separatorBuilder: (_, unused) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final w = tersaring[i];
        return ListTile(
          title: Text(
            w.label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(w.kodeWilayah, style: const TextStyle(fontSize: 12)),
          onTap: () => Navigator.of(context).pop(w),
        );
      },
    );
  }
}
