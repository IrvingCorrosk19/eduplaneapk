import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../services/discipline_service.dart';
import '../theme/app_theme.dart';
import '../utils/storage.dart';

class QuickIncidentDialog extends StatefulWidget {
  final String studentId;
  final String studentName;
  final String label;
  /// Al menos una etiqueta del catálogo (mismo texto que en el servidor).
  final List<String> disciplineActions;
  final VoidCallback onSuccess;
  final VoidCallback onCancel;

  const QuickIncidentDialog({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.label,
    required this.disciplineActions,
    required this.onSuccess,
    required this.onCancel,
  });

  @override
  State<QuickIncidentDialog> createState() => _QuickIncidentDialogState();
}

class _QuickIncidentDialogState extends State<QuickIncidentDialog> {
  final _descController = TextEditingController();
  File? _attachment;
  bool _submitting = false;

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(source: source);
      if (xfile != null && mounted) {
        setState(() => _attachment = File(xfile.path));
        HapticFeedback.mediumImpact();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tomar foto'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galería'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    HapticFeedback.mediumImpact();

    try {
      final jwt = await Storage.getToken();
      if (jwt == null || jwt.isEmpty) {
        throw Exception('No hay sesión activa. Inicie sesión.');
      }

      final teacherId = await Storage.getUserIdFromToken();
      if (teacherId == null || teacherId.isEmpty) {
        throw Exception('No se pudo obtener el usuario.');
      }

      if (widget.disciplineActions.isEmpty) {
        throw Exception('Acción disciplinaria no configurada.');
      }

      await DisciplineService.createDisciplineReport(
        studentId: widget.studentId,
        teacherId: teacherId,
        jwt: jwt,
        description: _descController.text.trim().isEmpty
            ? widget.label
            : _descController.text.trim(),
        category: 'Comportamiento',
        reportType: 'Comentario',
        status: 'Pendiente',
        disciplineActions: List<String>.from(widget.disciplineActions),
        attachment: _attachment,
      );

      if (mounted) widget.onSuccess();
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        String msg = e.toString().replaceFirst('Exception: ', '');
        if (msg.contains('SocketException') ||
            msg.contains('Connection refused') ||
            msg.contains('Failed host lookup')) {
          msg = 'Sin conexión. Verifique la red.';
        } else if (msg.contains('Timeout') || msg.contains('Tiempo de espera')) {
          msg = 'Tiempo de espera agotado. Revise la conexión.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.flash_on, color: AppTheme.primary, size: 28),
          const SizedBox(width: AppTheme.space8),
          Expanded(
            child: Text(
              widget.label,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.studentName,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              decoration: InputDecoration(
                labelText: 'Descripción (opcional)',
                hintText: 'Detalles adicionales...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _submitting ? null : _showImageSourceSheet,
              icon: Icon(
                _attachment != null ? Icons.check_circle : Icons.add_photo_alternate,
                color: AppTheme.primary,
                size: 20,
              ),
              label: Text(
                _attachment != null ? 'Cambiar foto' : 'Adjuntar foto (opcional)',
                style: TextStyle(color: AppTheme.primary),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : widget.onCancel,
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: _submitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text('Confirmar'),
        ),
      ],
    );
  }
}
