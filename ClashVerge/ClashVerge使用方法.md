# Clash Verge 使用方法

用公开模板 + 扩展脚本注入自己的订阅，模板自动更新，订阅只在本地。

## 步骤图解

```mermaid
flowchart TD
    A[订阅 → 新建 → 类型远程] --> B[粘贴 GitHub 公开模板链接 → 保存]
    B --> C[右键配置 → 扩展脚本]
    C --> D[脚本注入自己的机场订阅 → 保存]
    D --> E[启用订阅 → 开 TUN 或系统代理]
```

## 1. 新建远程配置

订阅 → 新建，类型选远程，名称随便填，订阅链接粘贴模板地址，保存。

- 排除 V3+V4：`https://raw.githubusercontent.com/wuyaohu806/clash/main/mihomo-MRS%E8%A7%84%E5%88%99-%E6%9C%80%E7%BB%88%E7%89%88%E5%88%86%E7%BB%84-V3V4-%E4%BC%98%E5%8C%96%E7%89%88.yaml`
- 只排除 V4：`https://raw.githubusercontent.com/wuyaohu806/clash/main/mihomo-MRS%E8%A7%84%E5%88%99-%E6%9C%80%E7%BB%88%E7%89%88%E5%88%86%E7%BB%84-%E6%8E%92%E9%99%A4V4-%E4%BC%98%E5%8C%96%E7%89%88.yaml`

## 2. 扩展脚本注入订阅

右键该配置 → 扩展脚本，粘贴 `ClashVerge覆写注入订阅.js` 内容，把占位符换成自己的订阅，引号用英文直引号，保存。

## 3. 启用

选中该配置，开启 TUN 或系统代理即可。
