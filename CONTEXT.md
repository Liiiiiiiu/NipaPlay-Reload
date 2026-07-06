# NipaPlay 领域词汇

播放器应用的领域语言。架构加深时 Module 命名应优先使用本文术语。

## 播放域

- **PlaybackCoordinator** — 播放编排 Module，协调各 Session，对外单一订阅面
- **PlaybackSession** — 某子域的运行时状态（字幕、弹幕、串流等）
- **VideoPlayerState** — 当前 PlaybackCoordinator 的具体 Implementation（迁移中）

## 播放器内核

- **PlayerKernel** — 视频解码/渲染 Adapter（MDK、MediaKit、Erika 等）
- **PlayerCapability** — 可选能力 Seam（Platform Surface、Upscaler、Native Danmaku）

## 弹幕

- **DanmakuEngine** — 弹幕渲染 Adapter（CPU、GPU、Next、Next2、DFM+）
- **DanmakuSession** — 弹幕加载、轨道、偏移、屏蔽词、导出的运行时 Module（`lib/playback/danmaku_session.dart`）

## 媒体服务器

- **MediaServer** — Jellyfin 或 Emby 串流后端
- **MediaServerFacade** — 统一访问两种 MediaServer 的 Seam

## 库管理

- **LibraryManagement** — 本地/WebDAV/SMB 媒体库扫描与刮削域
- **LibraryManagementController** — 库管理 UI 背后的状态 Module

## 播放 UI

- **PlayerChrome** — 主题无关的播放页骨架（手势、生命周期、overlay）
- **PlayerMenuPane** — 播放器侧栏/菜单中的一个功能面板
- **PlayerParameter** — 远程遥控与菜单共享的可读写播放参数

## 基础设施

- **ServiceRegistry** — 可注入的 Service 集合 Seam（替代 scattered `.instance`）
