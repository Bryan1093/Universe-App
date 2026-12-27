# ASTRALIS: plan completo para el agente

Este documento reemplaza a `REVISION_ASTRALIS.md`: incluye sus correcciones. Fecha: 27 de diciembre de 2026.

## 0. Reglas para el agente

1. Trabaja una fase por vez. Un commit por tarea, `flutter analyze` y `flutter test` sin errores, y espera aprobación al cerrar cada fase.
2. Antes de programar un endpoint, haz una petición real, guarda la respuesta en `test/fixtures/` y modela a partir de ella. Este plan no se probó contra las APIs en vivo: si algo no coincide, manda la respuesta real e informa.
3. No inventes datos, imágenes, cifras ni créditos. Si falta un valor: "Sin dato".
4. Toda imagen muestra fuente, crédito, fecha y tipo: fotografía, imagen procesada, ilustración o simulación.
5. No agregues funciones fuera de este plan.

## 1. Qué hace distinta a la app

**Frase guía: "Mira el mismo cielo con distintos ojos".** Un atlas en español donde cada objeto se puede comparar en varias luces, con datos verificables.

Tres funciones propias, en este orden:
1. **Comparador de luz:** visible, infrarrojo y rayos X del mismo objeto, con deslizador. Alinear las imágenes a mano y guardar el ajuste. Empezar con 10 objetos bien hechos (Cangrejo, Pilares, Carina, Anillo del Sur, Quinteto de Stephan, Casiopea A, Orión, Sombrero, Andrómeda, Júpiter), solo en las bandas que existan.
2. **Fichas curadas en español:** qué se ve, qué significa cada color, a qué distancia está, qué instrumento lo captó.
3. **Funciona sin internet:** favoritos y fichas curadas guardados en el teléfono.

Quitar: XP, rangos, racha, estrellas de fondo y cualquier pantalla que no ayude a ver o entender.

## 2. Fuentes de datos

| Fuente | Para qué | Key | Nota |
|---|---|---|---|
| Image and Video Library `images-api.nasa.gov` (`/search`, `/asset`, `/metadata`, `/captions`) | Galerías, video, audio | No | Sin filtro por telescopio ni tipo de objeto |
| APOD `science.nasa.gov/wp-json/wp/v2/apod-basic` | Imagen del día y archivo | No | El antiguo está retirado |
| Exoplanet Archive (TAP) | Exoplanetas filtrables | No | Tabla `pscomppars` |
| MAST (STScI) | Observaciones reales de Webb y Hubble por instrumento y filtro | No para datos públicos | No es api.nasa.gov. Vistas previas en `jpegURL` |
| SDO | Sol por longitud de onda | No | Imágenes directas, no API REST: verificar URL |
| EPIC | Disco completo de la Tierra | Según host | Probar `epic.gsfc.nasa.gov/api/natural` |
| EONET | Incendios, volcanes, tormentas | No | |
| GIBS | Mapas satelitales por fecha y capa | No | Son teselas de mapa |
| Mars, Moon y Vesta Trek | Mapas navegables | No | Teselas WMTS |
| NeoWs (api.nasa.gov) | Asteroides por fecha | Sí | |
| SSD/CNEOS (JPL) | Acercamientos, bolas de fuego, riesgo | No | Para web puede requerir proxy (CORS) |
| DONKI `ccmc.gsfc.nasa.gov/DONKI-API/get/` | Clima espacial | No | Mudado el 30/09/2026 |
| TLE `tle.ivanstanojevic.me` | Posición de satélites | No | Comunitaria y puede caer. Alternativa: CelesTrak |
| OSDR | Experimentos de biología espacial | No | Baja prioridad |

No usar: Mars Rover Photos y Earth API (archivadas), InSight (misión terminada).

Los telescopios también son satélites, pero James Webb no orbita la Tierra como los demás: no mostrarlo en un rastreador TLE.

Contenido de ESA/Webb y ESA/Hubble (no es NASA): sirve para las imágenes curadas, con el crédito que exige su licencia. Revisar cada imagen. No usar el logo de la NASA.

## 3. Filtros

Mostrar solo lo que cada fuente soporta.

- **Biblioteca de imágenes:** texto, tipo de medio, año desde y hasta, centro, palabras clave. Para "nebulosas" o "galaxias", usar consultas curadas y excluir fotos de personas y laboratorios.
- **Webb y Hubble (MAST):** misión, instrumento, filtro, objeto o coordenadas, fecha, programa. Solo datos públicos. No descargar FITS en el teléfono.
- **Exoplanetas:** método (`discoverymethod`), año (`disc_year`), instalación (`disc_facility`), radio (`pl_rade`), temperatura (`pl_eqt`), distancia (`sy_dist`, en pársecs).
- **Sol:** longitud de onda (171, 193, 304 Å, entre otras), con una línea que explique cada una.
- **Tierra:** fecha, capa, categoría de evento.
- **Asteroides:** fecha, tamaño, distancia, velocidad, potencialmente peligroso. Explicar que "peligroso" es una categoría orbital, no un aviso de impacto.

