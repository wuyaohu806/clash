# ClashMi 使用方法

用公开模板 + JS 覆写注入自己的订阅，模板自动更新，订阅只在本地。

## 步骤图解

```mermaid
flowchart TD
    A[我的配置 → 添加配置链接] --> B[粘贴 GitHub 公开模板链接]
    B --> C[核心设置 → 覆写 → 添加 JS 脚本]
    C --> D[脚本注入自己的机场订阅]
    D --> E[编辑配置 → 核心覆写选该脚本]
    E --> F[保存，连接使用]
```

## 1. 添加公开模板

我的配置 → 右上角 + → 添加配置链接，粘贴模板链接：

- 排除 V3+V4：`https://raw.githubusercontent.com/wuyaohu806/clash/main/mihomo-MRS%E8%A7%84%E5%88%99-%E6%9C%80%E7%BB%88%E7%89%88%E5%88%86%E7%BB%84-V3V4-%E4%BC%98%E5%8C%96%E7%89%88.yaml`
- 只排除 V4（保留 V2、V3）：`https://raw.githubusercontent.com/wuyaohu806/clash/main/mihomo-MRS%E8%A7%84%E5%88%99-%E6%9C%80%E7%BB%88%E7%89%88%E5%88%86%E7%BB%84-%E6%8E%92%E9%99%A4V4-%E4%BC%98%E5%8C%96%E7%89%88.yaml`

## 2. 添加 JS 覆写脚本

核心设置 → 覆写 → 右上角添加，类型选 JS，内容：

```js
function main(config) {
  config["proxy-providers"]["我的节点"].url = "自己的机场订阅";
  return config;
}
```

把「自己的机场订阅」换成真实订阅链接，引号用英文直引号。脚本含订阅，不要分享。

## 3. 启用覆写

配置 → 该配置右侧三个点 → 编辑配置 → 核心覆写选刚加的脚本 → 保存。

## 4. 连接

回到首页连接即可。模板更新时 ClashMi 自动拉取，订阅不变。
