# mihomo 最终版配置模板

## 配置文件（仓库根目录，公开模板）
- `mihomo-MRS规则-最终版分组-V3V4-优化版.yaml`：排除 V3+V4
- `mihomo-MRS规则-最终版分组-排除V4-优化版.yaml`：只排除 V4，保留 V2、V3

测速地址 `https://www.gstatic.com/generate_204`，间隔 900 秒；面板 Zashboard，密码已在模板里。

**安全说明**：公开模板不含真实订阅，`proxy-providers.我的节点.url` 为占位符「填写机场订阅」，请在客户端侧注入自己的订阅。

## 客户端侧注入方法
- **OpenClash**：覆写模块填 `EN_KEY1` 为真实订阅，见 [OpenClash覆写模块-本地注入订阅.conf](OpenClash%E8%A6%86%E5%86%99%E6%A8%A1%E5%9D%97-%E6%9C%AC%E5%9C%B0%E6%B3%A8%E5%85%A5%E8%AE%A2%E9%98%85.conf)。
- **Nikki**：混入文件注入订阅，见 [Nikki 文件夹](Nikki/)。
- **Clash Verge**：导入模板链接后，右键配置 → 扩展脚本，粘贴注入订阅的 JS 脚本，见 [ClashVerge 文件夹](ClashVerge/)。
- **ClashMi**：核心设置 → 覆写 → 添加 JS 脚本注入订阅，再在编辑配置里选该脚本，见 [ClashMi 文件夹](ClashMi/)。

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

## 各软件使用教程

### Nikki（路由器）
1. 配置文件 → 订阅 → 添加模板链接，名称英文，更新下载
2. 混入配置 → 启用混入文件，保存并应用
3. 编辑器 → 用于混入的文件，粘贴 `Nikki/Nikki混入-本地注入订阅.yaml`，占位符换自己的订阅
4. 插件配置 → 选择该订阅 → 保存并应用

### OpenClash（路由器）
1. 覆写设置 → 覆写模块 → 添加模块，链接填模块 raw 地址
2. 环境变量 `EN_KEY1` 填真实订阅，启用模块
3. 选择生成的配置文件启动

### ClashMi（手机/电脑）
1. 我的配置 → 添加配置链接，粘贴模板链接
2. 核心设置 → 覆写 → 添加 JS 脚本：
```js
function main(config) {
  config["proxy-providers"]["我的节点"].url = "自己的机场订阅";
  return config;
}
```
3. 编辑配置 → 核心覆写选该脚本，保存连接

### Clash Verge（电脑）
1. 订阅 → 新建 → 类型远程，粘贴模板链接保存
2. 右键配置 → 扩展脚本，粘贴上面 JS 脚本，占位符换自己的订阅
3. 启用配置，开 TUN 或系统代理
