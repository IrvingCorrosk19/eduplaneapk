# VERIFICACIÓN DE INTEGRACIÓN — FLUTTER ↔ BACKEND SCHOOLMANAGER

**Fecha:** 17 de febrero de 2026  
**Proyecto:** schoolmanager_id_scanner (Flutter)  
**Backend:** SchoolManager (ASP.NET Core MVC)  

---

## 1. RESUMEN EJECUTIVO

| Verificación                  | Estado  | Notas                                      |
|------------------------------|---------|--------------------------------------------|
| Build APK Flutter            | ✅      | Compila correctamente                      |
| Login API                    | ✅      | Endpoints y modelos alineados              |
| Scan API                     | ✅      | ScanResultDto ↔ ScanResult                 |
| GetVisibleDisciplineInfo     | ✅      | DTO anónimo ↔ DisciplineReport             |
| CreateWithFiles              | ✅      | Campos multipart coinciden                 |

---

## 2. ENDPOINTS Y RUTAS

| Flutter (IdCardApi / DisciplineService) | Backend (SchoolManager) | Coincide |
|----------------------------------------|-------------------------|----------|
| `$baseUrl/api/auth/login`               | `AuthController` [HttpPost("api/auth/login")] → `/api/auth/login` | ✅ |
| `$baseUrl/StudentIdCard/api/scan`       | `StudentIdCardController` [Route("StudentIdCard")] + [HttpPost("api/scan")] → `/StudentIdCard/api/scan` | ✅ |
| `$baseUrl/DisciplineReport/GetVisibleDisciplineInfo` | `DisciplineReportController` [HttpGet] `GetVisibleDisciplineInfo` → `/DisciplineReport/GetVisibleDisciplineInfo` | ✅ |
| `$baseUrl/DisciplineReport/CreateWithFiles` | `DisciplineReportController` [HttpPost] `CreateWithFiles` → `/DisciplineReport/CreateWithFiles` | ✅ |

---

## 3. LOGIN — `POST /api/auth/login`

### Request (Flutter)

```dart
POST $baseUrl/api/auth/login
Content-Type: application/json
Body: { "email": "...", "password": "..." }
```

### Response (Backend)

```json
{
  "token": "base64(userId:email:timestamp)",
  "userId": "guid",
  "email": "...",
  "name": "...",
  "role": "..."
}
```

### Flutter consume

- `json['token'] ?? json['accessToken'] ?? ''` → Usa `token` ✅

---

## 4. SCAN — `POST /StudentIdCard/api/scan`

### Request (Flutter)

```dart
POST $baseUrl/StudentIdCard/api/scan
Content-Type: application/json
Authorization: Bearer <jwt>
Body: { "token": "...", "scanType": "entry", "scannedBy": "00000000-0000-0000-0000-000000000000" }
```

### Response (Backend `ScanResultDto`)

| Campo C#        | JSON (camelCase) | Flutter `ScanResult.fromJson` |
|-----------------|------------------|-------------------------------|
| Allowed         | allowed          | `json['allowed'] ?? false` ✅ |
| Message         | message          | `json['message'] ?? ''` ✅    |
| StudentName     | studentName      | `json['studentName'] ?? ''` ✅|
| Grade           | grade            | `json['grade'] ?? ''` ✅      |
| Group           | group            | `json['group'] ?? ''` ✅      |
| StudentId       | studentId        | `json['studentId']?.toString()` ✅ |
| DisciplineCount | disciplineCount  | `json['disciplineCount']` (int o parse) ✅ |

- Serialización backend: `PropertyNamingPolicy.CamelCase` en Program.cs ✅
- Casos denied: `StudentId` = null, `DisciplineCount` = 0. Flutter maneja nullables ✅

---

## 5. GET DISCIPLINA — `GET /DisciplineReport/GetVisibleDisciplineInfo?studentId=`

### Response (Backend)

