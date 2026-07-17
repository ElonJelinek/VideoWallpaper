# VideoWallpaper

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Deutsch](README.de.md) | [日本語](README.ja.md) | [Français](README.fr.md) | [Español](README.es.md)

macOS ネイティブのビデオ壁紙アプリです。

## 機能

- 複数ビデオの順番、ランダム、1本ループ再生。
- 音声を任意で再生し、ロック、画面スリープ、スクリーンセーバー中は自動ミュート。
- 時間指定、カスタム、無期限の画面スリープ防止。
- 7言語、任意の Dock アイコン、システムスクリーンセーバー起動。

## ビルド

```sh
./tools/build_native_video_release.sh
```

AppKit と AVFoundation を使用します。

## 使用

`VideoWallpaper.app` を「アプリケーション」に移動し、メニューバーから操作します。
