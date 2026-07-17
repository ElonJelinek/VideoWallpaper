# VideoWallpaper

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Deutsch](README.de.md) | [日本語](README.ja.md) | [Français](README.fr.md) | [Español](README.es.md)

VideoWallpaper 0.0.1 es un fondo de vídeo nativo para macOS. No es un
salvapantallas y no instala ningún archivo `.saver`.

## Funciones

- AppKit y AVFoundation colocan vídeos detrás de los iconos del escritorio del
  Finder en cada pantalla.
- Dos instancias de `AVPlayerLayer` funden los vídeos y llenan la pantalla sin
  barras negras.
- Se puede añadir, elegir y quitar cualquier vídeo integrado o externo. Siempre
  se solicita confirmación, el archivo original no se elimina y se conserva al
  menos un vídeo.
- Reproducción en orden, aleatoria o repetición de un solo vídeo, sin reiniciar
  el vídeo actual al cambiar el orden.
- El audio del vídeo se puede activar o silenciar.
- La pantalla puede mantenerse activa durante 10, 15 o 30 minutos, 1, 2 o 5
  horas, o un tiempo personalizado. El menú muestra el tiempo restante, el
  icono cambia mientras está activo y después se desactiva automáticamente.
- El salvapantallas seleccionado actualmente en macOS se inicia desde el menú.
- Inglés, chino simplificado y tradicional, alemán, japonés, francés y español
  se pueden cambiar al instante desde la barra de menús.
- La aplicación funciona solo en la barra de menús de forma predeterminada; el
  icono del Dock es opcional.

No hay dependencias en tiempo de ejecución de Godot, Blender, SceneKit, SwiftUI
ni `ScreenSaver.framework`.

## Vídeos

Coloca archivos `.mp4`, `.mov` o `.m4v` en `video/`. Para reproducir en 4K real,
el vídeo de origen debe tener una resolución de 3840×2160.

## Compilar sin Xcode

Solo se necesitan las Apple Command Line Tools:

```sh
./tools/build_native_video_release.sh
```

La aplicación se genera en `dist/VideoWallpaper-0.0.1/VideoWallpaper.app`.

## Instalación

Arrastra `VideoWallpaper.app` a Aplicaciones y ábrela. El icono de tiburón de la
barra de menús permite gestionar vídeos, audio, tiempo activo, idioma e icono
del Dock.
