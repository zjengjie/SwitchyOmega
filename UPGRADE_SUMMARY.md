# SwitchyOmega Manifest V3 升级 - 快速参考

## ✅ 升级完成

SwitchyOmega 已成功升级到 Manifest V3 规范。

## 核心变更

### 1. Manifest 文件
- **manifest_version**: 2 → 3
- **minimum_chrome_version**: 88.0.0
- **background**: Service Worker (`service-worker.js`)
- **action**: 替代 browser_action
- **host_permissions**: 独立声明
- **移除**: webRequestBlocking 权限

### 2. Service Worker
新文件: `/src/js/service-worker.js`
- 使用 `importScripts()` 加载所有脚本
- 支持非持久化运行模式

### 3. 存储迁移
**localStorage → chrome.storage.session**
- 日志存储
- 运行时状态
- 新增 `BrowserStorage` 类

### 4. Canvas 绘制
**DOM Canvas → OffscreenCanvas**
- Service Worker 兼容
- 无 DOM 依赖

### 5. API 更新
- `chrome.browserAction.*` → `chrome.action.*`
- `chrome.extension.getURL()` → `chrome.runtime.getURL()`
- Context menus: `"browser_action"` → `"action"`

## 修改文件清单

### 新增 (2)
- `/src/js/service-worker.js`
- `/src/module/browser_storage.coffee`

### 修改 (11)
1. `/overlay/manifest.json`
2. `/src/coffee/background.coffee`
3. `/src/coffee/background_preload.coffee`
4. `/src/coffee/omega_debug.coffee`
5. `/src/coffee/omega_target_web.coffee`
6. `/src/module/options.coffee`
7. `/src/module/tabs.coffee`
8. `/src/module/index.coffee`
9. `/grunt/copy.coffee`
10. `/grunt/coffee.coffee`
11. `/Gruntfile.coffee`

## 构建与测试

### 构建
```bash
cd omega-target-chromium-extension
npm install
grunt release
```

### 验证
- ✅ Manifest V3 格式正确
- ✅ service-worker.js 已生成
- ✅ 无语法错误
- ⚠️  需要功能测试

### 下一步
1. 完整功能测试
2. Service Worker 生命周期测试
3. 存储迁移测试
4. 多浏览器兼容性测试
5. 更新版本号至 3.0.0
6. 准备 Chrome Web Store 提交

## 重要说明

- **最低 Chrome 版本**: 88
- **OffscreenCanvas**: Chrome 69+
- **webRequest**: 保留（观察模式）
- **数据持久化**: chrome.storage.session

详细信息请参阅 `MANIFEST_V3_MIGRATION.md`
