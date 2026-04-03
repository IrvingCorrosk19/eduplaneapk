# REPORTE COMPLETO — PROYECTO SCHOOLMANAGER ID SCANNER

**Fecha:** 17 de febrero de 2026  
**Versión:** 1.0  
**Proyectos:** SchoolManager (Backend ASP.NET Core) + schoolmanager_id_scanner (Flutter)  

---

## 1. RESUMEN EJECUTIVO

Se diseñó, implementó, validó y extendió el **módulo de disciplina** en la aplicación Flutter de escaneo de carnets estudiantiles, integrándolo con el backend SchoolManager. El sistema permite a inspectores y profesores:

- Escanear carnets QR de estudiantes
- Ver si el estudiante tiene reportes disciplinarios (indicador visual)
- Consultar historial disciplinario
- Ver detalle de cada incidente
- Registrar nuevos reportes desde la app (con foto adjunta)
- Recibir alertas visuales según la cantidad de reportes

---

## 2. ARQUITECTURA DEL SISTEMA

### 2.1 Backend — SchoolManager (ASP.NET Core MVC)

| Componente | Ubicación | Función |
|------------|-----------|---------|
| Scan API | `POST /StudentIdCard/api/scan` | Valida token QR, devuelve datos del estudiante + `studentId` + `disciplineCount` |
| Disciplina | `GET /DisciplineReport/GetVisibleDisciplineInfo?studentId=` | Lista reportes con permisos (director, teacher, parent) |
| Crear reporte | `POST /DisciplineReport/CreateWithFiles` | Crea incidente (multipart: StudentId, TeacherId, Date, Hora, ReportType, Status, Description, Category, Documents) |
| Auth | `POST /api/auth/login` | Devuelve token base64(userId:email:timestamp) |

**Tablas principales:** `discipline_reports`, `student_qr_tokens`, `scan_logs`, `users`, `student_assignments`.

### 2.2 Flutter — schoolmanager_id_scanner

```
lib/
├── main.dart, app.dart
├── config/test_credentials.dart
├── models/
│   ├── scan_result.dart        # allowed, studentName, grade, group, studentId?, disciplineCount?
│   └── discipline_report.dart  # id, date, time, type, category, status, description, teacher, documents
├── screens/
│   ├── login_screen.dart
│   ├── scan_screen.dart
│   ├── result_screen.dart           # + indicador disciplina, botón Ver historial
│   ├── discipline_history_screen.dart
│   ├── discipline_detail_screen.dart
│   └── create_discipline_report_screen.dart
├── services/
│   ├── id_card_api.dart        # login, scan
│   └── discipline_service.dart # getStudentDiscipline, createDisciplineReport
└── utils/
    └── storage.dart            # JWT, getUserIdFromToken
```

---

## 3. FLUJO COMPLETO VALIDADO

```
1. Login (email, contraseña)
   → POST /api/auth/login
   → JWT guardado en SharedPreferences

2. ScanScreen
   → Usuario escanea QR del carnet
   → POST /StudentIdCard/api/scan { token, scanType, scannedBy }
   → Respuesta: allowed, studentName, grade, group, studentId, disciplineCount

3. ResultScreen
   → allowed=true: acceso permitido, datos estudiante
   → disciplineCount > 0: tarjeta roja "ATENCIÓN: X reportes disciplinarios"
   → disciplineCount == 0: badge verde "Sin reportes disciplinarios"
   → Botón "Ver historial disciplinario" (si studentId != null)

4. DisciplineHistoryScreen
   → GET /DisciplineReport/GetVisibleDisciplineInfo?studentId=...
   → Lista de incidentes en cards
   → FAB "Registrar incidente" (teacherId del token)
   → Tap en card → DisciplineDetailScreen

5. CreateDisciplineReportScreen
   → Formulario: descripción, categoría, tipo, estado
   → Adjuntar foto (cámara/galería)
   → POST /DisciplineReport/CreateWithFiles (multipart)
   → SnackBar éxito → pop → refresh lista
```

---

## 4. CAMBIOS REALIZADOS (CRONOLÓGICO)

### 4.1 Auditoría técnica (SchoolManager)

- **Archivo:** `INFORME_AUDITORIA_CARNETS_DISCIPLINA.md`
- **Contenido:** Análisis de tablas, entidades, controladores, servicios, vistas, roles. Brechas y recomendaciones para carnets y disciplina.

### 4.2 Carnet — Imagen de fondo (SchoolManager)

