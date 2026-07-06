# ADR-004: PlayerParameterRegistry

## 状态

Accepted

## 背景

菜单 UI、`PlayerRemoteControlBridge`、PaneController 三处描述同一播放参数。

## 决策

`PlayerParameterRegistry` 为唯一参数 Schema；Bridge 只做 JSON 序列化。

## 后果

- 新增遥控参数 = Registry 注册一行
- PaneController 可读 Registry 元数据（label、type、range）