```json
[
  {
    "id": "guid",
    "date": "dd/MM/yyyy",
    "time": "HH:mm",
    "type": "Incidente",
    "category": "Asistencia",
    "status": "Pendiente",
    "description": "...",
    "documents": "json-string",
    "teacher": "Nombre Apellido",
    "subjectName": "Matemáticas"
  }
]
```

### Flutter `DisciplineReport.fromJson`

| Campo backend | Flutter |
|---------------|---------|
| id            | `json['id']?.toString()` ✅ |
| date          | `json['date'] ?? ''` ✅ |
| time          | `json['time'] ?? ''` ✅ |
| type          | `json['type'] ?? ''` ✅ |
| category      | `json['category'] ?? ''` ✅ |
| status        | `json['status'] ?? ''` ✅ |
| description   | `json['description'] ?? ''` ✅ |
| documents     | `json['documents']?.toString()` ✅ |
| teacher       | `json['teacher'] ?? ''` ✅ |
| subjectName   | `json['subjectName']?.toString()` ✅ |

---

## 6. CREATE DISCIPLINE — `POST /DisciplineReport/CreateWithFiles`

### Request (Flutter `DisciplineService.createDisciplineReport`)

| Campo multipart | Flutter envía | Backend espera | Estado |
|-----------------|---------------|----------------|--------|
| StudentId       | ✅            | `Request.Form["StudentId"]` | ✅ |
| TeacherId       | ✅            | `Request.Form["TeacherId"]` | ✅ |
| Date            | ✅ yyyy-MM-dd | `Request.Form["Date"]`      | ✅ |
| Hora            | ✅ HH:mm     | `Request.Form["Hora"]`      | ✅ |
| ReportType      | ✅            | `Request.Form["ReportType"]`| ✅ |
| Status          | ✅            | `Request.Form["Status"]`    | ✅ |
| Description     | ✅            | `Request.Form["Description"]` | ✅ |
| Category        | ✅            | `Request.Form["Category"]`  | ✅ |
| Documents       | ✅ opcional   | `Request.Form.Files["Documents"]` | ✅ |

- SubjectId, GroupId, GradeLevelId: Backend los trata como opcionales (Guid.Parse solo si no vacío). Flutter no los envía → correcto ✅

### Valores usados (Quick Actions)

- ReportType: `"Incidente"` ✅
- Status: `"Pendiente"` ✅
- Category: `"Asistencia"`, `"Respeto"`, `"Comportamiento"`, `"Otro"` (valores compatibles con backend)

---

## 7. COMPATIBILIDAD DE VALORES

### Categorías (CreateWithFiles)

Flutter usa: `Comportamiento`, `Asistencia`, `Respeto`, `Trabajo en clase`, `Otro`.  
Backend no valida valores; se guardan como string ✅

### Tipos de reporte

Flutter: `Incidente`, `Observación`, `Llamado de atención`, `Otro`.  
Backend: no valida ✅

### Estados

Flutter: `Pendiente`, `En revisión`, `Escalado`, `Resuelto`.  
Backend: no valida ✅

---

## 8. AUTENTICACIÓN

| Endpoint              | ¿Requiere auth? | Flutter envía Bearer |
|-----------------------|------------------|-----------------------|
| api/auth/login        | No               | No                    |
| StudentIdCard/api/scan| No (AllowAnonymous) | Sí (no afecta)    |
| GetVisibleDisciplineInfo | Sí           | Sí ✅                 |
| CreateWithFiles       | Sí               | Sí ✅                 |

- `teacherId` en CreateWithFiles: Flutter usa `Storage.getUserIdFromToken()` que decodifica el base64 del login ✅

---

## 9. CORRECCIÓN APLICADA DURANTE LA VERIFICACIÓN

- **Archivo:** `lib/screens/discipline_history_screen.dart`
- **Problema:** `chipColor.shade700` — `Color` no tiene `shade700` (solo `MaterialColor`)
- **Solución:** Uso de `chipColor` directamente para el color del texto ✅

---

## 10. CONCLUSIÓN

Los endpoints, modelos y campos están alineados entre Flutter y el backend. No hay incompatibilidades detectadas. El APK compila correctamente.
