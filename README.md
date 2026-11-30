# HAAVK // BABEL — Kiseki Terminal v2 赛博全息主题套件

基于 **Kiseki Terminal v2** 引擎打造的《三角洲行动（Delta Force）》哈夫克巴别塔同人终端主题包（附配对浅色实验室版 `haavk-relink-light`）。

融合极暗 OLED 虚空底色、电光冰青主光效与克制霓虹洋红高光，并在壁纸与实时着色器中实现全幅贴边巴别塔全息投影与「露娜侦察箭矢」高空流星划过效果。

---

## 实机预览

![HAAVK // BABEL 终端预览](./docs/preview.jpg)

---

## 视觉与设计亮点

- **赛博全息配色比例**：
  - **OLED 虚空深底**：主背景 `#030812`、极深标签栏 `#010207`、面板与选区 `#061024` / `#4D113B`；
  - **电光冰青与克制霓虹洋红**：主强调色与光标块 `#2BE4FF`、正文 `#D6FAFF` / `#9FF6FF`、关键字与提示符洋红点缀 `#FF58C6`、暖星光金塔尖信标与类型高亮 `#FFD1A8`；
  - **高可读性**：正文对比度达到 `18.12:1`，全部 12 项 WCAG 对比度检测均通过；左侧代码阅读区壁纸平均亮度仅 `8.7/255`，保证长时段编码与命令行阅读清晰不刺眼。
- **全幅贴边巴别塔**：基于官方巴别塔设定图经 `3x3 Sobel` 全息线框提取，叠加冰青泛光与斜向洋红星云光带；已内置 `padding: 0, 0`，右边缘与底边缘完整贴齐窗口，无黑框裁切。
- **双端实时着色器（GLSL / HLSL 同步支持 Ghostty & Windows Terminal）**：
  - `22s` 赛博青紫光学折射漂移；
  - 巴别塔 `36` 刻度 `3D` 倾斜 HUD 轨道环与双彗星弧尾；
  - 沿塔身上升的能量导流与双塔尖航标呼吸灯；
  - 每 `14s` 划过上空的**战术红露娜探测箭流星曳光 + 轻度向下波纹与塔顶单圈脉冲**（`Ultra` 档追加极淡二次延迟回波）；
  - 仅锁定 `#2BE4FF` 实体光标块的零鬼影光学晕影。
- **性能分档**：`Eco`（静态低耗）、`Balanced`（默认推荐，完整动态效果）、`Ultra`（额外外轨道环与探测箭二次回波）。
- **配对浅色版（`haavk-relink-light`）**：采用临床钛白 `#F2F6FA` + 钴蓝 CAD 建筑蓝图风格，同步支持露娜探测箭着色器。

---

## 安装与使用

> 前置依赖：请先安装 [Kiseki Terminal v2](https://kisekiterm.dev)（需引擎版本 `>= 2.0.0`）。主题包未打包字体二进制文件，字体栈自动引用 Kiseki 目录的 `jetbrains-mono-nf` 与 `maple-mono-nf-cn`。

### 1. 从 GitHub 安装

将本仓库上传至 GitHub 后，其他用户可通过以下命令直接安装：

```powershell
# 安装深色主力主题
kiseki theme install github:Iris-change/haavk-babel#haavk-babel

# 如需同时安装配对浅色版：
kiseki theme install github:Iris-change/haavk-babel#haavk-relink-light
```

### 2. 从本地目录或压缩包安装

```powershell
# 从本地目录安装
kiseki theme install ./haavk-babel --force

# 或打包分享 .tar.gz 后安装
kiseki theme install ./haavk-babel.tar.gz
```

### 3. 启用主题

```powershell
# 启用暗色主推主题（Balanced 档）
kiseki use haavk-babel --profile balanced

# 切换为高特效 Ultra 档 / 静态 Eco 档
kiseki profile ultra
kiseki profile eco

# 切换配对浅色实验室版
kiseki use haavk-relink-light --profile balanced
```

---

## Windows Terminal 满框贴边推荐配置

主题已在 `tokens.json` 中预设 `"padding": { "x": 0, "y": 0 }`。Windows Terminal 用户建议在 `settings.json` 的 `profiles.defaults` 中隐藏右侧滚动条槽位，使右侧巴别塔完全贴齐窗口右边框：

```json
"profiles": {
  "defaults": {
    "scrollbarState": "hidden"
  }
}
```

---

## 仓库目录说明

- `haavk-babel/` — **深色主力主题包（8 个纯声明式文件，已通过 `kiseki theme validate` 校验）**
- `haavk-relink-light/` — **配对浅色实验室主题包（8 个纯声明式文件，已通过 `kiseki theme validate` 校验）**
- `haavk-fastfetch.jsonc` — 仓库外层附带的极简 Fastfetch 参考配置（不属于 Kiseki 主题白名单文件，按需自取）
- `preview.html` — 静态双主题网页对照预览页（不属于 Kiseki 主题包内部文件）

---

## 校验与版权说明

- **打包校验**：`haavk-babel`（8 文件 / 6 着色器 `ok` / 12 项对比度通过）与 `haavk-relink-light`（8 文件 / 6 着色器 `ok` / 12 项对比度通过）均通过 `kiseki theme validate --json`。
- **授权与素材声明**：主题配置、Token 与 GLSL/HLSL 原创着色器基于 `MIT` 协议开源（`Copyright (c) 2026 Iris-change`）；壁纸中的巴别塔线框与 `HAAVK` 徽标衍生自《三角洲行动（Delta Force）》公开设定美术素材，仅作**非商业同人交流与桌面美化**用途，详见各主题目录内的 `CREDITS.md`。
