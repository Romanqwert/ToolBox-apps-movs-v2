# PRD — Toolbox App

## 1. Resumen

Toolbox App es una aplicación Flutter (Android/iOS/Web) que agrupa 6 utilidades independientes
(predicción de género, predicción de edad, universidades por país, clima en RD, buscador de
Pokémon y noticias de WordPress.org) más una pantalla "Acerca de", todas accesibles desde una
grilla en el Home (`lib/screens/home_screen.dart`).

Este documento cubre dos frentes de trabajo solicitados sobre la app ya existente:

1. **Corrección de 2 defectos** reportados con capturas de pantalla reales del dispositivo del
   usuario (ver sección 3).
2. **Rediseño visual completo** con una paleta pastel propia (base beige + salmón).

## 2. Problema / motivación

El usuario reportó, usando la app en un dispositivo Android real:

- Al presionar "Visitar noticia" (Noticias WordPress) o "Visitar sitio web" (Universidades por
  País), la app muestra el mensaje **"No se pudo abrir el enlace."** en vez de abrir el enlace.
  Esto rompe la función principal de 3 de las 8 pantallas (Noticias, Universidades, Acerca de),
  ya que ninguno de sus enlaces externos funciona.
- El SnackBar de error (el mismo mensaje anterior) aparece **superpuesto a la barra de
  navegación del sistema Android**, tapándola parcialmente — descrito por el usuario como "la
  imagen se monta sobre el menú".
- Adicionalmente, el usuario pidió modernizar la identidad visual de la app con una paleta
  pastel única (beige, salmón, y tonos relacionados) en lugar de la paleta actual, más
  corporativa/saturada (azul marino, rosa fuerte, rojo vino, amarillo Pokémon puro, etc.).

## 3. Evidencia (capturas del usuario)

- Captura 1 — pantalla "Noticias WordPress": SnackBar "No se pudo abrir el enlace." flotando
  sobre la barra de navegación de gestos de Android, en la parte inferior de la pantalla.
- Captura 2 — pantalla "Universidades por País" (búsqueda "Dominican Republic"): mismo
  SnackBar, mismo problema de superposición sobre los botones de navegación (⋮⋮⋮, ○, ←).

## 4. Usuarios objetivo

Estudiantes y usuarios generales que usan la app como caja de herramientas de consulta rápida
(clima, universidades, noticias, datos curiosos de nombres/Pokémon). Es una app personal/de
portafolio de un estudiante de Desarrollo de Software (ver `lib/screens/about_screen.dart`), no
un producto comercial con equipo de soporte — las decisiones de alcance priorizan simplicidad
sobre infraestructura empresarial (sin CI/CD, sin backend propio, sin analítica).

## 5. Objetivos

1. Todo enlace externo tocado en la app (noticias, sitios de universidades, email, LinkedIn,
   GitHub) debe abrir la app externa correspondiente en un dispositivo Android real con
   navegador/cliente de correo instalado.
2. Ningún SnackBar debe quedar visualmente superpuesto a la barra de sistema (gestos o
   3 botones) en ningún dispositivo Android.
3. La app debe tener una identidad visual pastel coherente y propia (beige + salmón como base)
   aplicada a las 8 pantallas, no solo a las 2 donde se detectaron los bugs.

## 6. No-objetivos (fuera de alcance)

- No se agregan pantallas ni funcionalidades nuevas (no se toca la lógica de negocio ni las
  llamadas a las APIs externas: agify, genderize, PokeAPI, Open-Meteo, universities API,
  WordPress REST API).
- No se agrega modo oscuro (queda como mejora futura, no solicitada).
- No se configura CI/CD ni control de versiones (el proyecto no es un repositorio git en este
  momento); la verificación es manual/estática.

## 7. Requerimientos funcionales

| # | Pantalla(s) | Requerimiento |
|---|---|---|
| RF-1 | Noticias, Universidades, Acerca de | Al tocar un enlace válido (`http`/`https`/`mailto`), la app debe abrirlo en una app externa. Si el dispositivo genuinamente no tiene ninguna app capaz de manejarlo, se muestra el SnackBar de error existente. |
| RF-2 | Todas (cualquier pantalla que muestre un SnackBar) | El SnackBar debe respetar el área segura inferior del dispositivo y no superponerse a los botones/gestos del sistema. |
| RF-3 | Home + las 8 pantallas | La app usa una paleta de colores pastel única (beige/salmón + acentos apagados por herramienta) de forma consistente en AppBar, botones, tarjetas, chips y textos. |
| RF-4 | Todas | Cada herramienta conserva un color de acento distinguible entre sí (no todo debe verse igual), para mantener la usabilidad de la grilla del Home. |

## 8. Criterios de éxito / cómo se valida

- Instalando el APK en un dispositivo Android 11+ real: los 3 botones "Visitar noticia" (uno
  por noticia), los botones "Visitar sitio web" (uno por universidad) y los 3 accesos de
  "Acerca de" (Email, LinkedIn, GitHub) abren la app externa correspondiente.
- Provocando un SnackBar (por ejemplo, dejando vacío el campo de búsqueda en Predicción de
  Género/Edad/Pokémon/Universidades y presionando buscar), el mensaje aparece flotando con
  margen, sin tapar la barra de navegación del sistema.
- Revisión visual de las 8 pantallas: fondo beige, tarjetas en tono crema, acento salmón como
  color de marca (AppBar de Home/Acerca de, botones primarios) y un acento pastel distinto por
  herramienta.

## 9. Riesgos / restricciones conocidas

- El entorno de desarrollo actual no tiene el SDK de Flutter instalado (no hay `flutter` en
  PATH, no existe `pubspec.lock`/`.dart_tool`), por lo que la verificación de esta iteración es
  estática (lectura de código) y no se pudo correr `flutter analyze`/`flutter test` ni compilar
  un APK. Ver `docs/Plan-Implementacion.md` sección de verificación para los pasos que el
  usuario debe correr localmente.
- El proyecto no es un repositorio git; no hay forma de revertir automáticamente con
  `git checkout` si algo sale mal — se recomienda que el usuario inicialice git antes de seguir
  iterando (fuera del alcance de este cambio).
