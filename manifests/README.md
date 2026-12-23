# Manifest 快照（构建本 ROM 时使用的版本）

当前快照对应 **Infinity-X 4.3**：`ProjectInfinity-X/manifest` 分支 `17` 的 **c42471d**（2026-12-03，`manifest: Initialize for v4.x`）。

历史：4.2 时用的是 `657f87c`（2026-11-05）；上游后来把这条提交重写成了 `c42471d`（同标题不同哈希，旧 commit 成孤儿），再 bump 到 4.3 —— 这就是要自己快照 manifest 的原因。

## 该用哪个

```bash
# 精确复现当前 4.3（所有项目钉在具体 commit SHA，推荐）
repo init -u https://github.com/zzm001-sys/k80-infinity-build -b main \
          -m manifests/pinned.xml --git-lfs
repo sync -j8 --force-sync --no-clone-bundle --retry-fetches 10

# 或者用 default.xml（c42471d 的 manifest，跟分支的项目会随上游前进）
repo init -u https://github.com/zzm001-sys/k80-infinity-build -b main \
          -m manifests/default.xml --git-lfs
cp manifests/local_manifests/zorn.xml .repo/local_manifests/
repo sync -j8 --force-sync --no-clone-bundle --retry-fetches 10
```

`pinned.xml` 由 `repo manifest -r` 生成，已把 `local_manifests/zorn.xml`（zorn-trees / SnowyQuest 的仓库）并进去了，所以用 pinned 时不必再 cp zorn.xml。

> 想跟上游最新分支：把 `-u` 换回 `https://github.com/ProjectInfinity-X/manifest` `-b 17`，
> 但设备树（`device-tree/zorn`）要保留本仓库版本。

## c42471d 相对 657f87c（4.2）的差异

- `default.xml` 12 行：CellBroadcastService、CrashRecovery、Media 等从 AOSP platform 换成 LineageOS fork
- `snippets/lineage.xml` +13 行：新增 sm8850（Kaanapali）支持、相关 linkfile
- `snippets/infinity.xml` −1 行：移除 `packages/apps/AppLocker`

## 4.3 构建时对树的额外改动（都记在 docs/）

- `vendor/infinity/config/version.mk`：删掉 `ro.infinity.device=$(INFINITY_BUILD)`（4.3 的 gen_build_prop.py 已自动输出 zorn，否则 duplicate sysprop）
- `vendor/xiaomi/sm8650-common/`：Dolby 栈替换 + Android.bp 改动，见 `docs/dolby-build.md` 与 `docs/vendor-androidbp.diff`
- `vendor/xiaomi/sm8650-common` 的 `git status` 里大量 modified 是 git-lfs 指针 vs 实体，正常
