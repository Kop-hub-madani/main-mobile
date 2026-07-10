import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Field bergaya sama seperti [AuthTextField] (pill, label di atas), tapi
/// membuka daftar pilihan lewat modal bottom sheet saat disentuh, alih-alih
/// keyboard — dipakai untuk memilih Koperasi/Wilayah dari daftar server.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.hint,
    required this.selectedLabel,
    required this.onTap,
    this.enabled = true,
    this.errorText,
  });

  final String label;
  final String hint;
  final String? selectedLabel;
  final VoidCallback onTap;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final adaError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.abu)),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: enabled ? Colors.white : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: adaError
                    ? AppTheme.merah
                    : const Color(0xFFE0E0E0),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedLabel ?? hint,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      color: selectedLabel != null
                          ? Colors.black87
                          : const Color(0xFFBDBDBD),
                    ),
                  ),
                ),
                Icon(
                  Icons.expand_more_rounded,
                  color: enabled ? AppTheme.abu : const Color(0xFFBDBDBD),
                ),
              ],
            ),
          ),
        ),
        if (adaError) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              errorText!,
              style: const TextStyle(fontSize: 12, color: AppTheme.merah),
            ),
          ),
        ],
      ],
    );
  }
}
