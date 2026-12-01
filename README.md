# LUMEN IoT

Aplicación móvil Android desarrollada en **Flutter** con **Material Design 3** para el monitoreo en tiempo real de un sensor de luz **LDR** conectado a un **Arduino UNO R4 WiFi** mediante el protocolo **MQTT**.

---

## Integrantes

- **Renato Miranda**
- **Adrieel Rubilar**

---

## Características principales

- **Conexión MQTT automática y resiliente:** se conecta al iniciar la app, se suscribe al tópico `inacap/luz` y se reconecta automáticamente ante pérdidas de red.
- **Dashboard en tiempo real:** muestra el valor analógico actual (`0` a `1023`), el estado de luminosidad (`OSCURO`, `TENUE`, `BRILLANTE`), un indicador luminoso dinámico, barra de progreso proporcional, fecha/hora del último mensaje y contador total de lecturas.
- **Estado de espera transparente:** si todavía no llegan mensajes del Arduino, muestra *"Esperando datos del sensor..."* sin inventar ni simular lecturas.
- **Historial de lecturas:** almacena y visualiza los últimos **50 mensajes** recibidos con valor de luz, estado, hora de recepción y tópico MQTT.
- **Interfaz oscura Material 3:** paleta oscura elegante con acentos luminosos amarillos y blancos, tarjetas redondeadas y navegación inferior entre **Dashboard** e **Historial**.

---

## Configuración MQTT

| Parámetro | Valor |
| :--- | :--- |
| **Broker** | `demo.tbmq.io` |
| **Puerto** | `1883` |
| **Protocolo** | MQTT TCP (v3.1.1) |
| **Usuario** | `demo` |
| **Contraseña** | *(vacía)* |
| **Tópico** | `inacap/luz` |
| **Client ID** | Generado automáticamente (`lumen_iot_<timestamp>_<random>`) |

---

## Formato de datos y clasificación

El Arduino UNO R4 WiFi publica mensajes JSON con la siguiente estructura:

```json
{"luz":500,"estado":"TENUE"}
```

La lectura `luz` corresponde al valor analógico directo del sensor (`0` a `1023`, sin conversión a lux) y se clasifica en:

| Rango analógico | Estado |
| :--- | :--- |
| `0` – `300` | **OSCURO** |
| `301` – `700` | **TENUE** |
| `701` – `1023` | **BRILLANTE** |

---

## Arquitectura del proyecto

```text
lib/
├── main.dart                      # Punto de entrada, Provider y navegación inferior
├── models/
│   └── light_data.dart            # Modelo LightData, LightLevel y parser JSON
├── services/
│   └── mqtt_service.dart          # Gestión de conexión MQTT, reconexión e historial
├── screens/
│   ├── dashboard_screen.dart      # Panel principal de monitoreo en tiempo real
│   └── history_screen.dart        # Historial de los últimos 50 mensajes
├── theme/
│   └── lumen_theme.dart           # Tema oscuro Material 3 y estilos por nivel de luz
└── widgets/
    ├── connection_status.dart     # Indicador de estado de conexión MQTT
    └── light_indicator.dart       # Indicador visual dinámico según luminosidad
```

---

## Dependencias principales

- `mqtt_client: ^10.14.0`
- `provider: ^6.1.5+1`
- `material_ui: ^1.1.0`
- `cupertino_icons: ^1.0.8`

---

## Cómo ejecutar el proyecto

### 1. Instalar dependencias y verificar

```powershell
flutter pub get
flutter analyze
flutter test
```

### 2. Ejecutar en un celular Android conectado por USB

Activa **Depuración USB** en tu teléfono Android, conéctalo al PC y ejecuta:

```powershell
flutter devices
flutter run
```

### 3. Compilar el APK para Android

```powershell
flutter build apk --debug
```

El instalador generado quedará disponible en `build/app/outputs/flutter-apk/app-debug.apk`.
