import 'package:flutter/material.dart';

class ContenidoPage extends StatelessWidget {
  const ContenidoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contenido'),
        backgroundColor: theme.appBarTheme.backgroundColor,
      ),
      body: const Center(
        child: Text(
          'Gestor de contenidos',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}