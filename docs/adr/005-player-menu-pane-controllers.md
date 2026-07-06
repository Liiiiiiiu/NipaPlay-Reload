# ADR-005: 全量 PlayerMenuPaneController

## 状态

Accepted（分批补齐）

## 背景

仅 3/13 个 Pane 有 Controller，其余逻辑仍在主题 Widget + `VideoPlayerState`。

## 决策

每个 `PlayerMenuPaneId` 对应一个 PaneController；主题 Widget 只消费 Controller。

## 后果

- 已验证模式：PlaybackRate / SeekStep / SubtitleSettings
- 其余 Pane 按 Danmaku → Audio → Streaming 顺序补齐
