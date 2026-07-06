# ADR-001: PlaybackCoordinator + Session 拆分

## 状态

Accepted（渐进迁移）

## 背景

`VideoPlayerState` 是播放域上帝 Module（~9700 行 part），Interface 与 Implementation 边界模糊。

## 决策

引入 `lib/playback/` 下的 Session Module（Subtitle、Danmaku、Streaming），由 `PlaybackCoordinator` 持有并对外暴露窄 Interface。`VideoPlayerState` 逐步委托给 Session，最终收成 Coordinator 的 Facade。

## 后果

- 新功能优先加在 Session，不再扩 part 文件
- UI / RemoteControl 通过 Session getter 访问，减少直接读 50+ 私有字段
