# VideoWallpaper

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Deutsch](README.de.md) | [日本語](README.ja.md) | [Français](README.fr.md) | [Español](README.es.md)

原生 macOS 视频桌面应用。

## 功能

- 支持多个视频、按顺序、随机和单视频循环播放。
- 可播放声音；进入屏保、锁屏或显示器休眠时自动静音。
- 支持定时、自定义和永久保持屏幕唤醒。
- 支持七种界面语言、可选程序坞图标和系统屏保快捷启动。

## 构建

```sh
./tools/build_native_video_release.sh
```

程序使用 AppKit 和 AVFoundation 编写。

## 使用

将 `VideoWallpaper.app` 移入“应用程序”，启动后通过菜单栏图标进行设置。
