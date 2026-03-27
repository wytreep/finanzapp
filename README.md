# FinanzApp - Tu Control Financiero Inteligente

Una aplicación móvil moderna de finanzas personales construida con Flutter y Firebase, diseñada para funcionar en Android, iOS y Web.

## Nombre de la App

**FinanzApp** - Control financiero inteligente

## Características

- **Autenticación completa**: Email/contraseña, Google Sign-In, recuperación de contraseña
- **Dashboard interactivo**: Balance total, gráficas mensuales, transacciones recientes
- **Gestión de transacciones**: Registrar, editar y eliminar ingresos y gastos
- **Categorías personalizables**: Categorías predefinidas + creación de categorías propias
- **Presupuestos mensuales**: Definir límites por categoría con alertas visuales
- **Reportes y exportación**: Gráficas de distribución, comparativas, exportar a CSV
- **Notificaciones**: Recordatorios diarios y alertas de presupuesto
- **Modo oscuro**: Tema claro y oscuro
- **Sincronización en la nube**: Datos en tiempo real con Firestore
- **Preparada para Premium**: Arquitectura lista para monetización

## Arquitectura

```
lib/
├── main.dart                    # Punto de entrada, inicialización Firebase
├── app.dart                     # MaterialApp, rutas, temas
├── core/
│   ├── constants/
│   │   ├── app_constants.dart   # Constantes globales
│   │   └── firebase_constants.dart # Nombres de colecciones Firestore
│   ├── theme/
│   │   ├── app_theme.dart       # Temas claro y oscuro
│   │   └── theme_provider.dart  # Estado del tema
│   ├── utils/
│   │   ├── formatters.dart      # Formateadores de moneda, fecha, porcentaje
│   │   └── validators.dart      # Validadores de formularios
│   └── widgets/
│       ├── custom_text_field.dart
│       ├── loading_overlay.dart
│       ├── empty_state.dart
│       └── category_icon.dart
├── models/
│   ├── user_model.dart          # Modelo de usuario
│   ├── transaction_model.dart   # Modelo de transacción (ingreso/gasto)
│   ├── category_model.dart      # Modelo de categoría
│   └── budget_model.dart        # Modelo de presupuesto
├── services/
│   ├── auth_service.dart        # Servicio de autenticación Firebase
│   ├── transaction_service.dart # CRUD transacciones en Firestore
│   ├── category_service.dart    # CRUD categorías en Firestore
│   ├── budget_service.dart      # CRUD presupuestos en Firestore
│   ├── export_service.dart      # Exportación a CSV
│   └── notification_service.dart # Notificaciones locales
├── providers/
│   ├── auth_provider.dart       # Estado de autenticación
│   ├── transaction_provider.dart # Estado de transacciones
│   ├── category_provider.dart   # Estado de categorías
│   └── budget_provider.dart     # Estado de presupuestos
└── features/
    ├── auth/screens/
    │   ├── splash_screen.dart
    │   ├── login_screen.dart
    │   ├── register_screen.dart
    │   └── forgot_password_screen.dart
    ├── home/screens/
    │   └── home_screen.dart     # Navegación principal con BottomAppBar
    ├── dashboard/
    │   ├── screens/dashboard_screen.dart
    │   └── widgets/
    │       ├── balance_card.dart
    │       ├── chart_section.dart
    │       └── recent_transactions.dart
    ├── transactions/
    │   ├── screens/
    │   │   ├── transactions_screen.dart
    │   │   └── add_transaction_screen.dart
    │   └── widgets/
    │       └── transaction_tile.dart
    ├── categories/screens/
    │   ├── categories_screen.dart
    │   └── add_category_screen.dart
    ├── budget/screens/
    │   └── budget_screen.dart
    ├── reports/screens/
    │   └── reports_screen.dart
    └── settings/
        ├── screens/settings_screen.dart
        └── widgets/premium_card.dart
```

## Requisitos Previos

- Flutter SDK >= 3.2.0
- Dart SDK >= 3.2.0
- Android Studio o VS Code con extensiones de Flutter
- Cuenta de Firebase
- Xcode (solo para iOS)

## Configuración de Firebase (Paso a Paso)

### 1. Crear Proyecto en Firebase

