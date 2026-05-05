#!/bin/bash

# Memos + Memogram 启动脚本

echo "=== 启动 Memos + Telegram Integration 集成服务 ==="

# 检查 .env 文件是否存在
if [ ! -f /app/.env ]; then
    echo "错误: /app/.env 文件不存在！"
    echo "请创建 .env 文件并配置 BOT_TOKEN"
    exit 1
fi

# 加载 .env 文件
echo "加载环境变量..."
set -a
source /app/.env
set +a

# 验证必要的环境变量
if [ -z "$BOT_TOKEN" ] || [ "$BOT_TOKEN" = "your_telegram_bot_token_here" ]; then
    echo "错误: BOT_TOKEN 未正确配置"
    exit 1
fi

echo "BOT_TOKEN 已配置: ${BOT_TOKEN:0:10}..."
echo "SERVER_ADDR: ${SERVER_ADDR:-dns:localhost:5230}"

# 确保数据目录存在
mkdir -p /var/opt/memos /app/data /var/log/supervisor

# 设置 memos 环境变量
export MEMOS_DATA_DIR=${MEMOS_DATA_DIR:-/var/opt/memos}
export MEMOS_ADDR=${MEMOS_ADDR:-0.0.0.0:5230}

# 生成 memos 的 supervisor 配置
cat > /etc/supervisor/conf.d/memos.conf << 'EOF'
[program:memos]
command=/usr/local/bin/memos --addr 0.0.0.0 --port 5230 --data /var/opt/memos
autostart=true
autorestart=true
stderr_logfile=/var/log/supervisor/memos.err.log
stdout_logfile=/var/log/supervisor/memos.out.log
user=root
EOF

# 生成 memogram 启动脚本（包含环境变量）
cat > /app/run_memogram.sh << 'EOF'
#!/bin/bash
# 加载环境变量
source /app/.env

# 启动 memogram
cd /app
exec /app/memogram
EOF
chmod +x /app/run_memogram.sh

# 生成 memogram 的 supervisor 配置
cat > /etc/supervisor/conf.d/memogram.conf << 'EOF'
[program:memogram]
command=/app/run_memogram.sh
directory=/app
autostart=true
autorestart=true
stderr_logfile=/var/log/supervisor/mogram.err.log
stdout_logfile=/var/log/supervisor/mogram.out.log
user=root
EOF

echo ""
echo "Memos 数据目录: $MEMOS_DATA_DIR"
echo "Memos 监听地址: $MEMOS_ADDR"
echo "配置文件已生成"
echo ""
echo "服务将在 supervisor 中启动..."
echo "=========================================="

# 启动 supervisor
exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf
