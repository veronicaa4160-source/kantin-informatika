import 'package:flutter/material.dart';

import 'halaman_menu.dart';

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int _indeksTab = 0;

  static const List<Widget> _isiTab = [
    HalamanMenu(),
    Center(child: Text('Keranjang masih kosong')),
    Center(child: Text('Halaman akun')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isiTab[_indeksTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeksTab,
        onDestinationSelected: (indeks) {
          setState(() => _indeksTab = indeks);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart),
            label: 'Keranjang',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Akun',
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Text('Kantin Informatika'),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Tentang'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/tentang');
              },
            ),
          ],
        ),
      ),
    );
  }
}
