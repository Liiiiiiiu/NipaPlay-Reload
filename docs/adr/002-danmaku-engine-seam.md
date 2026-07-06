# ADR-002: DanmakuEngine Interface

## 状态

Accepted

## 背景

`DanmakuKernelFactory` 只持久化 enum，不创建引擎；切换逻辑散落在 `VideoPlayerState` 与各 overlay。

## 决策

新增 `DanmakuEngine` Interface + `DanmakuEngineFactory.create()`，与 `player_abstraction/` 对称。

## 后果

- 新弹幕内核 = 新 Adapter + Factory 注册
- `DanmakuSession` 只依赖 Interface
