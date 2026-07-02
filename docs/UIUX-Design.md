# UI/UX Design — Paleta pastel Toolbox App

## 1. Concepto

Paleta pastel cálida con **beige** como base neutra y **salmón** como color de marca, en lugar
de la paleta anterior (azul marino corporativo `#2E5C8A`, rosa saturado, rojo vino, amarillo
Pokémon puro). Cada herramienta conserva un acento distinto, pero todos los acentos se llevaron
a un tono "dusty"/apagado de intensidad similar, para que la app se sienta como una sola familia
de colores y no como 6 apps distintas pegadas entre sí.

Regla de diseño: los tonos de acento son **dustys de profundidad media** (no pasteles muy
claros) precisamente para que el texto/ícono blanco que llevan encima (AppBar, `CircleAvatar`,
chips, botones) siga siendo legible. Los tonos "Fondo" (muy claros) se reservan para superficies
de fondo, nunca para texto/íconos blancos encima.

## 2. Paleta — neutros

| Token | Hex | Uso |
|---|---|---|
| `AppTheme.background` | `#F5ECDD` | Fondo general de todas las pantallas (beige) |
| `AppTheme.surface` | `#FFF8F0` | Tarjetas (`Card`), campos de texto (crema, más claro que el fondo) |
| `AppTheme.divider` | `#E4D5C2` | Separadores sutiles |
| `AppTheme.ink` | `#3F3128` | Texto principal (reemplaza `Colors.black87`) |
| `AppTheme.inkSecondary` | `#7C6A5C` | Texto secundario (reemplaza `Colors.black54`/`black45`) |
| `AppTheme.inkMuted` | `#B0A192` | Hints, pies de página, iconografía apagada (reemplaza `Colors.black38`/`grey`) |

## 3. Paleta — marca

| Token | Hex | Uso |
|---|---|---|
| `AppTheme.primary` (salmón) | `#D97A61` | AppBar de Home/Acerca de, botones primarios, marca general |
| `AppTheme.primaryDark` | `#C15D45` | Segundo color de degradados (hero del Home, header de Acerca de) |
| `AppTheme.primaryLight` | `#F6D9CC` | Tono claro de marca, disponible para futuros contenedores/chips |
| `AppTheme.error` | `#B5533C` | Ícono de error en `ErrorView` (terracota, semántico, distinto del acento de Universidades) |

## 4. Paleta — acentos por herramienta

| Herramienta | Token | Hex | Fondo claro |
|---|---|---|---|
| Predecir Género (masculino) | `AppTheme.masculino` | `#6C93B8` (azul empolvado) | `masculinoFondo` `#EAF2F8` |
| Predecir Género (femenino) | `AppTheme.femenino` | `#C9748C` (rosa empolvado) | `femeninoFondo` `#FBEAF0` |
| Predecir Edad — Joven | `AppTheme.joven` | `#7FA06B` (verde salvia) | — |
| Predecir Edad — Adulto | `AppTheme.adulto` | `#CE9046` (miel/ocre) | — |
| Predecir Edad — Anciano | `AppTheme.anciano` | `#8C7686` (malva) | — |
| Universidades | `AppTheme.universidades` | `#B96C4D` (terracota) | — |
| Clima en RD | `AppTheme.clima` | `#5D9FB0` (azul cielo apagado) | — |
| Pokémon (amarillo) | `AppTheme.pokemonAmarillo` | `#E9C158` (dorado pastel) | — |
| Pokémon (azul) | `AppTheme.pokemonAzul` | `#5E76A8` (azul índigo apagado) | — |
| Noticias | `AppTheme.noticias` | `#4F8F82` (verde azulado/seafoam) | — |

Con esto, la grilla de 6 herramientas del Home sigue teniendo 6 acentos claramente
distinguibles entre sí (azul, rosa, terracota, azul cielo, índigo, seafoam), pero todos dentro
de la misma familia pastel/apagada.

## 5. Componentes afectados

- **AppBar**: fondo `primary` (salmón) en Home/Acerca de; cada pantalla de herramienta usa su
  propio acento como fondo de AppBar (sin cambios de estructura, solo de color, vía
  `AppTheme.<tool>` ya usado en el código).
- **Cards**: fondo `surface` (crema) sobre `background` (beige), esquinas redondeadas 16px
  (sin cambios respecto al tema anterior, solo el color base).
- **Botones primarios** (`ElevatedButton`, `PrimaryButton`): fondo `primary` por defecto, o el
  acento de la herramienta cuando se pasa explícitamente (p. ej. botón "Buscar" en Pokémon usa
  `AppTheme.pokemonAzul`).
- **SnackBar**: fondo `ink` (marrón oscuro cálido) con texto blanco, flotante con esquinas
  redondeadas — ver corrección de bug en [TRD.md](TRD.md#3-defecto-2--snackbar-montado-sobre-la-barra-de-navegación-del-sistema).
- **Iconos de marca de terceros** en "Acerca de" (Gmail `#EA4335`, LinkedIn `#0A66C2`, GitHub
  `#24292F`) se mantienen sin cambios — son colores de marca reconocibles de servicios externos,
  no colores de la paleta propia de la app.

## 6. Antes / después (resumen)

| Elemento | Antes | Después |
|---|---|---|
| Fondo general | `#F6F8FB` (gris azulado frío) | `#F5ECDD` (beige cálido) |
| Color de marca | `#2E5C8A` (azul marino) | `#D97A61` (salmón) |
| Texto secundario | `Colors.black54` (gris neutro) | `#7C6A5C` (marrón cálido) |
| SnackBar | Fixed, pegado al borde, gris oscuro Material por defecto | Floating, con margen, fondo `ink`, esquinas redondeadas |
| Acentos de herramienta | Colores saturados/corporativos (`#4A90E2`, `#E91E8C`, `#7B2D26`, `#21759B`...) | Tonos pastel "dusty" de profundidad similar |

## 7. Accesibilidad / contraste

Los acentos de herramienta se calibraron a una luminosidad media (similar a la paleta original,
que ya usaba tonos como `#4A90E2`) para que el texto/ícono blanco encima mantenga un contraste
razonable — no se usaron pasteles muy claros para elementos con texto blanco encima (esos tonos
claros quedaron reservados para los "Fondo": `masculinoFondo`, `femeninoFondo`, `background`,
`surface`). No se hizo una auditoría formal WCAG (fuera de alcance para este cambio), pero el
criterio aplicado es el mismo nivel de contraste que ya tenía la app original, que no había
recibido quejas de legibilidad.
