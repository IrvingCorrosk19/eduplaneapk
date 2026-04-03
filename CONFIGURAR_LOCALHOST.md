# 🔧 Configurar API Local para Flutter

## 📍 URLs del Backend

### Producción
- URL: `https://eduplaner.net`
- Estado: ✅ Activo

### Local (Desarrollo)
- URL: `http://localhost:5172` (desde navegador)
- URL para Android: `http://10.0.2.2:5172` (desde emulador)
- URL para Android físico: `http://TU_IP_LOCAL:5172` (desde dispositivo real)

---

## 🚀 Pasos para Usar API Local

### 1. Obtener tu IP Local

Ejecuta en PowerShell:
```powershell
ipconfig | Select-String "IPv4"
```

Busca algo como: `192.168.1.100` o `192.168.0.50`

### 2. Levantar el Backend Local

```powershell
cd C:\Proyectos\EduplanerIIC\SchoolManager
dotnet run
```

El backend estará disponible en: `http://localhost:5172`

### 3. Configurar Flutter para Localhost

Edita `lib/services/id_card_api.dart`:

```dart
// Cambiar a true para usar localhost
static const bool useLocalhost = true;

// Si usas dispositivo físico, reemplaza con tu IP:
static const String localUrl = "http://192.168.1.100:5172";
```

### 4. Verificar que el Endpoint Funcione

Desde tu PC, prueba:
```powershell
$body = @{email='superadmin@schoolmanager.com';password='Admin123!'} | ConvertTo-Json
Invoke-WebRequest -Uri 'http://localhost:5172/api/auth/login' -Method POST -Body $body -ContentType 'application/json'
```

---

## ⚠️ Notas Importantes

1. **Dispositivo Físico**: 
   - Tu PC y celular deben estar en la misma red WiFi
   - Usa la IP de tu PC (ej: `192.168.1.100`)
   - No uses `localhost` ni `127.0.0.1` desde el celular

2. **Emulador Android**:
   - Usa `10.0.2.2` que es el alias de `localhost` del emulador

3. **Firewall**:
   - Asegúrate de que el puerto 5172 esté abierto en el firewall de Windows

---

## 🔄 Cambiar entre Local y Producción

En `id_card_api.dart`, cambia:
```dart
static const bool useLocalhost = true;  // ← true = local, false = producción
```
