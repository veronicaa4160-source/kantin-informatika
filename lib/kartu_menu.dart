import 'package:flutter/material.dart';

import 'menu.dart';

// Kartu untuk tampilan daftar (ListView)
class KartuMenu extends StatelessWidget {
  const KartuMenu({super.key, required this.menu, this.onTap});

  final Menu menu;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          menu.kategori == 'minuman' ? Icons.local_cafe : Icons.restaurant,
          size: 30,
        ),
        title: Text(
          menu.nama,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(menu.kategori),
        trailing: Text('Rp${menu.harga}'),
        onTap: onTap,
      ),
    );
  }
}

// Kartu untuk tampilan petak (GridView)
class KartuMenuPetak extends StatelessWidget {
  const KartuMenuPetak({super.key, required this.menu});

  final Menu menu;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(
              menu.kategori == 'minuman' ? Icons.local_cafe : Icons.restaurant,
              size: 28,
            ),
            Text(
              menu.nama,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text('Rp${menu.harga}'),
          ],
        ),
      ),
    );
  }
}
