# ANÁLISIS Y DISEÑO — MÓDULO DE DISCIPLINA (SchoolManager ID Scanner)

**Fecha:** 17 de febrero de 2026  
**Proyecto:** schoolmanager_id_scanner (Flutter)  
**Backend:** SchoolManager ASP.NET Core MVC  

---

## 1. ANÁLISIS DE ARQUITECTURA FLUTTER ACTUAL

### 1.1 Estructura de carpetas

```
lib/
├── main.dart              # Entry point
├── app.dart               # MaterialApp, tema, home: LoginScreen
├── config/
│   └── test_credentials.dart
├── models/
│   └── scan_result.dart   # ScanResult (allowed, message, studentName, grade, group)
├── screens/
│   ├── login_screen.dart
│   ├── scan_screen.dart
│   └── result_screen.dart
├── services/
│   └── id_card_api.dart   # IdCardApi (login, scan)
└── utils/
    └── storage.dart       # SharedPreferences para JWT
```

### 1.2 Flujo de navegación

```
LoginScreen
    └─ (login exitoso) → ScanScreen
ScanScreen
    └─ (scan QR exitoso) → ResultScreen (fullscreenDialog)
ResultScreen
    └─ (countdown 2s) → Navigator.pop() → vuelve a ScanScreen
```

### 1.3 Pantallas existentes

| Pantalla      | Responsabilidad                                    |
|---------------|----------------------------------------------------|
| LoginScreen   | Email, contraseña, login, redirección a Scan       |
| ScanScreen    | Escáner QR (mobile_scanner), POST /api/scan        |
| ResultScreen  | Mostrar resultado (allowed/denied), datos estudiante, auto-pop en 2s |

### 1.4 Modelos de datos

**ScanResult** (`lib/models/scan_result.dart`):
```dart
allowed: bool
message: String
studentName: String
grade: String
group: String
```
⚠️ **No incluye `studentId`**. Es imprescindible para el módulo de disciplina.

### 1.5 Servicios API

**IdCardApi** (`lib/services/id_card_api.dart`):
- `baseUrl`: localUrl (localhost/IP) o productionUrl (eduplaner.net)
- `login(email, password)` → `String` (JWT)
- `scan(token, jwt)` → `ScanResult`
- Cliente: `http` package
- Headers: `Content-Type: application/json`, `Authorization: Bearer $jwt`

### 1.6 Lógica de escaneo QR

1. `_handleScan(BarcodeCapture)` en ScanScreen
2. Lee `barcode.rawValue` (token QR)
3. Obtiene JWT de Storage
4. `IdCardApi.scan(token, jwt)` → POST `/StudentIdCard/api/scan`
5. `Navigator.push(ResultScreen(result))`

### 1.7 Manejo de estado

- **setState** en StatefulWidget
- No hay Provider, Bloc ni Riverpod
- Storage (SharedPreferences) para JWT

---

## 2. ANÁLISIS DEL API BACKEND DISPONIBLE

### 2.1 Endpoints de disciplina

| Endpoint | Método | Auth | Descripción |
|----------|--------|------|-------------|
| `GET /DisciplineReport/GetByStudent?studentId=...` | GET | No explícito | Lista reportes por estudiante. **No devuelve `id`**. |
| `GET /DisciplineReport/GetVisibleDisciplineInfo?studentId=...` | GET | Sí (JWT) | Lista reportes con permisos (director, teacher, parent). **Devuelve `id`**. |
| `GET /DisciplineReport/Details/{id}` | GET | - | Devuelve **View HTML**, no JSON. |
| `POST /DisciplineReport/CreateWithFiles` | POST | - | multipart/form-data. Crear reporte. |
| `GET /DisciplineReport/GetFiltered?fechaInicio&fechaFin&gradoId&groupId&studentId` | GET | - | Filtros. Requiere gradoId. Devuelve lista. |

### 2.2 Estructura JSON — GetVisibleDisciplineInfo

Respuesta: array de objetos con:

```json
{
  "id": "guid",
  "date": "dd/MM/yyyy",
  "time": "HH:mm",
  "type": "string",
  "category": "string",
  "status": "string",
  "description": "string",
  "documents": "json-string o null",
  "teacher": "string",
  "subjectName": "string"
}
```

### 2.3 CreateWithFiles (multipart/form-data)

Campos esperados:
- `StudentId`, `TeacherId` (requeridos)
- `Date`, `Hora` (requeridos)
- `ReportType`, `Status`, `Description`, `Category`
- `SubjectId`, `GroupId`, `GradeLevelId` (opcionales)
- `Documents` (archivos, opcional)

