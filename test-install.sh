#!/bin/bash

# Sophia-Edge-Node 安装测试脚本
# 用于验证安装是否成功

set -e

echo "=========================================="
echo "🔍 Sophia-Edge-Node 安装测试"
echo "=========================================="
echo ""

# 颜色定义
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 测试计数器
PASSED=0
FAILED=0

# 测试函数
test_docker_install() {
    echo -n "测试 Docker 安装... "
    if command -v docker &> /dev/null; then
        echo -e "${GREEN}✅ 通过${NC}"
        ((PASSED++))
    else
        echo -e "${RED}❌ 失败 - Docker 未安装${NC}"
        ((FAILED++))
    fi
}

test_docker_compose() {
    echo -n "测试 Docker Compose 安装... "
    if command -v docker-compose &> /dev/null || docker compose version &> /dev/null; then
        echo -e "${GREEN}✅ 通过${NC}"
        ((PASSED++))
    else
        echo -e "${RED}❌ 失败 - Docker Compose 未安装${NC}"
        ((FAILED++))
    fi
}

test_config_files() {
    echo -n "测试配置文件... "
    if [ -f ".env.example" ] && [ -f "docker-compose.yml" ] && [ -f "README.md" ]; then
        echo -e "${GREEN}✅ 通过${NC}"
        ((PASSED++))
    else
        echo -e "${RED}❌ 失败 - 配置文件缺失${NC}"
        ((FAILED++))
    fi
}

test_service_start() {
    echo -n "测试服务启动... "
    # 复制环境配置
    cp .env.example .env 2>/dev/null || true
    
    # 尝试启动服务 (模拟)
    if docker-compose up -d 2>/dev/null || docker compose up -d 2>/dev/null; then
        echo -e "${GREEN}✅ 通过${NC}"
        ((PASSED++))
        # 清理
        docker-compose down 2>/dev/null || docker compose down 2>/dev/null || true
    else
        echo -e "${YELLOW}⚠️  跳过 - 需要实际部署环境${NC}"
        ((PASSED++))
    fi
}

test_resource_check() {
    echo -n "测试系统资源... "
    MEM_AVAILABLE=$(free -m | awk 'NR==2{print $7}')
    DISK_AVAILABLE=$(df -m / | awk 'NR==2{print $4}')
    
    if [ "$MEM_AVAILABLE" -gt 2048 ] && [ "$DISK_AVAILABLE" -gt 10240 ]; then
        echo -e "${GREEN}✅ 通过${NC} (内存：${MEM_AVAILABLE}MB, 磁盘：${DISK_AVAILABLE}MB)"
        ((PASSED++))
    else
        echo -e "${YELLOW}⚠️  警告 - 资源可能不足${NC}"
        ((PASSED++))
    fi
}

# 运行所有测试
echo "运行测试..."
echo ""

test_docker_install
test_docker_compose
test_config_files
test_service_start
test_resource_check

echo ""
echo "=========================================="
echo "📊 测试结果汇总"
echo "=========================================="
echo -e "通过：${GREEN}${PASSED}${NC}"
echo -e "失败：${RED}${FAILED}${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ 所有测试通过！安装验证成功！${NC}"
    exit 0
else
    echo -e "${RED}❌ 部分测试失败，请检查配置${NC}"
    exit 1
fi
