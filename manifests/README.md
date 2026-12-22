# Manifest 快照（构建本 ROM 时使用的版本）

来源：`ProjectInfinity-X/manifest` 分支 `17`，提交 **`657f87c`**（2026-11-05，`manifest: Initialize for v4.x`）。

**为什么要有这份快照**：上游在 2026-12-03 重写了这条提交（新哈希 `c42471d`，同标题），
我们用的 `657f87c` 在上游分支上成了孤儿 commit；之后上游又 bump 到 **4.3**。
所以现在直接 `repo init` 官方分支拿到的已经不是我们这套配置。想精确复现 4.2 构建，用这份快照。

## 与上游当前（c42471d / 4.3）的差异

- `default.xml` 12 行：CellBroadcastService、CrashRecovery、Media 等从 AOSP platform 换成 LineageOS fork
- `snippets/lineage.xml` +13 行：新增 sm8850（Kaanapali）支持、相关 linkfile
- `snippets/infinity.xml` −1 行：移除 `packages/apps/AppLocker`

## 用法

```bash
mkdir -p ~/k80/a17-src && cd ~/k80/a17-src

# 用本仓库的 manifests 作为 manifest 仓库（-m 指定快照文件）
repo init -u https://github.com/zzm001-sys/k80-infinity-build -b main \
         -m manifests/default.xml --git-lfs
# 本地设备依赖（zorn-trees / SnowyQuest 等 remote）
cp manifests/local_manifests/zorn.xml .repo/local_manifests/

repo sync -j8 --force-sync --no-clone-bundle --retry-fetches 10
```

> 想跟上游 4.3 的话，把 `-u` 换回 `https://github.com/ProjectInfinity-X/manifest` `-b 17` 即可，
> 但设备树（`device-tree/zorn`）要保留本仓库的版本。
