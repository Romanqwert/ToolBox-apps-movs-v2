# TRD — Toolbox App

Documento técnico complementario al [PRD](PRD.md). Describe la causa raíz de cada defecto, la
solución técnica aplicada y los archivos afectados.

## 1. Stack

- Flutter (Material 3, `useMaterial3: true`), Dart `>=3.0.0 <4.0.0`.
- Dependencias relevantes (`pubspec.yaml`): `http`, `url_launcher: ^6.3.1`, `audioplayers`.
- Android: `android/app/build.gradle.kts` usa `flutter.targetSdkVersion` (heredado del SDK de
  Flutter instalado, típicamente API 34/35 en versiones recientes).
- No hay backend propio: todas las pantallas consumen APIs REST públicas de terceros.

## 2. Defecto 1 — "No se pudo abrir el enlace."

### Causa raíz

`android/app/src/main/AndroidManifest.xml` solo declaraba un bloque `<queries>` para
`android.intent.action.PROCESS_TEXT` (usado internamente por el motor de Flutter). No declaraba
ninguna consulta para `android.intent.action.VIEW` con esquema `https`, `http` o `mailto`.

Desde Android 11 (API 30), las reglas de **visibilidad de paquetes**
(https://developer.android.com/training/package-visibility) hacen que `PackageManager` oculte
por defecto qué apps pueden resolver un `Intent`, salvo que el `<queries>` del manifiesto declare
explícitamente ese tipo de intent. `url_launcher`'s `canLaunchUrl()` internamente hace una
consulta de resolución de intents — sin la declaración, **siempre devuelve `false`**, aunque el
dispositivo sí tenga Chrome/Gmail instalados.

Esto afectaba a los 3 puntos donde la app abre enlaces (código duplicado, ver también sección 4):

- `lib/screens/news_screen.dart` — método `_abrirUrl` (enlaces "Visitar noticia").
- `lib/screens/universities_screen.dart` — método `_abrirUrl` (enlaces "Visitar sitio web").
- `lib/screens/about_screen.dart` — método `_abrirUrl` (mailto, LinkedIn, GitHub).

Los tres seguían el mismo patrón:

```dart
if (await canLaunchUrl(uri)) {
  await launchUrl(uri, mode: LaunchMode.externalApplication);
} else {
  // SnackBar "No se pudo abrir el enlace."
}
```

Como `canLaunchUrl` siempre devolvía `false`, el `else` (SnackBar de error) se ejecutaba en el
100% de los casos, tal como capturó el usuario.

En iOS no se requiere una declaración equivalente para `http`/`https`/`mailto` (solo se necesita
`LSApplicationQueriesSchemes` en `Info.plist` para esquemas *no estándar*), por lo que este
defecto era específico de Android.

### Solución aplicada

1. Se agregaron 4 entradas nuevas al `<queries>` de
   `android/app/src/main/AndroidManifest.xml`:

   ```xml
   <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
   <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="http"/></intent>
   <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="mailto"/></intent>
   <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="tel"/></intent>
   ```

   `https`/`http`/`mailto` cubren todos los enlaces usados hoy; `tel` se agregó de forma
   preventiva y de bajo costo por si se agrega un número de contacto en "Acerca de" a futuro.

2. Se extrajo la lógica duplicada de los 3 archivos a una única función compartida:
   `lib/utils/url_launcher_helper.dart`:

   ```dart
   Future<void> abrirUrl(BuildContext context, String url) async {
     final uri = Uri.parse(url);
     final abierto = await canLaunchUrl(uri) &&
         await launchUrl(uri, mode: LaunchMode.externalApplication);
     if (!abierto && context.mounted) {
       ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(content: Text('No se pudo abrir el enlace.')),
       );
     }
   }
   ```

   Los 3 métodos privados `_abrirUrl` fueron eliminados de `news_screen.dart`,
   `universities_screen.dart` y `about_screen.dart`; ahora todos llaman a `abrirUrl(context, url)`.

## 3. Defecto 2 — SnackBar montado sobre la barra de navegación del sistema

### Causa raíz

`lib/theme/app_theme.dart` no definía `snackBarTheme`, por lo que todos los `SnackBar` de la app
usaban el valor por defecto de Flutter: `SnackBarBehavior.fixed`. Un SnackBar `fixed` ocupa todo
el ancho de la pantalla y se ancla al borde inferior absoluto del `Scaffold`, **sin** respetar el
`padding.bottom` del área segura (`MediaQuery.of(context).padding.bottom`), que en Android es la
altura de la barra de gestos o de los 3 botones. Por eso el SnackBar quedaba dibujado encima de
esa barra en vez de arriba de ella — es el comportamiento por defecto de Flutter, no un bug
introducido por la app, pero sí un defecto de UX que afecta a **todos** los SnackBar de la app
(fallos de enlace en Noticias/Universidades/Acerca de, validaciones de campo vacío en
Género/Edad/Pokémon/Universidades, y error de audio en Pokémon).

### Solución aplicada

Se centralizó la corrección en `lib/theme/app_theme.dart`, agregando `snackBarTheme` al
`ThemeData` global:

```dart
snackBarTheme: SnackBarThemeData(
  behavior: SnackBarBehavior.floating,
  backgroundColor: ink,
  contentTextStyle: const TextStyle(color: Colors.white),
  insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
),
```

`SnackBarBehavior.floating` sí respeta el área segura inferior (Flutter la añade
automáticamente al margen del SnackBar cuando `floating` está activo), y además le da una
apariencia más moderna (tarjeta flotante con esquinas redondeadas) acorde al rediseño pastel.

Al configurarse una sola vez en el tema global, **corrige los 8+ puntos de la app que muestran
un SnackBar sin tener que tocar cada `showSnackBar()` individualmente** — ninguno de los sitios
de llamada especifica `behavior` explícitamente, así que todos heredan el valor del tema.

## 4. Rediseño de paleta — cambios técnicos

`lib/theme/app_theme.dart` fue reescrito completo. Detalle de la paleta en
[UIUX-Design.md](UIUX-Design.md); a nivel técnico:

- Se mantienen los **mismos nombres de constantes** (`AppTheme.primary`, `AppTheme.masculino`,
  `AppTheme.universidades`, etc.) y solo cambian sus valores hexadecimales — esto evitó tener
  que tocar las referencias `AppTheme.<color>` ya existentes en las 8 pantallas (siguen
  compilando igual).
- Se agregaron constantes nuevas: `background`, `surface`, `divider`, `ink`, `inkSecondary`,
  `inkMuted`, `primaryDark`, `error`. Estas reemplazan los ~30 usos dispersos de
  `Colors.black54`/`Colors.black38`/`Colors.black45`/`Colors.black87`/`Colors.grey`/
  `Colors.black12`/`Colors.black26`/`Colors.redAccent` encontrados en:
  `lib/screens/{home,gender,age,weather,pokemon,news,universities,about}_screen.dart` y
  `lib/widgets/{error_view,loading_view,tool_card}.dart`.
- `primaryLight` existía en el tema original pero no se usaba en ninguna pantalla (verificado
  con búsqueda en `lib/`); se reaprovechó el nombre para el nuevo tono claro de marca en vez de
  dejarlo huérfano.
- Los 2 gradientes hardcodeados (`Color(0xFF4A7FB5)` en el hero del Home y en el header de
  "Acerca de") se reemplazaron por `AppTheme.primaryDark`, ya que ambos eran el mismo azul de
  marca antiguo usado como segundo color del degradado.
- No se modificó ninguna lógica de negocio, modelo o servicio (`lib/models/`, `lib/services/`).

## 5. Archivos modificados (resumen)

| Archivo | Cambio |
|---|---|
| `android/app/src/main/AndroidManifest.xml` | + 4 `<queries>` (https/http/mailto/tel) |
| `lib/theme/app_theme.dart` | Paleta pastel completa + `snackBarTheme` floating |
| `lib/utils/url_launcher_helper.dart` | **Nuevo** — función `abrirUrl` compartida |
| `lib/screens/news_screen.dart` | Usa `abrirUrl`; colores neutros → `AppTheme.ink*` |
| `lib/screens/universities_screen.dart` | Usa `abrirUrl`; colores neutros → `AppTheme.ink*` |
| `lib/screens/about_screen.dart` | Usa `abrirUrl`; colores neutros → `AppTheme.ink*` |
| `lib/screens/{home,gender,age,weather,pokemon}_screen.dart` | Colores neutros → `AppTheme.ink*` / `AppTheme.primaryDark` |
| `lib/widgets/{error_view,loading_view,tool_card}.dart` | Colores neutros → `AppTheme.ink*` / `AppTheme.error` |

## 6. Restricciones del entorno de desarrollo

Este entorno no tiene el SDK de Flutter instalado (`flutter` no está en PATH) y el proyecto
nunca tuvo `flutter pub get` ejecutado (no existe `pubspec.lock` ni `.dart_tool/`). Por lo tanto:

- No fue posible correr `flutter analyze`, `flutter test` ni compilar un APK como parte de este
  cambio. La verificación fue una revisión manual y exhaustiva de cada archivo modificado.
- El editor puede mostrar errores de análisis tipo "Undefined class 'Color'" en **todos** los
  archivos `.dart` del proyecto (no solo los tocados aquí) — es consecuencia de que el analizador
  de Dart no tiene resuelto el grafo de paquetes, no un error introducido por este cambio.
- Ver `docs/Plan-Implementacion.md` para los comandos exactos que el usuario debe ejecutar en su
  máquina (con Flutter instalado) para validar la compilación real.
