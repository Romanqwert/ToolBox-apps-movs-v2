# Plan de Implementación — Toolbox App

Estado: **implementado** en este cambio (los pasos 1-4 ya se aplicaron al código). Este
documento sirve como bitácora del orden seguido y como checklist de verificación pendiente para
el usuario (paso 5, requiere el SDK de Flutter instalado localmente).

## Paso 1 — Corregir apertura de enlaces (Android)

- [x] Agregar 4 entradas `<queries>` (`https`, `http`, `mailto`, `tel`) a
      `android/app/src/main/AndroidManifest.xml`.
- [x] Crear `lib/utils/url_launcher_helper.dart` con la función compartida `abrirUrl`.
- [x] Reemplazar los 3 métodos `_abrirUrl` duplicados en `news_screen.dart`,
      `universities_screen.dart` y `about_screen.dart` por llamadas a `abrirUrl(context, url)`.

## Paso 2 — Corregir SnackBar sobre la barra de navegación

- [x] Agregar `snackBarTheme` (`SnackBarBehavior.floating`) a `lib/theme/app_theme.dart`.
      Corrección centralizada: cubre todos los `showSnackBar()` existentes sin tocarlos uno por
      uno.

## Paso 3 — Rediseño de paleta pastel (beige + salmón)

- [x] Reescribir `lib/theme/app_theme.dart`: nuevos valores hex para todas las constantes de
      color existentes + constantes nuevas (`background`, `surface`, `divider`, `ink`,
      `inkSecondary`, `inkMuted`, `primaryDark`, `error`).
- [x] Reemplazar ~30 usos de `Colors.black54/38/45/87/12/26`, `Colors.grey` y `Colors.redAccent`
      dispersos en las 8 pantallas y 3 widgets compartidos por los tokens nuevos de `AppTheme`.
- [x] Reemplazar los 2 gradientes hardcodeados (`Color(0xFF4A7FB5)`) por `AppTheme.primaryDark`.
- [x] Mantener sin cambios los colores de marca de terceros en "Acerca de" (Gmail, LinkedIn,
      GitHub) y toda la lógica de negocio/servicios/modelos.

## Paso 4 — Documentación

- [x] `docs/PRD.md`, `docs/TRD.md`, `docs/UIUX-Design.md`, `docs/Flujo.md` (este archivo es el
      quinto).

## Paso 5 — Verificación (pendiente, requiere Flutter SDK local)

Este entorno de trabajo no tiene Flutter instalado (`flutter` no está en PATH) ni se había
corrido nunca `flutter pub get` en el proyecto (no existía `pubspec.lock`/`.dart_tool/`). La
revisión aquí fue estática: se releyó cada archivo modificado completo para confirmar sintaxis
válida de Dart y que no quedaran referencias colgantes (`_abrirUrl` ya no existe en ningún
archivo, verificado por búsqueda global).

El usuario debe correr, en una máquina con Flutter instalado:

```bash
flutter pub get
flutter analyze
flutter test
flutter run   # o: flutter build apk --debug
```

Y validar manualmente en un dispositivo/emulador Android 11+:

1. Abrir "Noticias" → tocar "Visitar noticia" en cualquiera de las 3 noticias → debe abrir el
   navegador con el artículo.
2. Abrir "Universidades" → buscar un país (p. ej. "Dominican Republic") → tocar "Visitar sitio
   web" en cualquier resultado → debe abrir el navegador.
3. Abrir "Acerca de" → tocar Email, LinkedIn y GitHub → cada uno debe abrir su app
   correspondiente (correo, navegador, navegador).
4. En cualquier pantalla, provocar un SnackBar (p. ej. presionar "Predecir"/"Buscar" con el
   campo de texto vacío) → el mensaje debe flotar con margen, sin tapar la barra de navegación
   del sistema, en un dispositivo con navegación por gestos.
5. Recorrer las 8 pantallas visualmente y confirmar la paleta pastel (fondo beige, tarjetas
   crema, AppBar salmón/acento por herramienta) — comparar contra `docs/UIUX-Design.md`.

## Notas de rollout

- El proyecto no es un repositorio git; no hubo commit de este cambio. Se recomienda al usuario
  inicializar git (`git init`) y hacer un primer commit antes de seguir iterando, para poder
  revertir cambios futuros con seguridad. Esto no se hizo de forma unilateral porque es una
  decisión que le corresponde al usuario.
- No se requieren migraciones de datos ni cambios de configuración de backend: todos los cambios
  son de cliente (Flutter + manifiesto de Android).
