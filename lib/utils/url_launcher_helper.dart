import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre [url] en una app externa (navegador, cliente de correo, etc.).
///
/// Centraliza la lógica que antes estaba duplicada en NewsScreen,
/// UniversitiesScreen y AboutScreen. Si no se puede abrir, muestra un
/// SnackBar (el tema global ya lo hace flotante y respeta el área segura
/// inferior, ver [AppTheme.theme]).
Future<void> abrirUrl(BuildContext context, String url) async {
  final uri = Uri.parse(url);
  final abierto = await canLaunchUrl(uri) &&
      await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!abierto && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No se pudo abrir el enlace.')),
    );
  }
}
