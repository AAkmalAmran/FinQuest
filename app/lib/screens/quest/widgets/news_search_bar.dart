import 'package:flutter/material.dart';

/// Rounded search input used to filter Quest financial news articles locally.
class NewsSearchBar extends StatelessWidget {
  const NewsSearchBar({
    super.key,
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Cari topik berita / tips...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear),
                tooltip: 'Hapus Pencarian',
                onPressed: onClear,
              ),
      ),
    );
  }
}
