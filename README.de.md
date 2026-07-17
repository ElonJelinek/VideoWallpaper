# VideoWallpaper

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Deutsch](README.de.md) | [日本語](README.ja.md) | [Français](README.fr.md) | [Español](README.es.md)

VideoWallpaper 0.0.1 ist ein nativer Video-Hintergrund für macOS. Die App ist
kein Bildschirmschoner und installiert keine `.saver`-Datei.

## Funktionen

- AppKit und AVFoundation zeigen Videos auf jedem Monitor hinter den
  Finder-Schreibtischsymbolen an.
- Zwei `AVPlayerLayer` überblenden Videos und füllen den Bildschirm ohne Balken.
- Jedes integrierte oder externe Video kann hinzugefügt, gewählt und entfernt
  werden. Vor dem Entfernen erscheint eine Bestätigung; die Originaldatei bleibt
  erhalten und mindestens ein Video verbleibt.
- Wiedergabe der Reihe nach, zufällig oder als Einzelvideo-Schleife. Eine
  Änderung startet das aktuelle Video nicht neu.
- Videoton kann wiedergegeben oder stummgeschaltet werden.
- Der Bildschirm bleibt 10, 15 oder 30 Minuten, 1, 2 oder 5 Stunden oder für
  eine eigene Dauer aktiv. Menü und Statussymbol zeigen den Zustand und die
  Restzeit; danach wird die Funktion automatisch beendet.
- Der aktuell in macOS ausgewählte Bildschirmschoner kann sofort gestartet werden.
- Englisch, vereinfachtes und traditionelles Chinesisch, Deutsch, Japanisch,
  Französisch und Spanisch lassen sich sofort über die Menüleiste wählen.
- Die App läuft standardmäßig nur in der Menüleiste; das Dock-Symbol ist optional.

Es bestehen keine Laufzeitabhängigkeiten von Godot, Blender, SceneKit, SwiftUI
oder `ScreenSaver.framework`.

## Videos

Legen Sie `.mp4`-, `.mov`- oder `.m4v`-Dateien in `video/` ab. Für echtes 4K ist
ein Quellvideo mit 3840×2160 Pixeln erforderlich.

## Ohne Xcode bauen

Es werden nur die Apple Command Line Tools benötigt:

```sh
./tools/build_native_video_release.sh
```

Die App entsteht unter `dist/VideoWallpaper-0.0.1/VideoWallpaper.app`.

## Installation

Ziehen Sie `VideoWallpaper.app` in den Programme-Ordner. Über das Hai-Symbol in
der Menüleiste verwalten Sie Videos, Ton, Aktivzeit, Sprache und Dock-Symbol.
