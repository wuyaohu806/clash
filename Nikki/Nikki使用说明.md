# Nikki 使用说明

用公开模板 + 混入注入自己的订阅，模板自动更新，订阅只在路由器本地。

## 步骤图解

```mermaid
flowchart TD
    A[配置文件 → 订阅 → 添加] --> B[粘贴 GitHub 公开模板链接]
    B --> C[混入配置 → 启用混入文件]
    C --> D[编辑器 → 用于混入的文件 → 填订阅]
    D --> E[插件配置 → 选择订阅 → 保存并应用]
    E --> F[面板看节点，连接使用]
```

## 1. 添加公开模板订阅

Nikki → 配置文件 → 订阅 → 添加，链接粘贴模板地址，名称用英文如 `github_template`，更新下载。

- 排除 V3+V4：`https://raw.githubusercontent.com/wuyaohu806/clash/main/mihomo-MRS%E8%A7%84%E5%88%99-%E6%9C%80%E7%BB%88%E7%89%88%E5%88%86%E7%BB%84-V3V4-%E4%BC%98%E5%8C%96%E7%89%88.yaml`
- 只排除 V4：`https://raw.githubusercontent.com/wuyaohu806/clash/main/mihomo-MRS%E8%A7%84%E5%88%99-%E6%9C%80%E7%BB%88%E7%89%88%E5%88%86%E7%BB%84-%E6%8E%92%E9%99%A4V4-%E4%BC%98%E5%8C%96%E7%89%88.yaml`

## 2. 混入注入订阅

混入配置 → 混入文件内容 → 勾选启用 → 保存并应用。
编辑器 → 选择「用于混入的文件」，粘贴 `Nikki混入-本地注入订阅.yaml` 内容，把占位符换成自己的订阅和面板密码，保存。

## 3. 启用

插件配置 → 选择配置文件选该订阅 → 保存并应用。不要和 OpenClash 同时开透明代理。