---

## 3. REQUISITO CRÍTICO: STUDENTID EN SCAN

El endpoint de scan actual **no devuelve `studentId`**. Sin él no se puede llamar a GetVisibleDisciplineInfo ni a CreateWithFiles.

**Solución recomendada (backend):**

1. Extender `ScanResultDto` con `Guid? StudentId`.
2. En `StudentIdCardService.ScanAsync`, al retornar éxito, incluir `StudentId = token.StudentId`.
3. En Flutter, extender `ScanResult` con `String? studentId` y parsearlo desde JSON.

Es un cambio mínimo y retrocompatible; clientes existentes ignorarán el nuevo campo.

---

## 4. DISEÑO DE INTEGRACIÓN DEL FLUJO

### 4.1 Flujo propuesto

```
Scan QR
  → POST /StudentIdCard/api/scan (respuesta con studentId si allowed)
  → ResultScreen(result)
  → Si allowed:
      - Sección "Historial disciplinario"
      - Botón "Ver disciplina" → DisciplineHistoryScreen(studentId)
  → DisciplineHistoryScreen
      - GET /DisciplineReport/GetVisibleDisciplineInfo?studentId=...
      - Lista de incidentes (cards)
      - Tap en item → DisciplineDetailScreen(report)
  → DisciplineDetailScreen
      - Muestra datos completos (id, date, type, category, teacher, description, documents)
      - Sin llamada API adicional (datos ya en el item)
  → (opcional) CreateDisciplineReportScreen
      - POST /DisciplineReport/CreateWithFiles
      - Solo si rol Teacher/Director/Inspector
```

### 4.2 Cambios en ResultScreen

- **Hoy:** Countdown 2s y auto-pop.
- **Propuesto:** Mantener countdown, pero añadir botón "Ver disciplina" antes del countdown. Si el usuario pulsa el botón, navegar a DisciplineHistoryScreen en lugar de hacer pop. Si no pulsa, el countdown sigue y hace pop como hoy.
- **Condición:** Mostrar botón solo si `result.allowed` y `result.studentId != null`.

---

## 5. NUEVOS MODELOS FLUTTER

### DisciplineReport

```dart
class DisciplineReport {
  final String? id;
  final String date;
  final String time;
  final String type;
  final String category;
  final String status;
  final String description;
  final String? documents;   // JSON string
  final String teacher;
  final String? subjectName;

  factory DisciplineReport.fromJson(Map<String, dynamic> json);
}
```

### Extensión de ScanResult

```dart
// Añadir:
final String? studentId;
```

---

## 6. NUEVO SERVICIO API

### DisciplineService

```dart
class DisciplineService {
  static String get baseUrl => IdCardApi.baseUrl;

  static Future<List<DisciplineReport>> getStudentDiscipline(
    String studentId,
    String jwt,
    {String? trimester}
  );

  // No hay getDisciplineDetail: usamos el item de la lista
}
```

- Endpoint: `GET /DisciplineReport/GetVisibleDisciplineInfo?studentId=$studentId`
- Headers: `Authorization: Bearer $jwt`
- Respuesta: `List<DisciplineReport>` parseada desde el array JSON

---

## 7. NUEVAS PANTALLAS

### 7.1 DisciplineHistoryScreen

- Parámetros: `studentId`, `studentName`
- Contenido: ListView/ListView.builder de cards (incidentes)
- Cada card: fecha, categoría, profesor, estado, descripción corta (truncada)
- Al tap: `Navigator.push(DisciplineDetailScreen(report: item))`
- FAB o botón "Registrar incidente" si el usuario tiene rol Teacher/Director/Inspector (requiere endpoint de usuario/rol o asumir desde contexto)

### 7.2 DisciplineDetailScreen

- Parámetro: `DisciplineReport report`
- Contenido: fecha, categoría, profesor, descripción completa, documentos (parsear JSON), estado, asignatura
- Sin llamadas adicionales al API

### 7.3 CreateDisciplineReportScreen (opcional)

- Parámetros: `studentId`, `teacherId` (del usuario logueado)
- Formulario: categoría, descripción, tipo, estado, fecha/hora
- Archivos: `multipart` con `http.MultipartFile`
- POST a `/DisciplineReport/CreateWithFiles`

