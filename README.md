# Astralis

Atlas astronómico interactivo en español construido en Flutter con datos e imágenes reales de APIs públicas de la NASA y archivos científicos abiertos.

> **Aviso:** Astralis es una aplicación educativa independiente y no está afiliada ni respaldada por la NASA, ESA o JPL.

## Fuentes de datos integradas

- **APOD** (`science.nasa.gov/wp-json/wp/v2/apod-basic`): Imagen astronómica del día y archivo histórico (sin API key).
- **NASA Image and Video Library** (`images-api.nasa.gov`): Galerías reales de James Webb, Hubble, Chandra, SDO, Perseverance, Cassini e ISS (sin API key).
- **EPIC** (`epic.gsfc.nasa.gov/api/natural`): Disco completo de la Tierra desde el punto Lagrange L1 (sin API key).
- **DONKI** (`ccmc.gsfc.nasa.gov/DONKI-API/get/FLR`): Registro de llamaradas solares (sin API key).
- **EONET** (`eonet.gsfc.nasa.gov/api/v3/events`): Eventos naturales activos en la Tierra (sin API key).
- **NASA Exoplanet Archive** (`exoplanetarchive.ipac.caltech.edu/TAP/sync`): Exoplanetas confirmados sobre tabla `pscomppars` (sin API key).
- **NeoWs** (`api.nasa.gov/neo/rest/v1/feed`): Asteroides cercanos a la Tierra (usa `NASA_API_KEY` o `DEMO_KEY`).

## Pruebas y análisis

```powershell
flutter analyze --no-pub
$env:NO_PROXY='127.0.0.1,localhost'; $env:no_proxy='127.0.0.1,localhost'; flutter test --no-pub
```
