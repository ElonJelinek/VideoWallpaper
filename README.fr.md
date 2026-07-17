# VideoWallpaper

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Deutsch](README.de.md) | [日本語](README.ja.md) | [Français](README.fr.md) | [Español](README.es.md)

VideoWallpaper 0.0.1 est un fond d’écran vidéo natif pour macOS. Ce n’est pas
un économiseur d’écran et aucun fichier `.saver` n’est installé.

## Fonctions

- AppKit et AVFoundation placent une vidéo derrière les icônes du Finder sur
  chaque écran.
- Deux `AVPlayerLayer` assurent les fondus et remplissent l’écran sans bandes.
- Toute vidéo intégrée ou externe peut être ajoutée, choisie et retirée. Une
  confirmation est toujours demandée, le fichier original n’est pas supprimé
  et au moins une vidéo est conservée.
- Lecture dans l’ordre, aléatoire ou en boucle sur une seule vidéo, sans
  redémarrer la vidéo actuelle lors d’un changement.
- Activation ou désactivation du son de la vidéo.
- L’écran peut rester éveillé pendant 10, 15 ou 30 minutes, 1, 2 ou 5 heures,
  ou pendant une durée personnalisée. Le menu affiche le temps restant,
  l’icône change pendant l’activation, puis la fonction se désactive.
- L’économiseur d’écran actuellement choisi dans macOS peut être lancé depuis le menu.
- Anglais, chinois simplifié et traditionnel, allemand, japonais, français et
  espagnol sont disponibles immédiatement depuis la barre des menus.
- L’application fonctionne par défaut dans la barre des menus ; l’icône du Dock
  est facultative.

Aucune dépendance d’exécution à Godot, Blender, SceneKit, SwiftUI ou
`ScreenSaver.framework`.

## Vidéos

Placez les fichiers `.mp4`, `.mov` ou `.m4v` dans `video/`. Une source de
3840×2160 est nécessaire pour une véritable lecture 4K.

## Compiler sans Xcode

Seuls les Apple Command Line Tools sont nécessaires :

```sh
./tools/build_native_video_release.sh
```

Le résultat se trouve dans `dist/VideoWallpaper-0.0.1/VideoWallpaper.app`.

## Installation

Glissez `VideoWallpaper.app` dans Applications, puis lancez-le. L’icône de
requin dans la barre des menus gère les vidéos, le son, l’éveil, la langue et
l’icône du Dock.