- **Views/StudentIdCard/Generate.cshtml:** Capa de fondo tipo watermark
- **StudentIdCardController:** `ViewBag.BackgroundImageUrl`
- **Carpeta:** `wwwroot/uploads/idcards/backgrounds/default.png`

### 4.3 Módulo de disciplina (Flutter)

| Archivo | Cambio |
|---------|--------|
| `models/scan_result.dart` | + studentId?, disciplineCount? |
| `models/discipline_report.dart` | Nuevo modelo |
| `services/discipline_service.dart` | getStudentDiscipline, createDisciplineReport |
| `utils/storage.dart` | getUserIdFromToken() |
| `screens/discipline_history_screen.dart` | Nueva pantalla |
| `screens/discipline_detail_screen.dart` | Nueva pantalla |
| `screens/create_discipline_report_screen.dart` | Nueva pantalla |
| `screens/result_screen.dart` | Botón Ver disciplina, indicador disciplina |
| `pubspec.yaml` | + image_picker |
| `AndroidManifest.xml` | Permisos cámara y almacenamiento |

### 4.4 Backend — Scan extendido (SchoolManager)

| Archivo | Cambio |
|---------|--------|
| `Dtos/ScanResultDto.cs` | + StudentId?, DisciplineCount |
| `StudentIdCardService.ScanAsync` | Query discipline_reports.CountAsync, asignación en DTO |

### 4.5 QA y correcciones (Flutter)

| Componente | Ajustes |
|------------|---------|
| DisciplineService | Manejo de errores, timeout, 401/403, body no JSON |
| CreateDisciplineReportScreen | Mensajes claros para SocketException, Timeout |
| DisciplineHistoryScreen | Idem para errores de red |

### 4.6 Indicador de disciplina (Flutter)

- **ResultScreen:** Tarjeta roja si disciplineCount > 0; badge verde si == 0
- **Modelo ScanResult:** disciplineCount opcional (compatible si falta)

---

## 5. ENDPOINTS API UTILIZADOS

| Método | Endpoint | Uso |
|--------|----------|-----|
| POST | /api/auth/login | Login móvil |
| POST | /StudentIdCard/api/scan | Validar QR, obtener studentId, disciplineCount |
| GET | /DisciplineReport/GetVisibleDisciplineInfo?studentId= | Historial disciplinario |
| POST | /DisciplineReport/CreateWithFiles | Crear reporte (multipart) |

---

## 6. SEGURIDAD

- **JWT:** Bearer en todas las peticiones de disciplina
- **studentId:** Siempre enviado cuando existe
- **teacherId:** Decodificado del token (base64) para CreateWithFiles
- **Permisos backend:** GetVisibleDisciplineInfo valida rol (director, teacher, parent)

---

## 7. DOCUMENTOS GENERADOS

| Archivo | Ubicación | Descripción |
|---------|-----------|-------------|
| INFORME_AUDITORIA_CARNETS_DISCIPLINA.md | SchoolManager | Auditoría técnica carnets/disciplina |
| DISENO_MODULO_DISCIPLINA.md | schoolmanager_id_scanner | Análisis y diseño del módulo Flutter |
| QA_REPORTE_DISCIPLINA.md | schoolmanager_id_scanner | Validación QA y correcciones |
| REPORTE_COMPLETO_PROYECTO.md | schoolmanager_id_scanner | Este reporte |

---

## 8. DEPENDENCIAS AÑADIDAS

**Flutter (pubspec.yaml):**
- `image_picker: ^1.0.7`

**Android (AndroidManifest.xml):**
- CAMERA
- READ_EXTERNAL_STORAGE
- READ_MEDIA_IMAGES

---

## 9. ESTADO ACTUAL

| Funcionalidad | Estado |
|---------------|--------|
| Login | ✅ |
| Escaneo QR | ✅ |
| Indicador disciplina en ResultScreen | ✅ |
| Historial disciplinario | ✅ |
| Detalle de incidente | ✅ |
| Crear reporte con foto | ✅ |
| Refresh tras crear | ✅ |
| Manejo de errores | ✅ |
| Compatibilidad con backend sin disciplineCount | ✅ |

---

## 10. NOTAS TÉCNICAS

- **token:** Formato base64(userId:email:timestamp). Se usa para obtener userId sin endpoint adicional.
- **disciplineCount:** Si el backend no lo envía, el indicador no se muestra (retrocompatible).
- **CreateDisciplineReportScreen:** Solo se muestra si `getUserIdFromToken()` devuelve un valor.
- **ResultScreen:** Al pulsar "Ver historial disciplinario" se cancela el countdown y al volver se hace pop a ScanScreen.
