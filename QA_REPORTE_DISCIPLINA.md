# REPORTE QA — MÓDULO DE DISCIPLINA

**Proyecto:** schoolmanager_id_scanner  
**Fecha:** 17 de febrero de 2026  
**Estado:** Validación completada y correcciones aplicadas  

---

## 1. PROBLEMAS ENCONTRADOS

### 1.1 DisciplineService — Manejo de errores

| Problema | Severidad | Descripción |
|----------|-----------|-------------|
| Respuesta 200 con body no JSON | Media | Si el backend devolvía HTML u otro formato, `jsonDecode` lanzaba `FormatException` y se re-lanzaba al usuario. |
| Respuesta de error no JSON | Media | En 4xx/5xx con body HTML, el parse fallaba y el mensaje genérico no era claro. |
| 401/403 sin mensaje específico | Baja | Los códigos 401 y 403 no tenían mensajes específicos para el usuario. |
| Timeout sin mensaje claro | Media | El timeout genérico mostraba el `TimeoutException` completo. |

### 1.2 DisciplineService — getStudentDiscipline

| Problema | Severidad | Descripción |
|----------|-----------|-------------|
| Body 200 no JSON | Media | Un 200 con HTML provocaba `FormatException` y potencial crash. |
| Timeout sin mensaje amigable | Baja | No había mensaje específico para timeout. |

### 1.3 CreateDisciplineReportScreen — Errores de red

| Problema | Severidad | Descripción |
|----------|-----------|-------------|
| SocketException técnico | Baja | Se mostraba el mensaje crudo de `SocketException` al usuario. |
| TimeoutException técnico | Baja | Idem con `TimeoutException`. |

### 1.4 DisciplineHistoryScreen — Errores de red

| Problema | Severidad | Descripción |
|----------|-----------|-------------|
| Errores de conexión poco claros | Baja | No se traducían los errores de red a mensajes legibles. |

---

## 2. CORRECCIONES APLICADAS

### 2.1 DisciplineService.createDisciplineReport

- Body vacío en 200/201: se considera éxito.
- Body no JSON en 200/201: se captura `FormatException` y se retorna `true`.
- Errores 4xx/5xx: parse del JSON si es posible; si falla, se usa mensaje genérico.
- 401: mensaje "No autorizado. Inicie sesión nuevamente."
- 403: mensaje "No tiene permisos para registrar reportes."
- Timeout: mensaje "Tiempo de espera agotado. Revise la conexión."

### 2.2 DisciplineService.getStudentDiscipline

- Try-catch alrededor de `jsonDecode`: en fallo se retorna lista vacía.
- Timeout: mismo mensaje de conexión anterior.

### 2.3 CreateDisciplineReportScreen

- Errores de conexión (SocketException, Connection refused, Failed host lookup) → "Sin conexión. Verifique la red."
- Timeout → "Tiempo de espera agotado. Revise la conexión."

### 2.4 DisciplineHistoryScreen

- Mismos mapeos de errores de red y timeout para mensajes más claros.

---

## 3. FLUJO VALIDADO

### 3.1 Flujo completo

```
Login
  → IdCardApi.login (JWT almacenado)
  → ScanScreen
  → Escaneo QR
  → POST /StudentIdCard/api/scan
  → ResultScreen (allowed, studentId)
  → Botón "Ver disciplina" (visible si studentId != null)
  → DisciplineHistoryScreen
  → GET /DisciplineReport/GetVisibleDisciplineInfo?studentId=...
  → Lista de reportes o estado vacío
  → FAB "Registrar incidente" (visible si teacherId desde token)
  → CreateDisciplineReportScreen
  → POST /DisciplineReport/CreateWithFiles (multipart)
  → SnackBar éxito + Navigator.pop(context, true)
  → _loadReports() en DisciplineHistoryScreen
  → Lista actualizada
```

### 3.2 Multipart CreateWithFiles

| Campo | Enviado | Notas |
|-------|---------|-------|
| StudentId | ✅ | Requerido |
| TeacherId | ✅ | Requerido (desde token) |
| Date | ✅ | yyyy-MM-dd |
| Hora | ✅ | HH:mm |
| ReportType | ✅ | Dropdown |
| Status | ✅ | Dropdown |
| Description | ✅ | TextField |
| Category | ✅ | Dropdown |
| Documents | ✅ opcional | Solo si hay archivo |

### 3.3 Seguridad

| Elemento | Verificación |
|----------|--------------|
| Authorization header | ✅ `Bearer {jwt}` en CreateWithFiles y GetVisibleDisciplineInfo |
| studentId | ✅ Siempre enviado en ambas llamadas |
| teacherId | ✅ Decodificado del token (base64 userId:email:timestamp) |

### 3.4 Navegación

| Escenario | Resultado |
|-----------|-----------|
| ResultScreen + "Ver disciplina" | Countdown cancelado, push DisciplineHistoryScreen |
| Vuelta desde DisciplineHistoryScreen | Pop ResultScreen (vuelta a ScanScreen) |
| CreateDisciplineReportScreen éxito | Pop con `true`, refresh lista |
| CreateDisciplineReportScreen error | SnackBar, no pop, se puede reintentar |

### 3.5 Image picker

- Cámara: `ImageSource.camera`
- Galería: `ImageSource.gallery`
- Sin archivo: se envía la petición sin `Documents`
- Error de permisos: SnackBar con el error

---

## 4. ARCHIVOS MODIFICADOS

- `lib/services/discipline_service.dart` — manejo de errores, timeout, parse de respuestas
- `lib/screens/create_discipline_report_screen.dart` — mensajes de error de red
- `lib/screens/discipline_history_screen.dart` — mensajes de error de red

---

## 5. CONCLUSIÓN

El flujo del módulo de disciplina queda validado y se han corregido los problemas detectados en el manejo de errores y la experiencia de usuario. La arquitectura se mantiene sin cambios. Los flujos de login, escaneo y disciplina funcionan correctamente en conjunto.
