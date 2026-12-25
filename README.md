# mihomo 最终版配置模板

## 配置文件（仓库根目录，公开模板）
- `mihomo-MRS规则-最终版分组.yaml`：全 MRS 规则 + 最终版中文分组，排除 V3/V4/SSR
- `mihomo-MRS规则-最终版分组-排除V4.yaml`：同上但保留 V3

测速地址 `https://www.gstatic.com/generate_204`，间隔 900 秒；面板 Zashboard。

**安全说明**：本仓库为公开模板，**不含**真实节点订阅地址与面板密码。
- `proxy-providers.我的节点.url` 为占位符，请在客户端侧注入你的真实订阅链接；
- `secret` 为 `YOUR_PANEL_PASSWORD`，请在客户端侧改成自己的面板密码。

## 客户端侧注入方法
- **OpenClash**：订阅配置里添加本仓库 raw 链接后，在「配置覆写 / Custom Overwrite」里写入：
  ```yaml
  proxy-providers:
    我的节点:
      url: 'https://你的真实订阅链接'
  secret: '你的面板密码'
  ```
- **Nikki 普通模式**：用 mixin 合并以上字段；**core_only=1** 无 mixin，可在拉取配置后用脚本替换占位符再重启。
- **Clash Verge / Clash Mi**：导入 Profile 后，在 Profile 的「覆写 / Extend」里加同样内容。

## 独立上游镜像仓库（各自每日自动同步）
- https://github.com/wuyaohu806/qichiyuhub-rule ← https://github.com/qichiyuhub/rule
- https://github.com/wuyaohu806/Rabbit-Spec-Clash ← https://github.com/Rabbit-Spec/Clash
- https://github.com/wuyaohu806/Perfect-Rules ← https://github.com/n0de-sudo/Perfect-Rules
