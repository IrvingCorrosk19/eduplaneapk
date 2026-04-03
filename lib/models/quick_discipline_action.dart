import 'package:flutter/material.dart';

/// Acción rápida desde el detalle del escaneo (mapea a etiquetas del catálogo del servidor).
class QuickDisciplineAction {
  final String label;
  final List<String> disciplineActions;
  final IconData icon;

  const QuickDisciplineAction({
    required this.label,
    required this.disciplineActions,
    required this.icon,
  });
}
