# Memos + Telegram Integration (Memogram)

🚀 **一键部署 Memos 与 Telegram Bot 集成服务**

将开源备忘录服务 [Memos](https://github.com/usememos/memos) 与 Telegram Bot 集成，通过 Docker 容器同时运行两个服务，实现通过 Telegram 发送消息/图片到 Memos。

## ✨ 功能特性

- 📝 通过 Telegram Bot 发送文本消息直接保存为 Memo
- 📷 支持发送图片/文件作为 Memo 资源
- 🔍 `/search` 命令搜索历史 Memo
- 🐳 单容器集成，Supervisor 管理双进程
- 🔒 支持用户白名单控制

## 🚀 快速开始

### 1. 克隆项目

```bash
git clone https://github.com/你的用户名/memos-memogram.git
cd memos-memogram
```

### 2. 配置 Bot Token

```bash
cp scripts/.env.template .env
nano .env  # 填入你的 Telegram Bot Token
```

### 3. 构建镜像

```bash
docker build -t memos-memogram:latest .
```

### 4. 启动容器

```bash
docker run -d \
  --name memos-memogram \
  -p 5230:5230 \
  -v $(pwd)/.env:/app/.env \
  -v memos-data:/var/opt/memos \
  memos-memogram:latest
```

### 5. 初始化 Bot

在 Telegram 中向你的 Bot 发送：
```
/start <你的Memos访问令牌>
```

访问 `http://你的IP:5230` 获取令牌：设置 → API Token

## 📖 使用说明

| 命令/操作 | 功能 |
|----------|------|
| `/start <token>` | 绑定 Memos 账户 |
| 发送文本 | 保存为 Memo |
| 发送图片/文件 | 保存为资源 |
| `/search <关键词>` | 搜索 Memo |

## 🛠️ 技术栈

- **Memos** v0.28.0 (开源备忘录)
- **Memogram** (Telegram 集成服务)
- **Supervisor** (进程管理)
- **Docker** (容器化)

## 📝 配置说明

`.env` 文件参数：

```env
BOT_TOKEN=你的Telegram_Bot_Token
SERVER_ADDR=dns:localhost:5230
ALLOWED_USERNAMES=用户名1,用户名2  # 可选白名单
```

## 🔧 管理命令

```bash
# 查看日志
docker logs -f memos-memogram

# 检查服务状态
docker exec memos-memogram supervisorctl status

# 重启服务
docker exec memos-memogram supervisorctl restart all
```

## 📄 License

MIT License - 与 Memos 项目保持一致

## 🙏 致谢

- [usememos/memos](https://github.com/usememos/memos)
- [usememos/telegram-integration](https://github.com/usememos/telegram-integration)
