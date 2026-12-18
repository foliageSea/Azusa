<h1 align="center">MCP 服务</h1>

<p align="center">
  <a href="../README.md">Azusa</a> · <strong>Model Context Protocol 接入指南</strong>
</p>

Azusa 桌面端（Linux / macOS / Windows）内置本地常驻 **MCP（Model Context Protocol）服务端**，可将 Azusa 已配置的 NAS 文件服务器（WebDAV / SMB）、TMDB 影视查询以及 AI 整理能力暴露给其他支持 MCP 的 Agent（如 Antigravity、Claude Code、Cursor 等）。

> 移动端（Android / iOS）不提供常驻本地 MCP 服务。

## 启用与配置

在桌面端打开「设置 → MCP 服务」：

1. 勾选 **启用本地 MCP 服务**（开启后，每次启动桌面端会自动运行）。
2. 按需修改 **监听端口**（默认 `37420`，仅绑定本机 `127.0.0.1`，不对外网开放）。
3. 按需设置 **Bearer 访问令牌**（可选，留空表示本机免鉴权；可点击「生成随机令牌」，令牌加密保存在系统凭据仓库中）。
4. 写操作默认关闭（只读模式）。如需允许外部 Agent 通过 `execute_rename_plan` 移动或重命名 NAS 文件，请手动勾选 **允许写入操作**。
5. 点击「保存」，状态徽章变为 `运行中 · 127.0.0.1:<port>` 即表示就绪。

## 传输协议与端点

服务端在同一端口同时兼容新版 **Streamable HTTP** 与旧版 **HTTP + SSE**：

| 协议 | 端点 | 兼容版本 |
| --- | --- | --- |
| Streamable HTTP（推荐） | `http://127.0.0.1:37420/mcp` | `2025-03-26` |
| HTTP + SSE（兼容旧版） | `http://127.0.0.1:37420/sse`（消息投递 `/messages`） | `2024-11-05` |
| 健康检查 | `GET http://127.0.0.1:37420/health` | — |

### 客户端配置示例

可在「设置 → MCP 服务」直接点击 **复制客户端配置 JSON**，格式如下：

```json
{
  "mcpServers": {
    "azusa": {
      "url": "http://127.0.0.1:37420/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_TOKEN"
      }
    }
  }
}
```

未配置访问令牌时省略 `headers` 即可。

## 暴露的工具

### 文件浏览与扫描（只读）

| 工具 | 说明 | 关键参数 |
| --- | --- | --- |
| `list_file_servers` | 列出所有已配置的 WebDAV / SMB 连接（脱敏，不含密码）及当前激活连接 | 无 |
| `list_directory` | 列出指定目录的直接子项 | `path?`, `connection_id?` |
| `scan_directory` | 扫描目录及子目录，返回视频标识、大小、修改时间与指纹 | `path?`, `recursive?`, `max_entries?`, `connection_id?` |

> 文件相关工具均支持可选参数 `connection_id`，可按次操作任意已保存的 WebDAV 或 SMB 服务器；省略时使用 Azusa 当前激活的服务器。

### TMDB 影视查询（只读）

| 工具 | 说明 | 关键参数 |
| --- | --- | --- |
| `search_tmdb_tv` | 按标题搜索 TMDB 剧集 | `query`, `language?` |
| `search_tmdb_movie` | 按片名与可选年份搜索 TMDB 电影 | `query`, `year?`, `language?` |
| `get_tmdb_movie` | 获取 TMDB 电影详情 | `movie_id`, `language?` |
| `get_tmdb_season` | 获取 TMDB 剧集某季的分集列表 | `series_id`, `season_number`, `language?` |

### 整理方案与执行

| 工具 | 权限 | 说明 | 关键参数 |
| --- | --- | --- | --- |
| `propose_rename_plan` | 只读 | 扫描目录并调用 Azusa 已配置的 AI + TMDB + 命名规则生成预览方案与冲突检查结果 | `directory`, `recursive?`, `instruction?`, `connection_id?` |
| `validate_rename_plan` | 只读 | 按实时 NAS 状态校验自定义重命名/移动方案（冲突、扩展名、指纹） | `items`, `connection_id?` |
| `execute_rename_plan` | **写入** | 执行已校验的重命名/移动方案（受「允许写入操作」开关保护） | `items`, `connection_id?` |

## 安全机制与执行记录

- **仅限本机访问**：固定监听 `127.0.0.1`，并校验 `Origin` 请求头拦截跨站浏览器请求（防 DNS Rebinding）。
- **默认只读**：未开启「允许写入操作」时，`execute_rename_plan` 会直接拒绝执行。
- **不覆盖已有文件**：执行前重新校验源文件指纹与目标路径冲突，绝不覆盖同名文件，遇错立即停止。
- **凭据隔离**：`list_file_servers` 与错误消息均不会返回任何密码或 API 密钥；MCP 访问令牌保存在 `azusa.credentials.v1` 安全凭据仓库中。
- **AI · MCP 执行记录**：所有通过 MCP 执行的移动、重命名与建目录操作都会实时写入 Azusa「执行记录」并显示 **`AI · MCP`** 徽章，便于事后审计。
