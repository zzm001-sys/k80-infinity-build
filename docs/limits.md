# 已知限制（诚实记录，别抱幻想）

这台机器是 **BL 已解锁 + AOSP testkey 自编 ROM + 自编内核（带 KSU/SUSFS）**。
很多平台的强校验会把这种环境判为"非原生"，下面每条都是实测结论，不是配置没调对。

## 1. Play Integrity：只过 BASIC
- 实测 `MEETS_BASIC_INTEGRITY ✅ / DEVICE ❌ / STRONG ❌`。
- 试过并失败：ROM 自带 Spoofing 面板（PIF + TrickyStore）+ **社区未过期的有效 keybox**（leaf 有效至 2026-12-20）+ 目标应用 51 个 + 清 Play 商店缓存 + 重启 → 仍然只有 BASIC。
- 结论：A13+ 的 DEVICE 走 RKP/硬件证明，解锁 BL + 自签 ROM 基本无解；STRONG 更不可能。修这个的收益也很低（国内主流 App 不看 PI）。

## 2. 支付宝刷脸 / 生物支付：不可用
- 现象：点刷脸直接弹「因兼容性问题，当前手机暂不能使用刷脸功能…确保使用厂商原生系统…」。
- 实测根因（logcat）：`BIOLOGY Runtime.inflateModules` 加载 `com.alipay.android.auto.automation.FaceAutomationService` 失败，缺 `android-phone-securitycommon-biometric` 这个 bundle；110 个已下载 bundle 里没有它 → **服务端按设备资质下发，本地补不了**。
- 也验证过：把整机伪装成 Pixel（brand/manufacturer/model/fingerprint/description 全换）后，失败点一字不差；支付宝 APK 里没有任何 Play Integrity 调用，用的是 Zoloz + 自有风控。
- 根因的另一面：我们的 ROM 比官方少 **173 个系统应用目录**（MIUISecurityCenter、MiTrustService、AON 人脸、安全键盘、miuix…）、少 **667 条属性**（`ro.miui.has_security_keyboard`、`support.aon.facev2` 等），而支付宝 dex 里确实引用 `com.miui.securitycenter`、`com.xiaomi.security.xsof`。想让它认，得搬整套 MIUI 框架——那就是官方系统了。

## 3. 快充：约 25W
- 官方 HyperOS 4 + root 与自编 ROM 在最佳条件（低电量、≤33°C、熄屏、原装 90W 头 + 6A 线）下都是 **~24.5-25W**（`battery/current_now` 多点平均）。
- 根因：adsp_dtb 的 `xm_cp_reg_cfg.bus-ocp-threshold = 5850mA`（DT 可配 OCP 阈值，实测 cp_iout 5848 正贴线）；改它要过 TZ 的 PAS 验签，做过完整 TZ/ADSP 研究（SCM debugfs + 390 变异 fuzz + 静态逆向），未找到漏洞。
- 结论：AP 侧所有可写属性（limit/ccc/sport_mode/uvm/cp_fsw/cp_mode/ICL）均无效，25W 是这台机器现有条件下的上限。

## 4. 第三方"检测器"会报异常
- 例如春秋 Native check-Eros 报 16 项异常（Miscellaneous Check、Tampered Attestation Key、TEE 伪造等）。
- 顺带发现：**SUSFS 的 uname 伪装只改 `uname()`，`/proc/version` 仍是真实内核串**，检测器读的是后者。
- 这些是解锁 BL + 自定义内核的固有特征，不是"再调两个参数就能过"。建议只改"诚实且无害"的部分（属性超长、description 与 release 不一致），不要为检测清单逐项调参。

## 5. 红线
- **不要刷 bootloader 分区**（abl/xbl/tz/uefi/keymaster/…），有回锁与 anti-rollback 风险，会失去解锁状态；
- 只刷 boot / dtbo / vendor_boot / init_boot / super 等分区。