1. Ve a [Firebase Console](https://console.firebase.google.com)
2. Click "Agregar proyecto"
3. Nombre: `finanzapp` (o el que prefieras)
4. Habilita Google Analytics (opcional)
5. Click "Crear proyecto"

### 2. Configurar Autenticación

1. En Firebase Console > Authentication > Sign-in method
2. Habilita **Email/Password**
3. Habilita **Google** (para Google Sign-In)

### 3. Configurar Firestore

1. En Firebase Console > Firestore Database
2. Click "Create database"
3. Selecciona modo **Production**
4. Selecciona la región más cercana
5. Aplica las siguientes reglas de seguridad:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;

      match /transactions/{transactionId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }

      match /categories/{categoryId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }

      match /budgets/{budgetId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

### 4. Configurar Firebase para Flutter

#### Opción A: FlutterFire CLI (Recomendado)

```bash
# Instalar FlutterFire CLI
dart pub global activate flutterfire_cli

# Configurar Firebase (ejecutar desde raíz del proyecto)
flutterfire configure --project=tu-proyecto-firebase
```

Esto genera automáticamente `firebase_options.dart` y configura Android/iOS/Web.

Luego actualiza `main.dart`:
```dart
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // ...
}
```

#### Opción B: Configuración Manual

**Android:**
1. Firebase Console > Configuración del proyecto > Agregar app > Android
2. Package name: `com.finanzapp.app`
3. Descarga `google-services.json`
4. Colócalo en `android/app/`
5. Agrega plugins en `android/build.gradle` y `android/app/build.gradle`

**iOS:**
1. Firebase Console > Configuración del proyecto > Agregar app > iOS
2. Bundle ID: `com.finanzapp.app`
3. Descarga `GoogleService-Info.plist`
4. Colócalo en `ios/Runner/`

**Web:**
1. Firebase Console > Configuración del proyecto > Agregar app > Web
2. Copia la configuración en `web/index.html`

### 5. Índices de Firestore

Crea los siguientes índices compuestos en Firestore:

**Colección:** `users/{userId}/transactions`
- Campos: `date` (Ascending), `__name__` (Ascending)

## Instalación y Ejecución

```bash
# 1. Clonar el repositorio
git clone https://github.com/tu-usuario/finanzapp.git
cd finanzapp

# 2. Instalar dependencias
flutter pub get

# 3. Configurar Firebase (ver sección anterior)
flutterfire configure

# 4. Crear directorio de assets
mkdir -p assets/images

# 5. Ejecutar en Android
flutter run -d android

# 6. Ejecutar en iOS
cd ios && pod install && cd ..
flutter run -d ios

# 7. Ejecutar en Web
flutter run -d chrome

# 8. Compilar para producción
flutter build apk --release          # Android APK
flutter build appbundle --release     # Android App Bundle
flutter build ios --release           # iOS
flutter build web --release           # Web
```

## Estructura de Datos en Firestore

```
users/
├── {userId}/
│   ├── email: string
│   ├── displayName: string
│   ├── photoUrl: string?
│   ├── createdAt: timestamp
│   ├── isPremium: bool
│   ├── currency: string
│   ├── transactions/
│   │   └── {transactionId}/
│   │       ├── userId: string
│   │       ├── amount: number
│   │       ├── type: string (income/expense)
│   │       ├── categoryId: string
│   │       ├── categoryName: string
│   │       ├── description: string
│   │       ├── date: timestamp
│   │       └── createdAt: timestamp
│   ├── categories/
│   │   └── {categoryId}/
│   │       ├── userId: string
│   │       ├── name: string
│   │       ├── icon: string
│   │       ├── color: string (hex)
│   │       ├── isDefault: bool
│   │       └── type: string (income/expense)
│   └── budgets/
│       └── {budgetId}/
│           ├── userId: string
│           ├── categoryId: string
│           ├── categoryName: string
│           ├── limit: number
│           ├── spent: number
│           ├── month: number
│           └── year: number
```

## Plan de Monetización (Premium)

### Modelo Freemium

**Versión Gratuita:**
- Hasta 100 transacciones/mes
- 10 categorías personalizadas
- Reportes básicos
- Exportar a CSV

**FinanzApp Premium ($4.99/mes o $39.99/año):**
- Transacciones ilimitadas
- Categorías ilimitadas
- Reportes avanzados con IA
- Exportar a Excel y PDF
- Sin anuncios
- Soporte prioritario
- Múltiples monedas
- Presupuestos inteligentes con predicción

### Implementación:
- Usar RevenueCat o Firebase In-App Purchases
- Flag `isPremium` en UserModel
- Verificar en cada feature premium

## Propuestas para Escalar a Startup Fintech

1. **Conexión bancaria**: Integrar con Plaid/Belvo para importar transacciones automáticamente
2. **IA Financiera**: Usar ML para categorizar gastos y dar recomendaciones personalizadas
3. **Metas de ahorro**: Objetivos financieros con progreso visual y gamificación
4. **Inversiones**: Seguimiento de portafolio y rendimientos
5. **Multi-moneda**: Soporte para viajeros y nómadas digitales
6. **Grupos compartidos**: Gastos compartidos tipo Splitwise
7. **OCR para recibos**: Escanear tickets y registrar automáticamente
8. **Open Banking**: Conectar con APIs bancarias para datos en tiempo real
9. **Widget de inicio**: Widget para Android/iOS con balance rápido
10. **Apple Watch / Wear OS**: Registro rápido desde reloj inteligente

## Tecnologías

| Componente | Tecnología |
|---|---|
| Framework | Flutter 3.2+ |
| Backend | Firebase |
| Base de datos | Cloud Firestore |
| Autenticación | Firebase Auth |
| Estado | Provider |
| Gráficas | fl_chart |
| Notificaciones | flutter_local_notifications |
| Exportación | csv + share_plus |

## Licencia

MIT License - Libre para uso personal y comercial.
