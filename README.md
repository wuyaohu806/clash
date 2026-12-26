# mihomo 最终版配置模板

## 配置文件（仓库根目录，公开模板）
- `mihomo-MRS规则-最终版分组-V3V4-优化版.yaml`：排除 V3+V4
- `mihomo-MRS规则-最终版分组-排除V4-优化版.yaml`：只排除 V4，保留 V2、V3

测速地址 `https://www.gstatic.com/generate_204`，间隔 900 秒；面板 Zashboard，密码已在模板里。

**安全说明**：公开模板不含真实订阅，`proxy-providers.我的节点.url` 为占位符「填写机场订阅」，请在客户端侧注入自己的订阅。

## 客户端侧注入方法
- **OpenClash**：覆写模块填 `EN_KEY1` 为真实订阅，见 `OpenClash覆写模块-本地注入订阅.conf`。
- **Nikki**：混入文件注入订阅，见 `Nikki/` 文件夹说明图解。
- **Clash Verge**：导入模板链接后，右键配置 → 扩展脚本，粘贴注入订阅的 JS 脚本，见 `ClashVerge/` 文件夹。
- **ClashMi**：核心设置 → 覆写 → 添加 JS 脚本注入订阅，再在编辑配置里选该脚本，见 `ClashMi/` 文件夹。

注入脚本内容（把占位符换成自己的订阅）：
```js
function main(config) {
  config["proxy-providers"]["我的节点"].url = "自己的机场订阅";
  return config;
}
```

## 独立上游镜像仓库（各自每日自动同步）
- https://github.com/wuyaohu806/qichiyuhub-rule ← https://github.com/qichiyuhub/rule
- https://github.com/wuyaohu806/Rabbit-Spec-Clash ← https://github.com/Rabbit-Spec/Clash
- https://github.com/wuyaohu806/Perfect-Rules ← https://github.com/n0de-sudo/Perfect-Rules
