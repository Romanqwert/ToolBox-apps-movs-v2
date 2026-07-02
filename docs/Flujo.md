# Flujo — Toolbox App

## 1. Flujo de navegación general

```
HomeScreen (grid 2x3 + acceso "Acerca de")
 ├─ GenderScreen        (Predecir Género)
 ├─ AgeScreen           (Predecir Edad)
 ├─ UniversitiesScreen  (Universidades)
 ├─ WeatherScreen       (Clima en RD)
 ├─ PokemonScreen       (Pokémon)
 ├─ NewsScreen          (Noticias)
 └─ AboutScreen         (Acerca de)
```

Todas las pantallas de herramienta son hojas (no navegan entre sí); se regresa al Home con el
botón "atrás" del `AppBar`/sistema (`Navigator.push` simple, sin rutas nombradas).

## 2. Flujo de estado por pantalla (patrón común)

Las 6 pantallas de herramienta comparten el mismo patrón de estados
(`enum _Estado { inicial?, cargando, exito, error }`):

```
[inicial] --(usuario busca / pantalla carga)--> [cargando]
[cargando] --(API responde OK)--> [exito]  -> LoadingView -> contenido
[cargando] --(API falla / sin conexión)--> [error] -> ErrorView (botón "Reintentar" -> cargando)
```

- `NewsScreen` y `WeatherScreen` cargan automáticamente en `initState()` (no tienen estado
  `inicial`, arrancan en `cargando`).
- `GenderScreen`, `AgeScreen`, `UniversitiesScreen`, `PokemonScreen` arrancan en `inicial` y
  esperan que el usuario escriba un valor y presione buscar.

## 3. Flujo: abrir un enlace externo (corrección del bug)

Antes de la corrección, este flujo **siempre** terminaba en el paso 4b (SnackBar de error),
sin importar si el dispositivo tenía apps capaces de abrir el enlace.

```
Usuario toca "Visitar noticia" / "Visitar sitio web" / Email / LinkedIn / GitHub
        │
        ▼
abrirUrl(context, url)   [lib/utils/url_launcher_helper.dart]
        │
        ▼
Uri.parse(url) + canLaunchUrl(uri)
        │
        ├─ true  ──► launchUrl(uri, mode: externalApplication)
        │              │
        │              ├─ éxito ──► (4a) se abre el navegador / cliente de correo / app externa
        │              └─ falla ──► (4b) SnackBar "No se pudo abrir el enlace."
        │
        └─ false ──► (4b) SnackBar "No se pudo abrir el enlace."
```

`canLaunchUrl` ahora puede devolver `true` en Android porque el manifiesto declara las
`<queries>` necesarias (ver [TRD.md](TRD.md#2-defecto-1--no-se-pudo-abrir-el-enlace)). El
SnackBar de error solo debería aparecer ahora en el caso genuino de que el dispositivo no tenga
ninguna app capaz de manejar el enlace.

## 4. Flujo: SnackBar y área segura (corrección del bug)

```
Cualquier pantalla llama ScaffoldMessenger.of(context).showSnackBar(SnackBar(...))
        │
        ▼
Scaffold consulta el `snackBarTheme` global (lib/theme/app_theme.dart)
        │
        ▼
behavior: SnackBarBehavior.floating
        │
        ▼
Flutter calcula el margen inferior incluyendo MediaQuery.padding.bottom
(altura de la barra de gestos / 3 botones del sistema)
        │
        ▼
El SnackBar se dibuja flotando POR ENCIMA de la barra de navegación del sistema,
nunca superpuesto a ella.
```

Este flujo aplica a **todos** los SnackBar de la app (fallo de enlace, validaciones de campo
vacío en Género/Edad/Pokémon/Universidades, error de audio en Pokémon) porque la corrección está
en el tema global, no en cada pantalla.

## 5. Flujo de datos (contexto, sin cambios funcionales)

Cada pantalla de herramienta sigue el mismo patrón MVC ligero, sin cambios en este trabajo:

```
Screen (StatefulWidget) --llama--> Service (lib/services/*.dart, usa `http`)
                                        │
                                        ▼
                                   API pública externa
                                        │
                                        ▼
Service --parsea JSON a--> Model (lib/models/*.dart)
                                        │
                                        ▼
Screen actualiza `_estado` con setState() y renderiza según el estado
```
