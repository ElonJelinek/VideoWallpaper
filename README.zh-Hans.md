# VideoWallpaper

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Deutsch](README.de.md) | [日本語](README.ja.md) | [Français](README.fr.md) | [Español](README.es.md)

VideoWallpaper 0.0.1 是一款原生 macOS 视频桌面应用。它不是屏保，也不会安装 `.saver` 文件。

## 功能

- 使用 AppKit 与 AVFoundation，在每台显示器的 Finder 桌面图标下方播放视频。
- 使用两个 `AVPlayerLayer` 淡入淡出切换视频，并以铺满方式显示，不留黑边。
- 可添加、选择和移除任意内置或外部视频。移除前必须二次确认，不会删除原始文件，并且至少保留一个视频。
- 支持按顺序、随机和单视频循环播放；更改顺序不会让当前视频从头播放。
- 可播放或静音视频声音。
- 可保持屏幕唤醒 10、15、30 分钟，1、2、5 小时，或输入自定义时长；菜单显示剩余时间，启用期间顶部图标改变，到期后自动关闭。
- 可从菜单立即启动系统当前设置的默认屏幕保护。
- 支持英语、简体中文、繁体中文、德语、日语、法语和西班牙语，可从菜单栏即时切换。
- 默认仅显示菜单栏图标，也可选择显示程序坞图标。

本项目运行时不依赖 Godot、Blender、SceneKit、SwiftUI 或 `ScreenSaver.framework`。

## 视频素材

将 `.mp4`、`.mov` 或 `.m4v` 文件放入 `video/`。视频会被打包，并按文件名顺序播放。真正的 4K 播放需要 3840×2160 的源视频。

## 不使用 Xcode 构建

只需要安装 Apple Command Line Tools：

```sh
./tools/build_native_video_release.sh
```

输出位置为 `dist/VideoWallpaper-0.0.1/VideoWallpaper.app`。

## 安装

将 `VideoWallpaper.app` 拖入“应用程序”文件夹并启动。通过菜单栏鲨鱼图标管理视频、播放、声音、屏幕唤醒时长、语言和程序坞图标。
