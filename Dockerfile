# Memos + Telegram Integration 集成镜像
# 将 memos 和 telegram-integration (memogram) 集成到单个容器中

FROM ubuntu:22.04

# 安装依赖
RUN apt-get update && apt-get install -y \
    wget \
    curl \
    supervisor \
    && rm -rf /var/lib/apt/lists/*

# 设置工作目录
WORKDIR /app

# 下载并安装 memos
RUN curl -L -o /tmp/memos.tar.gz https://github.com/usememos/memos/releases/download/v0.28.0/memos_0.28.0_linux_amd64.tar.gz && \
    tar -xzf /tmp/memos.tar.gz -C /usr/local/bin/ && \
    rm /tmp/memos.tar.gz

# 自动下载 memogram 二进制文件
RUN curl -L -o /app/memogram https://github.com/usememos/telegram-integration/releases/download/v0.0.1/memogram_linux_amd64 && \
    chmod +x /app/memogram

# 创建必要目录
RUN mkdir -p /var/opt/memos /var/log/supervisor /app/data

# 复制 supervisor 主配置（子配置由 start.sh 动态生成）
COPY supervisor/supervisord.conf /etc/supervisor/supervisord.conf
RUN mkdir -p /etc/supervisor/conf.d

# 复制启动脚本和配置模板
COPY scripts/start.sh /app/start.sh
COPY scripts/.env.template /app/.env.template
RUN chmod +x /app/start.sh

# 设置环境变量
ENV MEMOS_DATA_DIR=/var/opt/memos
ENV MEMOS_MODE=prod
ENV MEMOS_ADDR=0.0.0.0:5230

# 暴露端口
EXPOSE 5230

# 挂载数据卷
VOLUME ["/var/opt/memos", "/app/data"]

# 使用启动脚本初始化并启动所有服务
CMD ["/app/start.sh"]
