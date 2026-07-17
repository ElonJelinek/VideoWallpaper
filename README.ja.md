# VideoWallpaper

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Deutsch](README.de.md) | [日本語](README.ja.md) | [Français](README.fr.md) | [Español](README.es.md)

VideoWallpaper 0.0.1 は、macOS ネイティブのビデオ壁紙アプリです。スクリーンセーバーではなく、`.saver` ファイルもインストールしません。

## 機能

- AppKit と AVFoundation により、各ディスプレイの Finder デスクトップアイコンの背面でビデオを再生します。
- 2つの `AVPlayerLayer` でビデオをクロスフェードし、黒帯なしで画面全体に表示します。
- 内蔵・外部を問わず、ビデオの追加、選択、削除が可能です。削除前には確認が表示され、元ファイルは削除されず、少なくとも1本のビデオが保持されます。
- 順番、ランダム、1本のビデオのループ再生に対応し、順序を変更しても現在のビデオは先頭に戻りません。
- ビデオ音声の再生とミュートを選べます。
- 画面を10、15、30分、1、2、5時間、またはカスタム時間スリープさせません。メニューに残り時間が表示され、有効中は上部アイコンが変わり、終了時に自動で解除されます。
- macOSで現在選択されているスクリーンセーバーをメニューからすぐに開始できます。
- 英語、簡体字中国語、繁体字中国語、ドイツ語、日本語、フランス語、スペイン語をメニューバーからすぐに切り替えられます。
- 通常はメニューバーのみで動作し、Dockアイコンは任意で表示できます。

Godot、Blender、SceneKit、SwiftUI、`ScreenSaver.framework` への実行時依存はありません。

## ビデオ素材

`.mp4`、`.mov`、`.m4v` ファイルを `video/` に配置します。真の4K再生には 3840×2160 のソースビデオが必要です。

## Xcodeを使わずにビルド

必要なのは Apple Command Line Tools のみです。

```sh
./tools/build_native_video_release.sh
```

出力先は `dist/VideoWallpaper-0.0.1/VideoWallpaper.app` です。

## インストール

`VideoWallpaper.app` を「アプリケーション」にドラッグして起動します。メニューバーのサメアイコンからビデオ、再生、音声、画面の継続時間、言語、Dockアイコンを管理できます。
