#!/system/bin/sh

# 检查 Root 权限
if [ "$(id -u)" -ne 0 ]; then
    echo "错误: 请在 root 环境下运行 (su)"
    exit 1
fi

# 获取当前工作目录
CUR_DIR=$(pwd)
# 获取当前日期 (格式: 20260221)
DATE=$(date +%Y%m%d)

echo "--------------------------------"
echo "   安卓镜像提取工具 (Root)      "
echo "--------------------------------"
echo "请选择要提取的分区:"
echo "1) boot_a"
echo "2) boot_b"
echo "3) init_boot_a"
echo "4) init_boot_b"
printf "请输入序号 (1-4): "
read choice

case $choice in
    1) PART_NAME="boot_a" ;;
    2) PART_NAME="boot_b" ;;
    3) PART_NAME="init_boot_a" ;;
    4) PART_NAME="init_boot_b" ;;
    *) echo "无效选项，退出。"; exit 1 ;;
esac

# 拼接目标文件名
OUT_NAME="${DATE}_${PART_NAME}.img"
# 定位分区路径
PART_PATH="/dev/block/by-name/$PART_NAME"

# 检查分区是否存在
if [ ! -L "$PART_PATH" ]; then
    echo "错误: 未找到分区 $PART_PATH，请确认设备是否支持 A/B 分区。"
    exit 1
fi

echo "正在提取 $PART_NAME 到 $CUR_DIR/$OUT_NAME ..."

# 执行提取
dd if="$PART_PATH" of="$OUT_NAME" bs=4096 2>/dev/null

if [ $? -eq 0 ]; then
    chmod 666 "$OUT_NAME"
    echo "--- 提取成功 ---"
    echo "文件位置: $CUR_DIR/$OUT_NAME"
else
    echo "提取失败，请检查目录权限或空间。"
fi
