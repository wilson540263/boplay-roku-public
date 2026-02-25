# BOPlay TV7 para Roku (SceneGraph)

Este canal Roku replica el flujo principal de la APK:
- Carga listas desde `GET /api/playlists`
- Parsea M3U y muestra canales
- Inicia stream con `GET /api/start_hls`
- Reproduce HLS
- Mantiene sesión con `GET /api/heartbeat`
- Cierra con `GET /api/stop_hls`

## Estructura
- `manifest`
- `source/main.brs` (entrada SceneGraph)
- `components/MainScene.xml`
- `components/MainScene.brs`
- `components/ApiTask.xml`
- `components/ApiTask.brs`

## Configuración backend
En `source/main.brs`, edita:
- `scene.backendBaseUrl = "https://tv.boplay.com.ar"`

Debe apuntar a la IP/host real de tu backend TV7 accesible desde Roku.

Configuración actual de release: `https://tv.boplay.com.ar`.

## Sideload (modo desarrollador)
1. Habilita Developer Mode en Roku (`Home` x3, `Up` x2, `Right`, `Left`, `Right`, `Left`, `Right`).
2. Reinicia y toma IP del Roku.
3. Comprime el contenido de `roku-channel` en un `.zip` (raíz del zip: `manifest`, `source/`, `components/`).
4. Abre `http://IP_DEL_ROKU` en navegador.
5. Sube el `.zip` e instala.

## Generar ZIP de release
```bash
cd /opt/tv7/roku-channel
chmod +x scripts/build_roku_zip.sh
./scripts/build_roku_zip.sh
```

El archivo sale en `dist/`.

## Publicación en Channel Store
1. Completa metadata: `docs/STORE_METADATA_TEMPLATE.md`.
2. Publica policy/support en hosting público externo (GitHub Pages recomendado) usando `public-site/`.
3. Revisa `docs/PUBLISH_CHECKLIST.md`.
4. Sube el ZIP de `dist/` al portal de Roku Developer.

## Notas
- Versión actual: MVP funcional con SceneGraph.
- Incluye placeholders de arte para empaquetado; reemplázalos por branding final antes de release público.
