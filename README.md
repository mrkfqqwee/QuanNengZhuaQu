# QuanNengZhuaQu

Roblox · 安卓 Delta（忍者）执行器单文件脚本合集。

| 文件 | 是什么 | 版本 |
| --- | --- | --- |
| [`11.lua`](./11.lua) | 全能抓取工具 · 离线单文件版（WindUI 界面） | 3.2.82 |
| [`fanzui_v2.lua`](./fanzui_v2.lua) | 犯罪模拟器助手+绘制 · 合并版（21 个页签） | v2.0.89 |
| [`yingUI AI 乱改版.lua`](./yingUI%20AI%20%E4%B9%B1%E6%94%B9%E7%89%88.lua) | yingUI · Ying UI 复刻 AI 乱改版 | v4.0.53 |
| [`67 星空 UI.lua`](./67%20%E6%98%9F%E7%A9%BA%20UI.lua) | 星空UI库 · 3D 裸眼动效 UI 库（单文件） | v1.0.63 |

用 Delta「本地文件 / 导入脚本」导入执行。

## 全能抓取工具（`11.lua`）

Roblox 通用客户端抓取工具 · 离线单文件版 · WindUI 界面 · 约 9 MB

扫远程、抓出站/入站流量、拦调用、重放、反编译脚本、抓资源，一键打包发给 AI 写脚本。

### 怎么用

1. 用 Delta 导入 `11.lua` 并执行，进游戏
2. 正常玩几分钟（抓包默认全开）
3. 回「开始」页点「一键复制给 AI（整包）」，整段粘给 AI 写脚本
4. 或用「导出整包到文件夹」，自动拆卷

### 页签

| 页签 | 干什么的 |
| --- | --- |
| 开始 | 一键复制整包 / 导出整包 |
| 抓包 | 出站、入站流量，过滤、拦截、重放 |
| 远程列表 | 远程事件 / 函数清单 |
| 反编译 | 反编译脚本、找引用 |
| 资源 | 声音、图片、网格、动画 ID |
| 资源管理器 | Better Dex Explorer v2.5.4 + 经典 Dex |
| 一键复制 | 打包复制给 AI 或导出到文件夹 |
| 诊断 | 卡了排查、停 / 开出站钩子、性能自测 |
| 关于 | 说明、开源许可、风险 |

### 说明

- 抓包默认全开（正在抓包、入站抓包、写日志文件）；出站用原版全局 `__namecall` 抓包（只记 FireServer / InvokeServer / Fire / Invoke 四个方法）
- 数据目录：`GrabKit/`
- 内嵌开源组件：WindUI v1.6.66、Better Dex Explorer v2.5.4、经典 Dex（均 MIT）

## 犯罪模拟器助手+绘制（`fanzui_v2.lua`）

- 适配游戏：[工作坊] 犯罪模拟器 / Criminal Simulator（PlaceId 73251213967624）
- 助手 v1.3.53（231 种功能，16 个页签）+ 绘制 v1.0.24（ESP，5 个页签 / 25 个开关），一个窗口、两套循环一起开
- 页签：助手 16 个（赃物 / 战斗 / 交互 / 商店 / 任务 / 状态 / 信息 / 自动+ / 抢劫 / 快捷 / 提醒 / 统计 / 挂机 / 搜索 / 预设 / 杂项）+ 绘制 5 个（总控 / 玩家 / NPC与动物 / 载具与赃物 / 交互与特殊）
- 约 2.3 MB，单文件

## yingUI（`yingUI AI 乱改版.lua`）

- Ying UI v1.0 复刻 · AI 乱改版（v4.0.53）：984×676 横屏窗口，开窗 / 收起成胶囊 / 页签淡入 / 滑块 / 卡片折叠等动效，带魔改动效工具箱（NEO）
- 约 425 KB，Delta 里直接执行即可（自动建 UI 并返回 app 表）

## 星空UI库（`67 星空 UI.lua`）

- 星空主题的单文件 Delta 可注入 UI 库（v1.0.63）：主界面 + 灵动岛收起/展开（带回弹）、导航胶囊滑动切页、长按预览图弹出 67 原画、右下金箔 / 灵动岛 / 上边框三处流光、3D 裸眼视差 + 点哪哪抬起；桌面端长列表页支持鼠标滚轮滚动
- 自带功能页（开关 / 滑块 / 应用按钮 / 待生效徽标）与完整 UI 库 API（`AddTab` / `AddToggle` / `AddSlider` / `AddButton` / `SetValue` / `GetValue` / `Apply` / `SetTab` / `SetSetting` 等），演示功能可直接替换成自己的游戏逻辑
- 约 7.33 MB，内嵌 52 张 PNG（真机按执行器文件系统条件落盘缓存）；注入后对象挂在 `getgenv().XingKongUI`
- raw 链接：`https://raw.githubusercontent.com/mrkfqqwee/QuanNengZhuaQu/3.2.81/67%20%E6%98%9F%E7%A9%BA%20UI.lua`

## 贡献者

- [mrkfqqwee](https://github.com/mrkfqqwee)
- deepseek

## 风险

- Roblox 把第三方外挂 / 修改客户端算违规，可能封号，别拿大号试。