**Nota:** El rol del usuario (Teacher/Director/Inspector) no se devuelve actualmente en el login. El backend solo devuelve `token`. Para control de permisos habría que extender el login para devolver `role` o crear un endpoint `/api/me` que devuelva el perfil.

---

## 8. NAVEGACIÓN

| Origen              | Destino                    | Acción                     |
|---------------------|----------------------------|----------------------------|
| ResultScreen        | DisciplineHistoryScreen    | Botón "Ver disciplina"     |
| DisciplineHistoryScreen | DisciplineDetailScreen | Tap en card                |
| DisciplineHistoryScreen | CreateDisciplineReportScreen | Botón "Registrar"  |
| DisciplineDetailScreen  | (back)                 | AppBar back                |
| CreateDisciplineReportScreen | DisciplineHistoryScreen | Tras crear (pop + refresh) |

---

## 9. EXPERIENCIA VISUAL

- Reutilizar estilos de ResultScreen: cards con bordes redondeados, colores consistentes (azul `0xFF0D6EFD`), iconos Material.
- Cada incidente como `Card` con `ListTile` o layout similar.
- Estado con `Chip` o badge (colores según status).
- Tipografías: `TextStyle` con `fontWeight`, `fontSize` similares a la app actual.

---

## 10. PLAN DE IMPLEMENTACIÓN

### Fase 1 — Backend (prerequisito)

1. Añadir `StudentId` a `ScanResultDto` (nullable).
2. En `StudentIdCardService.ScanAsync`, asignar `StudentId = token.StudentId` cuando `allowed == true`.

### Fase 2 — Flutter: modelos y servicios

1. Extender `ScanResult` con `studentId`.
2. Crear `DisciplineReport` con `fromJson`.
3. Crear `DisciplineService` con `getStudentDiscipline`.

### Fase 3 — Flutter: pantallas

1. `DisciplineHistoryScreen`.
2. `DisciplineDetailScreen`.
3. `CreateDisciplineReportScreen` (opcional, según disponibilidad de TeacherId y permisos).

### Fase 4 — Integración en ResultScreen

1. Añadir botón "Ver disciplina" (solo si `allowed` y `studentId != null`).
2. Navegar a `DisciplineHistoryScreen(studentId: result.studentId!, studentName: result.studentName)`.
3. Ajustar UX: no cerrar inmediatamente si el usuario puede querer ver disciplina (por ejemplo, extender countdown o quitar auto-pop cuando hay botón visible).

### Fase 5 — Permisos (opcional)

1. Extender login para devolver `role` o crear `/api/me`.
2. Mostrar "Registrar incidente" solo si rol in (Teacher, Director, Inspector).

---

## 11. RESUMEN DE ARCHIVOS A CREAR/MODIFICAR

### Flutter (crear)

- `lib/models/discipline_report.dart`
- `lib/services/discipline_service.dart`
- `lib/screens/discipline_history_screen.dart`
- `lib/screens/discipline_detail_screen.dart`
- `lib/screens/create_discipline_report_screen.dart` (opcional)

### Flutter (modificar)

- `lib/models/scan_result.dart` — añadir `studentId`
- `lib/screens/result_screen.dart` — botón "Ver disciplina", navegación

### Backend (modificar)

- `Dtos/ScanResultDto.cs` — añadir `Guid? StudentId`
- `StudentIdCardService.ScanAsync` — asignar `StudentId` en respuesta exitosa
- `StudentIdCardController.ScanApi` — asegurar que el DTO incluya StudentId

---

## 12. DEPENDENCIAS FLUTTER

No se requieren dependencias nuevas. Se usa `http` para DisciplineService.

---

## 13. RIESGOS Y CONSIDERACIONES

1. **StudentId en scan:** Sin este cambio en backend, el módulo no puede funcionar.
2. **Detalle sin API:** Details devuelve HTML. Usamos los datos de la lista; no hay problema si la información es suficiente.
3. **CreateWithFiles:** Requiere TeacherId. El login actual no devuelve userId; habría que obtenerlo de un endpoint `/api/me` o del token JWT (si contiene claims).
4. **GetVisibleDisciplineInfo:** Requiere autenticación. El usuario de la app (inspector/docente) ya tiene JWT; se reutiliza el mismo token.
5. **Inspector:** El backend no tiene rol Inspector definido; los roles actuales son director, teacher, parent, etc. Para "Inspector" habría que añadirlo en el backend o mapear a un rol existente.

---

**Fin del análisis.** No se han realizado cambios en el código; este documento sirve como base para la implementación.
