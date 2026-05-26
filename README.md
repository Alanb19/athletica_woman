# Athletica Woman

App de bienestar para mujeres: **Pilates · Upper Body · Swimming · Recovery · Progress**.

PWA instalable en iPhone, sin App Store, sin Mac, sin coste.

## Pantallas

- **Dashboard** — fecha de hoy, bloque sugerido del día, slider Readiness, stats semanales (adherencia, días activos, ejercicios, carga).
- **Pilates / Upper / Swimming / Recovery** — checklist con vídeo de técnica por ejercicio. Marca completados; el estado persiste por fecha en el dispositivo.
- **Progress** — adherencia semanal en %, gráfico de barras de ejercicios por día, desglose por bloque.

## Stack

- Flutter 3.x · Dart 3.11+
- `shared_preferences` (persistencia local)
- `url_launcher` (vídeos YouTube)
- `intl` (fechas en español)

```
lib/
  main.dart
  models/exercise.dart
  data/training_data.dart
  services/storage_service.dart
  screens/
    dashboard_screen.dart
    block_screen.dart        ← genérico, lo usan los 4 bloques
    pilates_screen.dart
    training_screen.dart     ← Upper Body
    swimming_screen.dart
    recovery_screen.dart
    progress_screen.dart
web/
```

## Desarrollo local

```bash
flutter pub get
flutter run -d chrome
flutter test
flutter analyze
```

## Build PWA

```bash
flutter build web --release --base-href /athletica_woman/
```

Salida en `build/web/`.

## Instalar en iPhone

1. Push del código a GitHub (instrucciones abajo).
2. Espera 3-6 min a que el workflow despliegue a GitHub Pages.
3. En el iPhone: abre **Safari** → URL `https://<usuario>.github.io/athletica_woman/`.
4. Botón **Compartir** ⬆ → **Añadir a pantalla de inicio** → **Añadir**.
5. Se crea icono "Athletica" en home. Ábrelo desde ahí — se ve como app real, sin barras del navegador.

Datos guardados en `localStorage` del dispositivo. Cerrar la app no borra el progreso.

## Subir a GitHub + deploy automático

```bash
git init
git add .
git commit -m "Initial Athletica Woman PWA"
git branch -M main
git remote add origin https://github.com/<usuario>/athletica_woman.git
git push -u origin main
```

Después en GitHub: **Settings → Pages → Branch: `gh-pages` / root → Save**.

El workflow `.github/workflows/deploy.yml` recompila y publica en cada push a `main`.

## Limitaciones

- Vídeos abren en pestaña Safari/YouTube nueva (no embed in-app).
- Sin notifications push nativas.
- Sin acceso a HealthKit/Garmin (sería app nativa, requiere Mac).
