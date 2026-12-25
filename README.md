# mihomo 配置与上游镜像

## 我的最终版配置（仓库根目录）
- `mihomo-MRS规则-最终版分组.yaml`：全 MRS 规则 + 最终版中文分组，排除 V3/V4/SSR，19 个 V2 vmess
- `mihomo-MRS规则-最终版分组-排除V4.yaml`：同上但保留 V3，41 个 vmess

测速地址 `https://www.gstatic.com/generate_204`，间隔 900 秒；面板 Zashboard，密码 `wuyaohu806`。

## 上游完整镜像（每日自动同步）
- `qichiyuhub-rule/`：镜像 https://github.com/qichiyuhub/rule
- `Rabbit-Spec-Clash/`：镜像 https://github.com/Rabbit-Spec/Clash
- `Perfect-Rules/`：镜像 https://github.com/n0de-sudo/Perfect-Rules

每日 10:17（UTC+8）由 `.github/workflows/daily-upstream-mirror.yml` 自动拉取上游并推送变更；也可在 Actions 页面手动触发 `Run workflow`。

> 注意：本仓库为公开仓库，配置文件内含订阅链接与面板密码，请勿公开分享。
