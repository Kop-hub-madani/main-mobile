


import 'dart:async';

import 'package:flutter/material.dart';

import '../models/koperasi.dart';
import '../services/signup_lookup_service.dart';
import '../theme/app_theme.dart';

/// Buka bottom sheet pencarian koperasi (endpoint publik `GET
/// /api/v1/auth/koperasi`, tidak perlu login). Mengembalikan `null` bila
/// dibatalkan.
Future<Koperasi?> pilihKoperasi(BuildContext context) {
  return showModalBottomSheet<Koperasi>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _KoperasiPickerSheet(),
  );
}

class _KoperasiPickerSheet extends StatefulWidget {
  const _KoperasiPickerSheet();

  @override
  State<_KoperasiPickerSheet> createState() => _KoperasiPickerSheetState();
}

class _KoperasiPickerSheetState extends State<_KoperasiPickerSheet> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  List<Koperasi>? _hasil;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cari('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _cari(q));
  }

  Future<void> _cari(String q) async {
    setState(() {
      _hasil = null;
      _error = null;
    });
    try {
      final hasil = await SignupLookupService.instance.listKoperasi(q: q);
      if (mounted) setState(() => _hasil = hasil);
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal memuat daftar koperasi');
    }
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
                    'Pilih Koperasi',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchCtrl,
                  onChanged: _onChanged,
                  decoration: InputDecoration(
                    hintText: 'Cari nama koperasi...',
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
    if (_hasil == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_hasil!.isEmpty) {
      return const Center(
        child: Text(
          'Koperasi tidak ditemukan',
          style: TextStyle(color: AppTheme.abu),
        ),
      );
    }
    return ListView.separated(
      controller: scrollController,
      itemCount: _hasil!.length,
      separatorBuilder: (_, unused) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final k = _hasil![i];
        return ListTile(
          title: Text(
            k.namaKoperasi,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(k.koperasiRef, style: const TextStyle(fontSize: 12)),
          onTap: () => Navigator.of(context).pop(k),
        );
      },
    );
  }
}
