import 'package:flutter/material.dart';

class CekStokObatPage extends StatelessWidget {
  const CekStokObatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Cek Stok Obat")),
      body: const Center(
        child: Text("Halaman Cek Stok Obat", style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