## 4. Pantallas

Navegación de 4 secciones:
1. **Explorar:** buscador global y lista de misiones (Webb, Hubble, Chandra, SDO, Cassini, Perseverance, ISS). Ficha de misión: qué es, estado, instrumentos, filtros y cuadrícula.
2. **Atlas:** galaxias, nebulosas, agujeros negros, exoplanetas, sistema solar. Fichas curadas y comparador.
3. **Hoy:** APOD, Tierra, Sol, asteroides, eventos.
4. **Guardado:** favoritos, colecciones y descargas sin conexión.

**Visor:** zoom con carga progresiva (miniatura, mediana, grande), compartir con crédito, guardar, enlace a la fuente.

Cada pantalla tiene estados de carga, vacío, sin conexión, límite de API y error con "Reintentar".

## 5. Diseño

- Colores: fondo `#000000`, superficie `#101214`, texto `#ECEDEE`, secundario `#9BA1A8`, acento `#8AB4FF`.
- Tipografía: Schibsted Grotesk (interfaz) y Literata (lectura), incluidas como assets.
- Escala: 12, 14, 16, 20, 28, 40. Espaciado: 4, 8, 12, 16, 24, 40. Radio: 4.
- Imágenes de borde a borde. Listas en vez de tarjetas. Sin degradados decorativos, píldoras, emojis ni títulos en mayúsculas.
- Movimiento solo como respuesta: la foto se expande al abrirla y los filtros aparecen desde abajo.
- Cuadrícula de 2 columnas en teléfono, más en tablet y escritorio.
- Accesibilidad: áreas de 48 px, contraste AA, texto escalable, descripción en imágenes, respetar reducción de movimiento.
- Ícono y pantalla de arranque propios.

Antes de programar la fase de diseño, presenta 3 pantallas (Explorar, ficha, visor) para aprobación.

## 6. Idioma

Las descripciones de la NASA vienen en inglés.
- Interfaz en español neutro con tuteo (sin voseo), textos en archivos ARB con `flutter_localizations`.
- Fichas curadas: redactadas en español y revisadas.
- Contenido en vivo: mostrar el original marcado "en inglés". Si luego se traduce automáticamente, indicarlo y permitir ver el original.

## 7. Arquitectura

Paquetes sugeridos (usar versiones estables compatibles):
- `go_router` para navegación y enlaces.
- `flutter_riverpod` para estado, reemplazando el controlador único de 540 líneas.
- `dio` para tiempos límite, reintentos y cancelación.
- `drift` o `shared_preferences` para caché y favoritos (verificar soporte web).
- `freezed` y `json_serializable` para modelos.
- `cached_network_image` (ya está), `photo_view`, `share_plus`, `intl`.

Estructura por función: `features/explore`, `features/atlas`, `features/today`, `features/saved`, `core/`.

Un repositorio por fuente. Caché con vencimiento: imagen del día por fecha, asteroides y eventos 1 hora, exoplanetas 1 día. Pedir datos solo al abrir la pantalla, no todo al arrancar.

**Antes de publicar:** un proxy pequeño (por ejemplo Cloudflare Workers) que guarde la API key y cachee respuestas. Una key dentro de la app se puede extraer.

## 8. Correcciones obligatorias

- [ ] DONKI al host nuevo.
- [ ] Eliminar el APOD antiguo; no usar `url` como imagen.
- [ ] Corregir gravedad de TON 618 (unas 23 g en el horizonte) y Sagitario A* (unas 360 000 g); verificar los 12 objetos con fuentes.
- [ ] `nasa_id` revisado por objeto y etiqueta correcta.
- [ ] Sin valores por defecto inventados en exoplanetas.
- [ ] Errores visibles; no cachear fallos.
- [ ] Corregir la carrera al cambiar de galería.
- [ ] Permiso de red en `macos/Runner/Release.entitlements`.
- [ ] README, nombre visible e ícono.

## 9. Fases y criterio de "terminado"

| Fase | Contenido | Terminada cuando |
|---|---|---|
| 1 | Correcciones (sección 8, salvo ícono) | Cada fuente muestra datos reales o un error claro |
| 2 | Arquitectura y pruebas con fixtures | Pruebas de éxito, vacío y error por fuente |
| 3 | Diseño y navegación | Las 3 pantallas aprobadas y aplicadas |
| 4 | Explorar con filtros y visor | Filtros combinables y scroll continuo |
| 5 | Atlas y comparador | 10 objetos con créditos verificados |
| 6 | Guardado y sin conexión | Funciona en modo avión |
| 7 | MAST, Sol y exoplanetas avanzados | Filtros reales verificados |
| 8 | Publicación | Proxy, ícono, privacidad, reporte de errores, prueba en teléfonos reales |

Dejar para después: mapas GIBS y Trek, rastreador de satélites, notificaciones y widgets. No incluir cuentas de usuario ni chat con IA en la primera versión.
