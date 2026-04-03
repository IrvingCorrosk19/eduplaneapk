import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/discipline_report.dart';

class DisciplineDetailScreen extends StatelessWidget {
  final DisciplineReport report;

  const DisciplineDetailScreen({
    super.key,
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D6EFD),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text('Detalle del reporte'),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection('Información del incidente', [
              _buildInfoCard(Icons.calendar_today, 'Fecha', report.date),
              _buildInfoCard(Icons.access_time, 'Hora', report.time),
              _buildInfoCard(Icons.category_outlined, 'Categoría', report.category),
              _buildInfoCard(Icons.label_outline, 'Tipo', report.type),
              _buildInfoCard(Icons.info_outline, 'Estado', report.status),
            ]),
            if (report.disciplineActions.isNotEmpty)
              _buildSection('Acciones observadas', [
                Card(
                  elevation: 2,
                  shadowColor: Colors.black.withValues(alpha: 0.06),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: report.disciplineActions
                          .map(
                            (a) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.check_circle_outline, size: 18, color: Colors.blue.shade700),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      a,
                                      style: TextStyle(fontSize: 14, color: Colors.grey.shade800, height: 1.35),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ]),
            _buildSection('Profesor', [
              _buildInfoCard(Icons.person_outline, 'Registrado por', report.teacher),
              if (report.subjectName != null && report.subjectName!.isNotEmpty)
                _buildInfoCard(Icons.subject, 'Asignatura', report.subjectName!),
            ]),
            _buildSection('Descripción', [
              Card(
                elevation: 2,
                shadowColor: Colors.black.withValues(alpha: 0.06),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    report.description.isNotEmpty ? report.description : 'Sin descripción',
                    style: TextStyle(fontSize: 15, color: Colors.grey.shade800, height: 1.5),
                  ),
                ),
              ),
            ]),
            if (_parseDocuments(report.documents).isNotEmpty)
              _buildSection('Archivos adjuntos', [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _parseDocuments(report.documents)
                      .map((name) => _buildAttachmentCard(name))
                      .toList(),
                ),
              ]),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0D6EFD),
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF0D6EFD).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: const Color(0xFF0D6EFD)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentCard(String fileName) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        constraints: const BoxConstraints(minWidth: 120, maxWidth: 160),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insert_drive_file, color: const Color(0xFF0D6EFD), size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                fileName,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _parseDocuments(String? documents) {
    if (documents == null || documents.isEmpty) return [];
    try {
      final decoded = jsonDecode(documents);
      if (decoded is List) {
        return decoded
            .map((e) => (e is Map && e['fileName'] != null) ? e['fileName'].toString() : '')
            .where((s) => s.isNotEmpty)
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
