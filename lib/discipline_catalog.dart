/// Mismos valores que el libro web (TeacherGradebook) y el API CreateWithFiles.
class DisciplineCatalog {
  DisciplineCatalog._();

  static const List<String> observedActions = [
    'Uniforme Inapropiado',
    'Corte Inapropiado',
    'Llegada fuera de la hora de entrada',
    'Uso de maquillaje',
    'Uso de lenguaje inapropiado',
    'Burlas o acoso a compañeros',
    'Agresiones verbales',
    'Agresiones físicas',
    'Dañar mobiliario o infraestructura',
    'Ensuciar áreas comunes',
    'Uso indebido de baños',
    'Otras acciones',
  ];

  static const List<String> reportTypes = ['Comentario', 'Citacion'];

  static const List<String> categories = ['Comportamiento', 'Rendimiento'];

  static const List<String> statuses = ['Pendiente', 'Resuelto', 'Escalado'];
}
