# ADR-003: MediaServerFacade

## 状态

Accepted

## 背景

Jellyfin / Emby 在 Service、Provider、RemoteControl、PlayerMenuContext 多处双份分支。

## 决策

`MediaServerFacade` 按路径前缀解析 `MediaServerServiceBase`，共用逻辑只写一次。

## 后果

- 不立即删除 `JellyfinService` / `EmbyService` 子类
- 新调用方禁止直接 if jellyfin/emby，走 Facade
