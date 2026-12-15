import 'package:flutter/material.dart';

class HalamanPesanan extends StatelessWidget {
  const HalamanPesanan({super.key});

  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)!.settings.arguments;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: Center(
        child: Text(
          'Pesanan #$id',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
