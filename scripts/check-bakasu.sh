#!/bin/bash
# 编译前检查 BakaSU 内核源码更新（用户要求：每次编译都先看最新版）
# 用法：check-bakasu.sh [源码根目录]；源码根目录可用 SRC 环境变量覆盖
SRC="${1:-${SRC:-/run/media/zzm/c06d3dda-0bc2-47c6-8b4f-9228ddb11eee/k80/a17-src}}"
KSU="$SRC/kernel/xiaomi/sm8650/drivers/kernelsu"
[ -d "$KSU" ] || { echo "[bakasu] 未找到 kernelsu 目录: $KSU"; exit 1; }
GITROOT=$(git -C "$KSU" rev-parse --show-toplevel 2>/dev/null)
[ -n "$GITROOT" ] || { echo "[bakasu] $KSU 不是 git 仓库"; exit 1; }
echo "[bakasu] 检查更新: $GITROOT"
git -C "$GITROOT" fetch origin --quiet 2>/dev/null || { echo "[bakasu] fetch 失败（离线？跳过）"; exit 0; }
LOCAL=$(git -C "$KSU" rev-parse HEAD)
REMOTE=$(git -C "$GITROOT" rev-parse origin/main 2>/dev/null || true)
[ -n "$REMOTE" ] || { echo "[bakasu] 无法解析 origin/main"; exit 0; }
if [ "$LOCAL" = "$REMOTE" ]; then
  echo "[bakasu] 已是最新: ${LOCAL:0:8}"
  exit 0
fi
echo "[bakasu] 发现新提交: ${LOCAL:0:8} -> ${REMOTE:0:8}"
git -C "$GITROOT" log --oneline "$LOCAL..$REMOTE" | head -20
git -C "$GITROOT" pull --ff-only origin main >/dev/null 2>&1 || { echo "[bakasu] 拉取失败"; exit 1; }
OBJ="$SRC/out/target/product/zorn/obj/KERNEL_OBJ"
rm -f "$OBJ/vmlinux" "$OBJ/vmlinux.o" "$OBJ/System.map" "$OBJ/arch/arm64/boot/Image"
echo "[bakasu] 已更新到 ${REMOTE:0:8}，内核将重新链接"
