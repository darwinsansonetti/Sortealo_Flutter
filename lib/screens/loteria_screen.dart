import 'package:flutter/material.dart';

class LoteriaScreen extends StatelessWidget {
  final String tipo;

  LoteriaScreen({required this.tipo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tipo)),
      body: Center(
        child: Text(
          'Pantalla de $tipo',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
