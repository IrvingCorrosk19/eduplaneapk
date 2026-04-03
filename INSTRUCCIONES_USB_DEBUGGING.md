# Instrucciones para Conectar tu Galaxy Note10+ a Flutter

## Paso 1: Habilitar Opciones de Desarrollador

1. Ve a **Configuración** en tu teléfono
2. Desplázate hasta **Acerca del teléfono**
3. Busca **Número de compilación** (puede estar en "Información del software")
4. Toca **7 veces** en "Número de compilación"
5. Verás un mensaje: "Ahora eres desarrollador"

## Paso 2: Habilitar Depuración USB

1. Regresa a **Configuración**
2. Busca **Opciones de desarrollador** (al final de la lista)
3. Activa **Depuración USB**
4. (Opcional) Activa **Instalar vía USB** si aparece

## Paso 3: Conectar el Teléfono

1. Conecta tu teléfono al PC con el cable USB
2. En tu teléfono aparecerá un diálogo: **"¿Permitir depuración USB?"**
3. Marca **"Permitir siempre desde este equipo"**
4. Toca **"Permitir"**

## Paso 4: Verificar Conexión

Ejecuta en la terminal:
```
flutter devices
```

Deberías ver tu dispositivo listado.

## Paso 5: Ejecutar la App

```
cd C:\src\schoolmanager_id_scanner
flutter run
```

---

**Nota:** Si no aparece el diálogo de "Permetir depuración USB", desconecta y vuelve a conectar el cable.
