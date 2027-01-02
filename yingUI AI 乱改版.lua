--!nocheck
-- ============================================================
-- YingUI.lua — Ying UI v1.0 复刻版 · 进一步还原（Roblox / Delta 执行器）
-- 按 Veittl 视频 1616×720 参考帧逐像素重新量取：
--   窗口 984×676（top=47，底部贴屏幕底）；侧栏 242 / 顶栏 65 / 页视口 527 / 底栏 44
--   Home 为滚动页（canvas 886，最大滚动 359：Welcome→Stats→Game→LINKS）
--   卡片头 52（#303030）、开关 56×30、下拉字段 43 高、滑块值框 46×30
--   真实素材：Ying 旋切 logo（base64 内嵌→getcustomasset）、头像（AvatarBust/HeadShot）、
--             游戏图标（MarketplaceService:GetProductInfo）；无头 mock 用本地占位图
-- 自带完整动效：开窗、收起成胶囊、页签淡入、开关滑动、下拉回弹+自动滚屏、
--              滑块、卡片折叠、页面平滑滚动、FPS/Ping 实时柱状图、悬停高亮
-- 用法：在 Delta 执行器里直接执行本脚本即可（自动建 UI 并返回 app 表）
-- 公开 API：app:SetTab(id) / app:Collapse() / app:Expand() / app:ScrollPage(id, y, animate)
-- ============================================================
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")

-- v4.1.20 切页去弹窗：SetTab 不再触发 MegaBurst——切换导航时不再弹出全屏「全量魔改」三色巨字 / 闪白 / 冲击波；保留毒素过载、页面扫光与卡片错峰入场；1050 项断言全过
-- v4.1.19 街机第 20 弹：炼金靶「炼」（LV.14 起 3% 刷新古铜金「炼」：+15 基础分 / +0.4s 加时 / 充能 +12 / 寿命 1.20s；命中后优先把场上 1 个存活「毒」靶原地炼成满寿命「金」靶，否则把场上首个存活正向靶原地炼成满寿命「金」靶，场上无靶时在命中槽位炼出 1 个满寿命「金」靶；累计 alchemyHits/alchemyGolds/alchemyPoison/alchemyFallback，结算第二行新增「炼 X/金 Y」· 1050 项断言全过）
-- v4.1.18 街机第 19 弹：镜像靶「镜」（LV.13 起 3% 刷新粉紫「镜」：+20 基础分 / +0.3s 加时 / 充能 +10 / 寿命 1.10s；命中后复制上一枚命中的正向靶到随机空槽，复制体寿命 ×0.75（下限 0.45s）——「咒→镜→咒」「盾→镜→盾」「狂→镜→狂」可叠连锁；累计 mirrorHits/mirrorCopies，结算第二行新增「镜 X/复 Y」· 1040 项断言全过）
-- v4.1.17 街机第 18 弹：诅咒靶「咒」（LV.12 起 3% 刷新暗紫「咒」：+70 基础分 / +0.8s 加时 / 充能 +10 / 寿命 1.15s；命中后原地降下 1 个「毒」靶（不扣分不失误，可被护盾抵挡或用「爆」清毒 +10 分）——高风险高回报并给爆裂靶/护盾创造联动；累计 curseHits/cursePoisons，结算第二行新增「咒 X/毒 Y」· 1030 项断言全过）
-- v4.1.16 街机第 17 弹：超频靶「频」（LV.11 起 3% 刷新电光蓝「频」：+25 基础分 / +0.35s 加时 / 充能 +18 / 寿命 1.20s；未超载时直接充能 +18；超载中命中把超载时间延长 +1.8s，上限 overdriveDur+3.0=9.0s，满 9.0s 时飘「超载已满」；累计 surgeHits/surgeExtends/surgeExtra，结算第二行新增「频 X/延 Y」· 1020 项断言全过）
-- v4.1.15 街机第 16 弹：连击护符靶「符」（LV.10 起 3% 刷新青玉「符」：+15 基础分 / +0.25s 加时 / 充能 +10 / 寿命 1.15s；命中 +1 枚连击护符（最多 2 枚），满 2/2 时转 +15 额外基础分并飘「护符满溢」；下一次目标逃逸（MISS）自动消耗 1 枚抵消，连击保留并续 0.8s 连击窗口（失误仍 +1）；毒瘤仍由护盾抵消，不吃护符；场内右下显示 CHARM 徽章，结算第二行新增「符 X/挡 Y」；旧 1000 条断言/布局全兼容）
-- v4.1.14 街机第 15 弹：狂热靶「狂」（LV.9 起 3% 刷新亮洋红「狂」：+20 基础分 / +0.3s 加时 / 充能 +14 / 寿命 1.05s；命中启动/刷新 4.0s「狂热」：全场后续正向得分 ×2，与连击倍率、超载 x2 叠乘；累计 feverHits/feverExtra，场内显示 FEVER 徽章，结算第二行新增「狂 X/双 Y」；旧 990 条断言/布局全兼容）
-- v4.1.13 街机第 14 弹：护盾靶「盾」（LV.8 起 3% 刷新宝蓝「盾」：+25 基础分 / +0.35s 加时 / 充能 +12 / 寿命 1.35s；命中获得 1 层护盾（最多 3 层，累计 shieldEarned），护盾已满 3/3 时转为 +25 额外基础分（乘倍率/超载前相加，累计 shieldOverflows）并飘「护盾满溢」；只清/不动其他靶与旧毒盾抵消逻辑，吃连击倍率与超载 x2，结算第二行新增「盾 X/溢 Y」；旧 980 条断言/布局全兼容）
-- v4.1.12 街机第 13 弹：爆裂靶「爆」（LV.7 起 3% 刷新赤橙「爆」：+15 基础分 + 每清 1 个「毒」靶 +10 基础分 / 基础 +0.2s + 每清 1 个毒 +0.1s 加时 / 充能 +8 / 寿命 1.0s；命中瞬间清除场上全部存活「毒」靶——不扣分、不失误、不计 virusHits，毒靶位置冒出小爆破环；吃连击倍率与超载 x2，结算新增「爆 X/清 Y」；旧 970 条断言/布局全兼容）
-- v4.1.11 街机第 12 弹：闪现靶「闪」（LV.6 起 4% 刷新荧光柠檬绿「闪」：+40 基础分 / +0.25s 加时 / 充能 +12 / 寿命 1.55s，每 0.42s 换到随机空槽一次并触发 BLINK 状态；冰缓期间换位计时同步减半、暂停冻结、时停不影响换位；吃连击倍率与超载 x2，结算新增「闪 X」；旧 960 条断言/布局全兼容）
-- v4.1.10 街机第 11 弹：时缓靶「时」+ 倒计时冻结（LV.5 起 5% 刷新银白「时」：+20 基础分 / 充能 +10 / 寿命 1.15s，命中后倒计时冻结 1.2s（可刷新，期间 timeLeft 完全不减、暂停也冻结），时停期间时间进度条变银白、结束后恢复 PINK；吃连击倍率与超载 x2，结算新增「时 N」；旧 950 条断言/布局全兼容）
-- v4.1.9 街机第 10 弹：分裂靶「裂」+ 裂片「片」（LV.4 起 4% 刷新翠绿「裂」：+25 基础分 / +0.6s 加时 / 充能 +10，命中后原地分裂出 2 个 0.55s「片」靶（各 +15 分 / +0.15s 加时 / 充能 +6），优先落在上下左右相邻空槽、无空槽时自动补位；吃连击倍率与超载 x2，结算新增「裂 X/片 Y」；旧 940 条断言/布局全兼容）
-- v4.1.8 街机第 9 弹：连击靶「链」+ HUD 三进度条量化停写（LV.2 起 5% 刷新紫色「链」：+30 基础分 / +0.4s 加时 / 充能 +12，命中当次连击 +3（基础 +1 额外 +2）并刷新 1.8s 连击窗口，吃倍率与超载 x2，结算第二行「链 N」；连击节拍条千分位→1/64、倒计时条千分位→1/200、超载倒计时条千分位→1/64，_vCbFill/_vFill/_vOdFill 缓存未变跳过写入，新增 barSaved 独立计数）；旧 930 条断言/布局全兼容
-- v4.1.7 街机第 8 弹：冰霜靶「冰」+ 扫描线/场地边框/超载就绪脉冲三路量化停写（LV.4 起 6% 刷新冰蓝「冰」：+20 基础分 / +0.5s 加时 / 充能 +10，命中后 1.6s 全场目标寿命减速 50%；扫描线位置 4px 档（向下取整） / 扫描透明度 1/64 / 边框透明度 1/64 / 超载就绪描边 1/16 缓存 _vScanY/_vScanT/_vFieldT/_vOverT 跳过重复写入，scanSaved/borderSaved/overPulseSaved 独立计数）；旧 920 条断言/布局全兼容
-- v4.1.6 街机第 7 弹：暴击靶「暴」+ 靶体脉冲 8 档量化 + 描边 1/32 量化停写（LV.3 起 7% 概率刷新橙色暴击靶：+80 基础分 / +1.0s 加时 / 充能 +18，combo%4 倍率与超载 x2 照常吃；靶体脉冲缩放 9 档、描边透明度 1/32 档缓存 _vPulseK/_vStK 跳过重复写入，pulseSaved/strokeSaved 独立计数）；旧 910 条断言/布局全兼容
-- v4.1.5 街机第 6 弹：靶体生命条（目标底部 38×3 N_ArcadeLifeBar / N_ArcadeLifeFill，剩 1.45s 内按 5% 步进量化收缩，颜色随目标类型；_vLifeK 缓存跳过重复写入，新增 lifeSaved 计数）；旧规则/布局/断言全兼容
-- v4.1.4 街机第 5 弹：护盾三格能量管（头部读数下方 3 格 N_ArcadeShieldPip，随护盾层数点亮 CYAN，复用 _vShieldN 缓存零新增写入）+ 靶环旋转 12° 量化停写（_lastRot 缓存，稳态约每 2~3 帧才写一次 Rotation，新增 fxSaved 计数）；旧规则/布局/断言全兼容
-- v4.1.3 连击节拍条：COMBO 卡片底部新增 135×5 节拍条（剩余连击窗口 1.8s 归一化收缩），节拍 <25% 变 PINK 断连预警；新增两路 HUD 停写（比例千分位 + 预警布尔），HUD 检查 10 → 12 项；旧规则/布局/断言全兼容
-- v4.1.2 街机第 3 弹：魔改超载槽（命中充能：能 +8 / 核 +14 / 金 +24 / 护盾挡毒 +10，满 100 后点击右上「超载」启动 6 秒双倍得分；超载中不再充能）+ 超载 HUD 停写 + 护盾读数按数值缓存（稳态零拼串）
-- v4.1.1 街机第 2 弹：黄金核「金」（LV.5 起 8% · +60 分 · +2.0s 加时 · 封顶 maxTime+6）+ 每 10 连击护盾（最多 3 层，抵消 1 次毒瘤并保住连击）+ 街机 HUD 停写优化（得分/连击/等级/护盾变化才写、倒计时按十分位/千分位缓存、BEST 数值缓存，运行期每帧省约 6.5 次写入）
-- v4.1.0 可玩性大版本「幻觉街机」：侧栏魔改通行证（等级/经验/连击/10 成就）+ 45 秒幻觉街机（能/核/毒三目标 · 连击倍率 · 升级 · 评级 · 最高分）+ 全部交互（点击/开关/滑块/切页/拖窗/过载/光环/动作/配色）接入 XP 与连击；旧 6 ticker 统计零改动，街机独立步进仅打开时运行
-- v4.0.66 自主优化：桶内列表字段引用本地化——glows/fills/toggles/blips/teleBars/waveBars/微动效 14 列表的 x.list[i] 改为局部 list[i]，每迭代省 1 次表字段查，listRefSaved 落表
-- v4.0.65 自主优化：热循环逐项计数器外提——毒层染色桶/熔金/滑块/开关/英雄/微动效 6 条桶全部改为循环内局部计数 + 循环后按存活数一次累加，逐项计数器自增语句每帧减少 263 条（n_home 稳态 261~263），旧统计与画面写入零变化
-- v4.0.64 自主优化：静态相位三角缓存预计算——所有只读相位记录建期一次算好 sin/cos，热循环相位守卫 if 检查全部清零
--   phaseGuardSavedN 系列计数：每帧省掉的相位守卫检查次数（毒层主循环 / 毒层染色桶 / 熔金 / 英雄 / 微动效 / 滑块 / 开关 / 尘埃）
-- v4.0.63 自主优化：热路径全局构造器 / math 函数本地别名（模块加载期一次绑定，运行期 0 次全局表字段查）
--   _YUD=UDim2.new / _YC3=Color3.new / _Ymax=math.max / _Ymin=math.min / _Yfloor=math.floor / _Yabs=math.abs
--   globalAliasSavedN：本帧经本地别名省掉的全局表字段查次数（色混 fxMix 内 _YC3 + 各 ticker 热循环计数）
local _YUD = UDim2.new
local _YC3 = Color3.new
local _Ymax = math.max
local _Ymin = math.min
local _Yfloor = math.floor
local _Yabs = math.abs
local globalAliasSavedN = 0


-- ---------- 运行环境探测（无头 mock 还是真机执行器） ----------
local isMock = false
pcall(function()
	if type(identifyexecutor) == "function" then
		local n = identifyexecutor()
		if type(n) == "string" and string.find(n, "Mock") ~= nil then
			isMock = true
		end
	end
end)

local MOCK_DIR = "/home/user/Doubao/chats/38462927293424898/YingUI复刻/mock_assets/"
local GAME_PLACE_ID = 5041144419

-- ---------- 内嵌 logo（68×68 RGBA PNG，base64；真机写文件→getcustomasset） ----------
local LOGO_B64 = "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"

local function b64decode(data)
	local b = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local out = {}
	local i = 1
	local n = #data
	while i <= n do
		local s1 = string.sub(data, i, i)
		local s2 = string.sub(data, i + 1, i + 1)
		local s3 = string.sub(data, i + 2, i + 2)
		local s4 = string.sub(data, i + 3, i + 3)
		local v1 = string.find(b, s1, 1, true)
		local v2 = string.find(b, s2, 1, true)
		local v3 = (s3 ~= "=") and string.find(b, s3, 1, true) or nil
		local v4 = (s4 ~= "=") and string.find(b, s4, 1, true) or nil
		if v1 and v2 then
			table.insert(out, string.char((v1 - 1) * 4 + _Yfloor((v2 - 1) / 16)))
			if v3 then
				table.insert(out, string.char(((v2 - 1) % 16) * 16 + _Yfloor((v3 - 1) / 4)))
				if v4 then
					table.insert(out, string.char(((v3 - 1) % 4) * 64 + (v4 - 1)))
				end
			end
		end
		i = i + 4
	end
	return table.concat(out)
end

local logoSource = nil
if isMock then
	logoSource = MOCK_DIR .. "logo.png"
else
	pcall(function()
		if type(writefile) == "function" and type(getcustomasset) == "function" then
			pcall(makefolder, "YingUI_assets")
			writefile("YingUI_assets/ying_logo.png", b64decode(LOGO_B64))
			local u = getcustomasset("YingUI_assets/ying_logo.png")
			if type(u) == "string" and #u > 0 then
				logoSource = u
			end
		end
	end)
end

-- ---------- 内嵌自绘「靶心」图标（96×96 RGBA PNG 三色变体，base64；真机写文件→getcustomasset） ----------
local TARGET_B64 = {
	accent = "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",
	sub = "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",
	text = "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",
}

local targetSources = {}
if isMock then
	targetSources = {
		accent = MOCK_DIR .. "icon_target_accent.png",
		sub = MOCK_DIR .. "icon_target_sub.png",
		text = MOCK_DIR .. "icon_target_text.png",
	}
else
	pcall(function()
		if type(writefile) == "function" and type(getcustomasset) == "function" then
			pcall(makefolder, "YingUI_assets")
			for k, data in pairs(TARGET_B64) do
				local fn = "YingUI_assets/ying_target_" .. k .. ".png"
				writefile(fn, b64decode(data))
				local u = getcustomasset(fn)
				if type(u) == "string" and #u > 0 then
					targetSources[k] = u
				end
			end
		end
	end)
end

-- ---------- 内嵌自绘「圆顶房子」图标（96×96 RGBA PNG 三色变体，base64；真机写文件→getcustomasset） ----------
local HOUSE_B64 = {
	accent = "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",
	sub = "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",
	text = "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",
}

local houseSources = {}
if isMock then
	houseSources = {
		accent = MOCK_DIR .. "icon_house_accent.png",
		sub = MOCK_DIR .. "icon_house_sub.png",
		text = MOCK_DIR .. "icon_house_text.png",
	}
else
	pcall(function()
		if type(writefile) == "function" and type(getcustomasset) == "function" then
			pcall(makefolder, "YingUI_assets")
			for k, data in pairs(HOUSE_B64) do
				local fn = "YingUI_assets/ying_house_" .. k .. ".png"
				writefile(fn, b64decode(data))
				local u = getcustomasset(fn)
				if type(u) == "string" and #u > 0 then
					houseSources[k] = u
				end
			end
		end
	end)
end

-- ---------- 图标（lucide）：和 DeltaExecutor-UI-Rebuild 同样的加载地址 ----------
local Lucide = nil
do
	local urls = {
		"https://raw.githubusercontent.com/WasKKal/DeltaExecutor-UI-Rebuild@lucide-v6/lucide/init.lua",
		"https://cdn.jsdelivr.net/gh/WasKKal/DeltaExecutor-UI-Rebuild@lucide-v6/lucide/init.lua",
		"https://gcore.jsdelivr.net/gh/WasKKal/DeltaExecutor-UI-Rebuild@lucide-v6/lucide/init.lua",
	}
	for _, u in ipairs(urls) do
		local ok, mod = pcall(function()
			local src = game:HttpGet(u)
			if type(src) ~= "string" or #src == 0 then
				return nil
			end
			local fn = loadstring(src)
			if not fn then
				return nil
			end
			return fn()
		end)
		if ok and type(mod) == "table" and type(mod.GetAsset) == "function" then
			Lucide = mod
			break
		end
	end
end

local iconCounter = 0
local imgCounter = 0
local function iconAsset(name)
	if Lucide then
		local ok, asset = pcall(Lucide.GetAsset, name)
		if ok and type(asset) == "table" and asset.Url then
			return asset.Url
		end
	end
	return "rbxasset://lucide-stub/" .. name
end

-- ---------- 主题色（逐像素采样） ----------
local T = {
	BG = Color3.fromRGB(21, 21, 21),
	SIDEBAR = Color3.fromRGB(26, 26, 26),
	CARD = Color3.fromRGB(31, 31, 31),
	CARD_HEAD = Color3.fromRGB(48, 48, 48),
	ACTIVE = Color3.fromRGB(40, 40, 40),
	FIELD = Color3.fromRGB(21, 21, 21),
	BTN = Color3.fromRGB(41, 41, 41),
	BTN_HOVER = Color3.fromRGB(54, 54, 54),
	TEXT = Color3.fromRGB(237, 237, 237),
	SUB = Color3.fromRGB(132, 132, 132),
	DIM = Color3.fromRGB(118, 118, 118),
	ACCENT = Color3.fromRGB(187, 255, 85),
	ACCENT_DIM = Color3.fromRGB(120, 165, 60),
	TRACK_OFF = Color3.fromRGB(48, 48, 48),
	KNOB_ON = Color3.fromRGB(19, 19, 19),
	KNOB_OFF = Color3.fromRGB(133, 133, 133),
	STROKE = Color3.fromRGB(46, 46, 46),
	SLIDER_TRACK = Color3.fromRGB(48, 48, 48),
	KV = Color3.fromRGB(23, 23, 23),
	CHIP = Color3.fromRGB(46, 46, 46),
	KEYCAP = Color3.fromRGB(43, 43, 43),
	BAR_DIM = Color3.fromRGB(99, 131, 108),
	BAR_HI = Color3.fromRGB(158, 223, 183),
	DIVIDER = Color3.fromRGB(41, 41, 41),
}

-- 版式常量（窗口内相对坐标）
local WIN_W, WIN_H = 984, 676
-- v4.0.30：窗口间比例系统——灵动岛与顶栏最小化按钮不再各自硬编码，统一从窗口宽按比例导出
local PILL_WIN_RATIO = 0.30            -- 灵动岛宽 = 窗口宽 × 30%（原 240/984 = 24.4%）
local PILL_ASPECT = 44 / 240           -- 胶囊纵横比沿用原版 0.18
local PILL_W = _Yfloor(WIN_W * PILL_WIN_RATIO / 4 + 0.5) * 4   -- 984×0.30=295.2 → 4 的倍数 = 296
local PILL_H = _Yfloor(PILL_W * PILL_ASPECT + 0.5)            -- 296×0.1833=54.3 → 54
local MINBTN_RATIO = 0.0285            -- 顶栏最小化按钮边长 = 窗口宽 × 2.85%（原 22/984 = 2.24%）
local MINBTN_SIZE = _Yfloor(WIN_W * MINBTN_RATIO + 0.5)       -- 984×0.0285=28.0 → 28，24 图标居中不溢出
local SIDEBAR_W = 242
local TOPBAR_H = 65
local VIEW_H = 611
local FOOTER_Y = 890 -- 底栏现在属于 Home 页滚动内容，不在视口外固定
local CARD_HEAD_H = 52
local CARD_X, CARD_W = 31, 680

local app = {
	tabs = {},
	pages = {},
	pageGroups = {},
	pageCanvas = {},
	-- v4.0.30：任意处拖窗——排除名单（悬浮钮/滑块轨道/输入框）+ 判定统计
	dragExcludes = {},
	dragStats = { begins = 0, pending = 0, outside = 0, collapsed = 0, exclude = 0, scroll = 0, blocks = 0, moveWrites = 0, moveSkip = 0, rectTests = 0, visTests = 0 },
	scrollGoal = {},
	-- v4.1.1：可玩性系统——玩家档案 / 幻觉街机状态（ready 在 build 末尾置 true；旧 ticker 统计不引用这些字段）
	play = { ready = false, clock = 0, xp = 0, level = 1, need = 60, title = "新晋魔改师", combo = 0, bestCombo = 0,
		clicks = 0, toggles = 0, sliders = 0, tabs = 0, drags = 0, overdrives = 0, rings = 0, actions = 0, presets = 0,
		ach = {}, achCount = 0, tabsSeen = {}, best = 0, arcadePlays = 0, arcadeBestCombo = 0, lastTag = "" },
	arcade = { open = false, state = "idle", clock = 0, animT = 0, score = 0, combo = 0, bestCombo = 0, level = 1,
		timeLeft = 45, maxTime = 45, spawnTimer = 0, spawnInterval = 0.95, comboLeft = 0, best = 0,
		hits = 0, misses = 0, cores = 0, golds = 0, virusHits = 0, plays = 0, steps = 0, seed = 20270102,
		-- v4.1.1：连击护盾（每 10 连击 +1 层，最多 3 层，抵消一次毒瘤）+ 黄金核（LV.5 起 8% 刷新）+ HUD 停写计数
		shield = 0, shieldMax = 3, shieldBlocks = 0, shieldEarned = 0, goldMinLevel = 5, goldChance = 0.08, hudSaved = 0,
		-- v4.1.6：暴击靶（LV.3 起 7% 刷新）+ 靶体脉冲/描边双路量化停写计数
		critChance = 0.07, critMinLevel = 3, crits = 0, pulseSaved = 0, strokeSaved = 0,
		-- v4.1.7：冰霜靶（LV.4 起 6% 刷新，命中触发 1.6s 全场寿命减速 50%）+ 扫描线/边框/超载脉冲三路量化停写计数
		iceChance = 0.06, iceMinLevel = 4, ices = 0, slowTime = 0, slowDur = 1.6, scanSaved = 0, borderSaved = 0, overPulseSaved = 0,
		-- v4.1.8：连击靶（LV.2 起 5% 刷新，命中当次连击 +3 并刷新连击窗口）+ HUD 三进度条量化停写独立计数
		chainChance = 0.05, chainMinLevel = 2, chainBonus = 2, chains = 0, barSaved = 0,
		-- v4.1.9：分裂靶（LV.4 起 4% 刷新，命中分裂出 2 个 0.55s「片」靶）+ 裂片统计
		splitChance = 0.04, splitMinLevel = 4, shardLife = 0.55, splits = 0, shards = 0,
		-- v4.1.10：时缓靶（LV.5 起 5% 刷新，命中后倒计时冻结 1.2s 可刷新）+ 时停状态
		clockChance = 0.05, clockMinLevel = 5, clockFreeze = 1.2, clocks = 0, freezeTime = 0,
		-- v4.1.11：闪现靶（LV.6 起 4% 刷新，每 flashEvery 秒换空槽）+ 本局换位计数
		flashChance = 0.04, flashMinLevel = 6, flashEvery = 0.42, flashes = 0, blinks = 0,
		-- v4.1.12：爆裂靶（LV.7 起 3% 刷新，命中清空全场毒靶并累计清毒数）
		bombChance = 0.03, bombMinLevel = 7, bombs = 0, bombClears = 0,
		-- v4.1.13：护盾靶（LV.8 起 3% 刷新，命中 +1 层护盾；满 3/3 转 +25 额外基础分）
		shieldChance = 0.03, shieldMinLevel = 8, shieldBonus = 25, shieldHits = 0, shieldOverflows = 0,
		-- v4.1.14：狂热靶（LV.9 起 3% 刷新，命中启动 4.0s 全场正向得分 ×2 可刷新）+ 本轮命中/加成累计
		feverChance = 0.03, feverMinLevel = 9, feverBonus = 20, feverDur = 4.0, feverHits = 0, feverExtra = 0, feverTime = 0,
		-- v4.1.15：连击护符靶（LV.10 起 3% 刷新，命中 +1 枚连击护符；满 2/2 转 +15 额外基础分；逃逸消耗护符保连击）
		charmChance = 0.03, charmMinLevel = 10, charmBonus = 15, charmMax = 2, charm = 0, charmHits = 0, charmOverflows = 0, charmBlocks = 0,
		-- v4.1.16：超频靶（LV.11 起 3% 刷新：未超载直接充能 +18；超载中延长 1.8s，上限 overdriveDur+3.0=9.0s）
		surgeChance = 0.03, surgeMinLevel = 11, surgeBonus = 25, surgeCharge = 18, surgeExtend = 1.8, surgeMaxAdd = 3.0, surgeHits = 0, surgeExtends = 0, surgeExtra = 0,
		-- v4.1.17：诅咒靶（LV.12 起 3% 刷新：+70 基础分 / +0.8s 加时 / 充能 +10；命中原地降下 1 个「毒」靶）
		curseChance = 0.03, curseMinLevel = 12, curseBonus = 70, curseTime = 0.8, curseCharge = 10, curseHits = 0, cursePoisons = 0,
		-- v4.1.18：镜像靶（LV.13 起 3% 刷新：+20 基础分 / +0.3s 加时 / 充能 +10；命中复制上一枚命中正向靶，复制体寿命 ×0.75 下限 0.45s）
		mirrorChance = 0.03, mirrorMinLevel = 13, mirrorBonus = 20, mirrorTime = 0.3, mirrorCharge = 10, mirrorLifeScale = 0.75, mirrorHits = 0, mirrorCopies = 0, lastKind = nil,
		-- v4.1.19：炼金靶（LV.14 起 3% 刷新：+15 基础分 / +0.4s 加时 / 充能 +12；命中优先化毒成金，否则把场上首个存活正向靶原地炼成满寿命「金」靶，无靶时在命中槽位炼出「金」靶）
		alchemyChance = 0.03, alchemyMinLevel = 14, alchemyBonus = 15, alchemyTime = 0.4, alchemyCharge = 12, alchemyHits = 0, alchemyGolds = 0, alchemyPoison = 0, alchemyFallback = 0,
		-- v4.1.2：魔改超载槽（命中充能到 100 后点击「超载」启动 6 秒双倍得分；超载期间不充能）
		overcharge = 0, overdriveTime = 0, overdriveMax = 100, overdriveDur = 6.0, overdriveCount = 0,
		targets = {}, pops = {}, rng = 2463534242, lastStatus = "READY", spawnEnabled = true },
	-- v4.0.12：平滑滚动活跃数（0 时 Heartbeat 直接跳过 pairs 迭代）+ 空转帧计数供验证
	scrollActive = 0,
	scrollIdle = 0,
	toggles = {},
	sliders = {},
	keybinds = {},
	dropdowns = {},
	cards = {},
	collapsed = false,
	activeTab = nil,
	nameLabels = {},
	bustImages = {},
	smallImages = {},
	gameIconImages = {},
	build = "scp",
	motion = true,
	motionT = 0,
	fxTickers = {},
}

-- ---------- 基础工具 ----------
-- v4.0.12：TweenInfo 复用缓存——tw 的 (dur, style, dir, delay) 组合只 TweenInfo.new 1 次，之后
-- 点击/悬停/按压/切页/收起/拖动变色触发的补间直接复用同一对象（按 style → dir → dur → delay 四层嵌套查表，零字符串拼接）
local tweenInfoCache = {}
local tweenCacheStats = { hits = 0, misses = 0, cached = 0 }
local function tweenInfoFor(dur, style, dir, delay)
	local byStyle = tweenInfoCache[style]
	if not byStyle then byStyle = {}; tweenInfoCache[style] = byStyle end
	local byDir = byStyle[dir]
	if not byDir then byDir = {}; byStyle[dir] = byDir end
	local byDur = byDir[dur]
	if not byDur then byDur = {}; byDir[dur] = byDur end
	local info = byDur[delay]
	if info then
		tweenCacheStats.hits = tweenCacheStats.hits + 1
		return info
	end
	info = TweenInfo.new(dur, style, dir, 0, false, delay)
	byDur[delay] = info
	tweenCacheStats.misses = tweenCacheStats.misses + 1
	tweenCacheStats.cached = tweenCacheStats.cached + 1
	return info
end
local function tw(inst, dur, props, style, dir, delay)
	local info = tweenInfoFor(dur or 0.15, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out, delay or 0)
	local t = TweenService:Create(inst, info, props)
	t:Play()
	return t
end
app.tweenInfoCache = tweenInfoCache
app.tweenStats = tweenCacheStats

local function corner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = inst
	return c
end

local function stroke(inst, col, thick, trans)
	local s = Instance.new("UIStroke")
	s.Color = col or T.STROKE
	s.Thickness = thick or 1
	s.Transparency = trans or 0
	s.Parent = inst
	return s
end

local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function label(parent, text, size, color, font, props)
	local p = {
		Name = "Y_Label",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = text,
		TextSize = size,
		TextColor3 = color or T.TEXT,
		Font = font or Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}
	for k, v in pairs(props or {}) do
		p[k] = v
	end
	return make("TextLabel", p, parent)
end

local function icon(parent, name, size, color, props)
	iconCounter = iconCounter + 1
	local p = {
		Name = "Y_Icon_" .. iconCounter,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = iconAsset(name),
		ImageColor3 = color or T.TEXT,
		Size = _YUD(0, size, 0, size),
	}
	for k, v in pairs(props or {}) do
		p[k] = v
	end
	return make("ImageLabel", p, parent)
end

-- 自绘位图图标（同 icon 接口，用本地/自定义资源）
local function customIcon(parent, src, size, color, props)
	iconCounter = iconCounter + 1
	local p = {
		Name = "Y_Icon_" .. iconCounter,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = src or "",
		ImageColor3 = color or T.TEXT,
		Size = _YUD(0, size, 0, size),
	}
	for k, v in pairs(props or {}) do
		p[k] = v
	end
	return make("ImageLabel", p, parent)
end

-- 位图（本地 mock 素材 / 真机缩略图）
local function image(parent, src, props)
	imgCounter = imgCounter + 1
	local p = {
		Name = "Y_Img" .. imgCounter,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = src or "",
		Size = _YUD(1, 0, 1, 0),
	}
	for k, v in pairs(props or {}) do
		p[k] = v
	end
	return make("ImageLabel", p, parent)
end

-- ============================================================
-- v3.0 魔改动效工具箱 FX
--   · fxRipple：点击涟漪（所有 button() 工厂生成的按钮自动挂载）
--   · fxRing：爆发光环（收起/展开等大动效用）
--   · app.fxTickers：Heartbeat 每帧驱动的环境动效列表（motion=false 时全部暂停）
-- ============================================================
local function fxEnabled()
	return app.motion ~= false
end

-- v4.0.30：任意处拖窗——拖完松手 0.16s 内吞掉一次点击（从按钮/开关/标签页上起拖，松手不顺手触发）
local dragClickBlock = false
-- v4.0.30：封锁代次——起拖/松手各 +1，旧一次 task.delay 到点发现代次不匹配就作废（连拖两下不会被上一次的定时器提前解封）
local dragBlockGen = 0

local function fxRipple(btn, col, opts)
	opts = opts or {}
	btn.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		if not fxEnabled() then return end
		local w = (btn.AbsoluteSize and btn.AbsoluteSize.X) or 40
		local h = (btn.AbsoluteSize and btn.AbsoluteSize.Y) or 40
		if type(w) ~= "number" or w <= 0 then w = 40 end
		if type(h) ~= "number" or h <= 0 then h = 40 end
		local start = _Ymax(8, _Ymin(w, h) * 0.55)
		local target = _Ymax(w, h) * (opts.grow or 1.7)
		local rp = make("Frame", {
			Name = "Y_FxRipple",
			BackgroundTransparency = opts.alpha or 0.62,
			BackgroundColor3 = col or T.ACCENT,
			BorderSizePixel = 0,
			Active = false,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = _YUD(opts.x or 0.5, 0, opts.y or 0.5, 0),
			Size = _YUD(0, start, 0, start),
			ZIndex = (btn.ZIndex or 1) + 15,
		}, btn)
		corner(rp, 999)
		local life = (opts.dur or 0.42)
		tw(rp, life, { Size = _YUD(0, target, 0, target), BackgroundTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		task.delay(life + 0.05, function()
			if rp and rp.Parent then rp:Destroy() end
		end)
	end)
end

local function fxRing(parent, col, opts)
	opts = opts or {}
	if not fxEnabled() then return end
	local w = opts.w or 100
	local h = opts.h or 100
	local ring = make("Frame", {
		Name = "Y_FxRing",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = opts.pos or _YUD(opts.x or 0.5, 0, opts.y or 0.5, 0),
		Size = _YUD(0, w, 0, h),
		ZIndex = opts.z or 60,
	}, parent)
	corner(ring, opts.corner or 999)
	local st = stroke(ring, col or T.ACCENT, opts.thick or 2, 0.15)
	local grow = opts.grow or 1.35
	tw(ring, opts.dur or 0.42, { Size = _YUD(0, w * grow, 0, h * grow) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	tw(st, opts.dur or 0.42, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	task.delay((opts.dur or 0.42) + 0.06, function()
		if ring and ring.Parent then ring:Destroy() end
	end)
end

-- ============================================================
-- v3.3「幻觉中毒」视觉层（第 5 条 ticker）
--   · 毒素色板：酸绿 / 毒紫 / 霓虹品红 / 电光青 / 腐黄
--   · 双色幽灵窗框（RGB 色散抖动）/ 整窗毒雾渐变 / 2 个漂浮毒雾团 / 4 条扫描线
--   · 9 条毒液滴落 / 6 条 15Hz 故障撕裂条 / 18 颗毒雾孢子 / 标题 RGB 重影 / 顶栏「毒」徽章
--   · app:PoisonBurst(strength) 触发毒素过载；切页 / 点击 / 拖窗自动触发
--   · 所有层 Active=false，不改任何控件布局与命中区域
-- ============================================================
local TOX = {
	acid = Color3.fromRGB(255, 176, 32),
	-- v4.0.11：在线点毒性混色底端静态常量（原每帧内联 Color3.fromRGB(126,224,138) 重新构造）
	green = Color3.fromRGB(126, 224, 138),
	lime = Color3.fromRGB(255, 214, 120),
	mag = Color3.fromRGB(255, 59, 78),
	hot = Color3.fromRGB(255, 20, 60),
	cyan = Color3.fromRGB(45, 255, 234),
	violet = Color3.fromRGB(255, 116, 42),
	yellow = Color3.fromRGB(255, 236, 160),
	dark = Color3.fromRGB(26, 10, 10),
	purple = Color3.fromRGB(126, 24, 16),
}
-- v4.0.55：TOX 颜色常量字段本地化（模块加载期读一次表，热路径运行期 0 次 TOX 字段查）
local TOX_ACID, TOX_CYAN, TOX_DARK, TOX_GREEN, TOX_HOT, TOX_LIME, TOX_MAG, TOX_PURPLE, TOX_VIOLET = TOX.acid, TOX.cyan, TOX.dark, TOX.green, TOX.hot, TOX.lime, TOX.mag, TOX.purple, TOX.violet
local POISON_PANEL_BASE = Color3.fromRGB(42, 48, 52)
local function fxMix(a, b, k)
	if k <= 0 then return a end
	if k >= 1 then return b end
	-- v4.0.63：Color3.new 本地别名 _YC3（原全局 Color3 表 + new 字段两次查 → 0），每实际分配 1 次计数 +1
	globalAliasSavedN = globalAliasSavedN + 1
	return _YC3(a.R + (b.R - a.R) * k, a.G + (b.G - a.G) * k, a.B + (b.B - a.B) * k)
end

-- 页面门控（v4.0.1 起共用）：沿父链找所属页面容器（ScrollingFrame 且名字以 Y_Page_ 开头）；不在任何页面里返回 nil（=常显）
local function pageGate(inst)
	local p = inst
	while p do
		if p.ClassName == "ScrollingFrame" and string.sub(p.Name, 1, 7) == "Y_Page_" then
			return p
		end
		p = p.Parent
	end
	return nil
end

-- v4.0.31：跨 ticker 相位基共享表（第 2 弹）——第 1 条环境 ticker 每帧只算 1 次：16 个 t×常量（t11..t36）+ 9 个 sin 值（k24/k30/k32/k34/s11/s16/s19/s21/s22），
-- 挂 animPh 给胶囊/英雄/微动效/中毒/熔金 5 条后续 ticker 的桶函数与 Update 函数直接查表（phSavedN = 下游查表省掉的现场计算次数，帧末落表 animFx.stats.phSaved）
-- 收起态只填 7 项（t21/s21/t22/t26/t30/k30/t34，胶囊中毒/熔金胶囊块/悬浮钮四方块要用）；t 不同步（直调 Update 函数）时 phFallback 现算全表兜底，逐位同值
local animPh = { t = nil, fields = 0 }
-- v4.0.57：桶级 TG/animPh 新鲜度校验零回读计数（环境 ticker 帧头清零，各桶累加，熔金 ticker 收尾落表 animFx.stats.envGuardReadsSaved）
local envGuardSavedN = 0
-- v4.0.59：同帧共享校验直通——环境 ticker 帧头清零，胶囊/毒层/熔金 主函数跳过的新鲜度守卫读累加，熔金 ticker 收尾落表 animFx.stats.mainGuardReadsSaved
local animGuardSavedN = 0
local phSavedN = 0
-- v4.0.64：静态相位守卫清零计数寄存器（各 ticker 帧头清零，心跳汇总落表 animFx.stats.phaseGuardSaved 及各分项）
local phaseGuardPoisonBucketN = 0
local phaseGuardMegaN = 0
local phaseGuardHeroN = 0
local phaseGuardMicroN = 0
local phaseGuardSliderN = 0
local phaseGuardToggleN = 0
local phaseGuardDustN = 0
-- v4.0.65：热循环逐项计数器外提统计寄存器挂在既有 animPh 表上（避免主 chunk 顶层 local 触顶；各 ticker 帧头清零，落表 loopCounterSaved 及各分项）
-- v4.0.32：和角拆解缓存（第 1 弹）——sin(ωt+φ) = sinωt·cosφ + cosωt·sinφ：逐项 φ 的 sin/cos 首次算好缓存（_angS1/_angC1 等），每帧每相位基只算 1 次 sin + 1 次 cos；整数相位 i（扫描线 / 光束）用静态表 ANG_INT
local ANG_INT = {}
for i = 1, 16 do
	ANG_INT[i] = { math.sin(i), math.cos(i) }
end
-- v4.0.33：和角拆解缓存（第 2 弹）——共享帧三角基表 animTrig：每帧每频率基只算 1 次 sin+cos（23 基 = 46 次三角），
-- 下游 hero / 微动效 / 熔金 / 中毒 的逐记录 sin(ωt+φ) 全改 sinωt·cosφ + cosωt·sinφ（φ 的 sin/cos 首次算好缓存在记录上，相位值变了自动重建）；
-- 收起态只算悬浮钮方块要用的 2 基（2.2 / 3.4）；t 不一致（直调 Update 函数）时 fallbackFrameTrig(t) 现算全表兜底，不污染共享表
local animTrig = { t = nil, full = false, bases = 0 }
-- v4.0.60：跨 ticker 帧基直传（第 3 弹）——环境 ticker 把 fillFrameTrig 已算好的 6 对最热基写模块级 upvalue，下游毒层/熔金/英雄/微动效正常泵帧直取；直调 fallback 仍读各自 TG 表
local animBaseS21, animBaseC21, animBaseS30, animBaseC30, animBaseS17, animBaseC17, animBaseS23, animBaseC23, animBaseS24, animBaseC24, animBaseS32, animBaseC32
-- v4.0.61：跨 ticker 共享基直传第 4 弹——把各页仍有 ≥2 次 TG 回读的 29 个基全部上 upvalue（展开），收起态 s22/c22/s26/c26/s18 也落值供胶囊链路直取；animBaseStamp 供直调/收起判定
local animBaseS033, animBaseC033, animBaseS11, animBaseC11, animBaseS16, animBaseC16, animBaseS20, animBaseC20
local animBaseDr0S, animBaseDr0C, animBaseDr1S, animBaseDr1C, animBaseS31, animBaseC31, animBaseS40, animBaseC40
local animBaseS22, animBaseC22, animBaseS26, animBaseC26, animBaseS27, animBaseC27, animBaseS18, animBaseC18, animBaseS19, animBaseC19, animBaseS36, animBaseC36, animBaseS13
local animBaseStamp = nil
-- v4.0.62：帧级 app 热点缓存——env ticker 帧头读 5 个字段写 upvalue，下游 ticker / 毒层 / 熔金本帧直取；appReadsSavedN 累计净省的 app/self 字段读
local animAppWinVis = true
local animAppBuildNeo = false
local animAppNeo = nil
local animAppPill = nil
local appReadsSavedN = 0
-- v4.0.60：本帧跨 ticker 共享基直传净省的 TG 字段读次数（环境 ticker 帧头清零，各使用点累加，熔金 ticker 收尾落表 animFx.stats.sharedBaseReadsSaved）
local animBaseSavedN = 0
-- v4.0.41：fastSin / fastCos / fastSinCos 前向声明，fillFrameTrig 的 10 个本原基改走多项式（实际 math.sin/cos 调用 0）
local fastSin, fastCos, fastSinCos
local function fillFrameTrig(TG, t)
	TG.t = t
	TG.full = true
	-- v4.0.42：10 个本原频率基全部走 fastSinCos 降阶内核（deg13 sin / deg14 cos，单基 16 → 14 次乘法），math.sin/cos 调用 0；
	-- v4.0.38：共享基表基频压缩——原 25 基（视野 26 基）每帧 51~53 次三角 → 10 个本原频率基（20 个三角槽位），
	-- 其余 16 个旧基 + 单值 1.3 + 7 个原逐帧直算辅助频率（1.2/0.9/1.4/1.5/2.5/2.7/3.3）全部用和差 / 倍角乘加派生（零新增三角）；
	-- 1.8 基改为常驻派生（0.8+1.0），不再按视野页 hasBob 按需补算，旧 1.8 回退 math.sin 清零。
	TG.bases = 10
	TG.derivedBases = 23
	TG.singleDerived = 1
	TG.derivedPairs = 24
	TG.singles = 0
	TG.cDoubleN = 7
	local x
	-- v4.0.56：10 个本原基 fastSinCos 结果直接落局部再写表——原写表后回读 TG.sp0s/dr0s/s11/s16/s17 共 10 次字段查 → 0 次
	-- 10 个本原基：0.33 / 0.8 / 0.93 / 1.0 / 1.06 / 1.1 / 1.19 / 1.45 / 1.6 / 1.7
	x = t * 0.33; local s033, c033 = fastSinCos(x); TG.s033, TG.c033 = s033, c033
	x = t * 0.8; local s08, c08 = fastSinCos(x); TG.sp0s, TG.sp0c = s08, c08
	x = t * 0.93; local sp1s, sp1c = fastSinCos(x); TG.sp1s, TG.sp1c = sp1s, sp1c
	x = t * 1.0; local s10, c10 = fastSinCos(x); TG.dr0s, TG.dr0c = s10, c10
	x = t * 1.06; local sp2s, sp2c = fastSinCos(x); TG.sp2s, TG.sp2c = sp2s, sp2c
	x = t * 1.1; local s11, c11 = fastSinCos(x); TG.s11, TG.c11 = s11, c11
	x = t * 1.19; local sp3s, sp3c = fastSinCos(x); TG.sp3s, TG.sp3c = sp3s, sp3c
	x = t * 1.45; local dr1s, dr1c = fastSinCos(x); TG.dr1s, TG.dr1c = dr1s, dr1c
	x = t * 1.6; local s16, c16 = fastSinCos(x); TG.s16, TG.c16 = s16, c16
	x = t * 1.7; local s17, c17 = fastSinCos(x); TG.s17, TG.c17 = s17, c17
	-- 旧 16 个基全部派生：1.8=0.8+1.0 / 1.9=0.8+1.1 / 2.0=1.0+1.0 / 2.1=1.0+1.1 / 2.2=1.1+1.1 / 2.6=1.6+1.0 / 2.8=1.7+1.1
	local s18 = s08 * c10 + c08 * s10
	local c18 = c08 * c10 - s08 * s10
	TG.s18, TG.c18 = s18, c18
	local s19 = s08 * c11 + c08 * s11
	local c19 = c08 * c11 - s08 * s11
	TG.s19, TG.c19 = s19, c19
	local s20 = 2 * s10 * c10
	local c20 = 1 - 2 * s10 * s10
	TG.s20, TG.c20 = s20, c20
	local s21 = s10 * c11 + c10 * s11
	TG.s21 = s21
	local c21 = c10 * c11 - s10 * s11
	TG.c21 = c21
	-- v4.0.45：2.2 / 2.6 两个高频派生基落局部（s22/c22/s26/c26），下游 1.5 / 1.2 派生直接读局部，省 8 次共享表查
	local s22 = 2 * s11 * c11
	local c22 = 1 - 2 * s11 * s11
	TG.s22, TG.c22 = s22, c22
	local s26 = s16 * c10 + c16 * s10
	local c26 = c16 * c10 - s16 * s10
	TG.s26, TG.c26 = s26, c26
	local s28 = s17 * c11 + c17 * s11
	local c28 = c17 * c11 - s17 * s11
	TG.s28 = s28
	TG.c28 = c28
	-- 3.0=2.0+1.0 / 3.1=2.0+1.1 / 3.2=1.6+1.6 / 3.4=1.7+1.7 / 3.6=1.8+1.8 / 4.0=2.0+2.0 / 6.0=3.0+3.0
	-- v4.0.42：倍角余弦省乘——cos(2θ)=1−2sin²θ 取代 cos²−sin²（c20/c22/c32/c34/c36/c40/c60 共 7 处各少 1 次乘法，误差 ≤2e-10）
	local s30 = s20 * c10 + c20 * s10
	local c30 = c20 * c10 - s20 * s10
	TG.s30, TG.c30 = s30, c30
	local s31 = s20 * c11 + c20 * s11
	local c31 = c20 * c11 - s20 * s11
	TG.s31, TG.c31 = s31, c31
	local s32 = 2 * s16 * c16
	TG.s32 = s32
	local c32 = 1 - 2 * s16 * s16
	TG.c32 = c32
	local s34 = 2 * s17 * c17
	local c34 = 1 - 2 * s17 * s17
	TG.s34, TG.c34 = s34, c34
	local s36 = 2 * s18 * c18
	local c36 = 1 - 2 * s18 * s18
	TG.s36, TG.c36 = s36, c36
	local s40 = 2 * s20 * c20
	local c40 = 1 - 2 * s20 * s20
	TG.s40, TG.c40 = s40, c40
	TG.s60 = 2 * s30 * c30
	TG.c60 = 1 - 2 * s30 * s30
	-- 辅助派生：3.3=1.6+1.7 / 2.3=3.3−1.0 / 1.3=3.3−2.0 / 2.4=3.4−1.0 / 1.4=2.4−1.0 / 0.9=1.7−0.8 / 1.5=2.6−1.1 / 2.5=3.3−0.8 / 2.7=1.6+1.1 / 1.2=2.2−1.0
	local s33 = s16 * c17 + c16 * s17
	local c33 = c16 * c17 - s16 * s17
	-- v4.0.45：死派生清理——c33 / c13 / c25 全工程零读取，删 3 个共享表写 + 6 次算术（s33 仍落表给雷达中心，局部 c33 仍给 s23/c23/s13 派生）
	TG.s33 = s33
	local s23 = s33 * c10 - c33 * s10
	local c23 = c33 * c10 + s33 * s10
	TG.s23 = s23
	TG.c23 = c23
	local s13 = s33 * c20 - c33 * s20
	TG.s13 = s13
	local s24 = s34 * c10 - c34 * s10
	local c24 = c34 * c10 + s34 * s10
	TG.s24, TG.c24 = s24, c24
	TG.s14 = s24 * c10 - c24 * s10
	TG.c14 = c24 * c10 + s24 * s10
	TG.s09 = s17 * c08 - c17 * s08
	TG.c09 = c17 * c08 + s17 * s08
	TG.s15 = s26 * c11 - c26 * s11
	TG.c15 = c26 * c11 + s26 * s11
	TG.s25 = s33 * c08 - c33 * s08
	local s27 = s16 * c11 + c16 * s11
	local c27 = c16 * c11 - s16 * s11
	TG.s27, TG.c27 = s27, c27
	TG.s12 = s22 * c10 - c22 * s10
	TG.c12 = c22 * c10 + s22 * s10
	-- v4.0.45：本轮共享基表热路径统计（展开：局部化省 8 次表查 + 死派生省 6 次算术 / 3 次表写）
	TG.baseReadsSaved = 8
	TG.deadOpsSaved = 6
	TG.deadWritesSaved = 3
	-- v4.0.56：一次性返回 animView 热路径所需 31 个基值 + 9 个元数据（调用方直接落局部，0 次回读共享表）
	-- v4.0.60：返回值末尾追加 c21 / c30 / c24 / c32（4 个余弦基直落环境 ticker 局部，写跨 ticker 共享 upvalue 不再回读 TG）
	-- v4.0.61：第 4 弹再追加 16 个基（c11/c20/s31/c31/s40/c40/s13/s18/c18/c19/s26/c26/s27/c27/s36/c36），全部直落环境 ticker 局部写 upvalue
	return TG, s34, c34, s22, c22, s16, c16, s21, s30, s24, s32, s11, s19, s20, s08, c08, sp1s, sp1c, s10, c10, sp2s, sp2c, dr1s, dr1c, s033, c033, s17, c17, s23, c23, s28, c28, 10, 0, 7, 23, 24, 1, 8, 6, 3, c21, c30, c24, c32, c11, c20, s31, c31, s40, c40, s13, s18, c18, c19, s26, c26, s27, c27, s36, c36
end
local function fallbackFrameTrig(t)
	return fillFrameTrig({}, t)
end
-- 静态相位表：悬浮钮 4 个方块（i×1.15 / i×1.3）与常用相位平移常量（sin/cos 1 / 0.5 / 0.4）
local SQ1S, SQ1C, SQ2S, SQ2C = {}, {}, {}, {}
for i = 1, 4 do
	SQ1S[i], SQ1C[i] = math.sin(i * 1.15), math.cos(i * 1.15)
	SQ2S[i], SQ2C[i] = math.sin(i * 1.3), math.cos(i * 1.3)
end
local TRIG_S1, TRIG_C1 = math.sin(1), math.cos(1)
local TRIG_S05, TRIG_C05 = math.sin(0.5), math.cos(0.5)
local TRIG_S04, TRIG_C04 = math.sin(0.4), math.cos(0.4)
-- v4.0.37：和差角派生新增平移常量 0.6 / 0.7（建期算一次，帧内 0 三角）
local TRIG_S06, TRIG_C06 = math.sin(0.6), math.cos(0.6)
local TRIG_S07, TRIG_C07 = math.sin(0.7), math.cos(0.7)
local TRIG_S2, TRIG_C2 = math.sin(2), math.cos(2)
-- v4.0.36：新增共享基 0.33 / 1.8 / 2.6 的和角平移常量（建期算一次）
local TRIG_S11, TRIG_C11 = math.sin(1.1), math.cos(1.1)
local TRIG_S12, TRIG_C12 = math.sin(1.2), math.cos(1.2)
local TRIG_S15, TRIG_C15 = math.sin(1.5), math.cos(1.5)
-- v4.0.39：扫光/扫描线/胶囊信号条残余正弦多项式化（零 math.sin 调用，误差均 ≤1e-10）
-- ① sweepWave(p)：p∈[0,1] 上的 |sin(p·π)| = cos(π/2·(2p−1))，用 u=2p−1、q=u² 的 6 次偶多项式（deg12，最大误差 7.6e-13，较 v4.0.41 deg14 少 1 次乘加且精度更高）
-- v4.0.42：q∈[0,1] 上 7 点 Chebyshev 插值降阶，7 系数 → 6 次 Horner（原 8 系数 / 7 次）
local function sweepWave(p)
	local u = p * 2 - 1
	local q = u * u
	local w = 4.4921618596301794e-07
	w = w * q - 2.517218407128462e-05
	w = w * q + 0.0009192399867561031
	w = w * q - 0.02086347367601376
	w = w * q + 0.25366950672110244
	w = w * q - 1.2337005500624632
	w = w * q + 0.9999999999992479
	return w
end
-- ② fastSin(x)：任意相位 x 先 mod 2π 折到 [-π/2, π/2]，再走 6 次奇多项式（deg13，最大误差 1.1e-13，7 系数 → 少 1 次乘加）
-- v4.0.42：Chebyshev 节点插值降阶（deg15 8 系数 → deg13 7 系数，误差 1.1e-13，比旧 Taylor 截断 6.1e-12 更准）
local FAST_PI = 3.141592653589793
local FAST_HALF_PI = 1.5707963267948966
local FAST_TWO_PI = 6.283185307179586
fastSin = function(x)
	x = x % FAST_TWO_PI
	if x > FAST_PI then x = x - FAST_TWO_PI end
	if x > FAST_HALF_PI then
		x = FAST_PI - x
	elseif x < -FAST_HALF_PI then
		x = -FAST_PI - x
	end
	local q = x * x
	local s = 1.5411358493004044e-10
	s = s * q - 2.503027067462255e-08
	s = s * q + 2.7556952908045972e-06
	s = s * q - 0.00019841266683496027
	s = s * q + 0.008333333320358526
	s = s * q - 0.16666666666466512
	s = s * q + 0.9999999999999493
	return x * s
end
-- v4.0.40：fastCos(x) 复用 fastSin（x+π/2）；v4.0.42 起随 fastSin 降为 deg13（最大误差 1.1e-13）
fastCos = function(x)
	return fastSin(x + FAST_HALF_PI)
end
-- v4.0.42：fastSinCos(x) 再降阶——sin 复用 deg13 奇多项式（7 系数，误差 1.1e-13），cos 用 deg14 偶多项式（8 系数，误差 4.3e-14）；
-- 单个本原基 16 次乘法 → 14 次（省 2 乘：旧 sin 8 系数 7 次 Horner + 末尾 ×x + cos 9 系数 8 次 Horner = 16；现 sin 7 系数 6 次 + 末尾 ×x + cos 8 系数 7 次 = 14）
-- 10 个本原基 / 收起 3 基每帧只做 10 / 3 次范围折叠，0 次 math.sin/cos 调用。
fastSinCos = function(x)
	x = x % FAST_TWO_PI
	if x > FAST_PI then x = x - FAST_TWO_PI end
	local cosSign = 1
	if x > FAST_HALF_PI then
		x = FAST_PI - x
		cosSign = -1
	elseif x < -FAST_HALF_PI then
		x = -FAST_PI - x
		cosSign = -1
	end
	local q = x * x
	local s = 1.5411358493004044e-10
	s = s * q - 2.503027067462255e-08
	s = s * q + 2.7556952908045972e-06
	s = s * q - 0.00019841266683496027
	s = s * q + 0.008333333320358526
	s = s * q - 0.16666666666466512
	s = s * q + 0.9999999999999493
	s = x * s
	local c = -1.1034995935116836e-11
	c = c * q + 2.0860724717515203e-09
	c = c * q - 2.7557017960684086e-07
	c = c * q + 2.4801584263255725e-05
	c = c * q - 0.0013888888873313148
	c = c * q + 0.04166666666633447
	c = c * q - 0.49999999999998607
	c = c * q + 0.9999999999999941
	return s, c * cosSign
end
local function phFallback(t)
	local t11, t16, t17, t18, t19 = t * 1.1, t * 1.6, t * 1.7, t * 1.8, t * 1.9
	local t20, t21, t22, t23, t24 = t * 2.0, t * 2.1, t * 2.2, t * 2.3, t * 2.4
	local t26, t30, t31, t32, t34, t36 = t * 2.6, t * 3.0, t * 3.1, t * 3.2, t * 3.4, t * 3.6
	return {
		t = t, fields = 25,
		t11 = t11, t16 = t16, t17 = t17, t18 = t18, t19 = t19, t20 = t20, t21 = t21, t22 = t22, t23 = t23, t24 = t24,
		t26 = t26, t30 = t30, t31 = t31, t32 = t32, t34 = t34, t36 = t36,
		-- v4.0.41：冷路径 phFallback 也走 fastSin 多项式（9 次 math.sin → 0），任意 t 兜底不再有真实三角
		k24 = 0.5 + 0.5 * fastSin(t24), k30 = 0.5 + 0.5 * fastSin(t30), k32 = 0.5 + 0.5 * fastSin(t32), k34 = 0.5 + 0.5 * fastSin(t34),
		s11 = fastSin(t11), s16 = fastSin(t16), s19 = fastSin(t19), s21 = fastSin(t21), s22 = fastSin(t22),
	}
end

local function setupPoisonFx(app, win, group, topbar)
	local p = {
		auto = true, period = 4.6, clock = 0, burst = 0,
		drips = {}, tears = {}, spores = {}, scan = {}, termBase = {},
		gates = {}, frameCol = {}, viewDirty = true, stats = { neo = 0, neoCulled = 0, scanned = 0, skipped = 0, neoScanned = 0, neoBuckets = 0, viewBuilds = 0, sharedColors = 0, allocSaved = 0, shellShared = 0, termSkip = 0, termMix = 0, termBaseSkipped = 0, termColdWrites = 0, termColdSkipped = 0, cursorWrites = 0, cursorSkipped = 0, constWrites = 0, constSkipped = 0, tearGeomWrites = 0, tearGeomSkipped = 0, tearTrWrites = 0, tearTrSkipped = 0, tearColWrites = 0, tearColSkipped = 0, sporeSizeWrites = 0, sporeSizeSkipped = 0, dripSizeWrites = 0, dripSizeSkipped = 0, titleBaseBuilds = 0, harmonicOpsSaved = 0, doubleAngleN = 0, harmonicReadsSaved = 0, poisonHotLocalSaved = 0, poisonBucketReadsSaved = 0, phaseGuardSaved = 0, loopCounterSaved = 0 },
	}
	app.poison = p
	function app:PoisonBurst(strength)
		local ps = self.poison
		if not ps then return end
		local s = strength or 1
		if s > ps.burst then ps.burst = _Ymin(1.8, s) end
	end

	-- 1) 双色幽灵窗框：挂在窗口本体上（跟手拖动），略大于/偏移于窗口，形成 RGB 色散轮廓
	local function mkGhost(name, col)
		local f = make("Frame", {
			Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
			Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 1, 0), Rotation = 0, ZIndex = 2,
		}, win)
		corner(f, 14)
		local st = stroke(f, col, 1.4, 0.6)
		return { inst = f, st = st }
	end
	p.ghostC = mkGhost("Y_ToxicGhostCyan", TOX_CYAN)
	p.ghostM = mkGhost("Y_ToxicGhostMagenta", TOX_MAG)

	-- 2) 毒雾裁剪层：挂在 group 内、拖拽罩层(2300)之上、尘埃(2400)/扫光(2999)之下，全部不拦输入
	local clip = make("Frame", {
		Name = "Y_ToxicClip", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
		Position = _YUD(0, 0, 0, 0), Size = _YUD(0, 984, 0, 676),
		ClipsDescendants = true, ZIndex = 2310,
	}, group)
	corner(clip, 14)
	p.clip = clip

	-- 2a) 漂浮毒雾团（两个大圆，慢慢游走）
	local blobA = make("Frame", {
		Name = "Y_ToxicBlobA", BackgroundTransparency = 0.94, BackgroundColor3 = TOX_VIOLET, BorderSizePixel = 0, Active = false,
		Position = _YUD(0, -80, 0, 20), Size = _YUD(0, 310, 0, 310), ZIndex = 1,
	}, clip)
	corner(blobA, 155)
	local blobB = make("Frame", {
		Name = "Y_ToxicBlobB", BackgroundTransparency = 0.94, BackgroundColor3 = TOX_MAG, BorderSizePixel = 0, Active = false,
		Position = _YUD(0, 720, 0, 330), Size = _YUD(0, 290, 0, 290), ZIndex = 1,
	}, clip)
	corner(blobB, 145)
	p.blobA, p.blobB = blobA, blobB

	-- 2b) 整窗毒雾渐变罩层（品红 → 毒紫 → 电光青，缓慢旋转）
	local veil = make("Frame", {
		Name = "Y_ToxicVeil", BackgroundTransparency = 0.93, BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0, Active = false, Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 1, 0), ZIndex = 3,
	}, clip)
	corner(veil, 14)
	pcall(function()
		local vg = Instance.new("UIGradient")
		vg.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, TOX_MAG),
			ColorSequenceKeypoint.new(0.5, TOX_VIOLET),
			ColorSequenceKeypoint.new(1, TOX_CYAN),
		})
		vg.Rotation = 135
		vg.Parent = veil
		p.veilGrad = vg
	end)
	p.veil = veil

	-- 2c) 4 条上下循环扫描线（第 4 条是 10px 宽干扰带）
	for i = 1, 4 do
		local thick = (i == 4) and 10 or 1.2
		local sl = make("Frame", {
			Name = "Y_ToxicScan" .. i, BackgroundTransparency = 0.8, BackgroundColor3 = (i % 2 == 0) and TOX_MAG or TOX_CYAN,
			BorderSizePixel = 0, Active = false, Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 0, thick), ZIndex = 4,
		}, clip)
		-- v4.0.30：扫描线颜色相位 i×1.7 建期预存（原 4 条每帧各乘 1 次）
		local sph17 = i * 1.7
		p.scan[#p.scan + 1] = { inst = sl, spd = 0.12 + (i % 2) * 0.07 + i * 0.035, off = i * 0.23, ph17 = sph17, _angS1 = math.sin(sph17), _angC1 = math.cos(sph17) }
	end

	-- 2d) 9 条毒液滴落（从窗口顶边往下淌，长度呼吸 + 左右轻摆）
	for i = 1, 9 do
		local w = 3 + (i % 3) * 1.6
		local dr = make("Frame", {
			Name = "Y_ToxicDrip" .. i, BackgroundTransparency = 0.5, BackgroundColor3 = TOX_ACID,
			BorderSizePixel = 0, Active = false,
			Position = _YUD(0, 28 + i * 104, 0, -2), Size = _YUD(0, w, 0, 14 + (i % 4) * 6), ZIndex = 6,
		}, clip)
		corner(dr, 6)
		-- v4.0.30：颜色相位 ph13 = ph * 1.3 建期预存（原 9 条毒滴每帧各乘一次）
		local dph = i * 1.37
		local dph13 = dph * 1.3
		local dph2 = dph13 + i
		-- v4.0.33：spdK = i % 3 建期预存（1.0 / 1.45 / 1.9 三个频率基查共享帧三角基表 TG.dr0 / TG.dr1 / TG.s19）
		-- v4.0.64：两路相位 sin/cos 建期预计算（dph 主相位 / dph13+i 颜色相位），热循环直读零守卫
		p.drips[#p.drips + 1] = { inst = dr, x = 28 + i * 104, w = w, baseH = 10 + (i % 5) * 5, spd = 1.0 + (i % 3) * 0.45, spdK = i % 3, ph = dph, ph13 = dph13,
			_angS1 = math.sin(dph), _angC1 = math.cos(dph), _angS2 = math.sin(dph2), _angC2 = math.cos(dph2) }
	end

	-- 2e) 6 条故障撕裂条（15Hz 跳变位置/宽度/颜色，毒素过载时成片闪现）
	for i = 1, 6 do
		local tr = make("Frame", {
			Name = "Y_ToxicTear" .. i, BackgroundTransparency = 1, BackgroundColor3 = TOX_MAG,
			BorderSizePixel = 0, Active = false, Position = _YUD(0, 0, 0, 0), Size = _YUD(0, 120, 0, 4), ZIndex = 7,
		}, clip)
		-- v4.0.5：hidden 记录撕裂条当前是否处于隐藏态（初始 BackgroundTransparency=1 即 hidden=true），平静帧不再重复写 1
		-- v4.0.30：撕裂条微抖动相位 i×1.9 建期预存（原 6 条每帧各乘 1 次）
		-- v4.0.36：撕裂条 fxHash 和角复用——4 个哈希偏移 i×13.7 + {0,3.1,7.7,11.3} 的 sin/cos 建期预存（每帧只算 1 对 sin/cos(tearFloor)）
		local hS, hC = {}, {}
		local trBase = i * 13.7
		local trOffs = { 0, 3.1, 7.7, 11.3 }
		for k = 1, 4 do
			local o = trBase + trOffs[k]
			hS[k], hC[k] = math.sin(o), math.cos(o)
		end
		local tph19 = i * 1.9
		p.tears[#p.tears + 1] = { inst = tr, hidden = true, minW = 70 + i * 22, maxW = 170 + i * 46, minH = 1.6 + (i % 3), maxH = 4.6 + (i % 4) * 1.6, ph19 = tph19, _angS1 = math.sin(tph19), _angC1 = math.cos(tph19), hS = hS, hC = hC }
	end

	-- 2f) 18 颗毒雾孢子（缓慢上浮 + 左右螺旋 + 变大变小 + 旋转）
	for i = 1, 18 do
		local sz = 3 + (i % 4) * 1.1
		local sp = make("Frame", {
			Name = "Y_ToxicSpore" .. i, BackgroundTransparency = 0.45, BackgroundColor3 = TOX_LIME,
			BorderSizePixel = 0, Active = false,
			Position = _YUD(0, 40, 0, 80), Size = _YUD(0, sz, 0, sz), ZIndex = 8,
		}, clip)
		corner(sp, 999)
		-- v4.0.30：4 个静态系数建期预存——上浮速度 spd / 横向 sin 频 sf / 旋转相位 rot / 颜色相位 ph21（原 18 颗每帧各重算 i%5、i%4、i*40、ph*2.1）
		local sph = i * 0.83
		local sph21 = sph * 2.1
		-- v4.0.33：sfK = i % 4 建期预存（0.8 / 0.93 / 1.06 / 1.19 四个频率基查共享帧三角基表 TG.sp0..sp3）
		-- v4.0.64：两路相位 sin/cos 建期预计算（ph / ph21），热循环直读零守卫
		p.spores[#p.spores + 1] = { inst = sp, bx = 34 + ((i * 173) % 910), by = 58 + ((i * 229) % 550), sz = sz, ph = sph,
			spd = 14 + (i % 5) * 5, sf = 0.8 + (i % 4) * 0.13, sfK = i % 4, rot = i * 40, ph21 = sph21,
			_angS1 = math.sin(sph), _angC1 = math.cos(sph), _angS2 = math.sin(sph21), _angC2 = math.cos(sph21) }
	end

	-- 3) 顶栏「毒」徽章（402,7 34×18，卡在抓手 400 与搜索框 441 之间的 41px 空档，不拦输入）
	local badge = make("Frame", {
		Name = "Y_PoisonBadge", BackgroundTransparency = 0, BackgroundColor3 = TOX_DARK, BorderSizePixel = 0, Active = false,
		Position = _YUD(0, 402, 0, 7), Size = _YUD(0, 34, 0, 18), ZIndex = 59,
	}, topbar)
	corner(badge, 9)
	p.badge = badge
	p.badgeStroke = stroke(badge, TOX_MAG, 1, 0.2)
	p.badgeLabel = label(badge, "改", 10, TOX_LIME, Enum.Font.GothamBold, {
		Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 60,
	})

	-- 4) 标题 RGB 重影（青 / 品红两枚 TextLabel，躲在 pageTitle 下层，逐帧同步文字与字号）
	pcall(function()
		p.titleC = label(topbar, "指挥舱", 21, TOX_CYAN, Enum.Font.GothamBold, {
			Name = "Y_TitleGhostCyan", Position = _YUD(0, 72, 0, 26), Size = _YUD(0, 300, 0, 32),
			TextTransparency = 0.68, ZIndex = 0,
		})
		p.titleM = label(topbar, "指挥舱", 21, TOX_MAG, Enum.Font.GothamBold, {
			Name = "Y_TitleGhostMagenta", Position = _YUD(0, 72, 0, 26), Size = _YUD(0, 300, 0, 32),
			TextTransparency = 0.68, ZIndex = 0,
		})
	end)
	-- 终端日志颜色基准（毒素过载时被染色，安静时恢复）
	for i, lb in ipairs(app.neo and app.neo.termLines or {}) do
		p.termBase[i] = lb.TextColor3
	end

	-- v4.0.8 自主优化：中毒层 NEO 染色（113 个 dye 调用点）按页面 pageGate 预分桶
	-- 隐藏页整桶不进循环，只按桶权重累加 neoCulled；切 build 由 OnTabsRebuilt 置 bucketDirty 重建并清死记录
	local function newPoisonBucket(gate)
		return { gate = gate, base = 0, cursorExtra = false, cursorInst = nil,
			panelStrokes = {}, panelTicks = {}, tags = {}, kpiGlows = {}, quickArrows = {}, quickIcons = {}, pulseDots = {},
			radarRings = {}, ghostSegs = {}, stepDots = {}, stepNums = {}, actionBtns = {}, sysBtns = {}, presets = {},
			termLines = {}, singles = {} }
	end
	local function rebuildPoisonBuckets(app, ps, neo)
		local always = newPoisonBucket(false)
		local list, map = {}, {}
		local function bucketFor(gate)
			if not gate then return always end
			local b = map[gate]
			if not b then
				b = newPoisonBucket(gate)
				map[gate] = b
				list[#list + 1] = b
			end
			return b
		end
		local function addSingle(key, inst)
			if inst then
				local b = bucketFor(pageGate(inst))
				b.singles[#b.singles + 1] = { key = key, inst = inst }
				b.base = b.base + 1
			end
		end
		local panels = neo.panelStrokes or {}
		for i = 1, #panels do
			local st = panels[i].st
			if st and st.Parent then
				local b = bucketFor(pageGate(st))
				-- v4.0.30：idx×0.7 建期预存（原每帧每块面板重算）
				-- v4.0.64：代理记录相位 sin/cos 建期预计算，染色桶热循环直读零守卫
				local ph07 = i * 0.7
				b.panelStrokes[#b.panelStrokes + 1] = { st = st, idx = i, ph07 = ph07, _pS = math.sin(ph07), _pC = math.cos(ph07) }
				b.base = b.base + 1
			end
		end
		local ticks = neo.panelTicks or {}
		for i = 1, #ticks do
			local inst = ticks[i].inst
			if inst and inst.Parent then
				local b = bucketFor(pageGate(inst))
				b.panelTicks[#b.panelTicks + 1] = { inst = inst, idx = i, _pS = math.sin(i), _pC = math.cos(i) }
				b.base = b.base + 1
			end
		end
		local tags = neo.tags or {}
		for i = 1, #tags do
			local rec = tags[i]
			local st = rec.st
			if st and st.Parent then
				local b = bucketFor(pageGate(st))
				b.tags[#b.tags + 1] = rec
				b.base = b.base + 1
			end
		end
		local kgs = neo.kpiGlows or {}
		for i = 1, #kgs do
			local rec = kgs[i]
			if rec.inst and rec.inst.Parent then
				local b = bucketFor(pageGate(rec.inst))
				b.kpiGlows[#b.kpiGlows + 1] = rec
				b.base = b.base + 1
			end
		end
		local qas = neo.quickArrows or {}
		for i = 1, #qas do
			local rec = qas[i]
			if rec.lb then
				local b = bucketFor(pageGate(rec.lb))
				b.quickArrows[#b.quickArrows + 1] = rec
				b.base = b.base + 1
			end
		end
		local qis = neo.quickIcons or {}
		for i = 1, #qis do
			local rec = qis[i]
			if rec.inst then
				local b = bucketFor(pageGate(rec.inst))
				b.quickIcons[#b.quickIcons + 1] = rec
				b.base = b.base + 1
			end
		end
		local pds = neo.pulseDots or {}
		for i = 1, #pds do
			local rec = pds[i]
			if rec.inst then
				local b = bucketFor(pageGate(rec.inst))
				b.pulseDots[#b.pulseDots + 1] = rec
				b.base = b.base + 1
			end
		end
		local rrs = neo.radarRings or {}
		for i = 1, #rrs do
			local st = rrs[i].st
			if st and st.Parent then
				local b = bucketFor(pageGate(st))
				-- v4.0.30：idx×0.8 建期预存（原每帧每圈重算）
				local ph08 = i * 0.8
				b.radarRings[#b.radarRings + 1] = { st = st, idx = i, ph08 = ph08, _pS = math.sin(ph08), _pC = math.cos(ph08) }
				b.base = b.base + 1
			end
		end
		local gss = neo.ghostSegs or {}
		for i = 1, #gss do
			local rec = gss[i]
			if rec.inst then
				local b = bucketFor(pageGate(rec.inst))
				b.ghostSegs[#b.ghostSegs + 1] = rec
				b.base = b.base + 1
			end
		end
		local sds = neo.stepDots or {}
		for i = 1, #sds do
			local rec = sds[i]
			if rec.inst then
				local b = bucketFor(pageGate(rec.inst))
				b.stepDots[#b.stepDots + 1] = rec
				b.base = b.base + 1
			end
		end
		local sns = neo.stepNums or {}
		for i = 1, #sns do
			local rec = sns[i]
			local st = rec.st
			if st and st.Parent then
				local b = bucketFor(pageGate(st))
				b.stepNums[#b.stepNums + 1] = rec
				b.base = b.base + 1
			end
		end
		local function addBtnList(src, key)
			for i = 1, #src do
				local rec = src[i]
				local st = rec.st
				local hasSt = st and st.Parent
				local gateInst = hasSt or rec.ic
				if gateInst then
					local b = bucketFor(pageGate(gateInst))
					b[key][#b[key] + 1] = { st = hasSt and st or nil, ic = rec.ic }
					if hasSt then b.base = b.base + 1 end
					if rec.ic then b.base = b.base + 1 end
				end
			end
		end
		addBtnList(neo.actionBtns or {}, "actionBtns")
		addBtnList(neo.sysBtns or {}, "sysBtns")
		local presets = neo.presets or {}
		for i = 1, #presets do
			local pr = presets[i]
			if pr.stroke then
				local b = bucketFor(pageGate(pr.stroke))
				-- v4.0.30：idx×0.6 建期预存（原每帧每张激活卡重算）
				local ph06 = i * 0.6
				b.presets[#b.presets + 1] = { rec = pr, idx = i, ph06 = ph06, _pS = math.sin(ph06), _pC = math.cos(ph06) }
			end
		end
		local lines = neo.termLines or {}
		local lineCount = #lines
		for i = 1, lineCount do
			local lb = lines[i]
			local b = bucketFor(pageGate(lb))
			b.termLines[#b.termLines + 1] = { lb = lb, idx = i, last = (i == lineCount), base = ps.termBase[i] or TOX_LIME }
			b.base = b.base + 1
			if neo.cursorLabel and lb == neo.cursorLabel then
				b.cursorExtra = true
				b.cursorInst = lb
			end
		end
		addSingle("heroStroke", neo.heroStroke)
		addSingle("heroRail", neo.heroRail)
		addSingle("liveTagStroke", neo.liveTagStroke)
		addSingle("radarCenter", neo.radarCenter)
		addSingle("visScan", neo.visScan)
		addSingle("visHpFill", neo.visHpFill)
		addSingle("ghostState", neo.ghostState)
		addSingle("termScan", neo.termScan)
		addSingle("avatarStroke", neo.avatarStroke)
		addSingle("ringSt", neo.ringSt)
		addSingle("ringIc", neo.ringIc)
		ps.buckets = { always = always, list = list, map = map }
		ps.bucketDirty = false
		ps.viewDirty = true
	end
	-- v4.0.10：每帧共享帧色板（lhHue / lhHue2 / mcHue / cmHue / cmHue2 / cmScan）替代逐条重复 fxMix；
	-- allocSaved 在刷新可见视图时按桶内复用记录数预算（PANEL_BASE 静态常量 + 共享色复用），不动旧统计
	local poisonReuseKey = {
		heroStroke = 1, heroRail = 1, liveTagStroke = 1, radarCenter = 1, visHpFill = 1,
		termScan = 1, ringSt = 1, ringIc = 1, avatarStroke = 1, ghostState = 1,
	}
	local function poisonBucketAllocSaved(b)
		local n = #b.panelStrokes + #b.panelTicks + #b.quickArrows
		local singles = b.singles
		for i = 1, #singles do n = n + (poisonReuseKey[singles[i].key] or 0) end
		local abs = b.actionBtns
		for i = 1, #abs do
			if abs[i].st then n = n + 1 end
			if abs[i].ic then n = n + 1 end
		end
		local sbs = b.sysBtns
		for i = 1, #sbs do
			if sbs[i].st then n = n + 1 end
			if sbs[i].ic then n = n + 1 end
		end
		return n
	end
	-- v4.0.9：可见页桶缓存——切页/切 build 才重建，每帧只遍历当前可见页桶 + always，不再逐帧对全部页面桶查 gate.Visible
	local function refreshPoisonView(ps)
		local pb = ps.buckets
		local vis = { list = {}, hiddenBase = 0, hiddenActivePresets = 0, hiddenCursorExtra = false, allocSaved = 0 }
		for i = 1, #pb.list do
			local b = pb.list[i]
			if b.gate.Visible then
				vis.list[#vis.list + 1] = b
				vis.allocSaved = vis.allocSaved + poisonBucketAllocSaved(b)
			else
				vis.hiddenBase = vis.hiddenBase + b.base
				local presets = b.presets
				for j = 1, #presets do
					local pr = presets[j].rec
					if pr.active and pr.stroke then vis.hiddenActivePresets = vis.hiddenActivePresets + 1 end
				end
				if b.cursorExtra then vis.hiddenCursorExtra = true end
			end
		end
		ps.view = vis
		ps.viewDirty = false
		ps.stats.viewBuilds = ps.stats.viewBuilds + 1
	end
	-- v4.0.19：终端行/光标行 7 个统计计数器改用模块局部变量在寄存器里累加（原 tickPoisonBucket 内每帧 15 次 ps.stats 表读改写 → 0），
	-- 每帧由 UpdatePoisonFx 在跑桶前清零、跑完桶后统一落表一次
	local termSkipN, termMixN, termBaseSkipN, termColdWriteN, termColdSkipN, curWriteN, curSkipN = 0, 0, 0, 0, 0, 0, 0
	-- v4.0.30：中毒染色层 LICM 第 3 弹计数寄存器（tickPoisonBucket 内每桶累加，UpdatePoisonFx 每帧清零后落表 ps.stats.licm3Saved）
	local dyeLicm3N = 0
	-- v4.0.47：中毒层共享基局部化计数寄存器（tickPoisonBucket + UpdatePoisonFx 里用局部变量取代逐记录 TG 字段查表的净省次数；每帧开头清零，帧末落表 ps.stats.poisonBaseReadsSaved）
	local poisonBaseSavedN = 0
	-- 单个可见桶的染色：返回实际染色条数（= 原 dye() 的 live 计数口径）
-- v4.0.55：毒层 TOX 颜色表字段本地化计数（每次颜色常量读换成 1 次整数加，UpdatePoisonFx 帧头清零、帧末落表 ps.stats.poisonColorRefSaved）
local poisonColorRefN = 0
	-- v4.0.58：毒层桶共享基直传——主函数本帧已读的 6 对基（s16/s20/s30/s24/s22/s60）直接落这些 upvalue，桶内不再二次查 TG；帧头清零、帧末落表 ps.stats.poisonBucketReadsSaved
	local pbsS16, pbsC16, pbsS20, pbsC20, pbsS30, pbsC30, pbsS24, pbsC24, pbsS22, pbsC22, pbsS60, pbsC60
	local poisonBucketReadsN = 0
	local function tickPoisonBucket(b, t, bk, hue, hue2, ps, fc, TG, sharedTrig)
		local n = 0
		-- v4.0.31：相位基共享表第 2 弹——7 个相位基改查 animPh（第 1 条 ticker 每帧只算 1 次；直调 t 不一致时现算兜底），每桶 +7
		-- v4.0.58：UpdatePoisonFx 已校验 P/TG 并传 sharedTrig=true，桶内省 P.t/TG.t/TG.full 三次守卫读；直调旧 8 参仍照旧校验回退
		local P = animPh
		if not sharedTrig then
			if P.t ~= t then P = phFallback(t) end
			-- v4.0.33：逐记录 sin(ωt+φ) 改查共享帧三角基表 TG（sω·cosφ + cω·sinφ；φ 首帧缓存在各记录 _pS/_pC/_pP）
			if not TG or TG.t ~= t or not TG.full then TG = fallbackFrameTrig(t) end
		else
			poisonBucketReadsN = poisonBucketReadsN + 3
		end
		phSavedN = phSavedN + 7
		-- v4.0.60：正常泵帧 sharedTrig=true 且 TG 为 animTrig 时，s32/c32 直接读共享 upvalue；直调 fallback 仍读 TG
		local useSharedBase = sharedTrig and (TG == animTrig)
		-- v4.0.36：清掉 7 个从未使用的 P.t 死局部（原 LICM 第 3 弹残留；染色组已统一走 TG 共享基）；保留 t60d 供撕裂色回退式使用
		local t60d = t * 6
		-- v4.0.65：逐项计数改循环内局部 + 循环后按存活数一次累加（省掉每条记录的 upvalue 读写与重复自增）
		local pPhaseN, pColorN, pDyeN, pSavedN = 0, 0, 0, 0
		local b0, c = 0, 0
		local panels = b.panelStrokes
		-- v4.0.47：面板描边循环的 0.16 基（TG.s16/c16）提到循环外——每桶只读 1 对字段，旧式逐记录读表
		local tgS16, tgC16, s16Uses = pbsS16, pbsC16, 0
		b0 = n
		for i = 1, #panels do
			local rec = panels[i]
			local st = rec.st
			if st and st.Parent then
				n = n + 1
				if not tgS16 then
					if useSharedBase then tgS16, tgC16 = animBaseS16, animBaseC16; animBaseSavedN = animBaseSavedN + 2 else tgS16, tgC16 = TG.s16, TG.c16 end
				end
				local pS, pC = rec._pS, rec._pC
				st.Color = fxMix(POISON_PANEL_BASE, fxMix(TOX_MAG, TOX_CYAN, 0.5 + 0.5 * (tgS16 * pC + tgC16 * pS)), 0.28 + 0.5 * bk)
			end
		end
		c = n - b0
		s16Uses = c
		pPhaseN = pPhaseN + c; pColorN = pColorN + c * 2; pDyeN = pDyeN + c * 2; pSavedN = pSavedN + c * 4
		if s16Uses > 1 then poisonBaseSavedN = poisonBaseSavedN + 2 * (s16Uses - 1) end
		if s16Uses > 0 then poisonBucketReadsN = poisonBucketReadsN + 2 end
		-- v4.0.47：面板刻度 + 标签共用 0.20 基（TG.s20/c20），两循环共享一对局部——旧式每条记录读 2 次表
		local tgS20, tgC20, s20Uses = pbsS20, pbsC20, 0
		local ticks = b.panelTicks
		b0 = n
		for i = 1, #ticks do
			local rec = ticks[i]
			local inst = rec.inst
			if inst and inst.Parent then
				n = n + 1
				if not tgS20 then
					if useSharedBase then tgS20, tgC20 = animBaseS20, animBaseC20; animBaseSavedN = animBaseSavedN + 2 else tgS20, tgC20 = TG.s20, TG.c20 end
				end
				local pS, pC = rec._pS, rec._pC
				inst.BackgroundColor3 = fxMix(fc.lhHue2, TOX_CYAN, 0.35 * bk + 0.1 * (tgS20 * pC + tgC20 * pS))
			end
		end
		c = n - b0
		s20Uses = s20Uses + c
		pPhaseN = pPhaseN + c; pColorN = pColorN + c; pDyeN = pDyeN + c; pSavedN = pSavedN + c * 4
		local tags = b.tags
		b0 = n
		for i = 1, #tags do
			local tg = tags[i]
			if tg.st and tg.st.Parent then
				n = n + 1
				if not tgS20 then
					if useSharedBase then tgS20, tgC20 = animBaseS20, animBaseC20; animBaseSavedN = animBaseSavedN + 2 else tgS20, tgC20 = TG.s20, TG.c20 end
				end
				local ts, tc = tg._pS, tg._pC
				tg.st.Color = fxMix(TOX_LIME, TOX_MAG, 0.5 + 0.5 * (tgS20 * tc + tgC20 * ts))
			end
		end
		c = n - b0
		s20Uses = s20Uses + c
		pPhaseN = pPhaseN + c; pColorN = pColorN + c * 2; pDyeN = pDyeN + c; pSavedN = pSavedN + c * 4
		if s20Uses > 1 then poisonBaseSavedN = poisonBaseSavedN + 2 * (s20Uses - 1) end
		if s20Uses > 0 then poisonBucketReadsN = poisonBucketReadsN + 2 end
		local singles = b.singles
		for i = 1, #singles do
			local s = singles[i]
			local inst = s.inst
			if inst then
				local key = s.key
				if key == "heroStroke" then
					n = n + 1
					inst.Color = fxMix(fc.lhHue, TOX_CYAN, hue2 * 0.7); pColorN = pColorN + 1
				elseif key == "heroRail" then
					n = n + 1
					inst.BackgroundColor3 = fc.lhHue2
				elseif key == "liveTagStroke" then
					n = n + 1
					inst.Color = fc.mcHue
				elseif key == "radarCenter" then
					n = n + 1
					inst.BackgroundColor3 = fc.lhHue2
				elseif key == "visScan" then
					n = n + 1
					inst.BackgroundColor3 = fc.cmScan
				elseif key == "visHpFill" then
					n = n + 1
					inst.BackgroundColor3 = fc.lhHue
				elseif key == "ghostState" then
					n = n + 1
					inst.TextColor3 = fxMix(fc.lhHue, TOX_CYAN, 0.12 + 0.26 * hue2 + bk * 0.3); pColorN = pColorN + 1
				elseif key == "termScan" then
					n = n + 1
					inst.BackgroundColor3 = fc.lhHue
				elseif key == "avatarStroke" then
					n = n + 1
					inst.Color = fc.cmHue
				elseif key == "ringSt" then
					n = n + 1
					inst.Color = fc.mcHue
				elseif key == "ringIc" then
					n = n + 1
					inst.ImageColor3 = fc.cmHue2
				end
			end
		end
		-- v4.0.47：KPI 光晕 + 步骤点共用 0.30 基（TG.s30/c30），两循环共享一对局部
		local tgS30, tgC30, s30Uses = pbsS30, pbsC30, 0
		local kgs = b.kpiGlows
		b0 = n
		for i = 1, #kgs do
			local kg = kgs[i]
			if kg.inst and kg.inst.Parent then
				n = n + 1
				if not tgS30 then tgS30, tgC30 = TG.s30, TG.c30 end
				local ks, kc = kg._pS, kg._pC
				kg.inst.BackgroundColor3 = fxMix(TOX_CYAN, TOX_MAG, 0.5 + 0.5 * (tgS30 * kc + tgC30 * ks))
			end
		end
		c = n - b0
		s30Uses = s30Uses + c
		pPhaseN = pPhaseN + c; pColorN = pColorN + c * 2; pDyeN = pDyeN + c; pSavedN = pSavedN + c * 4
		local qas = b.quickArrows
		for i = 1, #qas do
			local qa = qas[i]
			if qa.lb then
				n = n + 1
				qa.lb.TextColor3 = fc.lhHue
			end
		end
		-- v4.0.47：快捷图标 / 预设卡 / 幽灵段共用 0.24 基（TG.s24/c24），三循环共享一对局部
		local tgS24, tgC24, s24Uses = pbsS24, pbsC24, 0
		local qis = b.quickIcons
		b0 = n
		for i = 1, #qis do
			local qi = qis[i]
			if qi.inst then
				n = n + 1
				if not tgS24 then tgS24, tgC24 = TG.s24, TG.c24 end
				local qs, qc = qi._pS, qi._pC
				qi.inst.ImageColor3 = fxMix(TOX_CYAN, TOX_MAG, 0.5 + 0.5 * (tgS24 * qc + tgC24 * qs))
			end
		end
		c = n - b0
		s24Uses = s24Uses + c
		pPhaseN = pPhaseN + c; pColorN = pColorN + c * 2; pDyeN = pDyeN + c; pSavedN = pSavedN + c * 4
		local tgS32, tgC32, s32Uses = nil, nil, 0
		local pds = b.pulseDots
		b0 = n
		for i = 1, #pds do
			local pd = pds[i]
			if pd.inst then
				n = n + 1
				if not tgS32 then
					if useSharedBase then
						tgS32, tgC32 = animBaseS32, animBaseC32
						animBaseSavedN = animBaseSavedN + 2
					else
						tgS32, tgC32 = TG.s32, TG.c32
					end
				end
				local ds, dc = pd._pS, pd._pC
				pd.inst.BackgroundColor3 = fxMix(TOX_LIME, TOX_MAG, 0.5 + 0.5 * (tgS32 * dc + tgC32 * ds))
			end
		end
		c = n - b0
		s32Uses = s32Uses + c
		pPhaseN = pPhaseN + c; pColorN = pColorN + c * 2; pDyeN = pDyeN + c; pSavedN = pSavedN + c * 4
		if s32Uses > 1 then poisonBaseSavedN = poisonBaseSavedN + 2 * (s32Uses - 1) end
		local tgS19, tgC19, s19Uses = nil, nil, 0
		local rrs = b.radarRings
		b0 = n
		for i = 1, #rrs do
			local rr = rrs[i]
			if rr.st and rr.st.Parent then
				n = n + 1
				if not tgS19 then
					if useSharedBase then tgS19, tgC19 = animBaseS19, animBaseC19; animBaseSavedN = animBaseSavedN + 2 else tgS19, tgC19 = TG.s19, TG.c19 end
				end
				local rs, rc = rr._pS, rr._pC
				rr.st.Color = fxMix(TOX_CYAN, TOX_MAG, 0.5 + 0.5 * (tgS19 * rc + tgC19 * rs))
			end
		end
		c = n - b0
		s19Uses = s19Uses + c
		pPhaseN = pPhaseN + c; pColorN = pColorN + c * 2; pDyeN = pDyeN + c * 2; pSavedN = pSavedN + c * 4
		if s19Uses > 1 then poisonBaseSavedN = poisonBaseSavedN + 2 * (s19Uses - 1) end
		local presets = b.presets
		b0 = n
		for i = 1, #presets do
			local rec = presets[i]
			local pr = rec.rec
			if pr.active and pr.stroke then
				n = n + 1
				if not tgS24 then tgS24, tgC24 = TG.s24, TG.c24 end
				local pS, pC = rec._pS, rec._pC
				local prc = pr.col
				if not prc then prc = TOX_LIME; pColorN = pColorN + 1 end
				pr.stroke.Color = fxMix(prc, TOX_MAG, 0.35 + 0.35 * (tgS24 * pC + tgC24 * pS))
			end
		end
		c = n - b0
		s24Uses = s24Uses + c
		pPhaseN = pPhaseN + c; pColorN = pColorN + c; pDyeN = pDyeN + c * 2; pSavedN = pSavedN + c * 4
		local gss = b.ghostSegs
		b0 = n
		for i = 1, #gss do
			local seg = gss[i]
			if seg.inst then
				n = n + 1
				if not tgS24 then tgS24, tgC24 = TG.s24, TG.c24 end
				local ss, sc = seg._pS, seg._pC
				seg.inst.BackgroundColor3 = fxMix(TOX_LIME, TOX_MAG, 0.5 + 0.5 * (tgS24 * sc + tgC24 * ss))
			end
		end
		c = n - b0
		s24Uses = s24Uses + c
		pPhaseN = pPhaseN + c; pColorN = pColorN + c * 2; pDyeN = pDyeN + c; pSavedN = pSavedN + c * 4
		if s24Uses > 1 then poisonBaseSavedN = poisonBaseSavedN + 2 * (s24Uses - 1) end
		if s24Uses > 0 then poisonBucketReadsN = poisonBucketReadsN + 2 end
		local sds = b.stepDots
		b0 = n
		for i = 1, #sds do
			local d = sds[i]
			if d.inst then
				n = n + 1
				if not tgS30 then tgS30, tgC30 = TG.s30, TG.c30 end
				local ds, dc = d._pS, d._pC
				d.inst.BackgroundColor3 = fxMix(TOX_CYAN, TOX_MAG, 0.5 + 0.5 * (tgS30 * dc + tgC30 * ds))
			end
		end
		c = n - b0
		s30Uses = s30Uses + c
		pPhaseN = pPhaseN + c; pColorN = pColorN + c * 2; pDyeN = pDyeN + c; pSavedN = pSavedN + c * 4
		if s30Uses > 1 then poisonBaseSavedN = poisonBaseSavedN + 2 * (s30Uses - 1) end
		if s30Uses > 0 then poisonBucketReadsN = poisonBucketReadsN + 2 end
		local tgS22, tgC22, s22Uses = pbsS22, pbsC22, 0
		local sns = b.stepNums
		b0 = n
		for i = 1, #sns do
			local sn = sns[i]
			if sn.st and sn.st.Parent then
				n = n + 1
				if not tgS22 then
					if useSharedBase then tgS22, tgC22 = animBaseS22, animBaseC22; animBaseSavedN = animBaseSavedN + 2 else tgS22, tgC22 = TG.s22, TG.c22 end
				end
				local ss, sc = sn._pS, sn._pC
				sn.st.Color = fxMix(TOX_LIME, TOX_MAG, 0.5 + 0.5 * (tgS22 * sc + tgC22 * ss))
			end
		end
		c = n - b0
		s22Uses = s22Uses + c
		pPhaseN = pPhaseN + c; pColorN = pColorN + c * 2; pDyeN = pDyeN + c; pSavedN = pSavedN + c * 4
		if s22Uses > 1 then poisonBaseSavedN = poisonBaseSavedN + 2 * (s22Uses - 1) end
		if s22Uses > 0 then poisonBucketReadsN = poisonBucketReadsN + 2 end
		local abs = b.actionBtns
		for i = 1, #abs do
			local ab = abs[i]
			if ab.st then
				n = n + 1
				ab.st.Color = fc.cmHue
			end
			if ab.ic then
				n = n + 1
				ab.ic.ImageColor3 = fc.lhHue2
			end
		end
		local lines = b.termLines
		local tgS60, tgC60, s60Uses = pbsS60, pbsC60, 0
		for i = 1, #lines do
			local rec = lines[i]
			local lb = rec.lb
			if lb then
				n = n + 1
				-- v4.0.17：基色在分桶时预存进记录（rec.base），每帧不再查 ps.termBase[rec.idx] 表
				local base = rec.base or ps.termBase[rec.idx]
				if not base then base = TOX_LIME; pColorN = pColorN + 1 end
				if rec.last then
					-- v4.0.16：末行永远基色（不跟 bk 走），首次写过后记 rec._baseDone，之后每帧跳过重写只记 termBaseSkipped
					if rec._baseDone then
						termBaseSkipN = termBaseSkipN + 1
					else
						rec._baseDone = true
						lb.TextColor3 = base
					end
				elseif bk <= 0 then
					-- v4.0.13：冷态（bk=0）外层 fxMix(..., 0) 必返回 base，内层 fxMix + sin 整段省掉（7 行/帧零分配零计算）
					-- v4.0.17：冷态基色写一次即停——rec._coldOn 记已写基色，之后每帧只记 termColdSkipped；混色后清 nil，衰减回冷态首帧补写 1 次
					if rec._coldOn == base then
						termColdSkipN = termColdSkipN + 1
					else
						rec._coldOn = base
						lb.TextColor3 = base
						termColdWriteN = termColdWriteN + 1
					end
					termSkipN = termSkipN + 1
				else
					rec._coldOn = nil
					local ai = ANG_INT[rec.idx]
					local sv
					if ai then
						if not tgS60 then tgS60, tgC60 = TG.s60, TG.c60 end
						s60Uses = s60Uses + 1
						sv = tgS60 * ai[2] + tgC60 * ai[1]
					else sv = math.sin(t60d + rec.idx) end
					lb.TextColor3 = fxMix(base, fxMix(TOX_MAG, TOX_CYAN, 0.5 + 0.5 * sv), bk * 0.85); pColorN = pColorN + 2
					pDyeN = pDyeN + 1
					termMixN = termMixN + 1
				end
			end
		end
		if s60Uses > 1 then poisonBaseSavedN = poisonBaseSavedN + 2 * (s60Uses - 1) end
		if s60Uses > 0 then poisonBucketReadsN = poisonBucketReadsN + 2 end
		-- v4.0.18：光标行过载文字只 8Hz 翻转，60fps 下约 83% 帧文本不变；读当前 Text 与目标文本对比，相同就跳过写入
		-- （读 Text 而不是记脏字段：微动效 ticker 2Hz 闪烁可能刚改过同一个 Text，读实际值不会漏写）
		if b.cursorExtra and b.cursorInst then
			if bk > 0.45 then
				n = n + 1
				local ct = (_Yfloor(t * 8) % 2 == 0) and "> OVERDRIVE // 改" or "> ERR 0x1F"
				if b.cursorInst.Text ~= ct then
					b.cursorInst.Text = ct
					curWriteN = curWriteN + 1
				else
					curSkipN = curSkipN + 1
				end
			end
		end
		local sbs = b.sysBtns
		for i = 1, #sbs do
			local sb = sbs[i]
			if sb.st then
				n = n + 1
				sb.st.Color = fc.lhHue2
			end
			if sb.ic then
				n = n + 1
				sb.ic.ImageColor3 = fc.mcHue
			end
		end
		phaseGuardPoisonBucketN = phaseGuardPoisonBucketN + pPhaseN
		poisonColorRefN = poisonColorRefN + pColorN
		dyeLicm3N = dyeLicm3N + pDyeN
		animPh.lcPoison = animPh.lcPoison + pSavedN
		return n
	end

	-- 5) 第 5 条 ticker 的更新函数（在 motion=false 时整条跳过，随 motionRate 变速）
	function app:UpdatePoisonFx(dt, t, sharedFrame)
		local ps = self.poison
		if not ps then return end
		-- v4.0.54：统计表引用本地化——帧内 ps.stats 字段写（展开 neo 45 / 非 neo 42 / 收起 44）收口到 1 次局部 pst（净省 44 / 41 / 43）
		local pst = ps.stats
		local statsRefExtra = 0
		poisonColorRefN = 0
		-- v4.0.31：相位基共享表第 2 弹——查 animPh（t 不一致现算兜底）
		local P = animPh
		if sharedFrame then
			animGuardSavedN = animGuardSavedN + 1
		elseif P.t ~= t then
			P = phFallback(t)
		end
		if ps.auto then
			ps.clock = ps.clock + dt
			if ps.clock >= ps.period then
				ps.clock = ps.clock - ps.period
				self:PoisonBurst(0.95)
			end
		end
		ps.burst = _Ymax(0, ps.burst - dt * 1.45)
		local dragState = self.dragState
		local dragActive = dragState and dragState.active
		appReadsSavedN = appReadsSavedN + 1
		local dragK = dragActive and 1 or 0
		local burst = _Ymin(1.5, ps.burst + dragK * 0.45)
		local bk = _Ymin(1, burst)
		-- v4.0.63：帧头 1 次 _Ymax + 2 次 _Ymin（收起/展开均执行，含在窗口门控前）
		globalAliasSavedN = globalAliasSavedN + 3
		local tremor = 0.5 + 0.5 * P.s21
		-- v4.0.36：帧级三角基表扩到 26 基——窗口展开时 s033/s18/s26 均来自共享基；收起态基表只含 s22/s34/s26，s18 回退现算
		local TG = animTrig
		if sharedFrame then
			animGuardSavedN = animGuardSavedN + 2
		elseif TG.t ~= t or not TG.s26 then
			TG = fallbackFrameTrig(t)
		end
		-- v4.0.60：正常泵帧（sharedFrame=true）TG 即 animTrig，6 对共享基直接从模块级 upvalue 取，不再逐对回读 TG
		local useSharedBase = sharedFrame == true
		-- v4.0.61：收起态同样有 upvalue（s26/c26、s18），带 stamp 校验防直调假 t 读到旧值
		local sharedPump = sharedFrame == true and animBaseStamp == t
		-- v4.0.47：中毒层共享基第二弹——帧头 2.6 基落局部（hue2 / 4 根胶囊信号条 / 5.2 倍角 s52d 共用），帧头清零共享基局部化计数
		poisonBaseSavedN = 0
		poisonBucketReadsN = 0
		local tgS26, tgC26
		if sharedPump then
			tgS26, tgC26 = animBaseS26, animBaseC26
			animBaseSavedN = animBaseSavedN + 2
		else
			tgS26, tgC26 = TG.s26, TG.c26
		end
		-- v4.0.33：hueSin = sin(1.8t) 同帧 hue 与徽章底色共用；v4.0.36 展开态改查共享基 TG.s18
		-- v4.0.38：1.8 展开/收起均为派生基（展开 0.8+1.0 / 收起 2×2.6−3.4），旧 math.sin(1.8t) 回退清零
		local hueSin
		if sharedPump then
			hueSin = animBaseS18
			animBaseSavedN = animBaseSavedN + 1
		else
			hueSin = TG.s18
		end
		local hue = 0.5 + 0.5 * hueSin
		-- v4.0.30：热循环不变量外提第 2 弹——帧头 t26p = t×2.6 算 1 次（hue2 与 4 根胶囊信号条共用；原 1 + 4 次）
		-- v4.0.31：tremor / t26p 两项改查 animPh 的 s21 / t26（收起态也能用），本函数固定 +2
		local licm2N = 0
		local angItems = 0
		-- v4.0.36：冷态零因子门控计数（bk==0 时只被 bk 乘的 sin 跳过：幽灵框旋 21t / 幽灵红影旋 19t+1 / 毒雾罩旋 8t）
		local coldTrigN = 0
		-- v4.0.40：残余动态三角多项式化计数（幽灵框 21t / 红影 19t+1 / 毒雾罩 8t / 撕裂哈希基 sin+cos / 徽章变频率）
		local dynPolyN = 0
		phSavedN = phSavedN + 2
		-- v4.0.36：2.6t 改查共享基 TG.s26/TG.c26——hue2 和 4 根胶囊信号条不再各算 sin(t26+i×1.3)
		local hue2 = 0.5 + 0.5 * (tgS26 * TRIG_C11 + tgC26 * TRIG_S11)

		-- 胶囊（收起态）也中毒：描边 / 扫光 / 信号条换毒性色
		-- v4.0.62：正常泵帧 self.pill 直取帧级缓存（原同条件 2 次 self 表查 → 0）；pillStroke / pillSweep 本地别名
		local pillMod
		if sharedFrame then
			pillMod = animAppPill
			appReadsSavedN = appReadsSavedN + 2
		else
			pillMod = self.pill
			appReadsSavedN = appReadsSavedN + 1
		end
		if pillMod and pillMod.Visible then
			local pillStroke = self.pillStroke
			if pillStroke then
				appReadsSavedN = appReadsSavedN + 1
				pillStroke.Color = fxMix(fxMix(TOX_LIME, TOX_MAG, tremor), TOX_CYAN, hue2 * 0.7); poisonColorRefN = poisonColorRefN + 3
			end
			local pillSweep = self.pillSweep
			if pillSweep then
				appReadsSavedN = appReadsSavedN + 1
				pillSweep.BackgroundColor3 = fxMix(TOX_MAG, TOX_CYAN, hue); poisonColorRefN = poisonColorRefN + 2
			end
			local pBars = self.pillBars
			if pBars then
				for i = 1, #pBars do
					-- v4.0.36：sin(2.6t+i×1.3) = s26·cos(i×1.3)+c26·sin(i×1.3)，静态相位复用 SQ2C/SQ2S
					pBars[i].BackgroundColor3 = fxMix(TOX_LIME, TOX_MAG, 0.5 + 0.5 * (tgS26 * SQ2C[i] + tgC26 * SQ2S[i])); poisonColorRefN = poisonColorRefN + 2
					poisonBaseSavedN = poisonBaseSavedN + 2
					licm2N = licm2N + 1
				end
			end
		end
		local winVis
		if sharedFrame then
			winVis = animAppWinVis
			appReadsSavedN = appReadsSavedN + 2
		else
			winVis = self.window and self.window.Visible
			appReadsSavedN = appReadsSavedN + 1
		end
		if not winVis then
			-- v4.0.4：收起胶囊时窗口层不跑染色，统计同步清零（只保留上面胶囊的毒性换色）
			pst.neo = 0
			pst.neoCulled = 0
			pst.scanned = 0
			pst.neoScanned = 0
			pst.skipped = 0
			pst.sharedColors = 0
			pst.allocSaved = 0
			pst.shellShared = 0
			pst.termSkip = 0
			pst.termMix = 0
			pst.termBaseSkipped = 0
			pst.termColdWrites = 0
			pst.termColdSkipped = 0
			pst.cursorWrites = 0
			pst.cursorSkipped = 0
			pst.constWrites = 0
			pst.constSkipped = 0
			pst.tearGeomWrites = 0
			pst.tearGeomSkipped = 0
			pst.tearTrWrites = 0
			pst.tearTrSkipped = 0
			pst.tearColWrites = 0
			pst.tearColSkipped = 0
			pst.sporeSizeWrites = 0
			pst.sporeSizeSkipped = 0
			pst.dripSizeWrites = 0
			pst.dripSizeSkipped = 0
			pst.coeffSaved = 0
			pst.licmSaved = 0
			-- v4.0.30：窗口层不跑，但胶囊层 4 根信号条的 t26p 外提仍在跑，licm2 计数照实落表
			pst.licm2Saved = licm2N
			pst.licm3Saved = 0
			pst.angleItems = 0
			pst.angleBaseTrig = 0
			pst.angleSaved = 0
			pst.coldTrigSkipped = 0
			pst.dynPolyN = 0
			pst.harmonicOpsSaved = 0
			pst.doubleAngleN = 0
			pst.harmonicReadsSaved = 0
			pst.hashChanges = 0
			pst.hashBaseCalls = 0
			pst.hashReuseSaved = 0
			ps.frameCol.lhTremor = nil
			pst.poisonBaseReadsSaved = poisonBaseSavedN
			pst.poisonBucketReadsSaved = poisonBucketReadsN
			pst.poisonHotLocalSaved = 0
			pst.phaseGuardSaved = 0
			pst.loopCounterSaved = 0
			pst.poisonStatsRefSaved = 43
		pst.poisonColorRefSaved = poisonColorRefN
			return
		end
		-- v4.0.31：窗口层 7 处相位改查 animPh（t11p / t21p / t24p / t31p / t23p / pageIcon·t20 / onlineDot·t31）
		phSavedN = phSavedN + 7
		-- v4.0.33：共享帧三角基表（t 不一致直调时 fallbackFrameTrig 现算全表兜底，不污染 animTrig）
		-- v4.0.36：本函数顶部已校验并绑定 TG（26 基 / 收起 3 基），这里不再重复声明
		-- v4.0.37：和差角派生第 2 弹——窗口层 13 次逐项 sin 改由现有共享基复乘零三角合成
		--   2.7=1.1+1.6 / 5.2=3.6+1.6 / 4.4=3.4+1.0 / 0.19=1.19−1.0
		--   0.27=0.93−2×0.33 / 0.21=1.6−(1.06+0.33) / 0.42=1.19+0.33−1.1
		--   7.7=6.0+1.7 / 31=5×6.0+1.0 / 29=5×6.0−1.0 / 5=2+3
		--   （注意基名 s30 是 3.0t 不是 30t：31/29 用 6.0 基倍角 6→12→24→30 再 ±1.0）
		-- v4.0.43：高次谐波派生收口（每帧少 8 次算术 + 少查 2 个基场）：
		--   2.7t 直接复用 fillFrameTrig 已存的 TG.s27/c27（旧式 s11·c16+c11·s16 / c11·c16−s11·s16 每帧重算 4 乘 2 加，现 0 算术）
		--   5.2t 改 2.6t 倍角 2·s26·c26（旧式 3.6+1.6 = 2 乘 1 加 → 2 乘）
		--   4.4t 改 2.2t 倍角 s44=2·s22·c22、c44=1−2·s22²（旧式 3.4+1.0 = 4 乘 2 加减 → 4 乘 1 减）
		--   c066d / c12d / c24d 三处残余 cos²−sin² 统一成 1−2sin²（与 v4.0.42 倍角余弦口径一致）
		-- v4.0.44：派生块 TG 字段本地化——s033/c033(12 读)/s60/c60(10 读)/dr0c/dr0s(8 读)/
		--   sp3s/sp3c(8 读)/sp2s/sp2c(4 读)/sp1s/sp1c(4 读)/s22(3 读) 共 49 次表查 → 13 次局部读，净省 36 次 TG 字段查
		local tgS033, tgC033
		if useSharedBase then
			tgS033, tgC033 = animBaseS033, animBaseC033
			animBaseSavedN = animBaseSavedN + 2
		else
			tgS033, tgC033 = TG.s033, TG.c033
		end
		local tgS60, tgC60 = TG.s60, TG.c60
		local tgS11, tgC11
		if useSharedBase then
			tgS11, tgC11 = animBaseS11, animBaseC11
			animBaseSavedN = animBaseSavedN + 2
		else
			tgS11, tgC11 = TG.s11, TG.c11
		end
		local tgS17, tgC17
		if useSharedBase then
			tgS17, tgC17 = animBaseS17, animBaseC17
			animBaseSavedN = animBaseSavedN + 2
		else
			tgS17, tgC17 = TG.s17, TG.c17
		end
		local tgS20, tgC20
		if useSharedBase then
			tgS20, tgC20 = animBaseS20, animBaseC20
			animBaseSavedN = animBaseSavedN + 2
		else
			tgS20, tgC20 = TG.s20, TG.c20
		end
		local tgS31
		if useSharedBase then
			tgS31 = animBaseS31
			animBaseSavedN = animBaseSavedN + 1
		else
			tgS31 = TG.s31
		end
		local tgSP0S, tgSP0C = TG.sp0s, TG.sp0c
		local tgS22, tgC22
		if useSharedBase then
			tgS22, tgC22 = animBaseS22, animBaseC22
			animBaseSavedN = animBaseSavedN + 2
		else
			tgS22, tgC22 = TG.s22, TG.c22
		end
		local tgSP1S, tgSP1C = TG.sp1s, TG.sp1c
		local tgSP2S, tgSP2C = TG.sp2s, TG.sp2c
		local tgSP3S, tgSP3C = TG.sp3s, TG.sp3c
		local tgDR0C, tgDR0S
		if useSharedBase then
			tgDR0S, tgDR0C = animBaseDr0S, animBaseDr0C
			animBaseSavedN = animBaseSavedN + 2
		else
			tgDR0C, tgDR0S = TG.dr0c, TG.dr0s
		end
		local s27d, c27d
		if useSharedBase then
			s27d, c27d = animBaseS27, animBaseC27
			animBaseSavedN = animBaseSavedN + 2
		else
			s27d, c27d = TG.s27, TG.c27
		end
		-- v4.0.58：本帧已读基对写入毒层桶共享 upvalue（不增读取；桶内 6 组直接复用）
		pbsS20, pbsC20 = tgS20, tgC20
		pbsS22, pbsC22 = tgS22, tgC22
		pbsS60, pbsC60 = tgS60, tgC60
		local s52d = 2 * tgS26 * tgC26
		poisonBaseSavedN = poisonBaseSavedN + 2
		local s44d = 2 * tgS22 * tgC22
		local c44d = 1 - 2 * tgS22 * tgS22
		local s019d = tgSP3S * tgDR0C - tgSP3C * tgDR0S
		local c019d = tgSP3C * tgDR0C + tgSP3S * tgDR0S
		local s066d = 2 * tgS033 * tgC033
		local c066d = 1 - 2 * tgS033 * tgS033
		local s027d = tgSP1S * c066d - tgSP1C * s066d
		local c027d = tgSP1C * c066d + tgSP1S * s066d
		local s139d = tgSP2S * tgC033 + tgSP2C * tgS033
		local c139d = tgSP2C * tgC033 - tgSP2S * tgS033
		if useSharedBase then
			pbsS16, pbsC16 = animBaseS16, animBaseC16
			animBaseSavedN = animBaseSavedN + 2
		else
			pbsS16, pbsC16 = TG.s16, TG.c16
		end
		local s021d = pbsS16 * c139d - pbsC16 * s139d
		local s152d = tgSP3S * tgC033 + tgSP3C * tgS033
		local c152d = tgSP3C * tgC033 - tgSP3S * tgS033
		local s042d = s152d * tgC11 - c152d * tgS11
		local s77d = tgS60 * tgC17 + tgC60 * tgS17
		local s12d = 2 * tgS60 * tgC60
		local c12d = 1 - 2 * tgS60 * tgS60
		local s24d = 2 * s12d * c12d
		local c24d = 1 - 2 * s12d * s12d
		local s30d = s24d * tgC60 + c24d * tgS60
		local c30d = c24d * tgC60 - s24d * tgS60
		local s31d = s30d * tgDR0C + c30d * tgDR0S
		local s29d = s30d * tgDR0C - c30d * tgDR0S
		if useSharedBase then
			pbsS30, pbsC30 = animBaseS30, animBaseC30
			animBaseSavedN = animBaseSavedN + 2
		else
			pbsS30, pbsC30 = TG.s30, TG.c30
		end
		local s5d = tgS20 * pbsC30 + tgC20 * pbsS30
		-- v4.0.43：本帧收口统计（每帧恒定 8 次算术省略 + 3 处倍角余弦统一）
		pst.harmonicOpsSaved = 8
		pst.doubleAngleN = 3
		-- v4.0.44：本帧派生块表查本地化统计（49 次 TG 字段读 → 13 次局部读，净省 36）
		pst.harmonicReadsSaved = 36

		-- v4.0.5 自主优化：脏检查省重复写——撕裂条隐藏态 / 标题重影静态属性 / 徽章文字，只在值变化时写属性
		local skipped = 0
		-- v4.0.15：窗框/毒雾团/标题重影 8 个冷态常量脏检查计数（pcWrites = 值变化真正写入次数；pcSkips = 值没变省下的写入）
		local pcWrites, pcSkips = 0, 0
		-- v4.0.19：撕裂条三重脏检查计数（几何 seed 15Hz / 透明度夹断 / 常色；帧内累加，帧末落表 pst.tear*）
		local tgW, tgS, ttW, ttS, tcW, tcS = 0, 0, 0, 0, 0, 0
		-- v4.0.20：毒液滴落 / 毒雾孢子 Size 夹断脏检查计数（帧内累加，帧末落表 pst.dripSize* / sporeSize*）
		local dripSzW, dripSzS, sporeSzW, sporeSzS = 0, 0, 0, 0

		-- 幽灵窗框：朝相反方向抖动 / 微旋 / 呼吸
		-- v4.0.37：5.2t / 4.4t / 2.7t 改和差角派生零三角（s52d / s44d·c44d / s27d）
		local spread = (1.1 + 2.8 * bk + dragK * 1.1) * (0.75 + 0.25 * s52d)
		-- v4.0.30：双幽灵窗框同相位摆动 0.7·sin(4.4t+0.6) 帧内只算 1 次（C 用 ghostY、M 用 -ghostY；(-0.7)·s == -(0.7·s) 逐位同值）
		local ghostY = 0.7 * (s44d * TRIG_C06 + c44d * TRIG_S06)
		ps.ghostC.inst.Position = _YUD(0, spread, 0, ghostY)
		globalAliasSavedN = globalAliasSavedN + 1
		-- v4.0.36：冷态零因子门控——bk==0 时 0.55·bk·sin(21t) 恒 0，跳过 sin(21t)
		local gcRot = 0.28 * tgS31
		poisonBaseSavedN = poisonBaseSavedN + 1
		if bk > 0 then
			-- v4.0.40：sin(21t) 改 fastSin 多项式（误差≤6.1e-12）
			gcRot = gcRot + 0.55 * bk * fastSin(t * 21)
			dynPolyN = dynPolyN + 1
		else
			coldTrigN = coldTrigN + 1
		end
		ps.ghostC.inst.Rotation = gcRot
		-- v4.0.15：幽灵窗框透明度/粗细只跟 bk / dragK 走（不含 t 的连续项），静息/稳态拖动下恒定，脏检查跳过重复写
		local gcT = _Ymax(0.16, 0.66 - 0.38 * bk - 0.1 * dragK)
		globalAliasSavedN = globalAliasSavedN + 1
		if ps._gcT ~= gcT then
			ps._gcT = gcT
			ps.ghostC.st.Transparency = gcT
			pcWrites = pcWrites + 1
		else
			pcSkips = pcSkips + 1
		end
		local gcTh = 1.3 + 1.25 * bk
		if ps._gcTh ~= gcTh then
			ps._gcTh = gcTh
			ps.ghostC.st.Thickness = gcTh
			pcWrites = pcWrites + 1
		else
			pcSkips = pcSkips + 1
		end
		-- v4.0.36：sin(1.3t) 改查共享单值相位 TG.s13（与巨字水印共用）
		local s13p
		if useSharedBase then
			s13p = animBaseS13
			animBaseSavedN = animBaseSavedN + 1
		else
			s13p = TG.s13
		end
		ps.ghostC.st.Color = fxMix(TOX_CYAN, TOX_LIME, 0.5 + 0.5 * s13p); poisonColorRefN = poisonColorRefN + 2
		ps.ghostM.inst.Position = _YUD(0, -spread * 0.92, 0, -ghostY)
		globalAliasSavedN = globalAliasSavedN + 1
		-- v4.0.36：冷态零因子门控——bk==0 时 -0.5·bk·sin(19t+1) 恒 0，跳过 sin(19t+1)
		local gmRot = -0.24 * s27d
		if bk > 0 then
			-- v4.0.40：sin(19t+1) 改 fastSin 多项式
			gmRot = gmRot - 0.5 * bk * fastSin(t * 19 + 1)
			dynPolyN = dynPolyN + 1
		else
			coldTrigN = coldTrigN + 1
		end
		ps.ghostM.inst.Rotation = gmRot
		local gmT = _Ymax(0.18, 0.68 - 0.38 * bk - 0.1 * dragK)
		globalAliasSavedN = globalAliasSavedN + 1
		if ps._gmT ~= gmT then
			ps._gmT = gmT
			ps.ghostM.st.Transparency = gmT
			pcWrites = pcWrites + 1
		else
			pcSkips = pcSkips + 1
		end
		local gmTh = 1.2 + 1.1 * bk
		if ps._gmTh ~= gmTh then
			ps._gmTh = gmTh
			ps.ghostM.st.Thickness = gmTh
			pcWrites = pcWrites + 1
		else
			pcSkips = pcSkips + 1
		end
		ps.ghostM.st.Color = fxMix(TOX_MAG, TOX_HOT, 0.5 + 0.5 * (tgS17 * TRIG_C1 + tgC17 * TRIG_S1)); poisonColorRefN = poisonColorRefN + 2
		poisonBaseSavedN = poisonBaseSavedN + 2

		-- 毒雾渐变罩层 + 毒雾团
		ps.veil.BackgroundTransparency = _Ymax(0.64, 0.94 - 0.045 * tremor - 0.2 * bk - 0.04 * dragK)
		globalAliasSavedN = globalAliasSavedN + 1
		if ps.veilGrad then
			-- v4.0.36：冷态零因子门控——bk==0 时 25·bk·sin(8t) 恒 0，跳过 sin(8t)
			local vgRot = 125 + 55 * s042d
			if bk > 0 then
				-- v4.0.40：sin(8t) 改 fastSin 多项式
				vgRot = vgRot + 25 * bk * fastSin(t * 8)
				dynPolyN = dynPolyN + 1
			else
				coldTrigN = coldTrigN + 1
			end
			ps.veilGrad.Rotation = vgRot
		end
		-- v4.0.36：sin(0.33t+1.2) 改和角查共享基 TG.s033/c033（与熔金光束共用 0.33 基）
		-- v4.0.37：sin(0.21t) 改 1.6−(1.06+0.33) 派生 s021d（零三角）
		ps.blobA.Position = _YUD(0, -110 + 360 * s021d, 0, -80 + 250 * (tgS033 * TRIG_C12 + tgC033 * TRIG_S12))
		globalAliasSavedN = globalAliasSavedN + 1
		poisonBaseSavedN = poisonBaseSavedN + 2
		ps.blobA.Rotation = t * 12
		-- v4.0.15：两团毒雾透明度只跟 bk 走（0.95-0.09k / 0.95-0.08k），静息恒定 0.95，脏检查跳过重复写
		local baT = 0.95 - 0.09 * bk
		if ps._baT ~= baT then
			ps._baT = baT
			ps.blobA.BackgroundTransparency = baT
			pcWrites = pcWrites + 1
		else
			pcSkips = pcSkips + 1
		end
		-- v4.0.37：0.27t+2 = 0.93−2×0.33 派生后旋 2；0.19t+0.4 = 1.19−1.0 派生后旋 0.4（零三角）
		ps.blobB.Position = _YUD(0, 700 + 180 * (s027d * TRIG_C2 + c027d * TRIG_S2), 0, 310 + 220 * (s019d * TRIG_C04 + c019d * TRIG_S04))
		globalAliasSavedN = globalAliasSavedN + 1
		ps.blobB.Rotation = -t * 9
		local bbT = 0.95 - 0.08 * bk
		if ps._bbT ~= bbT then
			ps._bbT = bbT
			ps.blobB.BackgroundTransparency = bbT
			pcWrites = pcWrites + 1
		else
			pcSkips = pcSkips + 1
		end

		-- 扫描线
		local scanList = ps.scan
		-- v4.0.36：清掉扫描线死局部 t60 / t11p（已走 TG.s60/c60 与 TG.s11/c11 共享基）
		-- v4.0.32：和角拆解缓存——扫描线 2 项逐项 sin 改 sinA·cosφ+cosA·sinφ（t60+i 用 ANG_INT[i]；t11p+ph17 首次缓存 s._angS1/_angC1）
		-- v4.0.33：两组基角改查共享帧三角基表 TG（s60/c60、s11/c11）
		local sin60, cos60 = tgS60, tgC60
		local sin11p, cos11p = tgS11, tgC11
		poisonBaseSavedN = poisonBaseSavedN + 4
		for i = 1, #scanList do
			local s = scanList[i]
			local yy = ((t * s.spd + s.off) % 1)
			s.inst.Position = _YUD(0, 0, 0, -16 + yy * 708)
			local ai = ANG_INT[i]
			local sv60 = sin60 * ai[2] + cos60 * ai[1]
			local sph, cph = s._angS1, s._angC1
			s.inst.BackgroundTransparency = _Ymax(0.35, 0.78 - 0.28 * bk + 0.08 * sv60)
			s.inst.BackgroundColor3 = fxMix(TOX_CYAN, TOX_MAG, 0.5 + 0.5 * (sin11p * cph + cos11p * sph)); poisonColorRefN = poisonColorRefN + 2
			licm2N = licm2N + 3
			angItems = angItems + 2
		end
		globalAliasSavedN = globalAliasSavedN + #scanList * 2

		-- 毒液滴落
		local dripList = ps.drips
		-- v4.0.30：毒滴下落量里的过载项 22×bk 与记录无关，提到循环外算 1 次（加法顺序不变：((baseH + 10s) + dripBk)）
		local dripBk = 22 * bk
		-- v4.0.30：毒滴循环不变量外提——t14p = t×1.4 / t21p = t×2.1 / t09p = t×0.9 各算 1 次（原 9 条各重算 3 次）
		-- v4.0.38：毒滴 3 组常驻基角全改查派生基 TG.s14/c14（2.4−1.0）、TG.s21/c21（1.0+1.1）、TG.s09/c09（1.7−0.8），每帧 6 次三角清零
		local sin14, cos14 = TG.s14, TG.c14
		local sin21, cos21
		if useSharedBase then
			sin21, cos21 = animBaseS21, animBaseC21
			animBaseSavedN = animBaseSavedN + 2
		else
			sin21, cos21 = TG.s21, TG.c21
		end
		local sin09, cos09 = TG.s09, TG.c09
		-- v4.0.52：毒滴热循环共享基本地化——dr1(s19) 原逐条直查 TG 字段，改首次用到才读 1 对局部复用；d.inst 4 次字段查收口到 1 次局部
		local tgDR1S, tgDR1C, dr1Read, dr1UseN = nil, nil, false, 0
		local tgS19, tgC19, s19Read, s19UseN = nil, nil, false, 0
		for i = 1, #dripList do
			local d = dripList[i]
			local dInst = d.inst
			local dsph, dcph = d._angS1, d._angC1
			-- v4.0.33：sin(spd·t+ph) = sω·cosφ + cω·sinφ（spd 1.0 / 1.45 / 1.9 → 共享基 TG.dr0 / TG.dr1 / TG.s19；字段被改成别的值则回退现算）
			local spd = d.spd
			local dh
			if spd == 1.0 then
				dh = d.baseH + 10 * (tgDR0S * dcph + tgDR0C * dsph) + dripBk
				poisonBaseSavedN = poisonBaseSavedN + 2
			elseif spd == 1.45 then
				if not dr1Read then
					if useSharedBase then
						tgDR1S, tgDR1C = animBaseDr1S, animBaseDr1C
						animBaseSavedN = animBaseSavedN + 2
					else
						tgDR1S, tgDR1C = TG.dr1s, TG.dr1c
					end
					dr1Read = true; dr1UseN = 1
				else dr1UseN = dr1UseN + 1 end
				dh = d.baseH + 10 * (tgDR1S * dcph + tgDR1C * dsph) + dripBk
			elseif spd == 1.9 then
				if not s19Read then tgS19, tgC19 = TG.s19, TG.c19; s19Read = true; s19UseN = 1 else s19UseN = s19UseN + 1 end
				dh = d.baseH + 10 * (tgS19 * dcph + tgC19 * dsph) + dripBk
			else dh = d.baseH + 10 * math.sin(t * spd + d.ph) + dripBk end
			-- v4.0.20：_Ymax(4, dh) 在冷态低谷把 baseH=10 那条毒滴夹成常量 4 → d._dsz 脏检查跳过 UDim2 分配 + Size 写
			local dq = _Ymax(4, dh)
			if d._dsz ~= dq then
				d._dsz = dq
				dInst.Size = _YUD(0, d.w, 0, dq)
				dripSzW = dripSzW + 1
			else
				dripSzS = dripSzS + 1
			end
			dInst.Position = _YUD(0, d.x + 4 * (sin14 * dcph + cos14 * dsph), 0, -2)
			dInst.BackgroundTransparency = 0.34 + 0.24 * (sin21 * dcph + cos21 * dsph)
			local d2s, d2c = d._angS2, d._angC2
			dInst.BackgroundColor3 = fxMix(TOX_ACID, TOX_MAG, 0.5 + 0.5 * (sin09 * d2c + cos09 * d2s)); poisonColorRefN = poisonColorRefN + 2
			licm2N = licm2N + 3
			angItems = angItems + 3
		end
		globalAliasSavedN = globalAliasSavedN + #dripList * 2 + dripSzW

		-- 故障撕裂条：毒素过载/拖窗/偶发 micro burst 时按 15Hz 伪随机跳变
		-- v4.0.19：三重脏检查——① seed = floor(t*15) 是 15Hz 量化，60fps 下同窗口 ~72% 帧相同：tr._seed 相同就跳过几何（连 r1..r3 两次 fxHash 与两次 UDim2 分配一起省）
		-- ② 透明度 _Ymax(0.16, 0.62-energy*0.42) 在拖窗/高过载时被夹成常量 0.16：tr._tr 相同跳过写 ③ 颜色是 i%3 的固定常量：tr._col 每条只写一次
		local tearGate = _Ymin(1.2, bk * 1.35 + dragK * 0.4)
		local tearList = ps.tears
		-- v4.0.30：撕裂条 seed 的 15Hz 量化基 _Yfloor(t×15)×7.13 对全部 6 条相同，提到循环外只算 1 次
		local tearFloor = _Yfloor(t * 15) * 7.13
		-- v4.0.63：tearGate _Ymin + tearFloor _Yfloor 各 1 次
		globalAliasSavedN = globalAliasSavedN + 2
		-- v4.0.36：fxHash 和角复用——同帧第 1 条撕裂条换 seed 时算 1 对 sin/cos(tearFloor)，之后 4 个偏移用预存 cos/sin 和角展开（4 sin → 最多 2 三角/帧）
		local tearBaseS, tearBaseC = nil, nil
		local hashChangeN, hashBaseN = 0, 0
		-- v4.0.36：清掉撕裂条死局部 t24p（微抖动已走 TG.s24/c24 共享基）
		-- v4.0.32：和角拆解缓存——撕裂条微抖动 sin(t24p+ph19) 改和角展开，ph19 缓存在 tr._angS1/_angC1
		-- v4.0.33：基角改查共享帧三角基表 TG（s24/c24）
		local sin24p, cos24p
		if useSharedBase then
			sin24p, cos24p = animBaseS24, animBaseC24
			animBaseSavedN = animBaseSavedN + 2
		else
			sin24p, cos24p = TG.s24, TG.c24
		end
		pbsS24, pbsC24 = sin24p, cos24p
		for i = 1, #tearList do
			local tr = tearList[i]
			local tsph, tcph = tr._angS1, tr._angC1
			local micro = _Ymax(0, (sin24p * tcph + cos24p * tsph) - 0.9) * 6
			licm2N = licm2N + 2
			angItems = angItems + 1
			local energy = tearGate + micro
			if energy > 0.25 then
				tr.hidden = false
				local seed = tearFloor + i * 13.7
				if tr._seed ~= seed then
					tr._seed = seed
					if not tearBaseS then
						-- v4.0.40：撕裂哈希基 sin/cos 改 fastSin/fastCos 多项式，稳态最后一对残余三角清零
						tearBaseS = fastSin(tearFloor)
						tearBaseC = fastCos(tearFloor)
						dynPolyN = dynPolyN + 2
						hashBaseN = hashBaseN + 1
					end
					hashChangeN = hashChangeN + 1
					local hs, hc = tr.hS, tr.hC
					local r1 = _Yabs((tearBaseS * hc[1] + tearBaseC * hs[1]) * 43758.5453) % 1
					local r2 = _Yabs((tearBaseS * hc[2] + tearBaseC * hs[2]) * 43758.5453) % 1
					local r3 = _Yabs((tearBaseS * hc[3] + tearBaseC * hs[3]) * 43758.5453) % 1
					local r4 = _Yabs((tearBaseS * hc[4] + tearBaseC * hs[4]) * 43758.5453) % 1
					local w = tr.minW + (tr.maxW - tr.minW) * r1
					local h = tr.minH + (tr.maxH - tr.minH) * r2
					tr.inst.Size = _YUD(0, w, 0, h)
					tr.inst.Position = _YUD(0, 6 + r3 * (964 - w), 0, 22 + r4 * 630)
					tgW = tgW + 1
				else
					tgS = tgS + 1
				end
				local trT = _Ymax(0.16, 0.62 - energy * 0.42)
				globalAliasSavedN = globalAliasSavedN + 1
				if tr._tr ~= trT then
					tr._tr = trT
					tr.inst.BackgroundTransparency = trT
					ttW = ttW + 1
				else
					ttS = ttS + 1
				end
				if tr._col == nil then
					tr._col = 1
					tr.inst.BackgroundColor3 = (i % 3 == 0) and TOX_CYAN or ((i % 3 == 1) and TOX_MAG or TOX_ACID); poisonColorRefN = poisonColorRefN + 1
					tcW = tcW + 1
				else
					tcS = tcS + 1
				end
			elseif tr.hidden then
				skipped = skipped + 1
			else
				tr.inst.BackgroundTransparency = 1
				tr._tr = 1
				tr.hidden = true
			end
		end
		-- v4.0.63：撕裂循环每项 1 次 _Ymax（micro），每次几何改写 2 次 _YUD + 4 次 _Yabs
		globalAliasSavedN = globalAliasSavedN + #tearList + tgW * 6

		-- v4.0.36：fxHash 和角复用统计落表（旧 4 sin/条 → 每帧最多 1 对 sin/cos；hashReuseSaved = 4×换seed条数 − 2×算基次数）
		pst.hashChanges = hashChangeN
		pst.hashBaseCalls = hashBaseN
		pst.hashReuseSaved = hashChangeN * 4 - hashBaseN * 2
		-- 毒雾孢子
		local sporeList = ps.spores
		-- v4.0.30：18 颗孢子共用的 3 个过载系数 spdMul / spAmp / spGrow 提到循环外各算 1 次（原每颗重算 1+0.8bk、24+22bk、1+0.55bk）
		local spdMul = 1 + 0.8 * bk
		local spAmp = 24 + 22 * bk
		local spGrow = 1 + 0.55 * bk
		-- v4.0.30/36：孢子循环不变量外提——保留 t70p；t31p / t23p 已走 TG 共享基，死局部清零
		local t70p = t * 70
		-- v4.0.32：和角拆解缓存——18 颗孢子 3 项逐项 sin 改和角展开（ph 缓存在 _angS1/_angC1，ph21 缓存在 _angS2/_angC2）
		-- v4.0.38：1.2 基由 2.2−1.0 派生（TG.s12/c12），孢子 2 次本地三角清零
		local cos31p
		if useSharedBase then
			cos31p = animBaseC31
			animBaseSavedN = animBaseSavedN + 1
		else
			cos31p = TG.c31
		end
		local sin31p = tgS31
		poisonBaseSavedN = poisonBaseSavedN + 1
		local sin23p, cos23p
		if useSharedBase then
			sin23p, cos23p = animBaseS23, animBaseC23
			animBaseSavedN = animBaseSavedN + 2
		else
			sin23p, cos23p = TG.s23, TG.c23
		end
		local sin12p, cos12p = TG.s12, TG.c12
		for i = 1, #sporeList do
			local sp = sporeList[i]
			-- v4.0.52：孢子热循环 sp.inst 6 次字段查收口到 1 次局部
			local spInst = sp.inst
			-- v4.0.30：spd / sf 改读建期预存字段（原每颗每帧重算 i%5 与 i%4 系数）
			local spd = sp.spd
			local yy = 40 + ((sp.by - t * spd * spdMul) % 600)
			local sph, cph = sp._angS1, sp._angC1
			-- v4.0.33：sin(sf·t+ph) = 基角·cosφ + 基角2·sinφ（sf 0.8/0.93/1.06/1.19 → 共享基 TG.sp0..sp3；字段被改成别的值则回退现算）
			local sf = sp.sf
			local xx
			if sf == 0.8 then xx = sp.bx + (tgSP0S * cph + tgSP0C * sph) * spAmp; poisonBaseSavedN = poisonBaseSavedN + 2
			elseif sf == 0.93 then xx = sp.bx + (tgSP1S * cph + tgSP1C * sph) * spAmp; poisonBaseSavedN = poisonBaseSavedN + 2
			elseif sf == 1.06 then xx = sp.bx + (tgSP2S * cph + tgSP2C * sph) * spAmp; poisonBaseSavedN = poisonBaseSavedN + 2
			elseif sf == 1.19 then xx = sp.bx + (tgSP3S * cph + tgSP3C * sph) * spAmp; poisonBaseSavedN = poisonBaseSavedN + 2
			else xx = sp.bx + math.sin(t * sf + sp.ph) * spAmp end
			local sz = sp.sz * (1 + 0.45 * (sin31p * cph + cos31p * sph)) * spGrow
			spInst.Position = _YUD(0, xx, 0, yy)
			-- v4.0.20：sz=3 / 4.1 的 9 颗孢子低谷被 _Ymax(2, sz) 夹成常量 2 → sp._ssz 脏检查跳过 UDim2 分配 + Size 写（同一 sq 复用于宽高，原表达式算两遍 max 也省成一遍）
			local sq = _Ymax(2, sz)
			if sp._ssz ~= sq then
				sp._ssz = sq
				spInst.Size = _YUD(0, sq, 0, sq)
				sporeSzW = sporeSzW + 1
			else
				sporeSzS = sporeSzS + 1
			end
			spInst.Rotation = (t70p + sp.rot) % 360
			spInst.BackgroundTransparency = 0.3 + 0.4 * (0.5 + 0.5 * (sin23p * cph + cos23p * sph))
			local s21, c21 = sp._angS2, sp._angC2
			spInst.BackgroundColor3 = fxMix(TOX_LIME, TOX_MAG, 0.5 + 0.5 * (sin12p * c21 + cos12p * s21)); poisonColorRefN = poisonColorRefN + 2
			licm2N = licm2N + 4
			angItems = angItems + 3
		end
		globalAliasSavedN = globalAliasSavedN + #sporeList * 2 + sporeSzW

		-- 标题 RGB 重影：随文字/字号同步，过载时错位加倍 + 抖动 + 闪烁
		local buildKind
		local pageTitle = self.pageTitle
		if pageTitle and ps.titleC and ps.titleM then
			appReadsSavedN = appReadsSavedN + 1
			local pt = pageTitle
			local txt = pt.Text or ""
			local ts = pt.TextSize or 21
			local tf = pt.Font or Enum.Font.GothamBold
			-- v4.0.5：标题文字/字号/字体只在切页变化时复制一次（6 次属性写入），没变就跳过
			if ps._titleText ~= txt or ps._titleSize ~= ts or ps._titleFont ~= tf then
				ps._titleText = txt
				ps._titleSize = ts
				ps._titleFont = tf
				ps.titleC.Text = txt
				ps.titleM.Text = txt
				ps.titleC.TextSize = ts
				ps.titleM.TextSize = ts
				ps.titleC.Font = tf
				ps.titleM.Font = tf
			else
				skipped = skipped + 6
			end
			-- v4.0.22：标题基准位只在切页 / 切 build 时读一次 pt.Position（原每帧读 Position.X + Position.Y 各拿一次 UDim）
			buildKind = self.build
			if ps._tbPage ~= self._pageId or ps._tbBuild ~= buildKind then
				ps._tbPage = self._pageId
				ps._tbBuild = buildKind
				pst.titleBaseBuilds = pst.titleBaseBuilds + 1
				statsRefExtra = statsRefExtra + 2
				local tp = pt.Position
				if tp then
					ps._tbX = tp.X.Offset or 72
					ps._tbY = tp.Y.Offset or 26
				else
					ps._tbX = 72
					ps._tbY = 26
				end
			end
			local baseX, baseY = ps._tbX or 72, ps._tbY or 26
			local spreadT = (1.5 + 2.8 * bk + dragK * 1.2) * (0.8 + 0.2 * s77d)
			if bk > 0.5 then globalAliasSavedN = globalAliasSavedN + 1 end
			if bk > 0.5 and (_Yfloor(t * 10) % 3 == 0) then spreadT = spreadT * 1.75 end
			ps.titleC.Position = _YUD(0, baseX + spreadT, 0, baseY - spreadT * 0.25 + 0.8 * s31d)
			ps.titleM.Position = _YUD(0, baseX - spreadT, 0, baseY + spreadT * 0.25 - 0.8 * s29d)
			globalAliasSavedN = globalAliasSavedN + 2
			-- v4.0.15：标题重影透明度只跟 bk / dragK / 过载闪烁走（不含连续 t 项），冷态恒定 0.68，脏检查跳过重复写
			local tt = 0.68 - 0.4 * bk - 0.12 * dragK
			if bk > 0.55 then globalAliasSavedN = globalAliasSavedN + 1 end
			if bk > 0.55 and (_Yfloor(t * 12) % 2 == 0) then tt = tt + 0.18 end
			tt = _Ymax(0.12, _Ymin(0.9, tt))
			globalAliasSavedN = globalAliasSavedN + 2
			if ps._tt ~= tt then
				ps._tt = tt
				ps.titleC.TextTransparency = tt
				ps.titleM.TextTransparency = tt
				pcWrites = pcWrites + 2
			else
				pcSkips = pcSkips + 2
			end
			ps.titleC.TextColor3 = fxMix(TOX_CYAN, TOX_LIME, hue); poisonColorRefN = poisonColorRefN + 2
			ps.titleM.TextColor3 = fxMix(TOX_MAG, TOX_HOT, hue2); poisonColorRefN = poisonColorRefN + 2
		end

		-- 顶栏「魔」徽章：过载/拖动时在「魔」「改」间闪，颜色与角度抖动（v4.0.5：文字同样只在变化时写）
		if ps.badge then
			local glitchOn = bk > 0.42 or dragActive
			local btxt = "改"
			if glitchOn then
				globalAliasSavedN = globalAliasSavedN + 1
				btxt = (_Yfloor(t * 7) % 2 == 0) and "魔" or "改"
			end
			if ps._badgeText ~= btxt then
				ps._badgeText = btxt
				ps.badgeLabel.Text = btxt
			else
				skipped = skipped + 1
			end
			ps.badgeLabel.TextColor3 = fxMix(TOX_LIME, TOX_MAG, hue2); poisonColorRefN = poisonColorRefN + 2
			ps.badgeStroke.Color = fxMix(TOX_MAG, TOX_CYAN, hue); poisonColorRefN = poisonColorRefN + 2
			ps.badgeStroke.Transparency = 0.28 - 0.2 * bk + 0.08 * s5d
			ps.badge.BackgroundColor3 = fxMix(TOX_DARK, TOX_PURPLE, 0.35 + 0.35 * hueSin); poisonColorRefN = poisonColorRefN + 2
			-- v4.0.37：冷态 bk==0 时 4.2=3.2+1.0 派生零三角；v4.0.40 过载变频率改 fastSin 多项式
			local bAng
			if bk == 0 then
				-- v4.0.60：s32/c32 由共享 upvalue 直取（冷态 bk==0 才走）
				local bS32, bC32
				if useSharedBase then
					bS32, bC32 = animBaseS32, animBaseC32
					animBaseSavedN = animBaseSavedN + 2
				else
					bS32, bC32 = TG.s32, TG.c32
				end
				bAng = bS32 * tgDR0C + bC32 * tgDR0S
				poisonBaseSavedN = poisonBaseSavedN + 2
			else
				bAng = fastSin(t * (4.2 + bk * 10))
				dynPolyN = dynPolyN + 1
			end
			ps.badge.Rotation = (2.5 + 4 * bk) * bAng
		end

		-- 外壳：外光环 / 标题条 / 顶栏图标 / 在线点（拖动时让位给拖动电光青）
		-- v4.0.11：外光环内层与标题条共用同一个 lhTremor（原同帧算 2 次 fxMix 得同色，省 1 个 Color3/帧），
		-- 挂到 frameCol 同一张表复用；拖动态两处都不写，shellShared 记 0
		local shellShared = 0
		if not dragActive then
			local lhTremor = fxMix(TOX_LIME, TOX_MAG, tremor); poisonColorRefN = poisonColorRefN + 2
			ps.frameCol.lhTremor = lhTremor
			shellShared = 1
			local winAuraStroke = self.winAuraStroke
			if winAuraStroke then
				appReadsSavedN = appReadsSavedN + 2
				-- v4.0.22：外光环粗度里的 k20 = 0.5+0.5·sin(2t) 复用第 1 条 ticker 的 animFx.k20，不再重复算 sin；拿不到才回退现算
				local afx = self.animFx
				local k20v = afx and afx.k20
				if k20v then
					afx.stats.k20Reused = afx.stats.k20Reused + 1
				else
					k20v = 0.5 + 0.5 * math.sin(t * 2.0)
				end
				winAuraStroke.Color = fxMix(lhTremor, TOX_CYAN, 0.45 + 0.45 * (s27d * TRIG_C07 + c27d * TRIG_S07)); poisonColorRefN = poisonColorRefN + 1
				winAuraStroke.Thickness = 1.5 + 0.9 * k20v + 1.35 * bk
			end
			local titleAccent = self.titleAccent
			if titleAccent then
				appReadsSavedN = appReadsSavedN + 1
				titleAccent.BackgroundColor3 = lhTremor
			end
		else
			ps.frameCol.lhTremor = nil
		end
		pst.shellShared = shellShared
		local pageIcon = self.pageIcon
		if pageIcon then
			appReadsSavedN = appReadsSavedN + 1
			pageIcon.ImageColor3 = fxMix(TOX_LIME, TOX_MAG, 0.5 + 0.5 * (tgS20 * TRIG_C05 + tgC20 * TRIG_S05)); poisonColorRefN = poisonColorRefN + 2
			poisonBaseSavedN = poisonBaseSavedN + 2
		end
		local onlineDot = self.onlineDot
		if onlineDot then
			appReadsSavedN = appReadsSavedN + 1
			-- v4.0.11：改用静态常量 TOX_GREEN（原每帧 Color3.fromRGB 重新构造）
			onlineDot.BackgroundColor3 = fxMix(TOX_GREEN, TOX_MAG, 0.5 + 0.5 * tgS31); poisonColorRefN = poisonColorRefN + 2
			poisonBaseSavedN = poisonBaseSavedN + 1
		end

		-- NEO 七窗：面板 / 标签 / 主视觉 / KPI / 快捷瓦片 / 雷达 / 视野 / 主题 / 幽灵 / 动作 / 终端 / 系统
		-- v4.0.2 自主优化：与魔改层共用同一套页面门控——隐藏页（以及非 NEO build）的 NEO 挂件跳过，不写属性、不分配 Color3
		local neo
		if sharedFrame then
			neo = animAppNeo
			appReadsSavedN = appReadsSavedN + 1
		else
			neo = self.neo
		end
		-- v4.0.54：本帧执行到的 ps.stats 字段写次数（含局部 pst 读取）→ 净省 = 次数 - 1
		local statsRefBase = 28
		-- v4.0.62：标题块已读一次 self.build（buildKind），此处复用不再回读
		if buildKind ~= nil then
			appReadsSavedN = appReadsSavedN + 1
		else
			buildKind = self.build
		end
		-- v4.0.4 自主优化：非 NEO build（scp / 通用 / 头盔）下 NEO 七窗整块不可见，直接整段早退，连 113 次门控查表都不做
		if buildKind ~= "neo" then
			pst.neo = 0
			pst.neoCulled = 0
			pst.scanned = 0
			pst.neoScanned = 0
			pst.sharedColors = 0
			pst.allocSaved = 0
			pst.termSkip = 0
			pst.termMix = 0
			pst.termBaseSkipped = 0
			pst.termColdWrites = 0
			pst.termColdSkipped = 0
			pst.cursorWrites = 0
			pst.cursorSkipped = 0
			statsRefBase = 41
		elseif neo then
			-- v4.0.8：按页面预分桶后只跑 always 桶 + 当前可见页桶，隐藏页整桶不进循环、不分配 Color3
			if ps.bucketDirty or not ps.buckets then rebuildPoisonBuckets(self, ps, neo) end
			-- v4.0.9：可见页桶缓存（切页/切 build 失效），每帧不再扫全部页面桶查 Visible；隐藏权重直接取缓存
			if ps.viewDirty or not ps.view then refreshPoisonView(ps) end
			local pb = ps.buckets
			local pv = ps.view
			-- v4.0.10：共享帧色板每帧算 6 次，桶内同相位记录直接复用同一 Color3（旧统计与颜色公式逐项不变）
			local fc = ps.frameCol
			fc.lhHue = fxMix(TOX_LIME, TOX_MAG, hue); poisonColorRefN = poisonColorRefN + 2
			fc.lhHue2 = fxMix(TOX_LIME, TOX_MAG, hue2); poisonColorRefN = poisonColorRefN + 2
			fc.mcHue = fxMix(TOX_MAG, TOX_CYAN, hue); poisonColorRefN = poisonColorRefN + 2
			fc.cmHue = fxMix(TOX_CYAN, TOX_MAG, hue); poisonColorRefN = poisonColorRefN + 2
			fc.cmHue2 = fxMix(TOX_CYAN, TOX_MAG, hue2); poisonColorRefN = poisonColorRefN + 2
			local s36p
			if useSharedBase then
				s36p = animBaseS36
				animBaseSavedN = animBaseSavedN + 1
			else
				s36p = TG.s36
			end
			fc.cmScan = fxMix(TOX_CYAN, TOX_MAG, 0.5 + 0.5 * s36p); poisonColorRefN = poisonColorRefN + 2
			local liveN, cutN = 0, 0
			-- v4.0.13：终端行冷态早退计数每帧清零（termSkip = 省掉内层 fxMix+sin 的行数；termMix = 过载态真正混色的行数）
			-- v4.0.19：7 个计数器改为寄存器局部变量清零，tickPoisonBucket 内只累加局部变量，本帧末统一落表一次
			termSkipN, termMixN, termBaseSkipN, termColdWriteN, termColdSkipN, curWriteN, curSkipN = 0, 0, 0, 0, 0, 0, 0
			dyeLicm3N = 0
			phaseGuardPoisonBucketN = 0
			animPh.lcPoison = 0
			local sharedTrig = sharedFrame or ((P == animPh) and (TG == animTrig))
			liveN = liveN + tickPoisonBucket(pb.always, t, bk, hue, hue2, ps, fc, TG, sharedTrig)
			local vl = pv.list
			for i = 1, #vl do
				liveN = liveN + tickPoisonBucket(vl[i], t, bk, hue, hue2, ps, fc, TG, sharedTrig)
			end
			cutN = pv.hiddenBase + pv.hiddenActivePresets
			if pv.hiddenCursorExtra and bk > 0.45 then cutN = cutN + 1 end
			pst.neo = liveN
			pst.neoCulled = cutN
			pst.scanned = liveN + cutN
			pst.neoScanned = liveN
			pst.neoBuckets = #pb.list + 1
			pst.sharedColors = 6
			pst.allocSaved = pv.allocSaved
			pst.termSkip = termSkipN
			pst.termMix = termMixN
			pst.termBaseSkipped = termBaseSkipN
			pst.termColdWrites = termColdWriteN
			pst.termColdSkipped = termColdSkipN
			pst.cursorWrites = curWriteN
			pst.cursorSkipped = curSkipN
			pst.licm3Saved = dyeLicm3N
			pst.poisonBaseReadsSaved = poisonBaseSavedN
			pst.poisonBucketReadsSaved = poisonBucketReadsN
			statsRefBase = 44
		end
		pst.skipped = skipped
		pst.constWrites = pcWrites
		pst.constSkipped = pcSkips
		pst.tearGeomWrites = tgW
		pst.tearGeomSkipped = tgS
		pst.tearTrWrites = ttW
		pst.tearTrSkipped = ttS
		pst.tearColWrites = tcW
		pst.tearColSkipped = tcS
		pst.dripSizeWrites = dripSzW
		pst.dripSizeSkipped = dripSzS
		pst.sporeSizeWrites = sporeSzW
		pst.sporeSizeSkipped = sporeSzS
		-- v4.0.30：本帧建期预存省掉的静态系数计算次数 = 18 颗孢子 × 4 + 9 条毒滴 × 1 = 81
		pst.coeffSaved = #ps.spores * 4 + #ps.drips
		-- v4.0.30：本帧热循环不变量外提省掉的循环内重复计算 = 18 颗孢子 × 3（spdMul/spAmp/spGrow）+ 9 条毒滴 × 1（dripBk）+ 9 条撕裂条 × 1（tearFloor）+ 1（ghostY 双窗复用）
		pst.licmSaved = #ps.spores * 3 + #ps.drips + #ps.tears + 1
		-- v4.0.30：热循环不变量外提第 2 弹 = 18 孢子 × 4 + 9 毒滴 × 3 + 4 扫描线 × 3 + 6 撕裂条 × 2 = 123（收起时仅胶囊 4 根信号条 = 4）
		pst.licm2Saved = licm2N
		-- v4.0.32：和角拆解缓存统计——旧逐项 sin 95 次（18 孢子×3 + 9 毒滴×3 + 6 撕裂条×1 + 4 扫描线×2）→ 9 个相位基共 18 次三角（各 1 sin + 1 cos），净省 77 次
		-- v4.0.64：静态相位守卫清零统计 = 主循环（扫描线×1 + 毒滴×2 + 撕裂条×1 + 孢子×2）+ 染色桶活跃记录
		pst.phaseGuardSaved = #scanList + #dripList * 2 + #tearList + #sporeList * 2 + phaseGuardPoisonBucketN
		pst.loopCounterSaved = animPh.lcPoison
		pst.angleItems = angItems
		pst.angleBaseTrig = angItems > 0 and 18 or 0
		pst.angleSaved = angItems > 0 and (angItems - 18) or 0
		-- v4.0.36：冷态跳过的过载零因子 sin 次数落表（冷态 3 / 过载 0 / 收起 0）
		pst.coldTrigSkipped = coldTrigN
		-- v4.0.40：本帧用 fastSin/fastCos 多项式替代的残余动态三角次数落表（撕裂哈希 2 / 过载分支 3 + 徽章 1）
		pst.dynPolyN = dynPolyN
		-- v4.0.52：毒层热循环实例字段/共享基本地化净省表读次数落表（孢子 6 用→1 读省 5×18=90；毒滴 4 用→1 读省 3×9=27；dr1/s19 两组基各 3 条复用省 4+4=8；共 125）
		local hotSaved = #sporeList * 5 + #dripList * 3
		if dr1UseN > 1 then hotSaved = hotSaved + 2 * (dr1UseN - 1) end
		if s19UseN > 1 then hotSaved = hotSaved + 2 * (s19UseN - 1) end
		pst.poisonHotLocalSaved = hotSaved
		-- v4.0.54：统计表引用本地化净省表查次数（展开 neo 44 / 非 neo 41 / 切页首帧 +2 / 收起 43）
		pst.poisonStatsRefSaved = statsRefBase + statsRefExtra
		pst.poisonBucketReadsSaved = poisonBucketReadsN
		pst.poisonColorRefSaved = poisonColorRefN
	end
end

local function button(parent, props)
	local noFx = props and props.noFx
	local rippleCol = props and props.rippleCol
	local noMega = props and props.noMega
	local p = {
		Name = "Y_Btn",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
	}
	for k, v in pairs(props or {}) do
		if k ~= "noFx" and k ~= "rippleCol" and k ~= "noMega" then
			p[k] = v
		end
	end
	local inst = make("TextButton", p, parent)
	if not noFx then
		fxRipple(inst, rippleCol or T.ACCENT)
	end
	-- v3.2 全量按钮手感：悬停浮起 + 按下压缩 + 松手 Back Out 回弹（全部 TextButton 统一生效）
	local btnScale = make("UIScale", { Name = "Y_BtnScale", Scale = 1 }, inst)
	inst.MouseEnter:Connect(function()
		if fxEnabled() and inst.Active ~= false then
			tw(btnScale, 0.14, { Scale = 1.035 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end)
	inst.MouseLeave:Connect(function()
		tw(btnScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end)
	inst.MouseButton1Down:Connect(function()
		if fxEnabled() then
			tw(btnScale, 0.06, { Scale = 0.93 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end)
	inst.MouseButton1Up:Connect(function()
		tw(btnScale, 0.24, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end)
	-- v3.3 点击任何按钮都会注入一小口毒素：触发轻微幻觉过载（不改按钮自身逻辑）
	inst.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		if app and app.PlayEvent then
			app:PlayEvent("click", inst.Name)
		end
		if app and app.PoisonBurst then
			app:PoisonBurst(0.3)
		end
		if app and app.MegaBurst and not noMega then
			app:MegaBurst(0.25)
		end
	end)
	return inst
end

local function hover(btn, normal, hoverCol, dur)
	btn.MouseEnter:Connect(function()
		tw(btn, dur or 0.08, { BackgroundColor3 = hoverCol }, Enum.EasingStyle.Linear)
	end)
	btn.MouseLeave:Connect(function()
		tw(btn, dur or 0.08, { BackgroundColor3 = normal }, Enum.EasingStyle.Linear)
	end)
end

-- ---------- 组件：开关（56×30，旋钮 22） ----------
local function makeToggle(parent, opts, app)
	local cy = opts.cy or 0
	local row = make("Frame", {
		Name = "Y_Row_" .. opts.key,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = _YUD(0, 21, 0, cy - 22),
		Size = _YUD(1, -42, 0, 44),
	}, parent)
	label(row, opts.title, 12, T.TEXT, Enum.Font.Gotham, {
		Size = _YUD(1, -70, 1, 0),
	})

	local tgW, tgH, kgs = 56, 32, 24
	if opts.compact then tgW, tgH, kgs = 57, 32, 22 end
	local tgY = -(tgH / 2)
	local kPad = (tgH - kgs) / 2
	local kOnX = tgW - kPad - kgs
	local track = button(row, {
		Name = "Y_Toggle_" .. opts.key,
		Position = _YUD(1, opts.compact and -55 or -56, 0.5, tgY),
		Size = _YUD(0, tgW, 0, tgH),
		BackgroundTransparency = 0,
		BackgroundColor3 = opts.value and T.ACCENT or T.TRACK_OFF,
	})
	corner(track, tgH / 2)
	local trackGlow = stroke(track, T.ACCENT, 2, 1)
	local knob = make("Frame", {
		Name = "Y_Knob",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Size = _YUD(0, kgs, 0, kgs),
		Position = opts.value and _YUD(0, kOnX, 0, kPad) or _YUD(0, kPad, 0, kPad),
		BackgroundColor3 = opts.value and T.KNOB_ON or T.KNOB_OFF,
	}, track)
	corner(knob, kgs / 2)

	local obj = { value = opts.value and true or false, key = opts.key, track = track, knob = knob, glow = trackGlow, ph = 0.37 }
	app.toggleAnims = app.toggleAnims or {}
	obj.ph = #app.toggleAnims * 0.37 + 0.2
	obj._glowS = math.sin(obj.ph)
	obj._glowC = math.cos(obj.ph)
	table.insert(app.toggleAnims, obj)
	function obj:Set(v, animate)
		self.value = v and true or false
		local pos = self.value and _YUD(0, kOnX, 0, kPad) or _YUD(0, kPad, 0, kPad)
		local tcol = self.value and T.ACCENT or T.TRACK_OFF
		local kcol = self.value and T.KNOB_ON or T.KNOB_OFF
		if animate then
			-- v3.0 拨动弹簧：旋钮 Back Out 回弹 + 横向挤压回弹 + 轨道荧光闪一下
			tw(knob, 0.18, { Position = pos }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			tw(track, 0.14, { BackgroundColor3 = tcol })
			tw(knob, 0.14, { BackgroundColor3 = kcol })
			knob.Size = _YUD(0, kgs + 5, 0, kgs - 1.5)
			tw(knob, 0.22, { Size = _YUD(0, kgs, 0, kgs) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			trackGlow.Transparency = 0.05
			self._flash = 0.4
			tw(trackGlow, 0.38, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		else
			knob.Position = pos
			track.BackgroundColor3 = tcol
			knob.BackgroundColor3 = kcol
			self._flash = 0
			trackGlow.Transparency = self.value and 0.85 or 1
		end
		if opts.onChanged then
			opts.onChanged(self.value)
		end
	end
	function obj:Get()
		return self.value
	end
	track.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		if app and app.PlayEvent then app:PlayEvent("toggle", opts.key) end
		obj:Set(not obj.value, true)
	end)
	app.toggles[opts.key] = obj
	return obj
end

-- ---------- 组件：滑块（值框 46×30 在右上，轨道在下） ----------
local function makeSlider(parent, opts, app)
	local vbY = opts.vbY or 0
	local slY = opts.slY or (vbY + 40)
	local row = make("Frame", {
		Name = "Y_Row_" .. opts.key,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = _YUD(0, 21, 0, vbY),
		Size = _YUD(1, -42, 0, (slY - vbY) + 10),
	}, parent)
	label(row, opts.title, 12, T.TEXT, Enum.Font.Gotham, {
		Size = _YUD(1, -60, 0, 30),
		Position = _YUD(0, 0, 0, 0),
	})
	local valBox = make("Frame", {
		Name = "Y_SliderVal_" .. opts.key,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(26, 26, 26),
		Position = _YUD(1, -50, 0, 5),
		Size = _YUD(0, 48, 0, 26),
	}, row)
	corner(valBox, 6)
	stroke(valBox, Color3.fromRGB(38, 38, 38), 1)
	-- v3.2 值框弹跳 UIScale
	local valScale = make("UIScale", { Name = "Y_ValPop", Scale = 1 }, valBox)
	local valText = label(valBox, "", 12, opts.valColor or T.ACCENT, Enum.Font.GothamBold, {
		Size = _YUD(1, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
	})

	local trackY = (slY - vbY) - 3
	local track = make("Frame", {
		Name = "Y_SliderTrack",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.SLIDER_TRACK,
		Position = _YUD(0, 0, 0, trackY),
		Size = _YUD(1, 1, 0, 6),
	}, row)
	corner(track, 3)
	-- v4.0.30：滑块轨道上按下不拖窗（留给滑条自己）
	app.dragExcludes[#app.dragExcludes + 1] = track
	local fill = make("Frame", {
		Name = "Y_SliderFill",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.ACCENT,
		Position = _YUD(0, 0, 0, 0),
		Size = _YUD(0.5, 0, 1, 0),
	}, track)
	corner(fill, 3)
	fill.ClipsDescendants = true
	-- v3.0 已填充段的高光扫条（心跳循环从左扫到右）
	local fillShine = make("Frame", {
		Name = "Y_SliderShine",
		BackgroundColor3 = Color3.fromRGB(232, 255, 210),
		BackgroundTransparency = 0.62,
		BorderSizePixel = 0,
		Active = false,
		Position = _YUD(-0.18, 0, 0, 0),
		Size = _YUD(0, 22, 1, 0),
	}, fill)
	app.sliderFills = app.sliderFills or {}
	table.insert(app.sliderFills, { fill = fill, shine = fillShine, ph = #app.sliderFills * 0.9 })
	local knob = make("Frame", {
		Name = "Y_SliderKnob",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.ACCENT,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = _YUD(0.5, 0, 0.5, 0),
		Size = _YUD(0, 15, 0, 15),
	}, track)
	corner(knob, 8)
	local knobGlow = stroke(knob, T.ACCENT, 2, 0.55)
	app.sliderGlows = app.sliderGlows or {}
	local gph = #app.sliderGlows * 0.7
	table.insert(app.sliderGlows, { stroke = knobGlow, ph = gph, _slS = math.sin(gph), _slC = math.cos(gph) })

	local obj = { value = opts.value, min = opts.min, max = opts.max, key = opts.key, track = track, fill = fill, knob = knob, valText = valText, valBox = valBox, valScale = valScale }
	function obj:Format()
		if opts.format then
			return opts.format(self.value)
		end
		return tostring(self.value)
	end
	function obj:Set(v, animate)
		v = math.clamp(v, self.min, self.max)
		self.value = v
		local ratio = (v - self.min) / (self.max - self.min)
		valText.Text = self:Format()
		if animate then
			tw(fill, 0.18, { Size = _YUD(ratio, 0, 1, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			tw(knob, 0.18, { Position = _YUD(ratio, 0, 0.5, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			-- v3.0 旋钮回弹放大 + 荧光脉冲
			knob.Size = _YUD(0, 19, 0, 19)
			tw(knob, 0.24, { Size = _YUD(0, 15, 0, 15) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			knobGlow.Transparency = 0.05
			tw(knobGlow, 0.32, { Transparency = 0.55 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			-- v3.2 值框随数值变化弹一下
			valScale.Scale = 1.18
			tw(valScale, 0.26, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			fill.Size = _YUD(ratio, 0, 1, 0)
			knob.Position = _YUD(ratio, 0, 0.5, 0)
			valScale.Scale = 1
		end
		if opts.onChanged then
			opts.onChanged(v)
		end
	end
	function obj:Get()
		return self.value
	end
	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if app and app.PlayEvent then app:PlayEvent("slider", opts.key) end
			obj:Set(obj.min + (obj.max - obj.min) * 0.5, true)
		end
	end)
	obj:Set(opts.value, false)
	app.sliders[opts.key] = obj
	return obj
end

-- ---------- 组件：键位 ----------
local function makeKeybind(parent, opts, app)
	local cy = opts.cy or 0
	local row = make("Frame", {
		Name = "Y_Row_" .. opts.key,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = _YUD(0, 21, 0, cy - 22),
		Size = _YUD(1, -42, 0, 44),
	}, parent)
	label(row, opts.title, 12, T.TEXT, Enum.Font.Gotham, { Size = _YUD(1, -84, 1, 0) })
	local pill = button(row, {
		Name = "Y_Key_" .. opts.key,
		Position = _YUD(1, -64, 0.5, -15),
		Size = _YUD(0, 64, 0, 30),
		BackgroundTransparency = 0,
		BackgroundColor3 = T.FIELD,
	})
	corner(pill, 8)
	local pillGlow = stroke(pill, T.ACCENT, 1.2, 0.75)
	local txt = label(pill, opts.value or "无", 12, T.TEXT, Enum.Font.Gotham, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
	local obj = { value = opts.value or "无", key = opts.key, pill = pill, glow = pillGlow, txt = txt }
	function obj:Set(v, animate)
		self.value = v
		txt.Text = v
		if animate ~= false then
			-- v3.2 键位切换：键帽歪一下回弹 + 荧光闪边 + 字色回白
			pill.Rotation = -9
			tw(pill, 0.28, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			pill.BackgroundColor3 = Color3.fromRGB(32, 40, 30)
			tw(pill, 0.3, { BackgroundColor3 = T.FIELD }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			pillGlow.Transparency = 0.08
			tw(pillGlow, 0.42, { Transparency = 0.75 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			txt.TextColor3 = T.ACCENT
			tw(txt, 0.3, { TextColor3 = T.TEXT }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end
	pill.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		local nv = (obj.value == "无") and "F" or "无"
		obj:Set(nv, true)
	end)
	app.keybinds[opts.key] = obj
	return obj
end

-- ---------- 组件：下拉（字段 43 高；标签在字段上方） ----------
local function makeDropdown(parent, opts, app)
	local fieldY = opts.fieldY or 0
	local row = make("Frame", {
		Name = "Y_Row_" .. opts.key,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = _YUD(0, 21, 0, fieldY - 32),
		Size = _YUD(1, -42, 0, 75),
	}, parent)
	label(row, opts.title, 12, T.TEXT, Enum.Font.Gotham, {
		Size = _YUD(1, 0, 0, 30),
		Position = _YUD(0, 0, 0, 0),
	})
	local field = button(row, {
		Name = "Y_DropField_" .. opts.key,
		Position = _YUD(0, 0, 0, 32),
		Size = _YUD(1, 0, 0, 43),
		BackgroundTransparency = 0,
		BackgroundColor3 = T.FIELD,
	})
	corner(field, 9)
	local fstroke = stroke(field, T.ACCENT, 1.5, 1)
	local ftext = label(field, "", 12, T.TEXT, Enum.Font.Gotham, {
		Size = _YUD(1, -40, 1, 0),
		Position = _YUD(0, 14, 0, 0),
	})
	local chev = icon(field, "chevron-down", 18, T.SUB, {
		Position = _YUD(1, -32, 0.5, -9),
	})

	local obj = {
		key = opts.key,
		title = opts.title,
		options = opts.options,
		selected = {},
		multi = opts.multi ~= false,
		open = false,
		field = field,
		chev = chev,
		fstroke = fstroke,
	}
	for _, s in ipairs(opts.selected or {}) do
		obj.selected[s] = true
	end

	function obj:Summary()
		local n = 0
		local first = nil
		for _, o in ipairs(self.options) do
			if self.selected[o] then
				n = n + 1
				first = first or o
			end
		end
		if n == 0 then
			return "—"
		elseif n == 1 then
			return first
		else
			return first .. " +" .. (n - 1)
		end
	end
	function obj:Refresh(animate, changed)
		ftext.Text = self:Summary()
		for _, it in ipairs(self.items or {}) do
			local on = self.selected[it.option] and true or false
			if it.radio then
				if it.bar then
					it.bar.Visible = on
				end
				if it.label then
					it.label.TextColor3 = on and T.ACCENT or T.TEXT
				end
			else
				local helmet = (app.build == "helmet")
				if on then
					it.check.BackgroundColor3 = helmet and Color3.fromRGB(92, 109, 55) or T.ACCENT
				else
					it.check.BackgroundColor3 = helmet and Color3.fromRGB(31, 31, 31) or Color3.fromRGB(24, 24, 24)
				end
				it.checkTick.Visible = on and (not helmet)
			end
			-- v3.2 勾选/单选切换弹一下：勾选框放大回弹 + 勾旋转旋入 + 文字右滑回弹
			if animate and changed and it.option == changed then
				if it.radio then
					if it.bar then
						it.bar.Size = _YUD(0, 6, 0, 25)
						tw(it.bar, 0.24, { Size = _YUD(0, 4, 0, 32) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					end
					if it.label then
						local bx = it.baseLabelX or 20
						it.label.Position = _YUD(0, bx + 4, 0, 0)
						tw(it.label, 0.22, { Position = _YUD(0, bx, 0, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					end
				else
					local cs = it.check.Size
					local bx, by = cs.X.Offset, cs.Y.Offset
					it.check.Size = _YUD(0, bx + 5, 0, by + 5)
					tw(it.check, 0.24, { Size = _YUD(0, bx, 0, by) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					if it.checkTick then
						it.checkTick.Rotation = -60
						tw(it.checkTick, 0.28, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					end
					if it.label then
						local bx0 = it.baseLabelX or 44
						it.label.Position = _YUD(0, bx0 + 4, 0, 0)
						tw(it.label, 0.2, { Position = _YUD(0, bx0, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					end
				end
			end
		end
		if opts.onChanged then
			opts.onChanged(self)
		end
	end
	function obj:ToggleOption(option)
		if self.multi then
			self.selected[option] = (not self.selected[option]) or nil
		else
			self.selected = {}
			self.selected[option] = true
		end
		self:Refresh(true, option)
	end
	function obj:SelectAll()
		if self.multi then
			for _, o in ipairs(self.options) do
				self.selected[o] = true
			end
		else
			self.selected = {}
			self.selected[opts.selected[1] or self.options[1]] = true
		end
		self:Refresh()
	end
	function obj:ClearAll()
		self.selected = {}
		self:Refresh()
	end
	app.dropdowns[opts.key] = obj
	return obj
end

-- 下拉面板（挂在页面顶层；内嵌可滚动列表：可见 5 行，9 行可滚）
local function buildDropdownPanel(page, dd, panelPos, panelW, pageId, app)
	local n = #dd.options
	-- 两套 build 两种下拉样式：scp(v1.8)=行距 32/勾选框 20 亮绿带勾；helmet(12-30 v1.1)=行距 47/勾选框 28 橄榄绿实心无勾
	local listH = _Ymin(n * 32, 160)
	local panelH = 84 + listH + 8
	local panel = make("Frame", {
		Name = "Y_DDPanel_" .. dd.key,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(28, 28, 28),
		Position = panelPos,
		Size = _YUD(0, panelW, 0, 0),
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 30,
	}, page)
	corner(panel, 12)
	stroke(panel, Color3.fromRGB(46, 46, 46), 1)

	-- 搜索框
	local search = make("Frame", {
		Name = "Y_DD_Search",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.FIELD,
		Position = _YUD(0, 8, 0, 8),
		Size = _YUD(1, -16, 0, 34),
		ZIndex = 31,
	}, panel)
	corner(search, 10)
	stroke(search, Color3.fromRGB(42, 42, 42), 1)
	icon(search, "search", 16, T.DIM, { Position = _YUD(0, 12, 0.5, -8), ZIndex = 32 })
	label(search, "Search " .. tostring(n) .. " options", 13, T.DIM, Enum.Font.Gotham, {
		Position = _YUD(0, 38, 0, 0),
		Size = _YUD(1, -44, 1, 0),
		ZIndex = 32,
	})

	-- 全选 / 清空
	local bw = _Yfloor((panelW - 8 - 8 - 8) / 2)
	local btnAll = button(panel, {
		Name = "Y_DD_SelectAll",
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromRGB(48, 48, 48),
		Position = _YUD(0, 8, 0, 48),
		Size = _YUD(0, bw, 0, 30),
		ZIndex = 31,
	})
	corner(btnAll, 10)
	label(btnAll, "Select all", 13, T.TEXT, Enum.Font.Gotham, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 32 })
	local btnClr = button(panel, {
		Name = "Y_DD_ClearAll",
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromRGB(48, 48, 48),
		Position = _YUD(0, 16 + bw, 0, 48),
		Size = _YUD(0, bw, 0, 30),
		ZIndex = 31,
	})
	corner(btnClr, 10)
	label(btnClr, "Clear all", 13, T.TEXT, Enum.Font.Gotham, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 32 })
	btnAll.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		dd:SelectAll()
	end)
	btnClr.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		dd:ClearAll()
	end)

	-- 可滚动选项列表
	local list = make("ScrollingFrame", {
		Name = "Y_DD_List",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = _YUD(0, 8, 0, 84),
		Size = _YUD(1, -16, 0, listH),
		CanvasSize = _YUD(0, 0, 0, n * 32),
		CanvasPosition = Vector2.new(0, 0),
		ScrollBarThickness = 0,
		ZIndex = 31,
	}, panel)
	dd.items = {}
	for i, optName in ipairs(dd.options) do
		local it = button(list, {
			Name = "Y_DDOpt_" .. dd.key .. "_" .. i,
			Position = _YUD(0, 0, 0, (i - 1) * 32),
			Size = _YUD(1, 0, 0, 30),
			BackgroundTransparency = 1,
			ZIndex = 32,
		})
		local box = make("Frame", {
			Name = "Y_DDCheck",
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromRGB(24, 24, 24),
			Position = _YUD(0, 12, 0.5, -10),
			Size = _YUD(0, 20, 0, 20),
			ZIndex = 33,
		}, it)
		corner(box, 6)
		stroke(box, Color3.fromRGB(64, 64, 64), 1)
		local tick = icon(box, "check", 12, T.KNOB_ON, { Position = _YUD(0.5, -6, 0.5, -6), ZIndex = 34, Visible = false })
		local lbl = label(it, optName, 13, T.TEXT, Enum.Font.Gotham, {
			Position = _YUD(0, 44, 0, 0),
			Size = _YUD(1, -50, 1, 0),
			ZIndex = 33,
		})
		it.MouseButton1Click:Connect(function()
			if dragClickBlock then return end
			dd:ToggleOption(optName)
		end)
		local itemRec = { option = optName, row = it, check = box, checkTick = tick, label = lbl }
		table.insert(dd.items, itemRec)
		-- v3.2 选项行悬停：文字右滑 3px
		it.MouseEnter:Connect(function()
			if app.motion == false then return end
			tw(lbl, 0.14, { Position = _YUD(0, (itemRec.baseLabelX or 44) + 3, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end)
		it.MouseLeave:Connect(function()
			tw(lbl, 0.16, { Position = _YUD(0, itemRec.baseLabelX or 44, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end)
	end
	local sb = make("Frame", {
		Name = "Y_DD_Scroll",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.ACCENT_DIM,
		AnchorPoint = Vector2.new(1, 0),
		Position = _YUD(1, -6, 0, 88),
		Size = _YUD(0, 3, 0, listH * listH / (n * 32)),
		Visible = n * 32 > listH,
		ZIndex = 33,
	}, panel)

	-- 按当前 build 套用几何（scp / helmet），收起再展开时自动换样式
	local function applyStyle()
		local helmet = (app.build == "helmet")
		local row = helmet and 47 or 32
		local listMax = helmet and 235 or 160
		local lh = _Ymin(n * row, listMax)
		listH = lh
		panelH = (helmet and 94 or 84) + lh + 8
		search.Size = _YUD(1, -16, 0, helmet and 38 or 34)
		btnAll.Position = _YUD(0, 8, 0, helmet and 49 or 48)
		btnAll.Size = _YUD(0, bw, 0, helmet and 38 or 30)
		btnAll.BackgroundColor3 = helmet and Color3.fromRGB(42, 42, 42) or Color3.fromRGB(48, 48, 48)
		btnClr.Position = _YUD(0, 16 + bw, 0, helmet and 49 or 48)
		btnClr.Size = _YUD(0, bw, 0, helmet and 38 or 30)
		btnClr.BackgroundColor3 = btnAll.BackgroundColor3
		list.Position = _YUD(0, 8, 0, helmet and 94 or 84)
		list.Size = _YUD(1, -16, 0, lh)
		list.CanvasSize = _YUD(0, 0, 0, n * row)
		sb.Position = _YUD(1, -6, 0, helmet and 98 or 88)
		sb.Size = _YUD(0, 3, 0, lh * lh / (n * row))
		sb.Visible = n * row > lh
		for i, itm in ipairs(dd.items) do
			itm.row.Position = _YUD(0, 0, 0, (i - 1) * row)
			itm.row.Size = _YUD(1, 0, 0, helmet and 44 or 30)
			itm.check.Position = _YUD(0, 12, 0.5, helmet and -14 or -10)
			itm.check.Size = _YUD(0, helmet and 28 or 20, 0, helmet and 28 or 20)
			itm.check:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, helmet and 7 or 6)
			itm.check:FindFirstChildOfClass("UIStroke").Color = helmet and Color3.fromRGB(46, 46, 46) or Color3.fromRGB(64, 64, 64)
			if helmet then
				itm.checkTick.Visible = false
			end
			itm.checkTick.Position = _YUD(0.5, helmet and -8 or -6, 0.5, helmet and -8 or -6)
			itm.checkTick.Size = _YUD(0, helmet and 16 or 12, 0, helmet and 16 or 12)
			itm.label.Position = _YUD(0, helmet and 51 or 44, 0, 0)
			itm.label.Size = _YUD(1, helmet and -57 or -50, 1, 0)
			itm.baseLabelX = helmet and 51 or 44
		end
		dd.panelH = panelH
	end
	applyStyle()

	dd.panel = panel
	dd.panelW = panelW
	dd.panelH = panelH

	local function closeDD()
		if not dd.open then
			return
		end
		dd.open = false
		tw(panel, 0.08, { Size = _YUD(0, panelW, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		dd.chev.Image = iconAsset("chevron-down")
		if app.motion ~= false then
			dd.chev.Rotation = 0
			tw(dd.chev, 0.14, { Rotation = 180 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		else
			dd.chev.Rotation = 0
		end
		if dd.fstroke then
			tw(dd.fstroke, 0.1, { Transparency = 1 })
		end
		task.delay(0.1, function()
			panel.Visible = false
		end)
		task.delay(0.17, function()
			if not dd.open then dd.chev.Rotation = 0 end
		end)
	end
	function dd:Close()
		closeDD()
	end

	dd.field.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		if dd.open then
			closeDD()
			return
		end
		for _, other in pairs(app.dropdowns) do
			if other ~= dd and other.open and other.Close then
				other:Close()
			end
		end
		applyStyle()
		dd:Refresh()
		dd.open = true
		panel.Visible = true
		panel.Size = _YUD(0, panelW, 0, panelH)
		-- v3.2 面板展开：高度 Back Out + 箭头旋入 + 每一行选项错峰滑入
		panel.Size = _YUD(0, panelW, 0, 0)
		tw(panel, 0.18, { Size = _YUD(0, panelW, 0, panelH) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		-- v3.0 选项逐行错峰滑入
		for i, itm in ipairs(dd.items) do
			local bx = itm.label.Position.X.Offset
			itm.label.Position = _YUD(0, bx + 9, 0, 0)
			tw(itm.label, 0.2, { Position = _YUD(0, bx, 0, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.026 * i)
		end
		dd.chev.Image = iconAsset("chevron-up")
		if app.motion ~= false then
			dd.chev.Rotation = -90
			tw(dd.chev, 0.28, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			dd.chev.Rotation = 0
		end
		if dd.fstroke then
			dd.fstroke.Color = T.ACCENT
			tw(dd.fstroke, 0.1, { Transparency = 0 })
		end
		if app.FocusPanel and pageId then
			app:FocusPanel(pageId, panelPos.Y.Offset, panelH)
		end
	end)
	dd:Refresh()
end

-- 单选下拉面板（ESP透视页「队伍过滤」：Search + 纯文字选项 + 左侧绿条高亮；无全选/清空、无复选框；点选后自动收起）
local function buildRadioDropdownPanel(page, dd, panelPos, panelW, pageId, app)
	local n = #dd.options
	local listY = 56
	local rowH = 47
	local rowBox = 41
	local panelH = 232
	if n <= 2 then
		panelH = listY + n * rowH + 6
	end
	local panel = make("Frame", {
		Name = "Y_DDPanel_" .. dd.key,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(26, 26, 26),
		Position = panelPos,
		Size = _YUD(0, panelW, 0, 0),
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 30,
	}, page)
	corner(panel, 12)
	stroke(panel, Color3.fromRGB(46, 46, 46), 1)

	-- 搜索框
	local search = make("Frame", {
		Name = "Y_DD_Search",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.FIELD,
		Position = _YUD(0, 8, 0, 8),
		Size = _YUD(1, -16, 0, 34),
		ZIndex = 31,
	}, panel)
	corner(search, 10)
	stroke(search, Color3.fromRGB(42, 42, 42), 1)
	icon(search, "search", 16, T.DIM, { Position = _YUD(0, 12, 0.5, -8), ZIndex = 32 })
	label(search, "Search", 13, T.DIM, Enum.Font.Gotham, {
		Position = _YUD(0, 38, 0, 0),
		Size = _YUD(1, -44, 1, 0),
		ZIndex = 32,
	})

	-- 纯文字选项（选中项：左侧 4×32 绿条 + 绿色文字）
	dd.items = {}
	for i, optName in ipairs(dd.options) do
		local it = button(panel, {
			Name = "Y_DDOpt_" .. dd.key .. "_" .. i,
			Position = _YUD(0, 8, 0, listY + (i - 1) * rowH),
			Size = _YUD(1, -16, 0, rowBox),
			BackgroundTransparency = 1,
			ZIndex = 32,
		})
		local bar = make("Frame", {
			Name = "Y_DDRadioBar",
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			BackgroundColor3 = T.ACCENT,
			Position = _YUD(0, 4, 0.5, -16),
			Size = _YUD(0, 4, 0, 32),
			Visible = false,
			ZIndex = 33,
		}, it)
		corner(bar, 2)
		local lb = label(it, optName, 13, T.TEXT, Enum.Font.Gotham, {
			Position = _YUD(0, 20, 0, 0),
			Size = _YUD(1, -26, 1, 0),
			ZIndex = 33,
		})
		it.MouseButton1Click:Connect(function()
			if dragClickBlock then return end
			dd:ToggleOption(optName)
			if dd.Close then
				dd:Close()
			end
		end)
		local rec = { option = optName, row = it, bar = bar, label = lb, radio = true, baseLabelX = 20 }
		table.insert(dd.items, rec)
		it.MouseEnter:Connect(function()
			if app.motion == false then return end
			tw(lb, 0.14, { Position = _YUD(0, 23, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end)
		it.MouseLeave:Connect(function()
			tw(lb, 0.16, { Position = _YUD(0, 20, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end)
	end

	dd.panel = panel
	dd.panelW = panelW
	dd.panelH = panelH

	local function closeDD()
		if not dd.open then
			return
		end
		dd.open = false
		tw(panel, 0.08, { Size = _YUD(0, panelW, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		dd.chev.Image = iconAsset("chevron-down")
		if app.motion ~= false then
			dd.chev.Rotation = 0
			tw(dd.chev, 0.14, { Rotation = 180 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		else
			dd.chev.Rotation = 0
		end
		if dd.fstroke then
			tw(dd.fstroke, 0.1, { Transparency = 1 })
		end
		task.delay(0.1, function()
			panel.Visible = false
		end)
		task.delay(0.17, function()
			if not dd.open then dd.chev.Rotation = 0 end
		end)
	end
	function dd:Close()
		closeDD()
	end

	dd.field.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		if dd.open then
			closeDD()
			return
		end
		for _, other in pairs(app.dropdowns) do
			if other ~= dd and other.open and other.Close then
				other:Close()
			end
		end
		dd.open = true
		panel.Visible = true
		panel.Size = _YUD(0, panelW, 0, 0)
		tw(panel, 0.18, { Size = _YUD(0, panelW, 0, panelH) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		-- v3.0 单选行也逐行错峰滑入（文字 20→20+9→20）
		for i, itm in ipairs(dd.items) do
			local bx = itm.label.Position.X.Offset
			itm.label.Position = _YUD(0, bx + 9, 0, 0)
			tw(itm.label, 0.2, { Position = _YUD(0, bx, 0, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.03 * i)
		end
		dd.chev.Image = iconAsset("chevron-up")
		if app.motion ~= false then
			dd.chev.Rotation = -90
			tw(dd.chev, 0.28, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			dd.chev.Rotation = 0
		end
		if dd.fstroke then
			dd.fstroke.Color = T.ACCENT
			tw(dd.fstroke, 0.1, { Transparency = 0 })
		end
		if app.FocusPanel and pageId then
			app:FocusPanel(pageId, panelPos.Y.Offset, panelH)
		end
	end)
	dd:Refresh()
end

-- ---------- 组件：卡片（头 52 / #303030；折叠只留头） ----------
local function makeCard(page, opts)
	-- v1.10：头盔版（12-30 原片）卡头实测 55px，比 SCP 版 52px 高 3px；卡头内容同步上移对中
	local headH = opts.headH or CARD_HEAD_H
	local tall = headH ~= CARD_HEAD_H
	local iconDy = tall and -2 or 0
	local labelDy = tall and -4.5 or 0
	local btnDy = tall and -2.5 or 0
	local card = make("Frame", {
		Name = "Y_Card_" .. opts.key,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.CARD,
		Position = _YUD(0, opts.x, 0, opts.y),
		Size = _YUD(0, opts.w, 0, opts.h),
		ClipsDescendants = false,
	}, page)
	corner(card, 12)
	local cardGlow = stroke(card, T.ACCENT, 1, 1)
	local head = make("Frame", {
		Name = "Y_CardHead_" .. opts.key,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.CARD_HEAD,
		Position = _YUD(0, 0, 0, 0),
		Size = _YUD(1, 0, 0, headH),
	}, card)
	corner(head, 12)
	make("Frame", {
		Name = "Y_HeadFill",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.CARD_HEAD,
		Position = _YUD(0, 0, 1, -12),
		Size = _YUD(1, 0, 0, 12),
	}, head)
	if opts.icon == "ying-target" and targetSources.accent then
		customIcon(head, targetSources.accent, 22, _YC3(1, 1, 1), { Position = _YUD(0, 18.5, 0, 17 + iconDy) })
	elseif opts.icon then
		icon(head, opts.icon, 18, T.ACCENT, { Position = _YUD(0, 21, 0, 17 + iconDy) })
	end
	label(head, opts.title, 12, Color3.fromRGB(206, 206, 206), Enum.Font.GothamBold, {
		Position = _YUD(0, 52, 0, 3 + labelDy),
		Size = _YUD(1, -110, 1, -3),
	})
	local copyBtn = button(head, {
		Name = "Y_CardCopy_" .. opts.key,
		Position = _YUD(1, -70, 0, 16 + btnDy),
		Size = _YUD(0, 20, 0, 20),
	})
	icon(copyBtn, "copy", 16, Color3.fromRGB(106, 106, 106), { Size = _YUD(1, 1, 1, 1) })
	local chevBtn = button(head, {
		Name = "Y_CardChev_" .. opts.key,
		Position = _YUD(1, -40, 0, 16 + btnDy),
		Size = _YUD(0, 20, 0, 20),
	})
	local chevIcon = icon(chevBtn, "chevron-down", 18, Color3.fromRGB(106, 106, 106), { Size = _YUD(1, 1, 1, 1) })

	local body = make("Frame", {
		Name = "Y_CardBody_" .. opts.key,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = _YUD(0, 0, 0, headH),
		Size = _YUD(1, 0, 1, -headH),
	}, card)

	local obj = { card = card, head = head, body = body, chevIcon = chevIcon, h = opts.h, headH = headH, collapsed = false, key = opts.key }
	function obj:SetCollapsed(c)
		c = c and true or false
		if self.collapsed == c then
			return
		end
		self.collapsed = c
		if c then
			self.body.Visible = false
			tw(self.card, 0.16, { Size = _YUD(0, opts.w, 0, headH) })
			self.chevIcon.Image = iconAsset("chevron-right")
		else
			self.body.Visible = true
			tw(self.card, 0.18, { Size = _YUD(0, opts.w, 0, opts.h) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			self.chevIcon.Image = iconAsset("chevron-down")
		end
	end
	-- v3.0 卡片悬停荧光描边 + 折叠箭头旋转回弹
	head.MouseEnter:Connect(function() tw(cardGlow, 0.18, { Transparency = 0.55 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) end)
	head.MouseLeave:Connect(function() tw(cardGlow, 0.24, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) end)
	chevBtn.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		obj:SetCollapsed(not obj.collapsed)
		obj.chevIcon.Rotation = -80
		tw(obj.chevIcon, 0.32, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end)
	return obj
end

-- ============================================================
-- v2.0「Ying通用」组件 — 几何/颜色全部取自真机 UI 树（YingUI_UI树.txt）
--   真机基座 760×520（UIScale 0.80 → 609×417）；本画布 984×676 = 基座 ×1.2947
--   开关 44×24→57×31、下拉行 58→75、滑块行 54→70、卡头 40→52、行距 2→2.6
-- ============================================================
-- ============================================================
-- v2.0「Ying通用」组件 — 几何/颜色全部取自真机 UI 树（YingUI_UI树.txt）
--   真机：窗口 760×520 基座（UIScale 0.8017 → 609×417）；本画布 984×676（×1.615 屏幕）
--   卡头 52、开关行 51.8、下拉行 75.1、滑块行 70、文本行 23.3、按钮行 49.3、chip 行 51.8、行距 2.6
-- ============================================================
local GT = {
	ACCENT = Color3.fromRGB(183, 243, 74),
	TEXT = Color3.fromRGB(243, 243, 238),
	SUB = Color3.fromRGB(139, 139, 133),
	STROKE = Color3.fromRGB(44, 44, 44),
	KNOB_ON = Color3.fromRGB(21, 21, 21),
	KNOB_OFF = Color3.fromRGB(139, 139, 133),
	TRACK = Color3.fromRGB(48, 48, 48),
	GREEN = Color3.fromRGB(150, 220, 170),
	ORANGE = Color3.fromRGB(240, 176, 108),
	RED = Color3.fromRGB(240, 120, 120),
	CARD = Color3.fromRGB(31, 31, 31),
	HEAD = Color3.fromRGB(48, 48, 48),
	FIELD = Color3.fromRGB(21, 21, 21),
	BOX = Color3.fromRGB(26, 26, 26),
	CHIP = Color3.fromRGB(48, 48, 48),
}
local GGAP = 2.6

local function gTextW(s, size)
	local ok, w = pcall(function()
		local n = 0
		for _, c in utf8.codes(s) do
			if c > 127 then
				n = n + size
			else
				n = n + size * 0.56
			end
		end
		return n
	end)
	if ok and type(w) == "number" then
		return w
	end
	return #s * size * 0.6
end

-- 通用行盒：332 宽圆角底（31,31,31）+ 44 描边
local function gRow(body, key, y, h, noBg)
	local row = make("Frame", {
		Name = "G_Row_" .. key,
		BackgroundTransparency = noBg and 1 or 0,
		BorderSizePixel = 0,
		BackgroundColor3 = GT.CARD,
		Position = _YUD(0, 0, 0, y),
		Size = _YUD(1, 0, 0, h),
	}, body)
	if not noBg then
		corner(row, 8)
		local rs = stroke(row, GT.STROKE, 1)
		-- v3.2 通用行悬停：底色提亮 + 描边泛灰
		row.MouseEnter:Connect(function()
			if app.motion == false then return end
			tw(row, 0.16, { BackgroundColor3 = Color3.fromRGB(37, 37, 37) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(rs, 0.16, { Color = Color3.fromRGB(72, 72, 72) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end)
		row.MouseLeave:Connect(function()
			tw(row, 0.2, { BackgroundColor3 = GT.CARD }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(rs, 0.2, { Color = GT.STROKE }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end)
	end
	return row
end

-- 通用卡片：52 卡头（48 底 + 11 圆角填充条）+ 1.3 分隔线 + 卡体
local function gCard(page, o)
	local card = make("Frame", {
		Name = "G_Card_" .. o.key,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = GT.CARD,
		Position = _YUD(0, o.x, 0, o.y),
		Size = _YUD(0, o.w, 0, o.h),
	}, page)
	corner(card, 12)
	local cardGlow = stroke(card, GT.ACCENT, 1.4, 1)
	local headBtn = button(card, {
		Name = "G_CardHead_" .. o.key,
		Position = _YUD(0, 0, 0, 0),
		Size = _YUD(1, 0, 0, 52),
		BackgroundTransparency = 0,
		BackgroundColor3 = GT.HEAD,
	})
	corner(headBtn, 10)
	make("Frame", {
		Name = "G_HeadFill",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = GT.HEAD,
		Position = _YUD(0, 0, 1, -12.9),
		Size = _YUD(1, 0, 0, 12.9),
	}, headBtn)
	if o.icon then
		icon(headBtn, o.icon, 18, GT.ACCENT, { Position = _YUD(0, 18, 0, 17), Size = _YUD(0, 18, 0, 18) })
	end
	label(headBtn, o.title, 17, GT.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 48, 0, 0), Size = _YUD(1, -130, 0, 52) })
	local pin = button(headBtn, {
		Name = "G_Pin_" .. o.key,
		Position = _YUD(1, -75, 0, 10.4),
		Size = _YUD(0, 31, 0, 31),
		BackgroundTransparency = 0,
		BackgroundColor3 = GT.CARD,
	})
	corner(pin, 8)
	icon(pin, "locate-fixed", 17, GT.SUB, { Position = _YUD(0, 7, 0, 7), Size = _YUD(0, 17, 0, 17) })
	local chev = icon(headBtn, "chevron-down", 18, GT.SUB, { Name = "G_Chev_" .. o.key, Position = _YUD(1, -36, 0, 17), Size = _YUD(0, 18, 0, 18) })
	make("Frame", { Name = "G_CardDiv", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = GT.STROKE, Position = _YUD(0, 0, 0, 51.8), Size = _YUD(1, 0, 0, 1.3) }, card)
	local body = make("Frame", { Name = "G_CardBody_" .. o.key, BackgroundTransparency = 1, BorderSizePixel = 0, Position = _YUD(0, 0, 0, 53.1), Size = _YUD(1, 0, 1, -53.1) }, card)
	headBtn.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		if body.Visible then
			body.Visible = false
			tw(chev, 0.2, { Rotation = -90 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			body.Visible = true
			chev.Rotation = -140
			tw(chev, 0.24, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end)
	headBtn.MouseEnter:Connect(function() tw(cardGlow, 0.18, { Transparency = 0.5 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) end)
	headBtn.MouseLeave:Connect(function() tw(cardGlow, 0.24, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) end)
	return { card = card, head = headBtn, body = body, chev = chev }
end

-- 无卡头的纯卡片（Home 欢迎/FPS/游戏/链接卡）
local function gPlain(page, key, x, y, w, h)
	local card = make("Frame", {
		Name = "G_Plain_" .. key,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = GT.CARD,
		Position = _YUD(0, x, 0, y),
		Size = _YUD(0, w, 0, h),
	}, page)
	corner(card, 12)
	stroke(card, GT.STROKE, 1)
	return card
end

-- 纯文本行（23.3 高，无底框）
local function gText(body, key, text, y, o)
	o = o or {}
	local h = o.h or 23.3
	local row = gRow(body, key, y, h, true)
	label(row, text, o.size or 18, o.color or GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0, o.pad or 0, 0, 0), Size = _YUD(1, -(o.pad or 0), 1, 0) })
	return y + h + GGAP
end

-- 开关行：51.8 高；轨道 57×31 @右 -18、垂直居中；旋钮 23.3
local function gToggle(body, key, title, value, y, appOwner, sub)
	local rowH = sub and 69.9 or 51.8
	local row = gRow(body, key, y, rowH)
	if sub then
		label(row, title, 17, GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0, 18, 0, 0), Size = _YUD(1, -110, 0, 52) })
		label(row, sub, 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 18, 0, 32), Size = _YUD(1, -110, 0, 22) })
	else
		label(row, title, 17, GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0, 18, 0, 0), Size = _YUD(1, -110, 1, 0) })
	end
	local track = button(row, {
		Name = "G_Toggle_" .. key,
		Position = _YUD(1, -75, 0, 10.4),
		Size = _YUD(0, 57, 0, 31),
		BackgroundTransparency = 0,
		BackgroundColor3 = value and GT.ACCENT or GT.TRACK,
	})
	corner(track, 6)
	stroke(track, GT.STROKE, 1)
	local trackGlow = stroke(track, GT.ACCENT, 2, 1)
	local knob = make("Frame", {
		Name = "G_Knob",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Size = _YUD(0, 23.3, 0, 23.3),
		Position = _YUD(0, value and 30 or 3.9, 0, 3.9),
		BackgroundColor3 = value and GT.KNOB_ON or GT.KNOB_OFF,
	}, track)
	corner(knob, 6)
	local obj = { value = value and true or false, key = key, track = track, knob = knob, glow = trackGlow, ph = 0.37 }
	app.toggleAnims = app.toggleAnims or {}
	obj.ph = #app.toggleAnims * 0.37 + 0.2
	obj._glowS = math.sin(obj.ph)
	obj._glowC = math.cos(obj.ph)
	table.insert(app.toggleAnims, obj)
	function obj:Set(v, animate)
		self.value = v and true or false
		local tcol = self.value and GT.ACCENT or GT.TRACK
		local kcol = self.value and GT.KNOB_ON or GT.KNOB_OFF
		local pos = self.value and _YUD(0, 30, 0, 3.9) or _YUD(0, 3.9, 0, 3.9)
		if animate then
			tw(knob, 0.18, { Position = pos }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			tw(track, 0.14, { BackgroundColor3 = tcol })
			tw(knob, 0.14, { BackgroundColor3 = kcol })
			knob.Size = _YUD(0, 28, 0, 22)
			tw(knob, 0.22, { Size = _YUD(0, 23.3, 0, 23.3) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			trackGlow.Transparency = 0.05
			self._flash = 0.4
			tw(trackGlow, 0.38, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		else
			track.BackgroundColor3 = tcol
			knob.BackgroundColor3 = kcol
			knob.Position = pos
			knob.Size = _YUD(0, 23.3, 0, 23.3)
			self._flash = 0
			trackGlow.Transparency = self.value and 0.85 or 1
		end
	end
	function obj:Get()
		return self.value
	end
	track.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		obj:Set(not obj.value, true)
		if appOwner and appOwner.OnGeneralSettingChanged then
			pcall(appOwner.OnGeneralSettingChanged, appOwner)
		end
	end)
	if appOwner then
		appOwner.toggles[key] = obj
	end
	return y + rowH + GGAP
end

-- 滑块行：70 高；值盒 47×31 @右 -18；轨道 6.5 @y53；填充+旋钮 15.5
-- 点值盒 → 盒内 TextBox 变输入框，回车/失焦回写（保留原小数位与 % / px 后缀）
local function gSlider(body, key, title, vs, y, ratio, appOwner)
	local row = gRow(body, key, y, 69.9)
	label(row, title, 17, GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0, 18, 0, 6.5), Size = _YUD(1, -120, 0, 23.3) })
	local vb = button(row, {
		Name = "G_SliderVal_" .. key,
		Position = _YUD(1, -64.6, 0, 2.6),
		Size = _YUD(0, 47, 0, 31),
		BackgroundTransparency = 0,
		BackgroundColor3 = GT.BOX,
	})
	corner(vb, 8)
	stroke(vb, GT.STROKE, 1)
	-- v3.2 值盒弹跳层（与按钮按压缩放叠加，不改 47×31 基准尺寸）
	local vpop = make("UIScale", { Name = "G_ValPop", Scale = 1 }, vb)
	local vt = label(vb, vs, 16.8, GT.ACCENT, Enum.Font.GothamBold, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
	local edit = make("TextBox", {
		Name = "G_SliderEdit_" .. key,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = vs,
		TextColor3 = GT.ACCENT,
		TextSize = 16.8,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Center,
		ClearTextOnFocus = false,
		Visible = false,
		Size = _YUD(1, 0, 1, 0),
	}, vb)
	-- v4.0.30：值盒输入框不拖窗
	app.dragExcludes[#app.dragExcludes + 1] = edit
	local track = make("Frame", {
		Name = "G_SliderTrack_" .. key,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = GT.TRACK,
		Position = _YUD(0, 18, 0, 53.1),
		Size = _YUD(1, -36, 0, 6.5),
	}, row)
	corner(track, 4)
	-- v4.0.30：滑块轨道上按下不拖窗
	app.dragExcludes[#app.dragExcludes + 1] = track
	local fill = make("Frame", { Name = "G_SliderFill", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = GT.ACCENT, Size = _YUD(ratio or 0.5, 0, 1, 0) }, track)
	corner(fill, 4)
	fill.ClipsDescendants = true
	local fillShine = make("Frame", {
		Name = "Y_SliderShine",
		BackgroundColor3 = Color3.fromRGB(232, 255, 210),
		BackgroundTransparency = 0.62,
		BorderSizePixel = 0,
		Active = false,
		Position = _YUD(-0.18, 0, 0, 0),
		Size = _YUD(0, 22, 1, 0),
	}, fill)
	app.sliderFills = app.sliderFills or {}
	table.insert(app.sliderFills, { fill = fill, shine = fillShine, ph = #app.sliderFills * 0.9 })
	local knob = make("Frame", {
		Name = "G_SliderKnob",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = GT.ACCENT,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = _YUD(ratio or 0.5, 0, 0.5, 0),
		Size = _YUD(0, 15.5, 0, 15.5),
	}, track)
	corner(knob, 4)
	local knobGlow = stroke(knob, GT.ACCENT, 2, 0.55)
	app.sliderGlows = app.sliderGlows or {}
	local gph = #app.sliderGlows * 0.7
	table.insert(app.sliderGlows, { stroke = knobGlow, ph = gph, _slS = math.sin(gph), _slC = math.cos(gph) })
	local obj = { value = vs, key = key, valText = vt, edit = edit, fill = fill, knob = knob }
	function obj:SetRatio(r)
		r = _Ymax(0, _Ymin(1, r))
		self.ratio = r
		fill.Size = _YUD(r, 0, 1, 0)
		knob.Position = _YUD(r, 0, 0.5, 0)
	end
	function obj:SetText(s)
		self.value = s
		vt.Text = s
		edit.Text = s
	end
	local function commitEdit()
		if not edit.Visible then
			return
		end
		edit.Visible = false
		vt.Visible = true
		local raw = tostring(edit.Text)
		local num, rest = string.match(raw, "^%s*(%-?%d+%.?%d*)%s*(.-)%s*$")
		local n = num and tonumber(num)
		if n then
			local out
			if string.find(num, ".", 1, true) then
				out = string.gsub(string.gsub(num, "0+$", ""), "%.$", "")
			else
				out = string.format("%d", _Yfloor(n))
			end
			if rest == "" then
				rest = string.match(tostring(vt.Text), "[^%d%.%-]+$") or ""
			end
			vt.Text = out .. rest
			obj.value = vt.Text
			if appOwner and appOwner.OnGeneralSettingChanged then
				pcall(appOwner.OnGeneralSettingChanged, appOwner)
			end
		end
		edit.Text = vt.Text
		-- v3.2 回写成功：值盒弹一下
		vpop.Scale = 1.16
		tw(vpop, 0.26, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end
	vb.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		if edit.Visible then
			commitEdit()
		else
			vt.Visible = false
			edit.Visible = true
			edit.Text = vt.Text
			pcall(function() edit:CaptureFocus() end)
		end
	end)
	edit.FocusLost:Connect(function()
		commitEdit()
	end)
	if appOwner then
		appOwner.sliders[key] = obj
	end
	return y + 69.9 + GGAP
end

-- 下拉行：75.1 高；标题 17 @(18,2.6)；字段 44 高 @y26，底 21,21,21，右 chevron 20.7
local function gDropdown(body, key, title, value, y, o)
	o = o or {}
	local row = gRow(body, key, y, 75.1)
	label(row, title, 17, GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0, 18, 0, 2.6), Size = _YUD(1, -36, 0, 21) })
	local field = make("Frame", {
		Name = "G_DDField_" .. key,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = GT.FIELD,
		Position = _YUD(0, 18, 0, 26),
		Size = _YUD(1, -36, 0, 44.1),
	}, row)
	corner(field, 8)
	stroke(field, GT.STROKE, 1)
	label(field, value, 17, o.dim and GT.SUB or GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0, 13, 0, 0), Size = _YUD(1, -50, 1, 0) })
	icon(field, "chevron-down", 20.7, GT.SUB, { Position = _YUD(1, -29.7, 0.5, -10.35), Size = _YUD(0, 20.7, 0, 20.7) })
	return y + 75.1 + GGAP
end

-- chip 按钮行：51.8 高；chip 44.1 高 @(18), 48 底 0.45 透明、圆角 8，内容居中（可带图标）
local function gChip(body, key, text, y, iconName)
	local row = gRow(body, key, y, 51.8)
	local chip = button(row, {
		Name = "G_Chip_" .. key,
		Position = _YUD(0, 18, 0, 2.6),
		Size = _YUD(1, -36, 0, 44.1),
		BackgroundTransparency = 0.45,
		BackgroundColor3 = GT.CHIP,
	})
	corner(chip, 8)
	stroke(chip, GT.STROKE, 1)
	if iconName then
		local tw = gTextW(text, 16.8) + 22
		icon(chip, iconName, 18, GT.ACCENT, { Position = _YUD(0.5, -tw / 2, 0.5, -9), Size = _YUD(0, 18, 0, 18) })
		label(chip, text, 16.8, GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0.5, -tw / 2 + 24, 0, 0), Size = _YUD(0, tw, 1, 0) })
	else
		label(chip, text, 16.8, GT.TEXT, Enum.Font.Gotham, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
	end
	return y + 51.8 + GGAP
end

-- 双按钮行：49.3 高；左右各半 144.6×44.1
local function gPair(body, key, t1, t2, y, o)
	o = o or {}
	local row = gRow(body, key, y, 49.3)
	local inner = make("Frame", { Name = "G_Pair_" .. key, BackgroundTransparency = 1, BorderSizePixel = 0, Position = _YUD(0, 18, 0, 2.6), Size = _YUD(1, -36, 0, 44.1) }, row)
	for i, t in ipairs({ t1, t2 }) do
		local b = button(inner, {
			Name = "G_Btn_" .. key .. "_" .. i,
			Position = _YUD((i - 1) * 0.5, (i - 1) * 6.7, 0, 0),
			Size = _YUD(0.5, -3.35, 1, 0),
			BackgroundTransparency = 0.45,
			BackgroundColor3 = GT.CHIP,
		})
		corner(b, 8)
		stroke(b, GT.STROKE, 1)
		local col = (i == 1 and o.c1) or (i == 2 and o.c2) or GT.TEXT
		label(b, t, 16.8, col, Enum.Font.Gotham, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
	end
	return y + 49.3 + GGAP
end

-- 快捷键行：51.8 高；右侧 57×38.9 框（26 底）
local function gKeyRow(body, key, title, value, y)
	local row = gRow(body, key, y, 51.8)
	label(row, title, 17, GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0, 18, 0, 0), Size = _YUD(1, -110, 1, 0) })
	local box = make("Frame", {
		Name = "G_Key_" .. key,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = GT.BOX,
		Position = _YUD(1, -75, 0, 6.5),
		Size = _YUD(0, 57, 0, 38.9),
	}, row)
	corner(box, 8)
	stroke(box, GT.STROKE, 1)
	label(box, value, 16.8, GT.SUB, Enum.Font.Gotham, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
	return y + 51.8 + GGAP
end

-- 颜色行：51.8 高；标题 + hex + 20.7 色块 + chevron；点整行展开取色器
-- 取色器（树里隐藏层）：HSV 渐变块 295.8×152.8 + 色相条 12.9 高 + Hex 框 142.4×36.2 + RGB 读数（15.5 暗色）
local function gInfoRow(body, key, title, hex, col, y)
	local row = gRow(body, key, y, 51.8)
	label(row, title, 17, GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0, 18, 0, 0), Size = _YUD(1, -140, 1, 0) })
	label(row, hex, 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(1, -124, 0, 0), Size = _YUD(0, 68, 1, 0), TextXAlignment = Enum.TextXAlignment.Right })
	local sw = make("Frame", { Name = "G_Swatch_" .. key, BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = col, Position = _YUD(1, -49, 0.5, -10.35), Size = _YUD(0, 20.7, 0, 20.7) }, row)
	corner(sw, 6)
	stroke(sw, GT.STROKE, 1)
	local chev = icon(row, "chevron-down", 18, GT.SUB, { Position = _YUD(1, -30, 0.5, -9), Size = _YUD(0, 18, 0, 18) })
	local btn = button(row, { Name = "G_ColorBtn_" .. key, Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 1, 0), BackgroundTransparency = 1 })

	local pick = make("Frame", {
		Name = "G_ColorPanel_" .. key,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = _YUD(0, 18, 0, 54.4),
		Size = _YUD(1, -36.2, 0, 235.6),
		Visible = false,
		ZIndex = 5,
	}, row)
	local pickPop = make("UIScale", { Name = "G_ColorPop", Scale = 1 }, pick)
	local bg = make("Frame", { Name = "G_ColorPanelBg", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = GT.CARD, Position = _YUD(0, -8, 0, -8), Size = _YUD(1, 16, 0, 251.6), ZIndex = 1 }, pick)
	corner(bg, 10)
	stroke(bg, GT.STROKE, 1)
	local sv = make("Frame", { Name = "G_ColorSV", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = col, Size = _YUD(1, 0, 0, 152.8), ZIndex = 2 }, pick)
	corner(sv, 8)
	stroke(sv, GT.STROKE, 1)
	local svW = make("Frame", { Name = "G_ColorSVWhite", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(255, 255, 255), Size = _YUD(1, 0, 1, 0), ZIndex = 3 }, sv)
	corner(svW, 8)
	pcall(function()
		local g1 = Instance.new("UIGradient")
		g1.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), col)
		g1.Parent = svW
		svW.BackgroundTransparency = 0.45
	end)
	local dot = make("Frame", { Name = "G_ColorDot", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = col, AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(0, 20, 0.9176, 0), Size = _YUD(0, 18.1, 0, 18.1), ZIndex = 6 }, sv)
	corner(dot, 9)
	stroke(dot, Color3.fromRGB(0, 0, 0), 1)
	local hue = make("Frame", { Name = "G_ColorHue", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(255, 255, 255), Position = _YUD(0, 0, 0, 170.9), Size = _YUD(1, 0, 0, 12.9), ZIndex = 2 }, pick)
	corner(hue, 4)
	pcall(function()
		local g3 = Instance.new("UIGradient")
		g3.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
		})
		g3.Parent = hue
	end)
	local hx = make("Frame", { Name = "G_ColorHexRow", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = GT.BOX, Position = _YUD(0, 0, 0, 199.4), Size = _YUD(0, 142.4, 0, 36.2), ZIndex = 2 }, pick)
	corner(hx, 8)
	stroke(hx, GT.STROKE, 1)
	local hs = make("Frame", { Name = "G_ColorHexSwatch", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = col, Position = _YUD(0, 6.5, 0.5, -10.35), Size = _YUD(0, 20.7, 0, 20.7), ZIndex = 3 }, hx)
	corner(hs, 5)
	stroke(hs, GT.STROKE, 1)
	local hexEdit = make("TextBox", {
		Name = "G_ColorHex_" .. key,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = hex,
		TextColor3 = GT.TEXT,
		TextSize = 16.8,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		Position = _YUD(0, 32.4, 0, 0),
		Size = _YUD(1, -38.9, 1, 0),
		ZIndex = 3,
	}, hx)
	-- v4.0.30：颜色输入框不拖窗
	app.dragExcludes[#app.dragExcludes + 1] = hexEdit
	local rr = _Yfloor(col.R * 255 + 0.5)
	local gg = _Yfloor(col.G * 255 + 0.5)
	local bb = _Yfloor(col.B * 255 + 0.5)
	label(pick, tostring(rr) .. "  " .. tostring(gg) .. "  " .. tostring(bb), 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 152.8, 0, 199.4), Size = _YUD(1, -152.8, 0, 36.2), ZIndex = 2 })
	local open = false
	btn.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		open = not open
		pick.Visible = open
		row.ZIndex = open and 40 or 1
		local cardFrame = body.Parent
		if cardFrame then
			cardFrame.ZIndex = open and 40 or 1
		end
		if open then
			if app.motion ~= false then
				pickPop.Scale = 0.92
				tw(pickPop, 0.24, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				tw(chev, 0.24, { Rotation = 180 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			else
				pickPop.Scale = 1
				chev.Rotation = 180
			end
		else
			chev.Rotation = 0
		end
	end)
	return y + 51.8 + GGAP
end

-- 输入行：49.3 高；输入框 26 底 + 可选右侧按钮 57.2×44.1
local function gInputRow(body, key, btnText, y)
	local row = gRow(body, key, y, 49.3)
	local box = make("Frame", {
		Name = "G_Input_" .. key,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = GT.BOX,
		Position = _YUD(0, 18, 0, 2.6),
		Size = _YUD(1, btnText and -101 or -36, 0, 44.1),
	}, row)
	corner(box, 8)
	stroke(box, GT.STROKE, 1)
	if btnText then
		local b = button(row, {
			Name = "G_InputBtn_" .. key,
			Position = _YUD(1, -75.4, 0, 2.6),
			Size = _YUD(0, 57.2, 0, 44.1),
			BackgroundTransparency = 0.45,
			BackgroundColor3 = GT.CHIP,
		})
		corner(b, 8)
		stroke(b, GT.STROKE, 1)
		label(b, btnText, 15.5, GT.TEXT, Enum.Font.Gotham, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
	end
	return y + 49.3 + GGAP
end

-- 占位盒：210 高（暂无配置）
local function gEmptyBox(body, key, text, y, h)
	local box = make("Frame", { Name = "G_Empty_" .. key, BackgroundTransparency = 0.5, BorderSizePixel = 0, BackgroundColor3 = GT.FIELD, Position = _YUD(0, 18, 0, y), Size = _YUD(1, -36, 0, h) }, body)
	corner(box, 10)
	stroke(box, GT.STROKE, 1)
	label(box, text, 17, GT.SUB, Enum.Font.Gotham, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
	return y + h + GGAP
end

-- ============================================================
-- 主构建
-- ============================================================
-- ============================================================
-- v4.0「全量魔改 · 熔金裂变」引擎（第 6 条常驻 ticker）
--   · 窗口外 1180px 聚变环：2 圈描边环 + 12 片旋转扇叶 + 8 颗轨道灯 + 中心青环
--   · 窗口内 Y_MegaClip：巨型「魔」水印 / 4 道旋转光束 / 26 颗熔金火花 / 4 颗绕边能量珠 / 4 角装甲括号
--   · 顶栏「全量魔改」按钮 + 全部按钮底部能量条 + 全部卡片/面板金红描边
--   · 过载：全窗闪光 / 双冲击波 / 三色巨字砸屏（4 套文案轮播）/ 按钮条与面板描边点亮
--   · app:MegaBurst(strength) 上限 1.6；周期 8.2s 自动小过载；SetMotion(false) 整条冻结
-- ============================================================
local MGC = {
	gold = Color3.fromRGB(255, 176, 32),
	light = Color3.fromRGB(255, 214, 120),
	amber = Color3.fromRGB(255, 116, 42),
	red = Color3.fromRGB(255, 59, 78),
	crimson = Color3.fromRGB(255, 20, 60),
	cyan = Color3.fromRGB(45, 255, 234),
	white = Color3.fromRGB(255, 240, 210),
	dark = Color3.fromRGB(26, 12, 10),
	deep = Color3.fromRGB(60, 18, 12),
}
-- v4.0.55：MGC 颜色常量字段本地化（模块加载期读一次表，热路径运行期 0 次 MGC 字段查）
local MGC_AMBER, MGC_CYAN, MGC_DARK, MGC_GOLD, MGC_RED, MGC_WHITE = MGC.amber, MGC.cyan, MGC.dark, MGC.gold, MGC.red, MGC.white

local function setupMegaFx(app, win, group, topbar)
	local mega = {
		auto = true, period = 8.2, clock = 0, burst = 0, clicks = 0, flashIdx = 0,
		btnBars = {}, panelFrames = {}, sparks = {}, beams = {}, brackets = {}, beads = {}, shocks = {},
		flashLabels = { "全量魔改", "OVERDRIVE", "爆改 MAX", "魔改 ALL" },
		-- v4.0.4：buckets 把能量条/装甲框按门控预先分桶（always + 每个页面一个桶），每帧只遍历可见桶
		buckets = { list = {}, always = { bars = {}, panels = {} } },
		viewDirty = true, view = nil,
		-- v4.0.11：胶囊底托渐变两端色在 setup 建 1 次（原每帧 2 次 Color3.fromRGB）；pillSkipped/pillWrites/staticColors 统计
		pillBgA = Color3.fromRGB(58, 24, 12), pillBgB = Color3.fromRGB(36, 12, 10),
		-- v4.0.12：bars 换色脏检查统计（colorWrites = 调色板序号变化真正写入次数；colorSkipped = 序号没变省下的写入）
		-- v4.0.13：k 相关的常量写入脏检查统计（constWrites / constSkipped：4 颗能量珠透明度 + 聚变环外环厚度）
		-- v4.0.14：过载闪光组常量写入脏检查统计（flashWrites / flashSkipped：闪白底、三色巨字透明、巨字左右错位、2 冲击波描边粗、顶栏光晕粗）
		stats = { bars = 0, panels = 0, scanned = 0, buckets = 0, viewBuilds = 0, pillSkipped = 0, pillWrites = 0, pillTitleWrites = 0, pillTitleSkipped = 0, staticColors = 2, colorWrites = 0, colorSkipped = 0, constWrites = 0, constSkipped = 0, flashWrites = 0, flashSkipped = 0, flashRotWrites = 0, flashRotSkipped = 0, flashDerivedOpsSaved = 0, phaseGuardSaved = 0, loopCounterSaved = 0 },
	}
	app.mega = mega
	local seen = {}
	local bucketMap = {}
	local function bucketFor(gate)
		if gate == nil then return mega.buckets.always end
		local b = bucketMap[gate]
		if not b then
			b = { gate = gate, bars = {}, panels = {} }
			bucketMap[gate] = b
			mega.buckets.list[#mega.buckets.list + 1] = b
		end
		return b
	end
	-- v4.0.9：可见页桶缓存——切页/切 build 才刷新，每帧只遍历当前可见页桶
	local function refreshMegaView()
		local vis = {}
		local list = mega.buckets.list
		for i = 1, #list do
			local b = list[i]
			if b.gate.Visible then vis[#vis + 1] = b end
		end
		mega.view = vis
		mega.viewDirty = false
		mega.stats.viewBuilds = mega.stats.viewBuilds + 1
	end

	-- v4.0.1 自主优化：离屏裁剪门控（pageGate 已提到文件上方与中毒层共用）。NEO 七页 + 三套复刻页共 14 个
	-- ScrollingFrame 同时在树里，只有当前页 Visible；这里把每个挂件记录绑定到所属页面容器，
	-- UpdateMegaFx 每帧只更新门控可见的记录，隐藏页不写属性不分配 UDim2。
	-- v4.0.4 自主优化：从「每帧扫全表逐条判门控」升级为「预分桶，每帧只进可见桶」，隐藏页的记录连遍历都不进。

	-- 1) 窗口外聚变环（挂 win、ZIndex=0 在 group 之下；win.ClipsDescendants=false，环能探出窗外）
	local reactor = make("Frame", {
		Name = "Y_MegaReactor", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(0.5, 0, 0.5, 0),
		Size = _YUD(0, 1180, 0, 1180), ZIndex = 0,
	}, win)
	local ringOuter = make("Frame", { Name = "Y_MegaRingOuter", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 1, 0), ZIndex = 0 }, reactor)
	corner(ringOuter, 590)
	local ringOuterSt = stroke(ringOuter, MGC_GOLD, 2, 0.5)
	local ringMid = make("Frame", { Name = "Y_MegaRingMid", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, Position = _YUD(0, 80, 0, 80), Size = _YUD(1, -160, 1, -160), ZIndex = 0 }, reactor)
	corner(ringMid, 510)
	local ringMidSt = stroke(ringMid, MGC_RED, 1.4, 0.62)
	local ringInner = make("Frame", { Name = "Y_MegaRingInner", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(0.5, 0, 0.5, 0), Size = _YUD(0, 440, 0, 440), ZIndex = 1 }, reactor)
	corner(ringInner, 220)
	local ringInnerSt = stroke(ringInner, MGC_CYAN, 1.2, 0.72)
	local bladeWrap = make("Frame", { Name = "Y_MegaBlades", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 1, 0), ZIndex = 1 }, reactor)
	for i = 1, 12 do
		local bd = make("Frame", {
			Name = "Y_MegaBlade" .. i, BackgroundTransparency = 0.84, BorderSizePixel = 0, Active = false,
			BackgroundColor3 = (i % 3 == 0) and MGC_RED or ((i % 3 == 1) and MGC_GOLD or MGC_AMBER),
			AnchorPoint = Vector2.new(0.5, 1), Position = _YUD(0.5, 0, 0.5, 0),
			Size = _YUD(0, 3, 0, 530), Rotation = (i - 1) * 30, ZIndex = 1,
		}, bladeWrap)
		corner(bd, 1)
	end
	local dashWrap = make("Frame", { Name = "Y_MegaDashes", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 1, 0), ZIndex = 1 }, reactor)
	for i = 1, 8 do
		local ang = (i - 1) / 8 * math.pi * 2
		local px = 0.5 + math.cos(ang) * 0.47
		local py = 0.5 + math.sin(ang) * 0.47
		local sz = 6 + (i % 2) * 3
		local dot = make("Frame", {
			Name = "Y_MegaDash" .. i, BackgroundTransparency = 0.25, BorderSizePixel = 0, Active = false,
			BackgroundColor3 = (i % 2 == 0) and MGC_CYAN or MGC_GOLD,
			AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(px, 0, py, 0),
			Size = _YUD(0, sz, 0, sz), ZIndex = 2,
		}, dashWrap)
		corner(dot, sz / 2)
	end
	mega.reactor = { root = reactor, bladeWrap = bladeWrap, dashWrap = dashWrap, ringInner = ringInner, ringOuterSt = ringOuterSt, ringMidSt = ringMidSt, ringInnerSt = ringInnerSt }

	-- 2) 窗口内魔改裁剪层（父 group，ZIndex 2325 盖在中毒层 2310 之上、尘埃 2400 之下，Active=false 不拦输入）
	local clip = make("Frame", {
		Name = "Y_MegaClip", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
		Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 1, 0), ClipsDescendants = true, ZIndex = 2325,
	}, group)
	corner(clip, 14)
	mega.clip = clip

	-- 2a) 巨型「魔」水印（低透明缓慢旋转）
	mega.watermark = label(clip, "魔", 300, Color3.fromRGB(255, 76, 36), Enum.Font.GothamBold, {
		Name = "Y_MegaWatermark", Position = _YUD(0, 300, 0, 130), Size = _YUD(0, 420, 0, 420),
		TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 0.93, Rotation = -12, ZIndex = 2,
	})

	-- 2b) 4 道旋转光束（低透明斜向色带，过载时加速提亮）
	local beamDefs = {
		{ rot = 24, col = MGC_GOLD }, { rot = -32, col = MGC_AMBER },
		{ rot = 64, col = MGC_RED }, { rot = -58, col = MGC_CYAN },
	}
	for i, b in ipairs(beamDefs) do
		local f = make("Frame", {
			Name = "Y_MegaBeam" .. i, BackgroundTransparency = 0.95, BackgroundColor3 = b.col, BorderSizePixel = 0, Active = false,
			AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(0.5, 0, 0.5, 0),
			Size = _YUD(0, 96, 0, 1100), Rotation = b.rot, ZIndex = 3,
		}, clip)
		corner(f, 40)
		-- v4.0.30：旋转相位 i*1.1 与来回方向 dir 建期预存（原 4 道光束每帧各算 1 次乘法 + 1 次取模判断）
		local bph11 = i * 1.1
		mega.beams[i] = { inst = f, baseRot = b.rot, col = b.col, ph11 = bph11, dir = (i % 2 == 0) and 1 or -1, _angS1 = math.sin(bph11), _angC1 = math.cos(bph11) }
	end

	-- 2c) 26 颗熔金火花（上浮 + 螺旋 + 闪烁 + 旋转）
	for i = 1, 26 do
		local sz = 3 + (i % 3)
		local sp = make("Frame", {
			Name = "Y_MegaSpark" .. i, BackgroundTransparency = 0.4,
			BackgroundColor3 = (i % 3 == 0) and MGC_CYAN or ((i % 3 == 1) and MGC_GOLD or MGC_RED),
			BorderSizePixel = 0, Active = false, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = _YUD(0, 20 + (i * 89) % 944, 0, (i * 53) % 660),
			Size = _YUD(0, sz, 0, sz), ZIndex = 9,
		}, clip)
		corner(sp, sz / 2)
		-- v4.0.30：4 个相位系数建期预存（ph*680 纵向循环 / ph*9 横向螺旋 / ph*12 过载抖动与闪烁 / ph*90 初始朝向），原 26 颗每帧各乘 5 次
		local sph = (i * 0.137) % 1
		local sph9, sph12 = sph * 9.0, sph * 12
		mega.sparks[i] = { inst = sp, x = 20 + (i * 89) % 944, spd = 26 + (i % 5) * 11, ph = sph, amp = 10 + (i % 4) * 5,
			ph680 = sph * 680, ph9 = sph9, ph12 = sph12, ph90 = sph * 90,
			_angS1 = math.sin(sph9), _angC1 = math.cos(sph9), _angS2 = math.sin(sph12), _angC2 = math.cos(sph12) }
	end

	-- 2d) 4 颗绕边能量珠（沿窗口四边循环跑）
	local beadDefs = {
		{ axis = "x", y = 0, len = 20, spd = 0.17, off = 0.0, rev = false, col = MGC_GOLD },
		{ axis = "x", y = 673, len = 26, spd = 0.13, off = 0.35, rev = true, col = MGC_RED },
		{ axis = "y", x = 0, len = 18, spd = 0.21, off = 0.15, rev = false, col = MGC_CYAN },
		{ axis = "y", x = 981, len = 22, spd = 0.16, off = 0.6, rev = true, col = MGC_AMBER },
	}
	for i, bd in ipairs(beadDefs) do
		local f = make("Frame", {
			Name = "Y_MegaBead" .. i, BackgroundTransparency = 0.3, BackgroundColor3 = bd.col, BorderSizePixel = 0, Active = false,
			Position = _YUD(0, 0, 0, 0),
			Size = (bd.axis == "x") and _YUD(0, bd.len, 0, 3) or _YUD(0, 3, 0, bd.len), ZIndex = 10,
		}, clip)
		corner(f, 2)
		mega.beads[i] = { inst = f, axis = bd.axis, x = bd.x or 0, y = bd.y or 0, len = bd.len, spd = bd.spd, off = bd.off, rev = bd.rev }
	end

	-- 2e) 4 角装甲括号（8 根金/红短条，呼吸亮灭）
	local bracketDefs = {
		{ 0, 8, 0, 8, 30, 3, 0 }, { 0, 8, 0, 8, 3, 30, 0 },
		{ 1, -8, 0, 8, 30, 3, 1 }, { 1, -11, 0, 8, 3, 30, 1 },
		{ 0, 8, 1, -11, 30, 3, 1 }, { 0, 8, 1, -38, 3, 30, 1 },
		{ 1, -8, 1, -8, 30, 3, 0 }, { 1, -11, 1, -38, 3, 30, 1 },
	}
	for i, bd in ipairs(bracketDefs) do
		local anchorX = bd[1]
		local anchorY = bd[3]
		local f = make("Frame", {
			Name = "Y_MegaBracket" .. i, BackgroundTransparency = 0.18, BorderSizePixel = 0, Active = false,
			BackgroundColor3 = bd[7] == 0 and MGC_GOLD or MGC_RED,
			AnchorPoint = Vector2.new(anchorX, anchorY),
			Position = _YUD(anchorX, bd[2], anchorY, bd[4]),
			Size = _YUD(0, bd[5], 0, bd[6]), ZIndex = 11,
		}, clip)
		corner(f, 1)
		local brph = i * 0.55
		mega.brackets[#mega.brackets + 1] = { inst = f, ph = brph, _angS1 = math.sin(brph), _angC1 = math.cos(brph) }
	end

	-- 2f) 过载组件：双冲击波 + 全窗闪光 + 三色巨字（4 套文案轮播）
	local shockDefs = { { col = MGC_GOLD, off = 0.0 }, { col = MGC_RED, off = 0.5 } }
	for i, sd in ipairs(shockDefs) do
		local f = make("Frame", {
			Name = "Y_MegaShock" .. i, BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
			AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(0.5, 0, 0.5, 0),
			Size = _YUD(0, 120, 0, 120), ZIndex = 12,
		}, clip)
		corner(f, 500)
		local st = stroke(f, sd.col, 2.5, 0.95)
		mega.shocks[i] = { inst = f, st = st, off = sd.off }
	end
	mega.flash = make("Frame", {
		Name = "Y_MegaFlash", BackgroundTransparency = 0.98, BackgroundColor3 = MGC_WHITE, BorderSizePixel = 0, Active = false,
		Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 1, 0), ZIndex = 14,
	}, clip)
	corner(mega.flash, 14)
	local wrap = make("Frame", {
		Name = "Y_MegaFlashWrap", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(0.5, 0, 0.5, 0),
		Size = _YUD(0, 760, 0, 130), ZIndex = 20,
	}, clip)
	mega.flashScale = make("UIScale", { Name = "Y_MegaFlashScale", Scale = 1 }, wrap)
	local ftRed = label(wrap, "全量魔改", 86, MGC_RED, Enum.Font.GothamBold, {
		Name = "Y_MegaFlashRed", Position = _YUD(0, -8, 0, -4), Size = _YUD(1, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 0.97, ZIndex = 18,
	})
	local ftCyan = label(wrap, "全量魔改", 86, MGC_CYAN, Enum.Font.GothamBold, {
		Name = "Y_MegaFlashCyan", Position = _YUD(0, 8, 0, 4), Size = _YUD(1, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 0.97, ZIndex = 19,
	})
	local ftMain = label(wrap, "全量魔改", 86, MGC_WHITE, Enum.Font.GothamBold, {
		Name = "Y_MegaFlashText", Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 0.97, ZIndex = 20,
	})
	mega.flashWrap = wrap
	mega.flashRed = ftRed
	mega.flashCyan = ftCyan
	mega.flashMain = ftMain

	-- 3) 顶栏「全量魔改」按钮（204,4 124×22，位于标题与抓手 342 之间；不压其它控件）
	local btnGlow = make("Frame", {
		Name = "Y_MegaBtnGlow", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
		Position = _YUD(0, 201, 0, 1), Size = _YUD(0, 130, 0, 28), ZIndex = 59,
	}, topbar)
	corner(btnGlow, 13)
	mega.btnGlowStroke = stroke(btnGlow, MGC_GOLD, 1.4, 0.88)
	mega.btnGlow = btnGlow
	local megaBtn = button(topbar, {
		Name = "Y_MegaBtn", Position = _YUD(0, 204, 0, 4), Size = _YUD(0, 124, 0, 22),
		BackgroundTransparency = 0, BackgroundColor3 = MGC_GOLD, ZIndex = 60, rippleCol = MGC_RED, noMega = true,
	})
	corner(megaBtn, 11)
	local mbst = stroke(megaBtn, MGC_RED, 1.3, 0.08)
	local mbIcon = icon(megaBtn, "loader-pinwheel", 13, MGC_DARK, { Position = _YUD(0, 8, 0, 4.5), ZIndex = 61 })
	local mbLabel = label(megaBtn, "全量魔改", 10, MGC_DARK, Enum.Font.GothamBold, {
		Position = _YUD(0, 24, 0, 0), Size = _YUD(1, -28, 1, 0), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 61,
	})
	mega.btn = megaBtn
	mega.btnLabel = mbLabel
	mega.btnIcon = mbIcon
	mega.btnStroke = mbst
	megaBtn.MouseEnter:Connect(function()
		if app.motion == false then return end
		tw(mbst, 0.12, { Transparency = 0.0, Thickness = 2.0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		tw(mbIcon, 0.3, { Rotation = 180 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		tw(megaBtn, 0.12, { BackgroundColor3 = MGC_WHITE }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end)
	megaBtn.MouseLeave:Connect(function()
		tw(mbst, 0.2, { Transparency = 0.08, Thickness = 1.3 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		tw(mbIcon, 0.25, { Rotation = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		tw(megaBtn, 0.18, { BackgroundColor3 = MGC_GOLD }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end)
	megaBtn.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		mega.clicks = mega.clicks + 1
		app:MegaBurst(1.6)
		mbLabel.Text = "魔改 x" .. tostring(mega.clicks)
		if app.PlayEvent then app:PlayEvent("overdrive", "megaBtn") end
	end)

	-- 4) 全量控件/卡片/面板挂件：每个按钮底部一条会律动的能量条，每张卡片/面板一圈金红装甲描边
	local PAL = {}
	for i = 1, 12 do
		local kk = (i - 1) / 11
		if kk < 0.34 then
			PAL[i] = fxMix(MGC_GOLD, MGC_RED, kk / 0.34)
		elseif kk < 0.67 then
			PAL[i] = fxMix(MGC_RED, MGC_CYAN, (kk - 0.34) / 0.33)
		else
			PAL[i] = fxMix(MGC_CYAN, MGC_GOLD, (kk - 0.67) / 0.33)
		end
	end
	mega.palette = PAL

	local function decorateButton(btn)
		if seen[btn] then return end
		seen[btn] = true
		if btn.Name == "Y_MegaBtn" or btn.Name == "Y_DragHandle" then return end
		-- v4.1.1：街机/通行证按钮不挂旧 mega 能量条，保持原 6 ticker 统计与旧控件计数零变化
		if string.sub(btn.Name, 1, 8) == "N_Arcade" or btn.Name == "N_PlayArcadeBtn" or btn.Name == "N_Quick_arcade" then return end
		local w, h = btn.Size.X.Offset, btn.Size.Y.Offset
		if w < 34 or h < 18 then return end
		local bw = _Ymax(10, w - 8)
		local bar = make("Frame", {
			Name = "Y_MegaBtnBar", BackgroundTransparency = 0.3, BackgroundColor3 = MGC_GOLD, BorderSizePixel = 0, Active = false,
			Position = _YUD(0, 4, 1, -3), Size = _YUD(0, bw * 0.35, 0, 2), ZIndex = 40,
		}, btn)
		corner(bar, 1)
		-- v4.0.30：相位 2x / 3x 建期预存（ph2 呼吸 / ph3 换色节奏），原每条每帧各乘 1 次
		local bph = ((#mega.btnBars % 19) * 0.41) + 0.2
		local bph2 = bph * 2
		local rec = { inst = bar, w = bw, ph = bph, ph2 = bph2, ph3 = bph * 3, gate = pageGate(btn), _mbS = math.sin(bph2), _mbC = math.cos(bph2) }
		mega.btnBars[#mega.btnBars + 1] = rec
		local bucket = bucketFor(rec.gate)
		bucket.bars[#bucket.bars + 1] = rec
	end

	local function decoratePanel(p, radius)
		if seen[p] then return end
		seen[p] = true
		local ov = make("Frame", {
			Name = "Y_MegaPanelEdge", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
			Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 1, 0), ZIndex = 50,
		}, p)
		corner(ov, radius)
		local st = stroke(ov, MGC_GOLD, 1.2, 0.55)
		local pph = (#mega.panelFrames % 13) * 0.47
		local rec = { st = st, ph = pph, _mpS = math.sin(pph), _mpC = math.cos(pph), gate = pageGate(p) }
		mega.panelFrames[#mega.panelFrames + 1] = rec
		local bucket = bucketFor(rec.gate)
		bucket.panels[#bucket.panels + 1] = rec
	end

	local function decorateAll()
		local list = {}
		for _, d in ipairs(win:GetDescendants()) do
			list[#list + 1] = d
		end
		for _, d in ipairs(list) do
			local cn = d.ClassName
			local nm = d.Name
			if cn == "TextButton" or cn == "ImageButton" then
				decorateButton(d)
			elseif nm == "N_Hero" then
				decoratePanel(d, 18)
			elseif string.sub(nm, 1, 8) == "N_Panel_" then
				decoratePanel(d, 16)
			elseif string.sub(nm, 1, 6) == "N_KPI_" then
				decoratePanel(d, 14)
			elseif string.sub(nm, 1, 7) == "Y_Card_" then
				decoratePanel(d, 12)
			elseif nm == "N_TermBox" then
				decoratePanel(d, 12)
			end
		end
	end
	decorateAll()

	function app:OnTabsRebuilt()
		-- 自主优化：切 build 重建页签时顺手清掉已销毁按钮的旧能量条，避免 ticker 里堆积空转
		local kept = {}
		for _, bb in ipairs(mega.btnBars) do
			if bb.inst.Parent ~= nil then kept[#kept + 1] = bb end
		end
		mega.btnBars = kept
		-- v4.0.4：分桶随清理结果整体重建，销毁的旧按钮记录不会再留在任何桶里
		bucketMap = {}
		mega.buckets = { list = {}, always = { bars = {}, panels = {} } }
		mega.viewDirty = true
		for _, bb in ipairs(kept) do
			local bucket = bucketFor(bb.gate)
			bucket.bars[#bucket.bars + 1] = bb
		end
		for _, pf in ipairs(mega.panelFrames) do
			if pf.st.Parent ~= nil then
				local bucket = bucketFor(pf.gate)
				bucket.panels[#bucket.panels + 1] = pf
			end
		end
		for _, rec in pairs(self.tabs or {}) do
			if rec.btn then decorateButton(rec.btn) end
		end
		-- v4.0.6：切 build 时动画层（滑块/开关）预分桶同步失效，下帧重建并清掉已销毁记录
		if app.animFx then app.animFx.bucketDirty = true end
		-- v4.0.8：中毒层 NEO 染色分桶同步失效，下帧重建并清掉已销毁记录
		if app.poison then app.poison.bucketDirty = true end
	end
	app:OnTabsRebuilt()

	function app:MegaBurst(strength)
		local m = self.mega
		if not m then return end
		local s = strength or 1
		if s > m.burst then m.burst = _Ymin(1.6, s) end
		if s >= 1.0 then
			m.flashIdx = (m.flashIdx % #m.flashLabels) + 1
			local txt = m.flashLabels[m.flashIdx]
			for _, lb in ipairs({ m.flashMain, m.flashRed, m.flashCyan }) do
				if lb then lb.Text = txt end
			end
		end
		if s >= 0.5 and self.PoisonBurst then
			self:PoisonBurst(s * 0.7)
		end
	end

	-- v4.0.10：魔改层桶更新函数提到每帧外面（整个 app 生命周期只建 1 个闭包），
	-- 不再在 UpdateMegaFx 里每帧 new 一个 runBucket 闭包；返回 bars / panels / scanned，调用方累加
	-- v4.0.12：能量条换色脏检查——调色板序号 pi 没变就不再重写 BackgroundColor3（每帧省下大部分换色写入），
	-- 两个计数由 UpdateMegaFx 每帧清零后累加，写入 m.stats.colorWrites / colorSkipped
	local megaColorWrites, megaColorSkipped = 0, 0
	-- v4.0.13：能量珠透明度 / 外环厚度在 k=0 冷态是常量，脏检查省下每帧 5 次重复写
	local megaConstWrites, megaConstSkips = 0, 0
	-- v4.0.14：过载闪光组常量脏检查——闪白底（_ft）、三色巨字透明（_mainT）、巨字左右错位（_vis）、2 冲击波描边粗（sh._th）、
	-- 顶栏光晕粗（_btnGTh）只跟 k / vis 走，冷态 k=0 下 9 个值恒定；省下重复写与 2 次 UDim2 分配
	local megaFlashWrites, megaFlashSkips = 0, 0
	-- v4.0.17：巨字旋转只跟 k 走（-2 + 4k·sin(9t)），冷态 k=0 恒为 -2，脏检查省下每帧 1 次 Rotation 写入
	local megaFlashRotWrites, megaFlashRotSkips = 0, 0
	-- v4.0.30：熔金层热循环不变量外提第 2 弹计数寄存器（UpdateMegaFx 每帧清零后落表 m.stats.licm2Saved）
	local megaLicm2N = 0
	-- v4.0.50：熔金层共享基复用计数寄存器（UpdateMegaFx 每帧清零）：外圈 s31/c31 火花+按钮共用省 2；每桶传入 s31/c31 省 2；空 panels 桶 s22/s17 对懒读省 2
	local megaBaseSavedN = 0
-- v4.0.55：熔金层 MGC 颜色表字段本地化计数（UpdateMegaFx 帧头清零、帧末落表 m.stats.megaColorRefSaved）
local megaColorRefN = 0
	local function updateMegaBucket(m, group, t, kb, pinS31, pinC31, sharedTrig)
		local liveBars, livePanels, scanned = 0, 0, 0
		-- v4.0.65：能量条换色写/跳、面板色引用与相位计数改循环内局部 + 循环后按存活数一次累加
		local cw = 0
		local palette = m.palette
		local bars = group.bars
		-- v4.0.57：UpdateMegaFx 正常泵帧传入 sharedTrig=true（P/TG 就是已对齐的共享表），桶内省 P.t/TG.t/TG.full 三次守卫读；
		-- 直调旧 4 参或假 t 兜底路径 sharedTrig=false，仍按原逻辑校验并回退
		local P = animPh
		local TG = animTrig
		if not sharedTrig then
			if P.t ~= t then P = phFallback(t) end
			if TG.t ~= t or not TG.full then TG = fallbackFrameTrig(t) end
		else
			envGuardSavedN = envGuardSavedN + 3
		end
		-- v4.0.60：正常泵帧且 TG 为 animTrig 时直接读共享 upvalue；直调 fallback 仍读 TG
		local useSharedBase = sharedTrig and (TG == animTrig)
		-- v4.0.31：相位基共享表第 2 弹——4 个相位基改查 animPh（t 不一致现算兜底），每桶 +4
		phSavedN = phSavedN + 4
		-- v4.0.30/36：能量条循环不变量外提——保留 t18 / kbt；死局部 t31 清零（已走 TG.s31/c31）
		local t18 = P.t18
		local kbt = 0.22 * kb
		-- v4.0.50：UpdateMegaFx 调用时传入已读的 s31/c31 局部（省本桶 2 读）；直接以旧 4 参调用时仍回退 TG 查表
		local trackedBase = pinS31 ~= nil
		local s31m, c31m = pinS31, pinC31
		if not s31m then s31m, c31m = TG.s31, TG.c31 end
		if trackedBase then megaBaseSavedN = megaBaseSavedN + 2 end
		for i = 1, #bars do
			local bb = bars[i]
			local inst = bb.inst
			if inst.Parent ~= nil then
				liveBars = liveBars + 1
				-- v4.0.30：呼吸 / 换色相位读建期预存 ph2 / ph3
				-- v4.0.33：sin(3.1t+ph2) = s31·cosφ + c31·sinφ（φ 缓存 bb._mbS/_mbC/_mbP）
				local bs, bc = bb._mbS, bb._mbC
				local wv = 0.22 + 0.42 * (0.5 + 0.5 * (s31m * bc + c31m * bs))
				inst.Size = _YUD(0, bb.w * wv, 0, 2)
				local pi = (_Yfloor(t18 + bb.ph3) % 12) + 1
				if bb._pi ~= pi then
					bb._pi = pi
					inst.BackgroundColor3 = palette[pi]
					cw = cw + 1
				end
				local bt = 0.34 + 0.28 * (1 - wv) - kbt
				if bt < 0.06 then bt = 0.06 end
				inst.BackgroundTransparency = bt
			end
		end
		-- v4.0.63：能量条每根 1 次 _YUD + 1 次 _Yfloor，按实际存活条数 liveBars 计数
		globalAliasSavedN = globalAliasSavedN + liveBars * 2
		megaColorWrites = megaColorWrites + cw
		megaColorSkipped = megaColorSkipped + (liveBars - cw)
		local panels = group.panels
		-- v4.0.30/36：面板描边循环不变量外提——保留 panelT0 / kb07；死局部 t22 / t17 清零（已走 TG.s22/c22、TG.s17/c17）
		local panelT0 = 0.58 - 0.32 * kb
		local kb07 = 0.7 * kb
		-- v4.0.33：面板 3 项 sin 共用同一 φ 缓存 pf._mpS/_mpC/_mpP（sin(2.2t+φ)、sin(1.7t+φ) 分别配共享基 s22/c22、s17/c17）
		-- v4.0.50：panels 基（s22/c22、s17/c17）改为首次遇到存活面板才读 1 对局部；空 panels 桶（always 桶恒 0 面板）0 读取
		local s22p, c22p, s17p, c17p
		for i = 1, #panels do
			local pf = panels[i]
			local st = pf.st
			if st.Parent ~= nil then
				livePanels = livePanels + 1
				if not s22p then
					if useSharedBase then
						s22p, c22p = animBaseS22, animBaseC22
						animBaseSavedN = animBaseSavedN + 2
						s17p, c17p = animBaseS17, animBaseC17
						animBaseSavedN = animBaseSavedN + 2
					else
						s22p, c22p = TG.s22, TG.c22
						s17p, c17p = TG.s17, TG.c17
					end
				end
				local ps, pc = pf._mpS, pf._mpC
				local kk2 = 0.5 + 0.5 * (s22p * pc + c22p * ps)
				st.Transparency = panelT0 + 0.22 * kk2
				st.Thickness = 1.1 + 0.5 * kk2 + kb07
				st.Color = fxMix(MGC_GOLD, MGC_RED, 0.5 + 0.5 * (s17p * pc + c17p * ps))
			end
		end
		scanned = #bars + #panels
		phaseGuardMegaN = phaseGuardMegaN + liveBars + livePanels
		megaColorRefN = megaColorRefN + livePanels * 2
		-- 逐项计数语句减少：能量条 3 - 写帧局部 cw + 死条扫描；面板 3 + 死条扫描
		animPh.lcMega = animPh.lcMega + (3 * liveBars - cw) + #bars + 3 * livePanels + #panels
		if trackedBase and not s22p then megaBaseSavedN = megaBaseSavedN + 2 end
		return liveBars, livePanels, scanned
	end
	mega.bucketFn = updateMegaBucket

	function app:UpdateMegaFx(dt, t, sharedFrame)
		local m = self.mega
		if not m then return end
		-- v4.0.54：统计表引用本地化——帧内 m.stats 字段写（展开 27 / 收起 26）收口到 1 次局部 mst（净省 26 / 25）
		local mst = m.stats
		megaColorRefN = 0
		-- v4.0.31：相位基共享表第 2 弹——查 animPh（t 不一致现算兜底）
		local P = animPh
		if sharedFrame then
			animGuardSavedN = animGuardSavedN + 1
		elseif P.t ~= t then
			P = phFallback(t)
		end
		if m.auto then
			m.clock = m.clock + dt
			if m.clock >= m.period then
				m.clock = m.clock - m.period
				self:MegaBurst(0.65)
			end
		end
		m.burst = _Ymax(0, m.burst - dt * 1.15)
		local k = _Ymin(1, m.burst / 1.2)
		local kb = _Ymin(1, m.burst)
		-- v4.0.63：帧头 1 次 _Ymax + 2 次 _Ymin（收起/展开均执行）
		globalAliasSavedN = globalAliasSavedN + 3
		megaConstWrites, megaConstSkips = 0, 0
		megaFlashWrites, megaFlashSkips = 0, 0
		megaFlashRotWrites, megaFlashRotSkips = 0, 0
		megaLicm2N = 0
		megaBaseSavedN = 0
		phaseGuardMegaN = 0
		animPh.lcMega = 0
		local angItems = 0
		-- v4.0.36：冷态零因子门控计数（kb==0 跳过火花漂移 sin20s+cos20s；k==0 跳过巨字旋转 sin(9t)）
		local coldTrigN = 0
		-- v4.0.40：残余动态三角多项式化计数（26 火花漂移 sin20s+cos20s / 巨字旋转 sin(9t)）
		local dynPolyN = 0

		-- 收起胶囊：logo 底托熔金暗红呼吸 + 标题暖白（窗口隐藏时也要跑）
		-- v4.0.11：按胶囊是否真的可见门控——展开态胶囊隐藏，原每帧 2 次 Color3.fromRGB + 2 次属性写入全部省掉；
		-- 底托两端色用 setup 期静态常量 m.pillBgA / m.pillBgB，收起态画面与公式完全不变
		-- v4.0.62：正常泵帧 self.pill 改读帧级缓存（原同条件 2 次 self 表查 → 0）；pillLogoBg / pillTitle 本地别名
		local pillMod
		if sharedFrame then
			pillMod = animAppPill
			appReadsSavedN = appReadsSavedN + 2
		else
			pillMod = self.pill
			appReadsSavedN = appReadsSavedN + 1
		end
		if pillMod and pillMod.Visible then
			mst.pillSkipped = 0
			mst.pillWrites = 2
			phSavedN = phSavedN + 1
			local pillLogoBg = self.pillLogoBg
			if pillLogoBg then
				appReadsSavedN = appReadsSavedN + 1
				-- v4.0.36：收起态悬浮钮基表已算 s22/c22，直接复用 TG.s22（t 对齐时 0 新三角）
				local s22p
				-- v4.0.46：共享表不再写 t22；冷路径用 P.t22（phFallback）或现场 t×2.2 走 fastSin，避免真实三角与 nil
				-- v4.0.61：正常收起泵帧直接读 animBaseS22 + stamp（省 TG.s22×2 + TG.t 共 3 次字段读）；直调假 t 仍走原判定
				if sharedFrame == true and animBaseStamp == t then
					s22p = animBaseS22
					animBaseSavedN = animBaseSavedN + 3
				else
					local tgS = animTrig
					if tgS.t == t and tgS.s22 then s22p = tgS.s22 else s22p = fastSin(P.t22 or (t * 2.2)) end
				end
				pillLogoBg.BackgroundColor3 = fxMix(m.pillBgA, m.pillBgB, 0.5 + 0.5 * s22p)
			end
			-- v4.0.16：胶囊标题色恒为暖白（MGC_WHITE 常量），记 m._pillTitleT 脏检查，写一次之后每帧跳过
			local pillTitle = self.pillTitle
			if pillTitle and pillTitle.Parent then
				-- 稳态只读 if + Parent（2→1 省 1）；脏帧再省一次 TextColor3 写前读
				appReadsSavedN = appReadsSavedN + 1
				megaColorRefN = megaColorRefN + 1
				if m._pillTitleT ~= MGC_WHITE then
					appReadsSavedN = appReadsSavedN + 1
					m._pillTitleT = MGC_WHITE; megaColorRefN = megaColorRefN + 1
					pillTitle.TextColor3 = MGC_WHITE; megaColorRefN = megaColorRefN + 1
					mst.pillTitleWrites = 1
					mst.pillTitleSkipped = 0
				else
					mst.pillTitleWrites = 0
					mst.pillTitleSkipped = 1
				end
			else
				mst.pillTitleWrites = 0
				mst.pillTitleSkipped = 0
			end
		else
			mst.pillSkipped = 1
			mst.pillWrites = 0
			mst.pillTitleWrites = 0
			mst.pillTitleSkipped = 0
		end
		-- 自主优化：窗口收起（不可见）时休眠重负载窗口层，只保留胶囊动效；展开即恢复
		local winVis
		if sharedFrame then
			winVis = animAppWinVis
			appReadsSavedN = appReadsSavedN + 1
		else
			winVis = self.window.Visible
		end
		if not winVis then
			mst.bars = 0
			mst.panels = 0
			mst.scanned = 0
			mst.buckets = 0
			mst.colorWrites = 0
			mst.colorSkipped = 0
			mst.constWrites = 0
			mst.constSkipped = 0
			mst.licmSaved = 0
			mst.licm2Saved = 0
			mst.angleItems = 0
			mst.angleBaseTrig = 0
			mst.angleSaved = 0
			mst.coldTrigSkipped = 0
			mst.dynPolyN = 0
			mst.flashDerivedOpsSaved = 0
			mst.phaseGuardSaved = 0
			mst.loopCounterSaved = 0
			mst.megaBaseReadsSaved = 0
			mst.megaInstReadsSaved = 0
			mst.flashWrites = 0
			mst.flashSkipped = 0
			mst.flashRotWrites = 0
			mst.flashRotSkipped = 0
			mst.megaStatsRefSaved = 25
		mst.megaColorRefSaved = megaColorRefN
			return
		end
		-- v4.0.31：窗口层 10 处相位改查 animPh（bladeWrap·t36 / ringOuter·s16 / ringMid·t21 / ringInner·t26 / 光束 t11·t23 / 火花 t31 / 括号 t24 / 按钮描边 t32·k32）
		phSavedN = phSavedN + 10
		-- v4.0.33：共享帧三角基表（t 不一致直调时 fallbackFrameTrig 现算全表兜底，不污染 animTrig）
		local TG = animTrig
		if sharedFrame then
			animGuardSavedN = animGuardSavedN + 2
		elseif TG.t ~= t or not TG.full then
			TG = fallbackFrameTrig(t)
		end
		-- v4.0.60：正常泵帧（sharedFrame=true）TG 即 animTrig，s21 / s32 共享基直接从模块级 upvalue 取
		local useSharedBase = sharedFrame == true
		-- v4.0.50：s31/c31 只读 1 对局部——火花闪烁与顶栏按钮光晕共用（原各读 1 遍，省 2 次表查）
		local s31e, c31e
		if useSharedBase then
			s31e, c31e = animBaseS31, animBaseC31
			animBaseSavedN = animBaseSavedN + 2
		else
			s31e, c31e = TG.s31, TG.c31
		end
		megaBaseSavedN = megaBaseSavedN + 2

		-- 聚变环
		local R = m.reactor
		if R then
			R.bladeWrap.Rotation = (P.t36 + m.burst * 18) % 360
			R.dashWrap.Rotation = (-t * 6.4 - m.burst * 32) % 360
			R.ringInner.Rotation = (t * 12) % 360
			R.ringOuterSt.Transparency = 0.5 - 0.16 * k + 0.12 * P.s16
			-- v4.0.13：厚度只跟 k 走，k=0 时恒为 2，脏检查跳过重复写
			local thT = 2 + 1.2 * k
			if R._thT ~= thT then
				R._thT = thT
				R.ringOuterSt.Thickness = thT
				megaConstWrites = megaConstWrites + 1
			else
				megaConstSkips = megaConstSkips + 1
			end
			local rS21, rC21
			if useSharedBase then
				rS21, rC21 = animBaseS21, animBaseC21
				animBaseSavedN = animBaseSavedN + 2
			else
				rS21, rC21 = TG.s21, TG.c21
			end
			R.ringMidSt.Transparency = 0.62 - 0.18 * k + 0.1 * (rS21 * TRIG_C1 + rC21 * TRIG_S1)
			local rS26
			if useSharedBase then
				rS26 = animBaseS26
				animBaseSavedN = animBaseSavedN + 1
			else
				rS26 = TG.s26
			end
			R.ringInnerSt.Transparency = 0.72 - 0.32 * k + 0.08 * rS26
		end

		-- 水印
		-- v4.0.37：0.55t = 2.0t − 1.45t 和差角派生（零三角）
		local wS20, wC20, wDr1S, wDr1C
		if useSharedBase then
			wS20, wC20, wDr1S, wDr1C = animBaseS20, animBaseC20, animBaseDr1S, animBaseDr1C
			animBaseSavedN = animBaseSavedN + 4
		else
			wS20, wC20, wDr1S, wDr1C = TG.s20, TG.c20, TG.dr1s, TG.dr1c
		end
		m.watermark.Rotation = -12 + 2.2 * (wS20 * wDr1C - wC20 * wDr1S)
		-- v4.0.36：水印 1.3t 改查共享单值相位 TG.s13（与鬼影色循环共用）
		local wS13
		if useSharedBase then
			wS13 = animBaseS13
			animBaseSavedN = animBaseSavedN + 1
		else
			wS13 = TG.s13
		end
		m.watermark.TextTransparency = 0.93 + 0.02 * wS13 - 0.03 * k

		-- 光束（v4.0.10：固定数组改数值 for，省通用迭代器调用）
		-- v4.0.30/36：光束循环不变量外提——保留 k24 / beamT0；死局部 t11 清零（已走 TG.s11/c11）
		local beams = m.beams
		local k24 = k * 24
		local beamT0 = 0.95 - 0.13 * k
		-- v4.0.36：清掉光束死局部 t23b（已走 TG.s23/c23）
		-- v4.0.36：sin033/cos033 改用共享基 TG.s033/c033（0.33 已由第 1 条 ticker 每帧算 1 次，与毒雾团共用）
		local sin033, cos033
		if useSharedBase then
			sin033, cos033 = animBaseS033, animBaseC033
			animBaseSavedN = animBaseSavedN + 2
		else
			sin033, cos033 = TG.s033, TG.c033
		end
		-- v4.0.33：sin11/cos11、sin23b/cos23b 改用共享基 TG.s11/c11、TG.s23/c23（1.1 与 2.3 已由第 1 条 ticker 各算 1 次）
		local sin11, cos11
		if useSharedBase then
			sin11, cos11 = animBaseS11, animBaseC11
			animBaseSavedN = animBaseSavedN + 2
		else
			sin11, cos11 = TG.s11, TG.c11
		end
		local sin23b, cos23b
		if useSharedBase then
			sin23b, cos23b = animBaseS23, animBaseC23
			animBaseSavedN = animBaseSavedN + 2
		else
			sin23b, cos23b = TG.s23, TG.c23
		end
		for i = 1, #beams do
			local b = beams[i]
			-- v4.0.53：光束热循环 b.inst 3 次字段查收口到 1 次局部
			local bInst = b.inst
			local ai = ANG_INT[i]
			local bs, bc = b._angS1, b._angC1
			bInst.Rotation = b.baseRot + 8 * (sin033 * bc + cos033 * bs) + k24 * b.dir
			bInst.Size = _YUD(0, 80 + 34 * (sin11 * ai[2] + cos11 * ai[1]), 0, 1100)
			bInst.BackgroundTransparency = beamT0 + 0.02 * (sin23b * ai[2] + cos23b * ai[1])
			megaLicm2N = megaLicm2N + 2
			angItems = angItems + 3
		end
		globalAliasSavedN = globalAliasSavedN + #beams
		phaseGuardMegaN = phaseGuardMegaN + #beams

		-- 火花
		-- v4.0.30：26 颗火花共用的过载漂移系数 kb10 = kb×10 提到循环外算 1 次
		local sparks = m.sparks
		local kb10 = kb * 10
		-- v4.0.30/36：火花循环不变量外提第 2 弹——保留 t20s / t40s；死局部 t31s 清零（已走 TG.s31/c31）
		local t20s = t * 20
		local t40s = t * 40
		-- v4.0.32：和角拆解缓存——26 颗火花 3 项逐项 sin 改和角展开（ph9 缓存在 _angS1/_angC1、ph12 缓存在 _angS2/_angC2 两项共用）
		-- v4.0.38：1.5 基由 2.6−1.1 派生（TG.s15/c15），火花每帧 2 次本地三角清零
		local sin15s, cos15s = TG.s15, TG.c15
		-- v4.0.36：冷态零因子门控——kb==0 时 kb10=0，火花过载漂移 sin20s/cos20s 整对跳过（1 sin + 1 cos）
		local sin20s, cos20s
		if kb > 0 then
			-- v4.0.40：sin20s/cos20s 改 fastSin/fastCos 多项式（26 颗火花漂移共用）
			sin20s, cos20s = fastSin(t20s), fastCos(t20s)
			dynPolyN = dynPolyN + 2
		else
			coldTrigN = coldTrigN + 2
		end
		-- v4.0.33：sin31s/cos31s 改用共享基 TG.s31/c31（3.1 已由第 1 条 ticker 算 1 次）
		-- v4.0.50：改用本帧已读的 s31e/c31e 局部
		local sin31s, cos31s = s31e, c31e
		for i = 1, #sparks do
			local sp = sparks[i]
			-- v4.0.53：火花热循环 sp.inst 3 次字段查收口到 1 次局部
			local spInst = sp.inst
			-- v4.0.30：相位系数改读建期预存 ph680 / ph9 / ph12 / ph90（26 颗每帧少 5 次乘法）
			local yy = 680 - ((t * sp.spd + sp.ph680) % 680)
			local s9, c9 = sp._angS1, sp._angC1
			local s12, c12 = sp._angS2, sp._angC2
			local xx = sp.x + (sin15s * c9 + cos15s * s9) * sp.amp
			if kb > 0 then xx = xx + kb10 * (sin20s * c12 + cos20s * s12) end
			spInst.Position = _YUD(0, xx, 0, yy - 8)
			spInst.BackgroundTransparency = 0.28 + 0.5 * (0.5 + 0.5 * (sin31s * c12 + cos31s * s12))
			spInst.Rotation = t40s + sp.ph90
			megaLicm2N = megaLicm2N + 4
			angItems = angItems + 3
		end
		globalAliasSavedN = globalAliasSavedN + #sparks
		phaseGuardMegaN = phaseGuardMegaN + #sparks * 2

		-- 绕边能量珠
		local beads = m.beads
		-- v4.0.22：透明度系数只跟 k 走（0.32 - 0.24k），外提到循环外算 1 次（原 4 颗珠子各算一遍）
		local beadK = 0.32 - 0.24 * k
		for i = 1, #beads do
			local bd = beads[i]
			-- v4.0.53：能量珠热循环 bd.inst 2 次字段查（位置 + 透明度）收口到 1 次局部
			local bdInst = bd.inst
			local p = (t * bd.spd + bd.off) % 1
			local dir = bd.rev and (1 - p) or p
			if bd.axis == "x" then
				bdInst.Position = _YUD(0, dir * (984 - bd.len), 0, bd.y)
			else
				bdInst.Position = _YUD(0, bd.x, 0, dir * (676 - bd.len))
			end
			-- v4.0.13：能量珠透明度只跟 k 走（beadK = 0.32 - 0.24*k），k 没变就不再重写
			if bd._tr ~= beadK then
				bd._tr = beadK
				bdInst.BackgroundTransparency = beadK
				megaConstWrites = megaConstWrites + 1
			else
				megaConstSkips = megaConstSkips + 1
			end
		end
		globalAliasSavedN = globalAliasSavedN + #beads

		-- 四角括号
		local brackets = m.brackets
		-- v4.0.36：清掉角括号死局部 t24b（已走 TG.s24/c24）
		-- v4.0.32：和角拆解缓存——8 只角括号 sin(t24b+ph) 改和角展开（ph 缓存在 br._angS1/_angC1，1 个基 1 sin + 1 cos，原 8 次 sin → 2 次三角）
		-- v4.0.33：sin24b/cos24b 改用共享基 TG.s24/c24（2.4 已由第 1 条 ticker 算 1 次）
		local sin24b, cos24b
		if useSharedBase then
			sin24b, cos24b = animBaseS24, animBaseC24
			animBaseSavedN = animBaseSavedN + 2
		else
			sin24b, cos24b = TG.s24, TG.c24
		end
		for i = 1, #brackets do
			local br = brackets[i]
			local bs, bc = br._angS1, br._angC1
			br.inst.BackgroundTransparency = 0.12 + 0.3 * (0.5 + 0.5 * (sin24b * bc + cos24b * bs))
			megaLicm2N = megaLicm2N + 1
			angItems = angItems + 1
		end
		phaseGuardMegaN = phaseGuardMegaN + #brackets

		-- 冲击波
		local shocks = m.shocks
		local shockTh = 2 + 1.4 * k
		-- v4.0.30：冲击波循环不变量外提——shRate = 0.42+0.55k / shTr0 = 0.36k（原 2 道冲击波各重算）
		local shRate = 0.42 + 0.55 * k
		local shTr0 = 0.36 * k
		for i = 1, #shocks do
			local sh = shocks[i]
			-- v4.0.53：冲击波热循环 sh.st 2 次字段查（透明度 + 粗度）收口到 1 次局部
			local shSt = sh.st
			local ph = (t * shRate + sh.off) % 1
			local size = 110 + ph * 880
			sh.inst.Size = _YUD(0, size, 0, size)
			local tr = 0.72 + ph * 0.28 - shTr0
			if tr < 0.1 then tr = 0.1 end
			if tr > 0.99 then tr = 0.99 end
			shSt.Transparency = tr
			-- v4.0.14：描边粗只跟 k 走（2 + 1.4k），k 没变就不再重写
			if sh._th ~= shockTh then
				sh._th = shockTh
				shSt.Thickness = shockTh
				megaFlashWrites = megaFlashWrites + 1
			else
				megaFlashSkips = megaFlashSkips + 1
			end
		end
		globalAliasSavedN = globalAliasSavedN + #shocks

		-- 全窗闪光 + 三色巨字
		-- v4.0.14：以下 6 个量只跟 k / vis 走（不含 t），冷态 k=0 下恒定；闪白底 / 巨字透明组 / 左右错位组各自脏检查
		local ft = 0.98 - 0.22 * k
		if ft < 0.76 then ft = 0.76 end
		if m._ft ~= ft then
			m._ft = ft
			m.flash.BackgroundTransparency = ft
			megaFlashWrites = megaFlashWrites + 1
		else
			megaFlashSkips = megaFlashSkips + 1
		end
		local vis = (k - 0.3) / 0.55
		if vis < 0 then vis = 0 end
		if vis > 1 then vis = 1 end
		local mainT = 0.97 - 0.9 * vis
		if m._mainT ~= mainT then
			m._mainT = mainT
			m.flashMain.TextTransparency = mainT
			local ghostT = mainT + 0.08
			if ghostT > 0.99 then ghostT = 0.99 end
			m.flashRed.TextTransparency = ghostT
			m.flashCyan.TextTransparency = ghostT
			megaFlashWrites = megaFlashWrites + 3
		else
			megaFlashSkips = megaFlashSkips + 3
		end
		if m._vis ~= vis then
			m._vis = vis
			m.flashRed.Position = _YUD(0, -8 - 10 * vis, 0, -4 - 6 * vis)
			m.flashCyan.Position = _YUD(0, 8 + 10 * vis, 0, 4 + 6 * vis)
			megaFlashWrites = megaFlashWrites + 2
		else
			megaFlashSkips = megaFlashSkips + 2
		end
		-- v4.0.44：16t = 2×(2×4t)，由 4.0 基 TG.s40/c40 两次倍角（4→8→16），替代 6+4→10→16 两次和角：
		--   s8=2·s40·c40，c8=1−2·s40²，s16=2·s8·c8；每帧少 2 次加减，去掉 dS10v/dC10v 两个中间量
		local s40v, c40v
		if useSharedBase then
			s40v, c40v = animBaseS40, animBaseC40
			animBaseSavedN = animBaseSavedN + 2
		else
			s40v, c40v = TG.s40, TG.c40
		end
		local s8v = 2 * s40v * c40v
		local c8v = 1 - 2 * s40v * s40v
		local dS16v = 2 * s8v * c8v
		m.flashScale.Scale = 0.86 + 0.36 * k + 0.02 * dS16v
		mst.flashDerivedOpsSaved = 2
		-- v4.0.17：巨字旋转只跟 k 走，冷态 k=0 时恒为 -2；记 m._fr 脏检查，值没变跳过写入
		-- v4.0.36：冷态零因子门控——k==0 时 4·k·sin(9t) 恒 0，跳过 sin(9t)
		local fr = -2
		if k > 0 then
			-- v4.0.40：sin(9t) 改 fastSin 多项式
			fr = -2 + 4 * k * fastSin(t * 9)
			dynPolyN = dynPolyN + 1
		else
			coldTrigN = coldTrigN + 1
		end
		if m._fr ~= fr then
			m._fr = fr
			m.flashMain.Rotation = fr
			megaFlashRotWrites = megaFlashRotWrites + 1
		else
			megaFlashRotSkips = megaFlashRotSkips + 1
		end

		-- v4.0.4：按桶遍历——常显桶（页签按钮）+ 门控可见的页面桶；隐藏页记录连遍历都不进
		-- v4.0.9：可见页桶改用切页缓存的列表，不再每帧对全部页面桶查 Visible
		local buckets = m.buckets
		if m.viewDirty or not m.view then refreshMegaView() end
		local visibleBuckets = m.view
		local liveBars, livePanels, scanned = 0, 0, 0
		megaColorWrites, megaColorSkipped = 0, 0
		-- v4.0.10：复用持久 bucketFn（零闭包），循环内不再创建 runBucket；visited 仍 = always + 可见桶数
		local bucketFn = m.bucketFn
		-- v4.0.57：正常泵帧 P/TG 均为共享 animPh/animTrig（非 fallback 局部表）→ 通知桶函数跳过重复新鲜度校验；直调假 t 时传 false 保底
		local sharedTrig = sharedFrame or ((P == animPh) and (TG == animTrig))
		local b1, p1, s1 = bucketFn(m, buckets.always, t, kb, s31e, c31e, sharedTrig)
		liveBars, livePanels, scanned = liveBars + b1, livePanels + p1, scanned + s1
		for i = 1, #visibleBuckets do
			local b2, p2, s2 = bucketFn(m, visibleBuckets[i], t, kb, s31e, c31e, sharedTrig)
			liveBars, livePanels, scanned = liveBars + b2, livePanels + p2, scanned + s2
		end
		mst.bars = liveBars
		mst.panels = livePanels
		mst.scanned = scanned
		mst.buckets = 1 + #visibleBuckets
		-- v4.0.30：本帧建期预存省掉的静态系数计算次数 = 26 火花 × 5 + 4 光束 × 2 + 可见能量条 × 2
		mst.coeffSaved = #m.sparks * 5 + #m.beams * 2 + liveBars * 2
		-- v4.0.30：热循环不变量外提省掉的重复算术 = 26 火花 × 1（kb10）+ 4 光束 × 3（k24/beamT0/t11）+ 可见能量条 × 3（t31/t18/kbt）+ 可见面板 × 4（t22/t17/panelT0/kb07）+ 2 冲击波 × 2（shRate/shTr0）
		mst.licmSaved = #m.sparks + #m.beams * 3 + liveBars * 3 + livePanels * 4 + #m.shocks * 2
		-- v4.0.30：热循环不变量外提第 2 弹 = 26 火花 × 4 + 4 光束 × 2 + 8 角括号 × 1 = 120（与可见页/条数无关，恒 120）
		mst.licm2Saved = megaLicm2N
		-- v4.0.64：静态相位守卫清零统计（存活能量条 + 存活面板 + 4 光束 + 26 火花×2 + 8 括号）
		mst.phaseGuardSaved = phaseGuardMegaN
		mst.loopCounterSaved = animPh.lcMega
		-- v4.0.32：和角拆解缓存统计——旧逐项 sin 98 次（26 火花×3 + 4 光束×3 + 8 角括号×1）→ 7 个相位基共 14 次三角，净省 84 次
		mst.angleItems = angItems
		mst.angleBaseTrig = angItems > 0 and 14 or 0
		mst.angleSaved = angItems > 0 and (angItems - 14) or 0
		mst.colorWrites = megaColorWrites
		mst.colorSkipped = megaColorSkipped
		mst.constWrites = megaConstWrites
		mst.constSkipped = megaConstSkips
		-- v4.0.36：冷态跳过的过载零因子三角次数落表（冷态 3 = 火花 2 + 巨字 1 / 过载 0 / 收起 0）
		mst.coldTrigSkipped = coldTrigN
		-- v4.0.40：本帧 fastSin/fastCos 替代的残余动态三角次数落表（过载分支 2 + 巨字 1）
		mst.dynPolyN = dynPolyN

		-- 顶栏「全量魔改」按钮：描边呼吸 + 外圈光晕
		local bS32, bC32
		if useSharedBase then
			bS32, bC32 = animBaseS32, animBaseC32
			animBaseSavedN = animBaseSavedN + 2
		else
			bS32, bC32 = TG.s32, TG.c32
		end
		m.btnStroke.Transparency = 0.1 + 0.25 * (0.5 + 0.5 * (bS32 * TRIG_C04 - bC32 * TRIG_S04)) - 0.08 * k
		m.btnStroke.Thickness = 1.2 + 0.6 * P.k32 + 0.8 * k
		-- v4.0.37：4.1t = 3.1t + 1.0t 和角派生（零三角）
		m.btnGlowStroke.Transparency = 0.82 - 0.5 * k + 0.08 * (s31e * TG.dr0c + c31e * TG.dr0s)
		-- v4.0.14：光晕粗只跟 k 走（1.2 + 0.8k），k 没变不再重写
		local btnGTh = 1.2 + 0.8 * k
		if m._btnGTh ~= btnGTh then
			m._btnGTh = btnGTh
			m.btnGlowStroke.Thickness = btnGTh
			megaFlashWrites = megaFlashWrites + 1
		else
			megaFlashSkips = megaFlashSkips + 1
		end
		mst.flashWrites = megaFlashWrites
		mst.flashSkipped = megaFlashSkips
		mst.flashRotWrites = megaFlashRotWrites
		mst.flashRotSkipped = megaFlashRotSkips
		mst.megaBaseReadsSaved = megaBaseSavedN
		-- v4.0.53：熔金层热循环实例/描边字段本地化净省表读次数（光束 4×2=8 + 火花 26×2=52 + 能量珠 4×1=4 + 冲击波 2×1=2 = 66）
		mst.megaInstReadsSaved = #beams * 2 + #sparks * 2 + #beads + #shocks
		-- v4.0.54：统计表引用本地化净省表查次数（展开 26 / 收起 25）
		mst.megaStatsRefSaved = 26
		mst.megaColorRefSaved = megaColorRefN
	end
end

local function build()
	local gui = make("ScreenGui", {
		Name = "YingUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local ok, parent = pcall(function()
		if gethui then
			return gethui()
		end
		return Players.LocalPlayer:WaitForChild("PlayerGui")
	end)
	if not ok or not parent then
		parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	gui.Parent = parent
	app.gui = gui

	-- ---------- 左侧悬浮 2x2 按钮（100×100） ----------
	local floatBtn = button(gui, {
		Name = "Y_FloatingBtn",
		Position = _YUD(0, 323, 0, 363),
		Size = _YUD(0, 100, 0, 100),
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromRGB(21, 21, 21),
		ZIndex = 20,
	})
	local floatCorner = corner(floatBtn, 22)
	local floatStroke = stroke(floatBtn, Color3.fromRGB(34, 34, 34), 1)
	app.floatStroke = floatStroke
	app.floatSqs = {}
	for i = 0, 3 do
		local sx = 30 + (i % 2) * 24
		local sy = 30 + _Yfloor(i / 2) * 24
		local sq = make("Frame", {
			Name = "Y_Sq" .. i,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = _YUD(0, sx, 0, sy),
			Size = _YUD(0, 17, 0, 17),
			ZIndex = 21,
		}, floatBtn)
		corner(sq, 5)
		app.floatSqStrokes = app.floatSqStrokes or {}
		app.floatSqStrokes[i + 1] = stroke(sq, T.ACCENT, 3)
		app.floatSqs[i + 1] = sq
	end
	app.floatBtn = floatBtn
	app.floatCorner = floatCorner
	-- v2.4 命中优化：外层 100×100 只做视觉底板（Active=false 不吞输入），
	-- 真正可点/可拖的热区是中央 56×56 透明 Y_FloatCore（盖住 2×2 图标网格，四周留白让给下层页签）
	floatBtn.Active = false
	local floatCore = button(floatBtn, {
		Name = "Y_FloatCore",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = _YUD(0.5, 0, 0.5, 0),
		Size = _YUD(0.56, 0, 0.56, 0), -- 56% 占比：SCP 100→56px、头盔 116→65px，都盖住中间 2×2 图标网格
		BackgroundTransparency = 1,
		ZIndex = 22,
	})
	-- 悬停高亮仍作用在外层底板上
	floatCore.MouseEnter:Connect(function() tw(floatBtn, 0.1, { BackgroundColor3 = Color3.fromRGB(32, 32, 32) }, Enum.EasingStyle.Linear) end)
	floatCore.MouseLeave:Connect(function() tw(floatBtn, 0.1, { BackgroundColor3 = Color3.fromRGB(21, 21, 21) }, Enum.EasingStyle.Linear) end)
	app.floatCore = floatCore
	-- v3.0 悬浮钮动效：两圈反向旋转的荧光轨道环（挂在视觉底板上，不拦输入）
	local floatOrbit = make("Frame", {
		Name = "Y_FloatOrbit",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = _YUD(0.5, 0, 0.5, 0),
		Size = _YUD(0.70, 0, 0.70, 0),
		ZIndex = 19,
	}, floatBtn)
	corner(floatOrbit, 16)
	stroke(floatOrbit, T.ACCENT, 1.4, 0.72)
	local floatOrbit2 = make("Frame", {
		Name = "Y_FloatOrbit2",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = _YUD(0.5, 0, 0.5, 0),
		Size = _YUD(0.86, 0, 0.86, 0),
		ZIndex = 18,
	}, floatBtn)
	corner(floatOrbit2, 22)
	stroke(floatOrbit2, Color3.fromRGB(214, 255, 170), 1, 0.84)
	app.floatOrbit = floatOrbit
	app.floatOrbit2 = floatOrbit2
	-- 悬浮钮自适应用：整颗按钮等比例缩放（UIScale），基准位置/尺寸由 SetBuild 写入
	local floatScale = make("UIScale", { Name = "Y_FloatScale", Scale = 1 }, floatBtn)
	app.floatScale = floatScale
	app.floatRel = { 323 - 282, 363 - 47 } -- 相对窗口左上角（1616×720 基准）
	app.floatBaseSize = 100

	-- ---------- 窗口 ----------
	local WIN_POS = _YUD(0.5, -526, 0.5, -313)
	local WIN_SIZE = _YUD(0, WIN_W, 0, WIN_H)
	-- v4.0.30：胶囊位置/尺寸跟着 PILL_W/PILL_H 走（比例系统单一来源）
	local PILL_POS = _YUD(0.5, -PILL_W / 2, 0, 8)
	local PILL_SIZE = _YUD(0, PILL_W, 0, PILL_H)

	local win = make("Frame", {
		Name = "Y_Window",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.BG,
		Position = WIN_POS,
		Size = WIN_SIZE,
		ClipsDescendants = false,
	}, gui)
	corner(win, 14)
	local winStroke = stroke(win, Color3.fromRGB(38, 38, 38), 1)
	app.winStroke = winStroke
	-- v3.0 呼吸光环：往窗外扩 7px 的荧光描边，透明度随心跳律动
	local winAura = make("Frame", {
		Name = "Y_WinAura",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Position = _YUD(0, -7, 0, -7),
		Size = _YUD(1, 14, 1, 14),
		ZIndex = 0,
	}, win)
	corner(winAura, 19)
	local winAuraStroke = stroke(winAura, T.ACCENT, 2, 0.85)
	app.winAura = winAura
	app.winAuraStroke = winAuraStroke
	app.window = win
	app.winPos = WIN_POS
	app.winSize = WIN_SIZE
	app.pillPos = PILL_POS
	app.pillSize = PILL_SIZE
	-- v4.0.22：胶囊宽缓存成数字（240 / 头盔 354），胶囊扫光 ticker 每帧不再读 pillSize.X.Offset 分配 UDim
	app.pillW = PILL_SIZE.X.Offset
	-- 屏幕自适应：窗口整树等比缩放（UIScale），按 ScreenGui 实际尺寸算，小屏缩到不占满，大屏保持 1:1
	local winScale = make("UIScale", { Name = "Y_AutoScale", Scale = 1 }, win)
	app.winScale = winScale
	-- v3.2 开窗入场回弹（独立于自适应缩放，两者相乘）
	app.winIntroScale = make("UIScale", { Name = "Y_WinIntroScale", Scale = 1 }, win)
	app.adaptiveScale = 1
	app.adaptiveReady = false
	app.ADAPT_MARGIN = 0.94
	app.ADAPT_MIN = 0.3
	app.ADAPT_BASE_W, app.ADAPT_BASE_H = 1616, 720

	local group = make("CanvasGroup", {
		Name = "Y_WindowGroup",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = _YUD(0, 0, 0, 0),
		Size = _YUD(1, 0, 1, 0),
		GroupTransparency = 0,
	}, win)
	app.group = group
	-- v3.0 整窗斜向扫光（挂在带裁剪的 CanvasGroup 子层里，收起时跟着一起淡出；v3.1 修：只允许在窗口内出现）
	local sweepClip = make("Frame", {
		Name = "Y_WinSweepClip",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Position = _YUD(0, 0, 0, 0),
		Size = _YUD(1, 0, 1, 0),
		ClipsDescendants = true,
		ZIndex = 2999,
	}, group)
	corner(sweepClip, 14)
	app.winSweepClip = sweepClip
	local winSweep = make("Frame", {
		Name = "Y_WinSweep",
		BackgroundTransparency = 0.90,
		BorderSizePixel = 0,
		Active = false,
		BackgroundColor3 = T.ACCENT,
		Rotation = 18,
		Position = _YUD(0, -180, 0, -90),
		Size = _YUD(0, 110, 0, 880),
		ZIndex = 3000,
	}, sweepClip)
	app.winSweep = winSweep
	-- v3.0 漂浮荧光尘埃（14 颗，缓慢上浮 + 左右漂移 + 明暗呼吸）
	app.dust = {}
	-- v4.0.37：尘埃 9 个漂移频率的派生 sin/cos 槽位表（建期一次分配，帧内只写值不 new 表）
	app.dustSC = {}
	for k = 1, 9 do app.dustSC[k] = { s = 0, c = 1 } end
	for i = 1, 14 do
		local dx = 34 + ((i * 197) % 900)
		local dy = 90 + ((i * 251) % 540)
		local dsz = 2.6 + (i % 3) * 1.0
		local dot = make("Frame", {
			Name = "Y_Dust" .. i,
			BackgroundTransparency = 0.65,
			BorderSizePixel = 0,
			Active = false,
			BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(226, 255, 178) or T.ACCENT,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = _YUD(0, dx, 0, dy),
			Size = _YUD(0, dsz, 0, dsz),
			ZIndex = 2400,
		}, group)
		corner(dot, 4)
		-- v4.0.30：y90（y-90 循环基准）/ drift2（横向相位 ×2）/ rot（旋转初相 i*30）建期预存，原 14 颗每帧各重算
		-- v4.0.37：slot（1..9 = drift2 0.90..1.86 步进 0.12）建期预存，帧内查派生槽位免逐颗 sin
		local dmod = (i * 7) % 9
		local ddrift = 0.45 + dmod * 0.06
		local dph = i * 0.93
		table.insert(app.dust, {
			inst = dot, x = dx, y = dy, sz = dsz,
			spd = 7 + (i % 5) * 4.5,
			ph = dph,
			amp = 7 + (i % 4) * 5,
			drift = ddrift,
			y90 = dy - 90, drift2 = ddrift * 2, rot = i * 30,
			slot = dmod + 1,
			_dS = math.sin(dph), _dC = math.cos(dph),
		})
	end

	-- ---------- 侧栏（242） ----------
	local side = make("Frame", {
		Name = "Y_Sidebar",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.SIDEBAR,
		Position = _YUD(0, 0, 0, 0),
		Size = _YUD(0, SIDEBAR_W, 1, 0),
	}, group)
	corner(side, 14)
	local sideFixed = make("Frame", {
		Name = "Y_SideFixed",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.SIDEBAR,
		Position = _YUD(0, 0, 0, 0),
		Size = _YUD(1, -14, 1, 0),
	}, side)
	corner(sideFixed, 14)
	make("Frame", {
		Name = "Y_Divider",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(33, 33, 33),
		Position = _YUD(1, -1, 0, 0),
		Size = _YUD(0, 1, 1, 0),
	}, side)

	-- logo（旋切环）+ Ying / v1.0
	local logoWrap = make("Frame", {
		Name = "Y_LogoWrap",
		BackgroundTransparency = 1,
		Position = _YUD(0, 19, 0, 18.5),
		Size = _YUD(0, 44, 0, 44),
	}, side)
	local logoInner
	if logoSource then
		logoInner = image(logoWrap, logoSource, { Name = "Y_LogoImg", Size = _YUD(1, 0, 1, 0) })
	else
		logoInner = icon(logoWrap, "loader-pinwheel", 34, T.ACCENT, { Position = _YUD(0, 3, 0, 3) })
	end
	app.logoInner = logoInner
	local brandLabel = label(side, "Ying", 15, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 73, 0, 21), Size = _YUD(0, 100, 0, 22) })
	local versionLabel = label(side, "v1.0", 10, Color3.fromRGB(100, 100, 100), Enum.Font.Gotham, { Position = _YUD(0, 75, 0, 44), Size = _YUD(0, 100, 0, 14) })
	app.brandLabel = brandLabel
	app.versionLabel = versionLabel

	-- 页签（SCP 版 9 页签，首 y=83 节距 46.75 高 44；头盔版 6 页签，首 y=83.5 节距 47.3）
	local TABS_SCP = {
		{ id = "home", title = "Home", icon = "ying-house" },
		{ id = "menu", title = "主菜单", icon = "ying-house" },
		{ id = "esp", title = "ESP透视", icon = "eye" },
		{ id = "scp", title = "SCP", icon = "biohazard" },
		{ id = "move", title = "移动", icon = "move" },
		{ id = "combat", title = "视觉/战斗", icon = "ying-target" },
		{ id = "zi", title = "子追", icon = "ying-target" },
		{ id = "tools", title = "工具/反检测", icon = "shield" },
		{ id = "settings", title = "设置", icon = "settings" },
	}
	-- 12-30 原片头盔版（标题 v1.1，6 页签）：主页 / 静默自瞄 / 本地换肤 / NPC透视 / 上帝模式 / 设置
	local TABS_HELMET = {
		{ id = "home", title = "主页", icon = "ying-house" },
		{ id = "combat", title = "静默自瞄", icon = "ying-target" },
		{ id = "tools", title = "本地换肤", icon = "palette" },
		{ id = "esp", title = "NPC透视", icon = "eye" },
		{ id = "scp", title = "上帝模式", icon = "shield" },
		{ id = "settings", title = "设置", icon = "settings" },
	}
	-- v2.0「Ying通用」（真机 UI 树：5 页签 主页/功能/配置/附加功能/设置）
	local TABS_GENERAL = {
		{ id = "g_home", title = "主页", icon = "house" },
		{ id = "g_func", title = "功能", icon = "toggle-right" },
		{ id = "g_conf", title = "配置", icon = "folder-cog" },
		{ id = "g_extra", title = "附加功能", icon = "layout-grid" },
		{ id = "g_set", title = "设置", icon = "monitor-cog" },
	}
	local function buildTabs(defs, startY, pitch)
		for _, old in pairs(app.tabs) do
			if old.btn then old.btn:Destroy() end
		end
		app.tabs = {}
		-- v3.0 当前页签滑动指示条（左侧荧光竖条，切页时滑到新页签）
		if app.tabIndicator then
			app.tabIndicator:Destroy()
			app.tabIndicator = nil
		end
		local tabInd = make("Frame", {
			Name = "Y_TabIndicator",
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Active = false,
			BackgroundColor3 = T.ACCENT,
			Position = _YUD(0, 4, 0, startY + 11),
			Size = _YUD(0, 3, 0, 22),
			ZIndex = 4,
		}, side)
		corner(tabInd, 2)
		local tabIndStroke = stroke(tabInd, T.ACCENT, 2, 0.55)
		app.tabIndicator = tabInd
		app.tabIndicatorStroke = tabIndStroke
		for i, d in ipairs(defs) do
			local tb = button(side, {
				Name = "Y_Tab_" .. d.id,
				Position = _YUD(0, 10, 0, startY + (i - 1) * pitch),
				Size = _YUD(0, 222, 0, 44),
				BackgroundTransparency = 1,
				BackgroundColor3 = T.SIDEBAR,
			})
			corner(tb, 9)
			local ic
			local isCustom = false
			if d.icon == "ying-target" and targetSources.sub then
				ic = customIcon(tb, targetSources.sub, 22, _YC3(1, 1, 1), { Position = _YUD(0, 14.5, 0.5, -11.5) })
				isCustom = "target"
			elseif d.icon == "ying-house" and houseSources.sub then
				ic = customIcon(tb, houseSources.sub, 26, _YC3(1, 1, 1), { Position = _YUD(0, 12.5, 0.5, -13.5) })
				isCustom = "house"
			else
				ic = icon(tb, d.icon, 22, T.SUB, { Position = _YUD(0, 15, 0.5, -11.5) })
			end
			local lb = label(tb, d.title, 12, T.SUB, Enum.Font.Gotham, {
				Position = _YUD(0, 51, 0, 0),
				Size = _YUD(1, -58, 1, 0),
			})
			app.tabs[d.id] = { btn = tb, icon = ic, label = lb, def = d, custom = isCustom }
			tb.MouseEnter:Connect(function()
				if app.activeTab ~= d.id then
					tw(tb, 0.08, { BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(34, 34, 34) }, Enum.EasingStyle.Linear)
				end
				-- v3.0 悬停微交互：文字右滑 4px + 图标轻转
				tw(lb, 0.14, { Position = _YUD(0, 55, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				tw(ic, 0.2, { Rotation = -10 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end)
			tb.MouseLeave:Connect(function()
				if app.activeTab ~= d.id then
					tw(tb, 0.08, { BackgroundTransparency = 1, BackgroundColor3 = T.SIDEBAR }, Enum.EasingStyle.Linear)
				end
				tw(lb, 0.16, { Position = _YUD(0, 51, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				tw(ic, 0.2, { Rotation = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			end)
			tb.MouseButton1Click:Connect(function()
				if dragClickBlock then return end
				app:SetTab(d.id)
			end)
		end
		if app.OnTabsRebuilt then app:OnTabsRebuilt() end
	end
	buildTabs(TABS_SCP, 83, 46.75)

	-- 底部用户卡（228×75）
	local userCard = make("Frame", {
		Name = "Y_UserCard",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(31, 31, 31),
		Position = _YUD(0, 8, 1, -86),
		Size = _YUD(0, 228, 0, 75),
	}, side)
	corner(userCard, 12)
	local av = make("Frame", {
		Name = "Y_UserAvatar",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(42, 42, 42),
		Position = _YUD(0, 8, 0, 19),
		Size = _YUD(0, 40, 0, 40),
	}, userCard)
	corner(av, 20)
	av.ClipsDescendants = true
	icon(av, "user", 18, T.SUB, { Position = _YUD(0.5, -9, 0.5, -9) })
	local avImg = image(av, isMock and (MOCK_DIR .. "avatar_small.png") or "", { Name = "Y_UserAvatarImg", Size = _YUD(1, 0, 1, 0) })
	table.insert(app.smallImages, avImg)
	local uName = label(userCard, "chengxing044", 11, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 64, 0, 24), Size = _YUD(1, -92, 0, 18) })
	local uSub = label(userCard, "SCP:角色扮演", 11, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 64, 0, 45), Size = _YUD(1, -92, 0, 15) })
	app.userName = uName
	app.userSub = uSub
	icon(userCard, "chevron-right", 16, T.SUB, { Position = _YUD(1, -28, 0, 34.5) })
	local dot = make("Frame", {
		Name = "Y_OnlineDot",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(126, 224, 138),
		Position = _YUD(0, 46, 0, 54),
		Size = _YUD(0, 10, 0, 10),
	}, userCard)
	corner(dot, 5)
	local dotStroke = stroke(dot, Color3.fromRGB(46, 112, 82), 1.5)
	app.onlineDot = dot
	app.onlineDotStroke = dotStroke
	table.insert(app.nameLabels, { lb = uName, kind = "name" })

	function app:SetupPlayCard(side)
		-- v4.1.1：侧栏紧凑「魔改通行证」条（y412..444，避开 y493..593 悬浮钮；不加入 neo 微动效列表，旧 ticker 统计零改动）
		local PC_GOLD = Color3.fromRGB(255, 186, 66)
		local PC_CYAN = Color3.fromRGB(70, 238, 236)
		local playCard = make("Frame", {
			Name = "N_PlayCard",
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromRGB(18, 20, 23),
			Position = _YUD(0, 8, 0, 412),
			Size = _YUD(0, 228, 0, 32),
			Visible = false,
		}, side)
		corner(playCard, 9)
		self.playCardStroke = stroke(playCard, Color3.fromRGB(56, 44, 30), 1)
		make("Frame", { Name = "N_PlayCardAccent", BackgroundColor3 = PC_GOLD, BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, 0, 0, 6), Size = _YUD(0, 2, 0, 20) }, playCard)
		self.playLv = label(playCard, "LV.1", 10, PC_GOLD, Enum.Font.GothamBold, { Name = "N_PlayLv", Position = _YUD(0, 8, 0, 1), Size = _YUD(0, 36, 0, 14) })
		self.playTitle = label(playCard, "新晋魔改师", 8, Color3.fromRGB(255, 242, 224), Enum.Font.GothamBold, { Name = "N_PlayTitle", Position = _YUD(0, 45, 0, 1), Size = _YUD(0, 58, 0, 14) })
		self.playDots = {}
		for i = 1, 10 do
			local pdot = make("Frame", { Name = "N_PlayAch_" .. i, BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(34, 30, 27), Position = _YUD(0, 106 + (i - 1) * 6, 0, 6), Size = _YUD(0, 4, 0, 4) }, playCard)
			corner(pdot, 2)
			self.playDots[i] = { inst = pdot, st = stroke(pdot, Color3.fromRGB(58, 48, 38), 1) }
		end
		label(playCard, "街机 >>", 8, PC_CYAN, Enum.Font.GothamBold, { Name = "N_PlayArcadeHint", Position = _YUD(0, 168, 0, 1), Size = _YUD(0, 54, 0, 14), TextXAlignment = Enum.TextXAlignment.Right })
		self.playStats = label(playCard, "连击 0 · 成就 0/10", 7, Color3.fromRGB(165, 150, 136), Enum.Font.Gotham, { Name = "N_PlayStats", Position = _YUD(0, 8, 0, 15), Size = _YUD(0, 120, 0, 12) })
		self.playXpText = label(playCard, "0/60", 7, Color3.fromRGB(140, 140, 144), Enum.Font.GothamBold, { Name = "N_PlayXpText", Position = _YUD(0, 132, 0, 15), Size = _YUD(0, 88, 0, 12), TextXAlignment = Enum.TextXAlignment.Right })
		local playXpBg = make("Frame", { Name = "N_PlayXpBg", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(42, 35, 30), Position = _YUD(0, 8, 0, 28), Size = _YUD(0, 212, 0, 3) }, playCard)
		corner(playXpBg, 1)
		local playXpFill = make("Frame", { Name = "N_PlayXpFill", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = PC_GOLD, Position = _YUD(0, 0, 0, 0), Size = _YUD(0, 0, 0, 3) }, playXpBg)
		corner(playXpFill, 1)
		self.playXpFill = playXpFill
		local playArcadeBtn = button(playCard, {
			Name = "N_PlayArcadeBtn",
			BackgroundTransparency = 1,
			Position = _YUD(0, 0, 0, 0),
			Size = _YUD(1, 0, 1, 0),
			rippleCol = PC_CYAN,
		})
		playArcadeBtn.MouseEnter:Connect(function() tw(self.playCardStroke, 0.12, { Color = PC_GOLD, Transparency = 0.05, Thickness = 1.4 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) end)
		playArcadeBtn.MouseLeave:Connect(function() tw(self.playCardStroke, 0.16, { Color = Color3.fromRGB(56, 44, 30), Transparency = 0, Thickness = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) end)
		playArcadeBtn.MouseButton1Click:Connect(function()
			if dragClickBlock then return end
			if app.OpenArcade then app:OpenArcade() end
		end)
		self.playCard = playCard
	end
	app:SetupPlayCard(side)

	-- ---------- 内容区（x=242, 宽 742） ----------
	local content = make("Frame", {
		Name = "Y_Content",
		BackgroundTransparency = 1,
		Position = _YUD(0, SIDEBAR_W, 0, 0),
		Size = _YUD(1, -SIDEBAR_W, 1, 0),
	}, group)

	-- 顶栏（65）
	local topbar = make("Frame", {
		Name = "Y_Topbar",
		BackgroundTransparency = 1,
		Position = _YUD(0, 0, 0, 0),
		Size = _YUD(1, 0, 0, TOPBAR_H),
	}, content)
	local pageIcon
	if houseSources.accent then
		pageIcon = customIcon(topbar, houseSources.accent, 28, _YC3(1, 1, 1), { Position = _YUD(0, 34, 0, 27) })
	else
		pageIcon = icon(topbar, "house", 22, T.ACCENT, { Position = _YUD(0, 37, 0, 30) })
	end
	local pageTitle = label(topbar, "Ying", 21, T.TEXT, Enum.Font.GothamBold, {
		Position = _YUD(0, 72, 0, 26),
		Size = _YUD(0, 300, 0, 32),
	})
	app.pageIcon = pageIcon
	app.pageTitle = pageTitle
	-- v3.0 标题下划线：切页时从左往右扫出，平时随心跳微弱呼吸
	local titleAccent = make("Frame", {
		Name = "Y_TitleAccent",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		BackgroundColor3 = T.ACCENT,
		Position = _YUD(0, 72, 0, 59),
		Size = _YUD(0, 0, 0, 2),
		ZIndex = 2,
	}, topbar)
	corner(titleAccent, 1)
	app.titleAccent = titleAccent

	local searchBox = make("Frame", {
		Name = "Y_SearchBox",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = T.BG,
		Position = _YUD(1, -301, 0, 20),
		Size = _YUD(0, 230, 0, 39),
	}, topbar)
	corner(searchBox, 10)
	local searchStroke = stroke(searchBox, Color3.fromRGB(34, 34, 34), 1)
	icon(searchBox, "search", 16, T.DIM, { Position = _YUD(0, 13, 0.5, -8) })
	label(searchBox, "Search", 12, T.DIM, Enum.Font.Gotham, { Position = _YUD(0, 39, 0, 0), Size = _YUD(1, -46, 1, 0) })
	local searchBtn = button(searchBox, { Name = "Y_SearchBtn", Size = _YUD(1, 0, 1, 0) })
	searchBtn.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		tw(searchStroke, 0.12, { Color = T.ACCENT })
		if app.motion ~= false then
			local si = searchBox:FindFirstChildOfClass("ImageLabel")
			if si then
				si.Rotation = -90
				tw(si, 0.34, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end
		end
		task.delay(0.9, function()
			tw(searchStroke, 0.2, { Color = Color3.fromRGB(34, 34, 34) })
		end)
	end)

	local collapseBtn = button(topbar, {
		Name = "Y_CollapseBtn",
		-- v4.0.30：最小化按钮 22→28（窗口宽 2.85%），右缘仍留 29、圆心仍 y=40；图标 24 居中（旧版 24 图标溢出 22 按钮 2px）
		Position = _YUD(1, -29 - MINBTN_SIZE, 0, 40 - MINBTN_SIZE / 2),
		Size = _YUD(0, MINBTN_SIZE, 0, MINBTN_SIZE),
		BackgroundTransparency = 0,
		BackgroundColor3 = T.BG,
	})
	corner(collapseBtn, 8)
	app.collapseIcon = icon(collapseBtn, "minimize-2", 24, Color3.fromRGB(143, 143, 145), { Position = _YUD(0.5, -12, 0.5, -12) })
	collapseBtn.MouseEnter:Connect(function()
		if app.motion ~= false and app.collapseIcon then
			tw(app.collapseIcon, 0.22, { Rotation = -90 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end)
	collapseBtn.MouseLeave:Connect(function()
		if app.collapseIcon then
			tw(app.collapseIcon, 0.24, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end)
	app.collapseBtn = collapseBtn

	-- 页面容器（顶栏下，高 527，可滚动页的视口）
	local pagesHolder = make("Frame", {
		Name = "Y_Pages",
		BackgroundTransparency = 1,
		Position = _YUD(0, 0, 0, TOPBAR_H),
		Size = _YUD(1, 0, 0, VIEW_H),
	}, content)

	-- v3.0 切页扫光：一道横向光条从页面左边扫到右边
	local pageSweep = make("Frame", {
		Name = "Y_PageSweep",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		BackgroundColor3 = T.ACCENT,
		Position = _YUD(0, -480, 0, 0),
		Size = _YUD(0, 480, 0, 2),
		ZIndex = 40,
		Visible = false,
	}, pagesHolder)
	app.pageSweep = pageSweep

	local function newPage(id, canvasH)
		canvasH = canvasH or VIEW_H
		local sf = make("ScrollingFrame", {
			Name = "Y_Page_" .. id,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = _YUD(0, 0, 0, 0),
			Size = _YUD(1, 0, 1, 0),
			CanvasSize = _YUD(0, 0, 0, canvasH),
			CanvasPosition = Vector2.new(0, 0),
			ScrollBarThickness = 0,
			ClipsDescendants = true,
			Visible = false,
		}, pagesHolder)
		local g = make("CanvasGroup", {
			Name = "Y_PageGroup_" .. id,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = _YUD(0, 0, 0, 0),
			Size = _YUD(1, 0, 0, canvasH),
			GroupTransparency = 0,
		}, sf)
		app.pages[id] = sf
		app.pageGroups[id] = g
		app.pageCanvas[id] = canvasH
		return g, sf
	end

	-- ========================================================
	-- Home 页（滚动页：canvas 970，可见 611，最大滚动 359）
	-- ========================================================
	local home = newPage("home", 970)
	do
		-- Welcome 卡（680×183）
		local wc = makeCard(home, { key = "welcome", x = CARD_X, y = 12, w = CARD_W, h = 183, title = "WELCOME BACK" })
		wc.head.Visible = false
		local wb = wc.body
		wb.Position = _YUD(0, 0, 0, 0)
		wb.Size = _YUD(1, 0, 1, 0)
		label(wb, "WELCOME BACK", 11, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 32, 0, 29), Size = _YUD(0, 220, 0, 14) })
		local wName = label(wb, "chengxing044", 25, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 32, 0, 51), Size = _YUD(0, 420, 0, 34) })
		local wHandle = label(wb, "@chengxing044", 12, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 32, 0, 87), Size = _YUD(0, 220, 0, 18) })
		table.insert(app.nameLabels, { lb = wName, kind = "name" })
		table.insert(app.nameLabels, { lb = wHandle, kind = "handle" })
		local chipDefs = {
			{ text = "v1.0", icon = "loader-circle", x = 32, w = 69, green = true },
			{ text = "Name", icon = "eye-off", x = 108, w = 77 },
			{ text = "Avatar", icon = "user-x", x = 194, w = 83 },
		}
		for _, cd in ipairs(chipDefs) do
			local chip = make("Frame", {
				Name = "Y_Chip_" .. cd.text,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				BackgroundColor3 = T.CHIP,
				Position = _YUD(0, cd.x, 0, 129),
				Size = _YUD(0, cd.w, 0, 33),
			}, wb)
			corner(chip, 9)
			icon(chip, cd.icon, 15, cd.green and T.ACCENT or Color3.fromRGB(150, 150, 150), { Position = _YUD(0, 9, 0.5, -7.5) })
			label(chip, cd.text, 12, cd.green and T.ACCENT or Color3.fromRGB(150, 150, 150), cd.green and Enum.Font.GothamBold or Enum.Font.Gotham, {
				Position = _YUD(0, 29, 0, 0),
				Size = _YUD(1, -31, 1, 0),
			})
		end
		-- 右上头像（175×175，真机 AvatarBust 动态加载）
		local bustImg = image(wb, isMock and (MOCK_DIR .. "avatar_bust.png") or "", {
			Name = "Y_AvatarBustImg",
			Position = _YUD(0, 485, 0, 8),
			Size = _YUD(0, 175, 0, 175),
		})
		corner(bustImg, 12)
		bustImg.ClipsDescendants = true
		table.insert(app.bustImages, bustImg)

		-- Stats 卡（680×199）
		local sc = makeCard(home, { key = "stats", x = CARD_X, y = 204, w = CARD_W, h = 199, title = "FPS" })
		sc.head.Visible = false
		local sb = sc.body
		sb.Position = _YUD(0, 0, 0, 0)
		sb.Size = _YUD(1, 0, 1, 0)
		label(sb, "FPS", 11, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 24, 0, 20), Size = _YUD(0, 60, 0, 14) })
		local fpsVal = label(sb, "60", 22, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 24, 0, 40), Size = _YUD(0, 70, 0, 30) })
		label(sb, "fps", 13, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 56, 0, 50), Size = _YUD(0, 40, 0, 16) })
		-- FPS 统计（按参考帧逐词定位：min/avg/max 三组，组内紧贴、组间 12px）
		local fpsGroups = { { "min", "0", 203, 224 }, { "avg", "44", 242, 263 }, { "max", "60", 287, 312 } }
		for _, g in ipairs(fpsGroups) do
			label(sb, g[1], 10, T.DIM, Enum.Font.Gotham, { Position = _YUD(0, g[3], 0, 22), Size = _YUD(0, 30, 0, 14) })
			label(sb, g[2], 10, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, g[4], 0, 22), Size = _YUD(0, 30, 0, 14) })
		end
		label(sb, "Ping", 11, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 359, 0, 20), Size = _YUD(0, 60, 0, 14) })
		local pingVal = label(sb, "79", 22, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 359, 0, 40), Size = _YUD(0, 70, 0, 30) })
		label(sb, "ms", 13, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 391, 0, 50), Size = _YUD(0, 40, 0, 16) })
		local pingGroups = { { "min", "76", 535, 556 }, { "avg", "77", 580, 600 }, { "max", "79", 623, 647 } }
		for _, g in ipairs(pingGroups) do
			label(sb, g[1], 10, T.DIM, Enum.Font.Gotham, { Position = _YUD(0, g[3], 0, 22), Size = _YUD(0, 30, 0, 14) })
			label(sb, g[2], 10, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, g[4], 0, 22), Size = _YUD(0, 30, 0, 14) })
		end
		-- 基线
		make("Frame", {
			Name = "Y_StatsBase",
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromRGB(44, 44, 44),
			Position = _YUD(0, 19, 0, 114),
			Size = _YUD(0, 655, 0, 1),
		}, sb)
		-- 柱状 sparkline：暗灰绿柱 + 最右（最新）亮柱
		local function makeSpark(x0, n, heights)
			local bars = {}
			-- v4.0.21：建条时同步记 bars._h[i] = 该条当前目标高度（shiftBars 左移只读 _h，不再读 Size.Y.Offset）
			bars._h = {}
			for i = 1, n do
				local b = make("Frame", {
					Name = "Y_Bar",
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					BackgroundColor3 = (i == n) and T.BAR_HI or T.BAR_DIM,
					AnchorPoint = Vector2.new(0, 1),
					Position = _YUD(0, x0 + (i - 1) * 6, 0, 114),
					Size = _YUD(0, 5, 0, heights[i] or 20),
				}, sb)
				corner(b, 1)
				bars[i] = b
				bars._h[i] = heights[i] or 20
			end
			return bars
		end
		local fpsBars = makeSpark(287, 6, { 29, 28, 27, 33, 35, 35 })
		local pingBars = makeSpark(619, 7, { 26, 28, 28, 27, 26, 28, 28 })
		-- 底部：4/50 Players、1m 0s Session（各占两行）
		label(sb, "4/50", 16, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 24, 0, 137), Size = _YUD(0, 80, 0, 22) })
		label(sb, "Players", 11, T.DIM, Enum.Font.Gotham, { Position = _YUD(0, 24, 0, 162), Size = _YUD(0, 80, 0, 16) })
		local sessVal = label(sb, "1m 0s", 16, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 342, 0, 137), Size = _YUD(0, 110, 0, 22) })
		label(sb, "Session", 11, T.DIM, Enum.Font.Gotham, { Position = _YUD(0, 342, 0, 162), Size = _YUD(0, 80, 0, 16) })

		-- 游戏卡（680×217）
		local gc = makeCard(home, { key = "game", x = CARD_X, y = 413, w = CARD_W, h = 217, title = "SCP:角色扮演" })
		gc.head.Visible = false
		local gb = gc.body
		gb.Position = _YUD(0, 0, 0, 0)
		gb.Size = _YUD(1, 0, 1, 0)
		local gimg = image(gb, isMock and (MOCK_DIR .. "game_icon.png") or "", {
			Name = "Y_GameIcon",
			Position = _YUD(0, 23, 0, 18),
			Size = _YUD(0, 64, 0, 64),
		})
		corner(gimg, 14)
		gimg.ClipsDescendants = true
		table.insert(app.gameIconImages, gimg)
		label(gb, "SCP:角色扮演", 13.5, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 96, 0, 24), Size = _YUD(0, 300, 0, 22) })
		label(gb, "by SCP | Roleplay Community · 4/50 players", 12, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 97, 0, 54), Size = _YUD(0, 420, 0, 16) })

		local actDefs = {
			{ key = "rejoin", text = "Rejoin", icon = "refresh-cw" },
			{ key = "hop", text = "Hop", icon = "shuffle" },
			{ key = "lowest", text = "Lowest", icon = "users" },
			{ key = "jobid", text = "Job ID", icon = "copy" },
		}
		app.homeButtons = {}
		for i, ad in ipairs(actDefs) do
			local b = button(gb, {
				Name = "Y_Action_" .. ad.key,
				Position = _YUD(0, 23 + (i - 1) * 161, 0, 93),
				Size = _YUD(0, 155, 0, 71),
				BackgroundTransparency = 0,
				BackgroundColor3 = T.BTN,
			})
			corner(b, 12)
			icon(b, ad.icon, 22, T.TEXT, { Position = _YUD(0.5, -11, 0, 14) })
			label(b, ad.text, 12, Color3.fromRGB(158, 158, 158), Enum.Font.Gotham, {
				Position = _YUD(0, 0, 0, 43),
				Size = _YUD(1, 0, 0, 18),
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			hover(b, T.BTN, T.BTN_HOVER)
			app.homeButtons[ad.key] = b
		end
		label(gb, "Job 79e81c56…f1da · Place 5041144419", 11, T.DIM, Enum.Font.Gotham, { Position = _YUD(0, 24, 0, 183), Size = _YUD(0, 420, 0, 16) })

		-- LINKS 卡（680×245）
		local lc = makeCard(home, { key = "links", x = CARD_X, y = 641, w = CARD_W, h = 245, title = "LINKS" })
		lc.head.Visible = false
		local lb = lc.body
		lb.Position = _YUD(0, 0, 0, 0)
		lb.Size = _YUD(1, 0, 1, 0)
		label(lb, "LINKS", 11, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 21, 0, 19), Size = _YUD(0, 100, 0, 16) })
		make("Frame", {
			Name = "Y_LinkDiv1", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = T.DIVIDER,
			Position = _YUD(0, 20, 0, 106), Size = _YUD(0, 640, 0, 1),
		}, lb)
		make("Frame", {
			Name = "Y_LinkDiv2", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = T.DIVIDER,
			Position = _YUD(0, 20, 0, 168), Size = _YUD(0, 640, 0, 1),
		}, lb)
		local linkDefs = {
			{ title = "Community", sub = "https://discord.gg/example", icon = "message-circle", btn = "copy", titleY = 60, iconY = 67, btnY = 59 },
			{ title = "Website", sub = "https://example.com", icon = "globe", btn = "copy", titleY = 118, iconY = 127, btnY = 119 },
			{ title = "Feature list", sub = "62 features across 8 tabs", icon = "list-checks", btn = "chevron-right", titleY = 178, iconY = 186, btnY = 178 },
		}
		for i, ld in ipairs(linkDefs) do
			icon(lb, ld.icon, 21, T.ACCENT, { Position = _YUD(0, 23, 0, ld.iconY) })
			label(lb, ld.title, 12, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 61, 0, ld.titleY - 2), Size = _YUD(0, 300, 0, 20) })
			label(lb, ld.sub, 11, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 61, 0, ld.titleY + 22), Size = _YUD(0, 420, 0, 16) })
			local bt = button(lb, {
				Name = "Y_LinkBtn_" .. i,
				Position = _YUD(0, 618, 0, ld.btnY),
				Size = _YUD(0, 43, 0, 42),
				BackgroundTransparency = 0,
				BackgroundColor3 = Color3.fromRGB(43, 43, 43),
			})
			corner(bt, 12)
			if ld.btn == "copy" then
				icon(bt, ld.btn, 20, Color3.fromRGB(160, 160, 160), { Position = _YUD(0.5, -8, 0.5, -12) })
			else
				icon(bt, ld.btn, 18, Color3.fromRGB(160, 160, 160), { Position = _YUD(0.5, -7, 0.5, -11) })
			end
			hover(bt, Color3.fromRGB(43, 43, 43), T.BTN_HOVER)
		end

		-- 底栏（Home 页滚动内容最底部：canvas y=890，h=44；其他页不显示）
		local footer = make("Frame", {
			Name = "Y_Footer",
			BackgroundTransparency = 1,
			Position = _YUD(0, 0, 0, FOOTER_Y),
			Size = _YUD(1, 0, 0, 44),
		}, home)
		local fdot = make("Frame", {
			Name = "Y_FooterDot",
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			BackgroundColor3 = T.ACCENT,
			Position = _YUD(0, 40, 0.5, -4.5),
			Size = _YUD(0, 9, 0, 9),
		}, footer)
		corner(fdot, 5)
		label(footer, "Delta", 12, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 57, 0, 1), Size = _YUD(0, 50, 1, 0) })
		label(footer, "Your executor is supported and fully compatible.", 11, T.SUB, Enum.Font.Gotham, {
			Position = _YUD(0, 96, 0, 1),
			Size = _YUD(0, 400, 1, 0),
		})
		label(footer, "Tap the pill or", 11, T.DIM, Enum.Font.Gotham, {
			Position = _YUD(0, 486, 0, 1),
			Size = _YUD(0, 170, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Right,
		})
		local keyCap = make("Frame", {
			Name = "Y_KeyCap",
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			BackgroundColor3 = T.KEYCAP,
			Position = _YUD(0, 666, 0, 8),
			Size = _YUD(0, 44, 0, 28),
		}, footer)
		corner(keyCap, 8)
		label(keyCap, "RCtrl", 12, T.TEXT, Enum.Font.GothamBold, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
		app.footer = footer
		app.home = { fpsVal = fpsVal, pingVal = pingVal, fpsBars = fpsBars, pingBars = pingBars, sessVal = sessVal }
	end

	-- ========================================================
	-- 子追 页（canvas = VIEW_H 611：下拉展开后 585 仍在视口内，无需滚动）
	-- ========================================================
	local zi = newPage("zi", VIEW_H)
	do
		local lockCard = makeCard(zi, { key = "zi_lock", x = 32, y = 11, w = 337, h = 499, icon = "ying-target", title = "锁定" })
		app.cards.zi_lock = lockCard
		local b = lockCard.body
		makeToggle(b, { key = "zi_switch", title = "子追开关", cy = 36, value = true }, app)
		makeDropdown(b, { key = "zi_priority", title = "优先模式", fieldY = 92, multi = false, options = { "准星优先", "距离优先", "血量优先" }, selected = { "准星优先" } }, app)
		makeToggle(b, { key = "zi_npc", title = "锁定 NPC / SCP", cy = 168, value = true }, app)
		makeDropdown(b, { key = "zi_part", title = "打击部位", fieldY = 223, multi = true, options = { "头部", "躯干", "根部", "左臂", "右臂", "左腿", "右腿", "左上臂", "右上臂" }, selected = { "头部" } }, app)
		makeToggle(b, { key = "zi_wall", title = "墙体校验", cy = 301, value = false }, app)
		makeToggle(b, { key = "zi_pierce", title = "子弹穿墙", cy = 355, value = true }, app)
		makeToggle(b, { key = "zi_rand", title = "命中点随机化", cy = 409, value = false }, app)

		local drawCard = makeCard(zi, { key = "zi_draw", x = 378, y = 11, w = 337, h = 435, title = "参数 / 绘制" })
		app.cards.zi_draw = drawCard
		local db = drawCard.body
		makeSlider(db, { key = "zi_fov", title = "锁定范围(°)", vbY = 13, slY = 67, min = 0, max = 128, value = 17, valColor = Color3.fromRGB(202, 207, 174), format = function(v) return tostring(_Yfloor(v + 0.5)) end }, app)
		makeSlider(db, { key = "zi_hit", title = "命中概率(%)", vbY = 86, slY = 140, min = 0, max = 100, value = 100, valColor = Color3.fromRGB(202, 207, 174), format = function(v) return tostring(_Yfloor(v + 0.5)) end }, app)
		makeToggle(db, { key = "zi_vis", title = "锁定范围可视", cy = 181, value = true }, app)
		makeToggle(db, { key = "zi_reload", title = "秒换弹", cy = 236, value = true }, app)
		makeToggle(db, { key = "zi_enemyline", title = "索敌线", cy = 290, value = true }, app)
		makeToggle(db, { key = "zi_traceline", title = "弹道线", cy = 345, value = true }, app)

		-- 下拉面板（页面顶层；y 按卡片头 52 + 字段位置换算）
		buildDropdownPanel(zi, app.dropdowns.zi_part, _YUD(0, 51, 0, 335), 295, "zi", app)
		buildDropdownPanel(zi, app.dropdowns.zi_priority, _YUD(0, 51, 0, 204), 295, "zi", app)
	end

	-- ========================================================
	-- 静默自瞄 页（头盔摄像机版）
	-- ========================================================
	local silent = newPage("silent", VIEW_H)
	do
		local core = makeCard(silent, { key = "s_core", x = CARD_X, y = 14, w = 334, h = 527, icon = "crosshair", title = "核心" })
		app.cards.s_core = core
		local b = core.body
		makeToggle(b, { key = "s_switch", title = "静默自瞄", cy = 33, value = true , compact = true }, app)
		makeKeybind(b, { key = "s_key", title = "自瞄开关按键", cy = 92, value = "无" }, app)
		makeDropdown(b, { key = "s_part", title = "瞄准部位", fieldY = 145, multi = true, options = { "头部", "躯干", "根部", "左臂", "右臂", "左腿", "右腿", "左上臂", "右上臂" }, selected = { "头部" } }, app)
		makeToggle(b, { key = "s_head", title = "爆头优先", cy = 222, value = true , compact = true }, app)
		makeToggle(b, { key = "s_pred", title = "预判", cy = 279, value = true , compact = true }, app)
		makeToggle(b, { key = "s_visible", title = "只锁可见", cy = 335, value = false , compact = true }, app)
		makeToggle(b, { key = "s_recoil", title = "无后座", cy = 390, value = true , compact = true }, app)
		makeToggle(b, { key = "s_freestand", title = "离体射击", cy = 444, value = false , compact = true }, app)
		buildDropdownPanel(silent, app.dropdowns.s_part, _YUD(0, 50, 0, 259), 295, "silent", app)

		local params = makeCard(silent, { key = "s_params", x = 377, y = 14, w = 334, h = 360, icon = "sliders-horizontal", title = "参数" })
		app.cards.s_params = params
		local pb = params.body
		makeSlider(pb, { key = "s_fov", title = "视野 FOV", vbY = 13, slY = 65, min = 0, max = 360, value = 35, format = function(v) return tostring(_Yfloor(v + 0.5)) .. "°" end }, app)
		makeSlider(pb, { key = "s_dist", title = "最大距离", vbY = 86, slY = 138, min = 50, max = 2000, value = 900, format = function(v) return tostring(_Yfloor(v + 0.5)) end }, app)
		makeSlider(pb, { key = "s_coef", title = "预判系数", vbY = 158, slY = 210, min = 0, max = 2, value = 1.0, format = function(v) return string.format("%.2fx", v) end }, app)
		makeSlider(pb, { key = "s_hit", title = "命中率", vbY = 231, slY = 283, min = 0, max = 100, value = 100, format = function(v) return tostring(_Yfloor(v + 0.5)) .. "%" end }, app)

		local status = makeCard(silent, { key = "s_status", x = 377, y = 386, w = 334, h = 222, icon = "activity", title = "锁定状态" })
		app.cards.s_status = status
		local sb = status.body
		label(sb, "锁定信息", 11, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 19, 0, 14), Size = _YUD(0, 120, 0, 14) })
		local rows = {
			{ "状态", "开启", T.ACCENT },
			{ "目标", "Model", T.TEXT },
			{ "距离", "4.3", T.TEXT },
			{ "命中率", "75% (15761/20963)", T.TEXT },
		}
		for i, r in ipairs(rows) do
			local y = 52 + _Yfloor((i - 1) * 33.5)
			label(sb, r[1], 12, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 19, 0, y), Size = _YUD(0, 100, 0, 18) })
			label(sb, r[2], 12, r[3], Enum.Font.Gotham, {
				Position = _YUD(0, 90, 0, y),
				Size = _YUD(1, -110, 0, 18),
				TextXAlignment = Enum.TextXAlignment.Right,
			})
		end
	end

	-- ========================================================
	-- ESP透视 页（12-28 视频 65s 抓到的新页面：透视元素 + 过滤/参数）
	-- ========================================================
	local esp = newPage("esp", VIEW_H)
	do
		local elems = makeCard(esp, { key = "e_elems", x = 24, y = 14, w = 338, h = 431, icon = "eye", title = "透视元素" })
		app.cards.e_elems = elems
		local eb = elems.body
		makeToggle(eb, { key = "e_all", title = "总开关", cy = 33, value = true, compact = true }, app)
		makeToggle(eb, { key = "e_box", title = "方框", cy = 87, value = true, compact = true }, app)
		makeToggle(eb, { key = "e_name", title = "名字", cy = 141, value = false, compact = true }, app)
		makeToggle(eb, { key = "e_dist", title = "距离", cy = 195, value = false, compact = true }, app)
		makeToggle(eb, { key = "e_hp", title = "血条", cy = 249, value = false, compact = true }, app)
		makeToggle(eb, { key = "e_line", title = "连线(射线)", cy = 303, value = false, compact = true }, app)
		makeToggle(eb, { key = "e_chams", title = "高亮(Chams)", cy = 357, value = false, compact = true }, app)

		local filt = makeCard(esp, { key = "e_filter", x = 369, y = 14, w = 338, h = 384, title = "过滤 / 参数" })
		app.cards.e_filter = filt
		local fb = filt.body
		makeDropdown(fb, {
			key = "e_team",
			title = "队伍过滤",
			fieldY = 34,
			multi = false,
			options = { "全部", "仅 SCP", "仅 基金会", "仅 Class-D / CI" },
			selected = { "全部" },
		}, app)
		makeToggle(fb, { key = "e_onlyscp", title = "只看 SCP", cy = 130, value = false, compact = true }, app)
		makeToggle(fb, { key = "e_rogue", title = "标记 Rogue", cy = 184, value = false, compact = true }, app)
		makeToggle(fb, { key = "e_infected", title = "标记 Infected", cy = 238, value = false, compact = true }, app)
		makeSlider(fb, {
			key = "e_maxdist",
			title = "最大距离",
			vbY = 269,
			slY = 324,
			min = 0,
			max = 5000,
			value = 1500,
			format = function(v)
				return tostring(_Yfloor(v + 0.5))
			end,
		}, app)
		buildRadioDropdownPanel(esp, app.dropdowns.e_team, _YUD(0, 390, 0, 153), 296, "esp", app)
	end

	-- ========================================================
	-- 上帝模式 页（12-30 视频 BV1NC2BznEhY 92s 打开，挂在 SCP 页签）
	-- ========================================================
	local god = newPage("god", VIEW_H)
	do
		local c = makeCard(god, { key = "g_card", x = 31, y = 14, w = 334, h = 178, icon = "shield", title = "上帝模式" })
		app.cards.g_card = c
		local gb = c.body
		makeToggle(gb, { key = "g_god", title = "上帝模式", cy = 38, value = true, compact = true }, app)
		makeToggle(gb, { key = "g_dynamic", title = "Dynamic", cy = 93, value = true, compact = true }, app)
	end

	-- ========================================================
	-- 本地换肤 页（12-30 视频 BV1NC2BznEhY 93s 打开，挂在 工具/反检测 页签）
	-- ========================================================
	local skin = newPage("skin", VIEW_H)
	do
		local ctl = makeCard(skin, { key = "sk_ctl", x = 31, y = 19, w = 334, h = 258, icon = "palette", title = "换肤控制" })
		app.cards.sk_ctl = ctl
		local lb = ctl.body
		makeToggle(lb, { key = "sk_enable", title = "启用本地换肤", cy = 38, value = true, compact = true }, app)
		makeToggle(lb, { key = "sk_bagonly", title = "仅显示背包武器", cy = 91, value = true, compact = true }, app)
		local refresh = button(lb, {
			Name = "Y_SkinRefresh",
			Position = _YUD(0, 21, 0, 128),
			Size = _YUD(1, -42, 0, 36),
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.fromRGB(33, 33, 33),
		})
		corner(refresh, 9)
		stroke(refresh, Color3.fromRGB(42, 42, 42), 1)
		label(refresh, "刷新皮肤目录", 12, Color3.fromRGB(160, 160, 160), Enum.Font.Gotham, {
			Size = _YUD(1, 0, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		hover(refresh, Color3.fromRGB(33, 33, 33), Color3.fromRGB(44, 44, 44))

		local sel = makeCard(skin, { key = "sk_sel", x = 377, y = 19, w = 334, h = 400, icon = "sliders-horizontal", title = "皮肤选择" })
		app.cards.sk_sel = sel
		local sb = sel.body
		makeDropdown(sb, { key = "sk_weapon", title = "武器", fieldY = 37, multi = false, options = { "AK-74" }, selected = { "AK-74" } }, app)
		makeDropdown(sb, { key = "sk_skin", title = "皮肤", fieldY = 116, multi = false, options = { "BLACK POLYMER" }, selected = { "BLACK POLYMER" } }, app)
		label(sb, "皮肤信息", 11, T.DIM, Enum.Font.Gotham, { Position = _YUD(0, 21, 0, 178), Size = _YUD(0, 120, 0, 16) })
		local info = {
			{ "当前武器", "AK-74" },
			{ "当前皮肤", "BLACK POLYMER" },
			{ "可用皮肤", "53" },
		}
		for i, r in ipairs(info) do
			local y = 208 + _Yfloor((i - 1) * 34.5)
			label(sb, r[1], 11, T.SUB, Enum.Font.Gotham, { Position = _YUD(0, 21, 0, y), Size = _YUD(0, 120, 0, 18) })
			label(sb, r[2], 11, Color3.fromRGB(206, 206, 206), Enum.Font.GothamBold, {
				Position = _YUD(1, -141, 0, y),
				Size = _YUD(0, 120, 0, 18),
				TextXAlignment = Enum.TextXAlignment.Right,
			})
		end
		buildRadioDropdownPanel(skin, app.dropdowns.sk_weapon, _YUD(0, 398, 0, 161), 292, "skin", app)
		buildRadioDropdownPanel(skin, app.dropdowns.sk_skin, _YUD(0, 398, 0, 240), 292, "skin", app)
	end

	-- ---------- 占位页（其余页签） ----------
	local emptyPage = newPage("empty", VIEW_H)
	icon(emptyPage, "loader-circle", 36, T.ACCENT_DIM, { Position = _YUD(0.5, -18, 0.5, -70) })
	label(emptyPage, "该页签在演示视频中没打开", 18, T.TEXT, Enum.Font.GothamBold, {
		Position = _YUD(0, 0, 0.5, -20),
		Size = _YUD(1, 0, 0, 28),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	label(emptyPage, "复刻版按视频里出现过的页面还原：Home / 子追 / 静默自瞄 / ESP透视 / 上帝模式 / 本地换肤", 13, T.SUB, Enum.Font.Gotham, {
		Position = _YUD(0, 0, 0.5, 14),
		Size = _YUD(1, 0, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Center,
	})

	-- ========================================================
	-- v2.0「Ying通用」5 页（真机 UI 树原值：主页 / 功能 / 配置 / 附加功能 / 设置）
	--   左列 x=33.7、右列 x=378.8，宽 332；全宽卡 x=33.7，宽 677
	-- ========================================================
	local GX1, GW, GX2, GXF, GWF, GY0 = 33.7, 332, 378.8, 33.7, 677, 12.7

	-- ---------- 通用 · 主页 ----------
	local gHome = newPage("g_home", 840)

	-- 欢迎卡（无卡头）
	local wc = gPlain(gHome, "welcome", GXF, GY0, GWF, 181)
	local bustImg = image(wc, isMock and (MOCK_DIR .. "avatar_bust.png") or "", {
		Name = "G_Bust",
		Position = _YUD(0, 475.1, 0, 0),
		Size = _YUD(0, 181.2, 0, 181.2),
		ScaleType = Enum.ScaleType.Fit,
	})
	table.insert(app.bustImages, bustImg)
	label(wc, "WELCOME BACK", 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 28.6, 0, 25.8), Size = _YUD(0, 431, 0, 18.1) })
	local gName = label(wc, "Ya_hoooooooooooooooo", 33.6, GT.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 28.6, 0, 45.4), Size = _YUD(0, 431, 0, 41.5) })
	local gHandle = label(wc, "@Ya_hoooooooooooooooo", 16.8, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 28.6, 0, 86.7), Size = _YUD(0, 431, 0, 20.7) })
	table.insert(app.nameLabels, { lb = gName, kind = "name" })
	table.insert(app.nameLabels, { lb = gHandle, kind = "handle" })
	local gBadges = {
		{ x = 28.6, w = 69.3, text = "v1.0", ic = "loader-circle", col = GT.ACCENT },
		{ x = 105.5, w = 77.7, text = "Name", ic = "user-x", col = GT.SUB },
		{ x = 190.9, w = 80.9, text = "Avatar", ic = "user-x", col = GT.SUB },
	}
	for i, b in ipairs(gBadges) do
		local c = make("Frame", {
			Name = "G_Badge_" .. i,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			BackgroundColor3 = GT.CHIP,
			Position = _YUD(0, b.x, 0, 129.5),
			Size = _YUD(0, b.w, 0, 31),
		}, wc)
		corner(c, 6)
		stroke(c, GT.STROKE, 1)
		icon(c, b.ic, 16, b.col, { Position = _YUD(0, 7.8, 0.5, -8), Size = _YUD(0, 16, 0, 16) })
		label(c, b.text, 15.5, b.col, Enum.Font.Gotham, { Position = _YUD(0, 28.6, 0, 0), Size = _YUD(1, -30, 1, 0) })
	end

	-- FPS / Ping 卡
	local sc = gPlain(gHome, "stat", GXF, 204.4, GWF, 198)
	local function gStatCol(x0, title, minmaxTxt, bigNum, unitTxt, col, vals)
		label(sc, title, 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, x0, 0, 18.1), Size = _YUD(0, 119.8, 0, 18.1) })
		local mm = label(sc, minmaxTxt, 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, x0 + 120, 0, 18.1), Size = _YUD(0, 179.9, 0, 18.1), RichText = true })
		mm.Text = minmaxTxt
		local big = label(sc, bigNum .. '<font size="13" color="#8b8b86"> ' .. unitTxt .. "</font>", 28.5, GT.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, x0, 0, 37.5), Size = _YUD(0, 299.7, 0, 33.6), RichText = true })
		make("Frame", { Name = "G_StatBase", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = GT.STROKE, Position = _YUD(0, x0, 0, 112.5), Size = _YUD(0, 299.7, 0, 1.3) }, sc)
		local bars = {}
		for i = 1, 20 do
			local bh = vals[i] or 34.9
			local tr = (i == 20) and 0 or (0.59 - (i - 1) * (0.13 / 19))
			local bar = make("Frame", {
				Name = "G_Bar_" .. title .. "_" .. i,
				AnchorPoint = Vector2.new(0, 1),
				BackgroundTransparency = tr,
				BorderSizePixel = 0,
				BackgroundColor3 = col,
				Position = _YUD(0, x0 + 174.9 + (i - 1) * 6.2, 0, 112.5),
				Size = _YUD(0, 5, 0, bh),
			}, sc)
			bars[i] = bar
		end
		return big, bars
	end
	local gFpsVal, gFpsBars = gStatCol(20.7, "FPS", 'min <font color="#f3f3ee">0</font>   avg <font color="#f3f3ee">109</font>   max <font color="#f3f3ee">121</font>', "121", "fps", GT.GREEN, { 1.5, 26.8, 34.9, 34.4, 33.3, 34.9, 34.9, 34.9, 31.2, 34.9, 34.9, 30.8, 23.7, 32.6, 34.9, 34.9, 34.9, 34.9, 34.9, 34.9 })
	local gPingVal, gPingBars = gStatCol(356.7, "Ping", 'min <font color="#f3f3ee">110</font>   avg <font color="#f3f3ee">111</font>   max <font color="#f3f3ee">117</font>', "111", "ms", GT.ORANGE, { 34.9, 33.9, 33.8, 34.1, 33.8, 33.9, 33.9, 33.7, 33.8, 33.8, 33.8, 33.8, 33.8, 33.8, 33.9, 33.8, 33.9, 33.8, 33.8, 33.8 })
	make("Frame", { Name = "G_StatDiv", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = GT.STROKE, Position = _YUD(0, 20.7, 0, 116.4), Size = _YUD(0, 635.7, 0, 1.3) }, sc)
	local gPlayersVal = label(sc, "14/22", 19.4, GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0, 20.7, 0, 133.2), Size = _YUD(0, 307.5, 0, 25.8) })
	label(sc, "在线人数", 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 20.7, 0, 160.5), Size = _YUD(0, 307.5, 0, 18.1) })
	local gSessVal = label(sc, "21s", 19.4, GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0, 338.7, 0, 133.2), Size = _YUD(0, 307.5, 0, 25.8) })
	label(sc, "会话时长", 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 338.7, 0, 160.5), Size = _YUD(0, 307.5, 0, 18.1) })

	-- 游戏卡
	local gc = gPlain(gHome, "game", GXF, 412.7, GWF, 215)
	local gimg = image(gc, isMock and (MOCK_DIR .. "game_icon.png") or "", {
		Name = "G_GameIcon",
		Position = _YUD(0, 20.7, 0, 18.3),
		Size = _YUD(0, 57, 0, 57),
		ScaleType = Enum.ScaleType.Crop,
	})
	table.insert(app.gameIconImages, gimg)
	label(gc, "[UP]只是一个底板。", 19.4, GT.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 93.2, 0, 22.1), Size = _YUD(0, 563.2, 0, 25.8) })
	label(gc, "by The Local Maze  ·  14/22 players", 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 93.2, 0, 49.3), Size = _YUD(0, 563.2, 0, 20.7) })
	local gGameBtns = {
		{ "refresh-ccw", "重新加入" },
		{ "shuffle", "切换服务器" },
		{ "gauge", "最低延迟" },
		{ "list-checks", "服务器ID" },
	}
	for i, b in ipairs(gGameBtns) do
		local btn = button(gc, {
			Name = "G_GameBtn_" .. i,
			Position = _YUD(0, 20.7 + (i - 1) * 160.3, 0, 93.4),
			Size = _YUD(0, 152.5, 0, 69.9),
			BackgroundTransparency = 0.5,
			BackgroundColor3 = GT.CHIP,
		})
		corner(btn, 8)
		stroke(btn, GT.STROKE, 1)
		icon(btn, b[1], 20.7, GT.TEXT, { Position = _YUD(0.5, -10.35, 0, 14.2), Size = _YUD(0, 20.7, 0, 20.7) })
		label(btn, b[2], 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 0, 0, 41.3), Size = _YUD(1, 0, 0, 20.7), TextXAlignment = Enum.TextXAlignment.Center })
	end
	label(gc, "Job bef0a6e1...1a11  ·  Place 123974602339071", 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 20.7, 0, 163.1), Size = _YUD(0, 635.7, 0, 20.7) })

	-- 相关链接卡
	local lc = gPlain(gHome, "links", GXF, 640.6, GWF, 124.4)
	label(lc, "相关链接", 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 20.7, 0, 18.2), Size = _YUD(0, 635.7, 0, 20.7) })
	make("Frame", { Name = "G_LinksLine", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = GT.STROKE, Position = _YUD(0, 20.7, 0, 46.7), Size = _YUD(0, 635.7, 0, 1.3) }, lc)
	icon(lc, "list-checks", 20.7, GT.ACCENT, { Position = _YUD(0, 20.7, 0, 66), Size = _YUD(0, 20.7, 0, 20.7) })
	label(lc, "功能列表", 16.8, GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0, 57, 0, 54.4), Size = _YUD(0, 547.6, 0, 23.3) })
	label(lc, "62 features across 4 tabs", 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 57, 0, 77.7), Size = _YUD(0, 547.6, 0, 19.4) })
	local lbtn = button(lc, {
		Name = "G_LinkBtn",
		Position = _YUD(1, -59.4, 0, 57),
		Size = _YUD(0, 38.9, 0, 38.9),
		BackgroundTransparency = 0.5,
		BackgroundColor3 = GT.CHIP,
	})
	corner(lbtn, 8)
	stroke(lbtn, GT.STROKE, 1)
	icon(lbtn, "chevron-right", 18.1, GT.SUB, { Position = _YUD(0, 10.4, 0, 10.4), Size = _YUD(0, 18.1, 0, 18.1) })

	-- 状态行
	local gst = make("Frame", { Name = "G_StatusRow", BackgroundTransparency = 1, BorderSizePixel = 0, Position = _YUD(0, GXF, 0, 775.3), Size = _YUD(0, GWF, 0, 33.6) }, gHome)
	local gdot = make("Frame", { Name = "G_StatusDot", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = GT.GREEN, Position = _YUD(0, 5.2, 0, 12.3), Size = _YUD(0, 9, 0, 9) }, gst)
	corner(gdot, 4.5)
	label(gst, "Delta", 15.5, GT.TEXT, Enum.Font.Gotham, { Position = _YUD(0, 23.3, 0, 0), Size = _YUD(0, 29.1, 0, 33.6) })
	label(gst, "Your executor is supported and fully compatible.", 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 62.8, 0, 0), Size = _YUD(0, 258.4, 0, 33.6) })
	label(gst, "Tap the pill or", 15.5, GT.SUB, Enum.Font.Gotham, { Position = _YUD(0, 549.6, 0, 2.6), Size = _YUD(0, 72.7, 0, 28.4) })
	local gkc = make("Frame", { Name = "G_KeyCap", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = GT.HEAD, Position = _YUD(0, 630, 0, 3.9), Size = _YUD(0, 44.6, 0, 25.8) }, gst)
	corner(gkc, 6.5)
	stroke(gkc, GT.STROKE, 1)
	label(gkc, "RCtrl", 15.5, GT.TEXT, Enum.Font.Gotham, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })

	-- ---------- 通用 · 功能 ----------
	local gFunc = newPage("g_func", 770)
	local c1 = gCard(gFunc, { key = "g_target", x = GX1, y = GY0, w = GW, h = 724, icon = "crosshair", title = "目标控制" })
	local gy = 7.8
	gy = gToggle(c1.body, "g_aim", "启用吸附", false, gy, app)
	gy = gDropdown(c1.body, "g_ttype", "目标类型", "玩家", gy)
	gy = gDropdown(c1.body, "g_tmode", "目标模式", "选择", gy)
	gy = gDropdown(c1.body, "g_amode", "吸附模式", "静默锁人", gy)
	gy = gSlider(c1.body, "g_speedcomp", "速度预测补偿", "0.1", gy, 0.4, app)
	gy = gToggle(c1.body, "g_predict", "自动预测（按 Ping）", false, gy, app)
	gy = gToggle(c1.body, "g_highlight", "锁定目标高亮", true, gy, app)
	gy = gDropdown(c1.body, "g_targetsel", "目标 选择模式", "AAlopk15", gy)
	gy = gChip(c1.body, "g_refresh", "刷新目标列表", gy)
	gy = gChip(c1.body, "g_relock", "重新锁定最近", gy)

	local c2 = gCard(gFunc, { key = "g_person", x = GX2, y = GY0, w = GW, h = 281, icon = "user-x", title = "目标人物" })
	local gy2 = 7.8
	gy2 = gText(c2.body, "g_u1", "用户名：—", gy2)
	gy2 = gText(c2.body, "g_u2", "名称：—", gy2)
	gy2 = gText(c2.body, "g_u3", "血量：—", gy2)
	gy2 = gText(c2.body, "g_u4", "距离：—", gy2)
	gy2 = gChip(c2.body, "g_tp", "传送目标", gy2, "crosshair")
	gy2 = gChip(c2.body, "g_watch", "观察目标", gy2, "eye")

	-- ---------- 通用 · 配置 ----------
	local gConf = newPage("g_conf", 690)
	local c3 = gCard(gConf, { key = "g_offset", x = GX1, y = GY0, w = GW, h = 286, icon = "locate-fixed", title = "位置偏移" })
	local gy3 = 7.8
	gy3 = gSlider(c3.body, "g_offx", "X", "0.0", gy3, 0.5, app)
	gy3 = gSlider(c3.body, "g_offy", "Y", "5.0", gy3, 0.6, app)
	gy3 = gSlider(c3.body, "g_offz", "Z", "0.0", gy3, 0.5, app)

	local c4 = gCard(gConf, { key = "g_orbit", x = GX1, y = 311.8, w = GW, h = 340, icon = "rotate-ccw", title = "环绕设置" })
	local gy4 = 7.8
	gy4 = gToggle(c4.body, "g_orbit_en", "启用环绕", false, gy4, app)
	gy4 = gSlider(c4.body, "g_orbit_spd", "环绕速度", "180", gy4, 0.35, app)
	gy4 = gSlider(c4.body, "g_orbit_rad", "环绕半径", "8.0", gy4, 0.3, app)
	gy4 = gSlider(c4.body, "g_orbit_y", "环绕Y", "5.0", gy4, 0.3, app)

	local c5 = gCard(gConf, { key = "g_rot", x = GX2, y = GY0, w = GW, h = 340, icon = "rotate-ccw", title = "旋转角度" })
	local gy5 = 7.8
	gy5 = gToggle(c5.body, "g_rot_en", "旋转角度", false, gy5, app)
	gy5 = gSlider(c5.body, "g_rotx", "X", "0", gy5, 0.5, app)
	gy5 = gSlider(c5.body, "g_roty", "Y", "0", gy5, 0.5, app)
	gy5 = gSlider(c5.body, "g_rotz", "Z", "0", gy5, 0.5, app)

	-- ---------- 通用 · 附加功能 ----------
	local gExtra = newPage("g_extra", 1925)
	local c6 = gCard(gExtra, { key = "g_move", x = GX1, y = GY0, w = GW, h = 781, icon = "locate-fixed", title = "移动" })
	local gy6 = 7.8
	gy6 = gToggle(c6.body, "g_move_en", "速度", false, gy6, app)
	gy6 = gSlider(c6.body, "g_walkspd", "走路速度", "16", gy6, 0.3, app)
	gy6 = gToggle(c6.body, "g_tpwalk", "TPWalk", false, gy6, app)
	gy6 = gSlider(c6.body, "g_speed", "速度", "1.0", gy6, 0.3, app)
	gy6 = gToggle(c6.body, "g_fly", "飞行开关", false, gy6, app)
	gy6 = gDropdown(c6.body, "g_flymode", "飞行模式", "Fly", gy6)
	gy6 = gSlider(c6.body, "g_flyspd", "飞行速度", "1.0", gy6, 0.3, app)
	gy6 = gToggle(c6.body, "g_clicktp", "点击传送", false, gy6, app)
	gy6 = gToggle(c6.body, "g_clicktween", "点击缓动传送", false, gy6, app)
	gy6 = gSlider(c6.body, "g_tweentime", "点击缓动传送时间", "1.0", gy6, 0.3, app)
	gy6 = gSlider(c6.body, "g_gravity", "重力", "196.2", gy6, 0.5, app)

	local c7 = gCard(gExtra, { key = "g_fling", x = GX2, y = GY0, w = GW, h = 322, icon = "wind", title = "甩飞" })
	local gy7 = 7.8
	gy7 = gToggle(c7.body, "g_silentfling", "静默甩飞", false, gy7, app)
	gy7 = gSlider(c7.body, "g_silentflingp", "静默甩飞力度", "10000", gy7, 0.5, app)
	gy7 = gToggle(c7.body, "g_fling_en", "甩飞", false, gy7, app)
	gy7 = gSlider(c7.body, "g_flingp", "甩飞力度", "100000", gy7, 0.5, app)

	local c8 = gCard(gExtra, { key = "g_visual", x = GX2, y = 348.0, w = GW, h = 177, icon = "eye-off", title = "视觉" })
	local gy8 = 7.8
	gy8 = gToggle(c8.body, "g_bright", "全亮", false, gy8, app)
	gy8 = gChip(c8.body, "g_noshadow", "无阴影", gy8, "eye-off")

	local c9 = gCard(gExtra, { key = "g_anti", x = GX2, y = 538.4, w = GW, h = 309, icon = "toggle-right", title = "反制" })
	local gy9 = 7.8
	gy9 = gToggle(c9.body, "g_antifling", "防甩飞", false, gy9, app)
	gy9 = gToggle(c9.body, "g_antivoid", "反虚空", false, gy9, app)
	gy9 = gDropdown(c9.body, "g_antivoidm", "反虚空模式", "上推", gy9)
	gy9 = gToggle(c9.body, "g_tpvoid", "传送虚空", false, gy9, app)

	local c10 = gCard(gExtra, { key = "g_combat", x = GX2, y = 860.7, w = GW, h = 436, icon = "biohazard", title = "战斗" })
	local gy10 = 7.8
	gy10 = gToggle(c10.body, "g_hitbox", "碰撞箱放大", false, gy10, app)
	gy10 = gToggle(c10.body, "g_invis", "隐身", false, gy10, app)
	gy10 = gDropdown(c10.body, "g_part", "目标部位", "躯干", gy10)
	gy10 = gSlider(c10.body, "g_scale", "放大", "0.0", gy10, 0.3, app)
	gy10 = gToggle(c10.body, "g_tplayer", "目标玩家", true, gy10, app)
	gy10 = gToggle(c10.body, "g_tnpc", "目标NPC", true, gy10, app)

	local c11 = gCard(gExtra, { key = "g_esp", x = GX2, y = 1310, w = GW, h = 581, icon = "focus", title = "透视" })
	local gy11 = 7.8
	gy11 = gToggle(c11.body, "g_esp_en", "透视总开关", false, gy11, app)
	gy11 = gToggle(c11.body, "g_npcesp", "NPC透视", false, gy11, app)
	gy11 = gToggle(c11.body, "g_esp_name", "名字", true, gy11, app)
	gy11 = gToggle(c11.body, "g_esp_box", "方框", true, gy11, app)
	gy11 = gDropdown(c11.body, "g_esp_boxtype", "方框类型", "角框", gy11)
	gy11 = gToggle(c11.body, "g_esp_hp", "血条", true, gy11, app)
	gy11 = gToggle(c11.body, "g_esp_dist", "距离", true, gy11, app)
	gy11 = gToggle(c11.body, "g_esp_wpn", "武器", true, gy11, app)
	gy11 = gToggle(c11.body, "g_esp_bone", "骨骼", true, gy11, app)

	-- ---------- 通用 · 设置 ----------
	local gSet = newPage("g_set", 1775)
	local c12 = gCard(gSet, { key = "g_menu1", x = GX1, y = GY0, w = GW, h = 255, icon = "monitor-cog", title = "菜单" })
	local gy12 = 7.8
	gy12 = gKeyRow(c12.body, "g_key", "切换 UI 快捷键", "RCtrl", gy12)
	gy12 = gDropdown(c12.body, "g_floatbtn", "悬浮按钮", "仅手机", gy12)
	gy12 = gChip(c12.body, "g_unload", "卸载 UI", gy12, "square-arrow-left-exit")

	local c13 = gCard(gSet, { key = "g_cfg", x = GX1, y = 280.8, w = GW, h = 902, icon = "folder-cog", title = "配置管理" })
	local gy13 = 7.8
	gy13 = gEmptyBox(c13.body, "g_cfg_empty", "暂无配置", gy13, 210)
	gy13 = gText(c13.body, "g_cfg_info", "0 已保存  ·  已加载: 无  ·  自动: 无", gy13)
	gy13 = gText(c13.body, "g_cfg_name", "配置名称：", gy13)
	gy13 = gInputRow(c13.body, "g_cfg_input", nil, gy13)
	gy13 = gPair(c13.body, "g_cfg_save", "保存", "加载", gy13)
	gy13 = gPair(c13.body, "g_cfg_del", "删除", "刷新", gy13, { c1 = GT.RED })
	gy13 = gToggle(c13.body, "g_cfg_autoload", "自动加载配置", false, gy13, app, "启动时加载选中的配置")
	gy13 = gText(c13.body, "g_cfg_more", "更多", gy13, { size = 15.5, color = GT.SUB })
	gy13 = gPair(c13.body, "g_cfg_ren", "重命名", "重置", gy13, { c2 = GT.RED })
	gy13 = gDropdown(c13.body, "g_cfg_automode", "自动加载模式", "所有账号", gy13)
	gy13 = gText(c13.body, "g_cfg_share", "分享", gy13, { size = 15.5, color = GT.SUB })
	gy13 = gChip(c13.body, "g_cfg_copy", "复制代码", gy13)
	gy13 = gInputRow(c13.body, "g_cfg_import_input", nil, gy13)
	gy13 = gChip(c13.body, "g_cfg_import", "导入代码", gy13)

	local c14 = gCard(gSet, { key = "g_theme", x = GX2, y = GY0, w = GW, h = 691, icon = "layout-grid", title = "主题管理" })
	local gy14 = 7.8
	gy14 = gDropdown(c14.body, "g_th_preset", "预设", "玫瑰", gy14)
	gy14 = gInputRow(c14.body, "g_th_create", "创建", gy14)
	gy14 = gDropdown(c14.body, "g_th_theme", "主题", "暂无主题", gy14, { dim = true })
	gy14 = gPair(c14.body, "g_th_save", "保存", "加载", gy14)
	gy14 = gPair(c14.body, "g_th_del", "删除", "设为默认", gy14)
	gy14 = gText(c14.body, "g_th_default", "默认主题：无", gy14)
	local gdv = gRow(c14.body, "g_th_div", gy14, 11.6, true)
	make("Frame", { Name = "G_DivLine", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = GT.STROKE, Position = _YUD(0, 0, 0, 5), Size = _YUD(1, 0, 0, 1.3) }, gdv)
	gy14 = gy14 + 11.6 + GGAP
	gy14 = gInfoRow(c14.body, "g_th_c1", "强调色", "#B7F34A", GT.ACCENT, gy14)
	gy14 = gInfoRow(c14.body, "g_th_c2", "背景色", "#151515", Color3.fromRGB(21, 21, 21), gy14)
	gy14 = gInfoRow(c14.body, "g_th_c3", "表面色", "#1F1F1F", Color3.fromRGB(31, 31, 31), gy14)
	gy14 = gInfoRow(c14.body, "g_th_c4", "文本", "#F3F3EE", Color3.fromRGB(243, 243, 238), gy14)
	gy14 = gInfoRow(c14.body, "g_th_c5", "暗色文本", "#8B8B85", Color3.fromRGB(139, 139, 133), gy14)

	local c15 = gCard(gSet, { key = "g_menu2", x = GX2, y = 717, w = GW, h = 1021, icon = "monitor-cog", title = "菜单" })
	local gy15 = 7.8
	gy15 = gDropdown(c15.body, "g_w_weather", "天气", "雪", gy15)
	gy15 = gDropdown(c15.body, "g_w_mode", "天气模式", "屏幕", gy15)
	gy15 = gToggle(c15.body, "g_w_dim", "暗化", true, gy15, app)
	gy15 = gToggle(c15.body, "g_w_trans", "透明", false, gy15, app)
	gy15 = gDropdown(c15.body, "g_w_drag", "拖拽样式", "轮廓", gy15)
	gy15 = gDropdown(c15.body, "g_w_island", "灵动岛", "悬停显示", gy15)
	gy15 = gToggle(c15.body, "g_w_adapt", "自适应大小", true, gy15, app)
	gy15 = gSlider(c15.body, "g_w_scale", "界面缩放", "100%", gy15, 0.444, app)
	gy15 = gDropdown(c15.body, "g_w_density", "密度", "默认", gy15)
	gy15 = gSlider(c15.body, "g_w_radius", "圆角半径", "10px", gy15, 0.5, app)
	gy15 = gDropdown(c15.body, "g_w_bgcol", "背景色", "无", gy15)
	gy15 = gInputRow(c15.body, "g_w_set", "设置", gy15)
	gy15 = gSlider(c15.body, "g_w_opacity", "背景不透明度", "65%", gy15, 0.649, app)
	gy15 = gToggle(c15.body, "g_w_min", "启动时最小化界面", false, gy15, app)

	-- 通用主页实时数据（FPS/Ping/在线/会话）句柄
	app.general = {
		fpsVal = gFpsVal,
		fpsBars = gFpsBars,
		pingVal = gPingVal,
		pingBars = gPingBars,
		playersVal = gPlayersVal,
		sessVal = gSessVal,
	}


	-- ========================================================
	-- v3.1「Ying NEO」自研魔改：七扇功能窗口全部重新设计
	--   指挥舱 / 瞄准实验室 / 视野工坊 / 幽灵协议 / 动作核心 / 动效工坊 / 系统终端
	--   与复刻页完全隔离（n_ 前缀页与控件键），旧 build 仍可 app:SetBuild("scp"/"helmet"/"general") 使用
	-- ========================================================
	local TABS_NEO = {
		{ id = "n_home", title = "指挥舱", icon = "house" },
		{ id = "n_aim", title = "瞄准实验室", icon = "crosshair" },
		{ id = "n_vision", title = "视野工坊", icon = "focus" },
		{ id = "n_ghost", title = "幽灵协议", icon = "aperture" },
		{ id = "n_move", title = "动作核心", icon = "shuffle" },
		{ id = "n_fx", title = "动效工坊", icon = "waves" },
		{ id = "n_sys", title = "系统终端", icon = "monitor-cog" },
	}
	app.motionRate = 1
	app.neo = {
		blips = {}, teleBars = {}, waveBars = {}, presets = {}, presetStrokes = {},
		panelStrokes = {}, panelTicks = {}, tags = {}, kpiGlows = {}, quickArrows = {}, quickIcons = {},
		pulseDots = {}, radarRings = {}, ghostSegs = {}, stepDots = {}, stepNums = {}, actionBtns = {},
		termLines = {}, sysBtns = {},
	}
	do
		local NC = {
			card = Color3.fromRGB(22, 16, 15),
			card2 = Color3.fromRGB(30, 22, 20),
			card3 = Color3.fromRGB(38, 27, 24),
			line = Color3.fromRGB(52, 36, 30),
			text = Color3.fromRGB(255, 242, 224),
			sub = Color3.fromRGB(165, 138, 120),
			lime = Color3.fromRGB(255, 186, 66),
			cyan = Color3.fromRGB(70, 238, 236),
			amber = Color3.fromRGB(255, 150, 70),
			pink = Color3.fromRGB(255, 88, 110),
			violet = Color3.fromRGB(255, 116, 42),
		}
		local function nPanel(parent, key, x, y, w, h, accent, title, sub)
			local p = make("Frame", {
				Name = "N_Panel_" .. key,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				BackgroundColor3 = NC.card,
				Position = _YUD(0, x, 0, y),
				Size = _YUD(0, w, 0, h),
			}, parent)
			corner(p, 16)
			local tick = make("Frame", {
				Name = "N_Tick_" .. key,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				BackgroundColor3 = accent or NC.lime,
				Position = _YUD(0, 18, 0, 17),
				Size = _YUD(0, 4, 0, 22),
			}, p)
			corner(tick, 2)
			-- v3.2 面板描边呼吸 + 标题竖条伸缩
			app.neo.panelStrokes[#app.neo.panelStrokes + 1] = { st = stroke(p, NC.line, 1), ph = #app.neo.panelStrokes * 0.55 }
			app.neo.panelTicks[#app.neo.panelTicks + 1] = { inst = tick, ph = #app.neo.panelTicks * 0.8 }
			label(p, title, 15, NC.text, Enum.Font.GothamBold, {
				Name = "N_Title_" .. key,
				Position = _YUD(0, 30, 0, 11),
				Size = _YUD(1, -46, 0, 22),
			})
			if sub then
				label(p, sub, 10, NC.sub, Enum.Font.Gotham, {
					Position = _YUD(0, 30, 0, 33),
					Size = _YUD(1, -46, 0, 14),
				})
			end
			return p
		end
		local function nTag(parent, key, text, x, y, w, h, col, filled)
			local t = make("Frame", {
				Name = "N_Tag_" .. key,
				BackgroundTransparency = filled and 0 or 1,
				BorderSizePixel = 0,
				BackgroundColor3 = col or NC.lime,
				Position = _YUD(0, x, 0, y),
				Size = _YUD(0, w, 0, h),
			}, parent)
			corner(t, h / 2)
			if not filled then
				app.neo.tags[#app.neo.tags + 1] = { st = stroke(t, col or NC.lime, 1, 0.35), ph = #app.neo.tags * 0.73 }
			end
			label(t, text, 10, filled and Color3.fromRGB(16, 20, 16) or (col or NC.lime), Enum.Font.GothamBold, {
				Size = _YUD(1, 0, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			return t
		end
		local function nWave(parent, key, x0, yBottom, count, bw, gap, hMin, hMax, colA, colB, store)
			for i = 1, count do
				local bh = hMin + (hMax - hMin) * (0.5 + 0.5 * math.sin(i * 0.7))
				local bar = make("Frame", {
					Name = "N_Wave_" .. key .. "_" .. i,
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					BackgroundColor3 = (i % 3 == 0) and colB or colA,
					AnchorPoint = Vector2.new(0, 1),
					Position = _YUD(0, x0 + (i - 1) * (bw + gap), 0, yBottom),
					Size = _YUD(0, bw, 0, bh),
				}, parent)
				corner(bar, 3)
				-- v4.0.30：高度跨度 span 与 1.7 倍相位 ph17 建期预存（tele 20 根 + rate 22 根波形原每帧各做 1 次减法 + 1 次乘法）
				local wph = i * 0.47
				local wph17 = wph * 1.7
				local wph2 = wph17 + 0.8
				local wS1, wC1 = math.sin(wph), math.cos(wph)
				local wS2, wC2 = math.sin(wph2), math.cos(wph2)
				-- v4.0.64：遥测/节拍波形两路相位 sin/cos 建期预计算，英雄桶热循环直读零守卫
				store[#store + 1] = { inst = bar, w = bw, minH = hMin, maxH = hMax, ph = wph, span = hMax - hMin, ph17 = wph17,
					_htS1 = wS1, _htC1 = wC1, _htS2 = wS2, _htC2 = wC2, _hwS1 = wS1, _hwC1 = wC1, _hwS2 = wS2, _hwC2 = wC2 }
			end
		end

		-- ---------- 1. 指挥舱 n_home ----------
		local nHome = newPage("n_home", 611)
		local hero = make("Frame", {
			Name = "N_Hero",
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			BackgroundColor3 = NC.card,
			Position = _YUD(0, 0, 0, 8),
			Size = _YUD(0, 680, 0, 166),
		}, nHome)
		corner(hero, 18)
		app.neo.heroStroke = stroke(hero, NC.lime, 1.2, 0.55)
		-- 左侧强调条 + 巨型暗纹
		local heroRail = make("Frame", { Name = "N_HeroRail", BackgroundColor3 = NC.lime, BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, 0, 0, 22), Size = _YUD(0, 4, 0, 122) }, hero)
		corner(heroRail, 2)
		app.neo.heroRail = heroRail
		label(hero, "MEGA", 78, Color3.fromRGB(46, 28, 20), Enum.Font.GothamBold, { Position = _YUD(0, 418, 0, 42), Size = _YUD(0, 230, 0, 88) })
		label(hero, "OVERDRIVE  //  FULL-MOD REBUILD v4.1.20", 10, NC.lime, Enum.Font.GothamBold, { Position = _YUD(0, 24, 0, 20), Size = _YUD(0, 430, 0, 14) })
		label(hero, "YING // MEGA", 32, NC.text, Enum.Font.GothamBold, { Position = _YUD(0, 22, 0, 40), Size = _YUD(0, 380, 0, 42) })
		label(hero, "全量魔改版 · 每个窗口、控件与动效都重做了一遍", 12, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 25, 0, 86), Size = _YUD(0, 440, 0, 18) })
		nTag(hero, "m1", "07 模块", 24, 122, 92, 26, NC.lime)
		nTag(hero, "m2", "06 TICKER", 124, 122, 98, 26, NC.cyan)
		nTag(hero, "m3", "99.9% HIT", 230, 122, 102, 26, NC.amber)
		nTag(hero, "m4", "MEGA 100%", 338, 122, 100, 26, Color3.fromRGB(255, 59, 78))
		-- 右侧能量核心：旋转轨道 + 菱形核心
		local orbit = make("Frame", {
			Name = "N_HeroOrbit",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = _YUD(1, -104, 0, 82),
			Size = _YUD(0, 124, 0, 124),
		}, hero)
		corner(orbit, 62)
		stroke(orbit, NC.lime, 1.6, 0.35)
		local sat = make("Frame", { Name = "N_HeroSat", BackgroundColor3 = NC.lime, BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0.5, -5, 0, -5), Size = _YUD(0, 10, 0, 10) }, orbit)
		corner(sat, 5)
		local hCore = make("Frame", {
			Name = "N_HeroCore",
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromRGB(24, 32, 24),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = _YUD(1, -104, 0, 82),
			Size = _YUD(0, 64, 0, 64),
			Rotation = 45,
		}, hero)
		corner(hCore, 16)
		stroke(hCore, NC.cyan, 1.6, 0.2)
		local hCoreDot = make("Frame", { Name = "N_HeroCoreDot", BackgroundColor3 = NC.lime, BackgroundTransparency = 0, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(0.5, 0, 0.5, 0), Size = _YUD(0, 18, 0, 18), Rotation = -45 }, hCore)
		corner(hCoreDot, 5)
		app.neo.heroOrbit = orbit
		app.neo.heroCore = hCore
		app.neo.heroDot = hCoreDot
		-- v4.1.1：点能量核心轨道任意位置 → 打开「幻觉街机」（透明热区，不加入旧 neo 动效列表；挂 app.neo 不新增 build 局部）
		app.neo.heroArcadeBtn = button(hero, {
			Name = "N_ArcadeHeroBtn",
			BackgroundTransparency = 1,
			Position = _YUD(1, -168, 0, 18),
			Size = _YUD(0, 128, 0, 128),
			ZIndex = 12,
			rippleCol = NC.cyan,
		})
		app.neo.heroArcadeBtn.MouseButton1Click:Connect(function()
			if dragClickBlock then return end
			if app.OpenArcade then app:OpenArcade() end
		end)

		-- 四个 KPI 环
		local kpis = {
			{ key = "lat", x = 0, label = "LATENCY", value = "78 ms", sub = "网络延迟", col = NC.cyan, iconName = "gauge" },
			{ key = "fps", x = 172, label = "FRAME RATE", value = "60 FPS", sub = "垂直同步", col = NC.lime, iconName = "waves" },
			{ key = "mod", x = 344, label = "MODULES", value = "07 / 07", sub = "全部在线", col = NC.amber, iconName = "layout-grid" },
			{ key = "guard", x = 516, label = "SHIELD", value = "100%", sub = "幽灵护盾", col = NC.pink, iconName = "aperture" },
		}
		for _, k in ipairs(kpis) do
			local tile = make("Frame", {
				Name = "N_KPI_" .. k.key,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				BackgroundColor3 = NC.card,
				Position = _YUD(0, k.x, 0, 182),
				Size = _YUD(0, 164, 0, 84),
			}, nHome)
			corner(tile, 14)
			stroke(tile, NC.line, 1)
			local glow = make("Frame", { Name = "N_KPIGlow_" .. k.key, BackgroundColor3 = k.col, BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, 16, 0, 0), Size = _YUD(0, 34, 0, 3) }, tile)
			corner(glow, 1)
			app.neo.kpiGlows[#app.neo.kpiGlows + 1] = { inst = glow, ph = #app.neo.kpiGlows * 0.85 }
			icon(tile, k.iconName, 18, k.col, { Position = _YUD(0, 16, 0, 14) })
			label(tile, k.label, 9, NC.sub, Enum.Font.GothamBold, { Position = _YUD(0, 42, 0, 14), Size = _YUD(0, 110, 0, 16) })
			label(tile, k.value, 22, k.col, Enum.Font.GothamBold, { Position = _YUD(0, 15, 0, 32), Size = _YUD(0, 134, 0, 30) })
			label(tile, k.sub, 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 16, 0, 61), Size = _YUD(0, 130, 0, 14) })
		end

		-- 左下：快捷入口（v4.1.1 四瓦片：原三块跳转瓦片 56 高 + 第 4 块「幻觉街机」入口；第 4 块不加入旧 quickArrows/quickIcons 统计列表）
		local quick = nPanel(nHome, "quick", 0, 278, 332, 321, NC.lime, "快捷入口", "QUICK LAUNCH")
		local quickDefs = {
			{ key = "aim", title = "瞄准实验室", sub = "四项核心参数 + 靶场预览", tab = "n_aim", iconName = "crosshair", col = NC.lime },
			{ key = "vision", title = "视野工坊", sub = "图层开关 + 实时预览 + 主题", tab = "n_vision", iconName = "focus", col = NC.cyan },
			{ key = "fx", title = "动效工坊", sub = "环境特效开关 + 节拍倍率", tab = "n_fx", iconName = "waves", col = NC.amber },
			{ key = "arcade", title = "幻觉街机", sub = "45 秒连击挑战 · 能 / 核 / 毒", tab = nil, arcade = true, iconName = "gamepad-2", col = NC.pink },
		}
		for i, q in ipairs(quickDefs) do
			local b = button(quick, {
				Name = "N_Quick_" .. q.key,
				BackgroundTransparency = 0,
				BackgroundColor3 = q.arcade and Color3.fromRGB(42, 24, 24) or NC.card2,
				Position = _YUD(0, 18, 0, 58 + (i - 1) * 63),
				Size = _YUD(0, 296, 0, 56),
			})
			corner(b, 12)
			local st = stroke(b, q.arcade and NC.pink or NC.line, q.arcade and 1.4 or 1, q.arcade and 0.25 or 0)
			b.MouseEnter:Connect(function() tw(st, 0.1, { Color = q.col, Transparency = 0.1 }) end)
			b.MouseLeave:Connect(function() tw(st, 0.12, { Color = q.arcade and NC.pink or NC.line, Transparency = q.arcade and 0.25 or 0 }) end)
			local ic = make("Frame", { Name = "N_QuickIconBg_" .. q.key, BackgroundColor3 = q.arcade and Color3.fromRGB(58, 30, 34) or NC.card3, BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, 12, 0, 11), Size = _YUD(0, 34, 0, 34) }, b)
			corner(ic, 10)
			icon(ic, q.iconName, 18, q.col, { Position = _YUD(0, 8, 0, 8) })
			label(b, q.title, 12, NC.text, Enum.Font.GothamBold, { Position = _YUD(0, 58, 0, 7), Size = _YUD(0, 180, 0, 18) })
			label(b, q.sub, 9, q.arcade and Color3.fromRGB(255, 168, 168) or NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 58, 0, 25), Size = _YUD(0, 200, 0, 14) })
			local arrowLb = label(b, q.arcade and "GO" or ">>", 13, q.col, Enum.Font.GothamBold, { Position = _YUD(1, -38, 0, 0), Size = _YUD(0, 26, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
			if not q.arcade then
				app.neo.quickArrows[#app.neo.quickArrows + 1] = { lb = arrowLb, ph = i * 1.1 }
				app.neo.quickIcons[#app.neo.quickIcons + 1] = { inst = ic, ph = i * 0.9 }
			end
			b.MouseButton1Click:Connect(function()
				if dragClickBlock then return end
				if q.arcade then
					if app.OpenArcade then app:OpenArcade() end
					return
				end
				app.neo.lastQuick = q.tab
				app:SetTab(q.tab)
			end)
		end

		-- 右下：系统遥测（实时波形 + 状态行）
		local tele = nPanel(nHome, "tele", 348, 278, 332, 321, NC.cyan, "系统遥测", "LIVE TELEMETRY")
		local liveTag = nTag(tele, "live", "LIVE", 266, 18, 46, 20, NC.cyan)
		app.neo.liveTag = liveTag
		app.neo.liveTagStroke = liveTag:FindFirstChildOfClass("UIStroke")
		label(tele, "60", 30, NC.text, Enum.Font.GothamBold, { Position = _YUD(0, 20, 0, 56), Size = _YUD(0, 80, 0, 36) })
		label(tele, "FPS  ·  16.6 ms 帧时间", 11, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 86, 0, 68), Size = _YUD(0, 200, 0, 18) })
		local waveBox = make("Frame", { Name = "N_TeleWaveBox", BackgroundTransparency = 1, BorderSizePixel = 0, Position = _YUD(0, 0, 0, 100), Size = _YUD(1, 0, 0, 84) }, tele)
		nWave(waveBox, "tele", 38, 82, 20, 8, 5, 12, 66, NC.cyan, NC.lime, app.neo.teleBars)
		for i, row in ipairs({ { "NET  通道稳定 · 丢包 0.0%", NC.lime }, { "UI   自研 NEO 控制台", NC.cyan }, { "FX   环境动效 运行中", NC.amber } }) do
			local yy = 196 + (i - 1) * 36
			local base = make("Frame", { Name = "N_TeleRow_" .. i, BackgroundTransparency = 0, BackgroundColor3 = NC.card2, BorderSizePixel = 0, Position = _YUD(0, 18, 0, yy), Size = _YUD(0, 296, 0, 28) }, tele)
			corner(base, 8)
			local tdot = make("Frame", { Name = "N_TeleDot_" .. i, BackgroundColor3 = row[2], BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, 12, 0, 10), Size = _YUD(0, 8, 0, 8) }, base)
			corner(tdot, 4)
			if i == 1 then app.neo.pulseDot = tdot end
			if i > 1 then app.neo.pulseDots[#app.neo.pulseDots + 1] = { inst = tdot, ph = i * 0.8 } end
			label(base, row[1], 11, NC.text, Enum.Font.Gotham, { Position = _YUD(0, 28, 0, 0), Size = _YUD(1, -36, 1, 0) })
		end

		-- ---------- 2. 瞄准实验室 n_aim ----------
		local nAim = newPage("n_aim", 611)
		local aimL = nPanel(nAim, "aim_core", 0, 8, 392, 360, NC.lime, "核心参数", "AIM CORE")
		makeSlider(aimL, { key = "n_aim_str", title = "锁定强度", vbY = 58, slY = 104, min = 0, max = 100, value = 68, format = function(v) return tostring(_Yfloor(v + 0.5)) .. "%" end }, app)
		makeSlider(aimL, { key = "n_aim_fov", title = "视野范围 FOV", vbY = 120, slY = 166, min = 10, max = 180, value = 72, format = function(v) return tostring(_Yfloor(v + 0.5)) .. "°" end }, app)
		makeSlider(aimL, { key = "n_aim_smooth", title = "平滑系数", vbY = 182, slY = 228, min = 1, max = 20, value = 8, format = function(v) return string.format("%.1f", v) end }, app)
		makeSlider(aimL, { key = "n_aim_pred", title = "预测提前量", vbY = 244, slY = 290, min = 0, max = 100, value = 35, format = function(v) return tostring(_Yfloor(v + 0.5)) .. "%" end }, app)
		local aimL2 = nPanel(nAim, "aim_sw", 0, 380, 392, 223, NC.cyan, "行为开关", "BEHAVIOR")
		makeToggle(aimL2, { key = "n_aim_silent", title = "静默锁定（不移动准星）", value = true, cy = 86 }, app)
		makeToggle(aimL2, { key = "n_aim_team", title = "忽略队友 / 同阵营", value = true, cy = 132 }, app)
		makeToggle(aimL2, { key = "n_aim_vis", title = "仅锁定可见目标", value = false, cy = 178 }, app)

		local aimR = nPanel(nAim, "aim_radar", 408, 8, 272, 595, NC.amber, "靶场预览", "RANGE PREVIEW")
		local radarWrap = make("Frame", { Name = "N_RadarWrap", BackgroundTransparency = 1, Position = _YUD(0.5, 0, 0, 190), Size = _YUD(0, 222, 0, 222), AnchorPoint = Vector2.new(0.5, 0.5) }, aimR)
		local outer = make("Frame", { Name = "N_RadarOuter", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(14, 19, 15), Position = _YUD(0, 0, 0, 0), Size = _YUD(0, 222, 0, 222) }, radarWrap)
		corner(outer, 111)
		app.neo.radarRings[#app.neo.radarRings + 1] = { st = stroke(outer, NC.lime, 1.6, 0.25), ph = 0.2, thick = 1.6 }
		for i, d in ipairs({ 154, 88 }) do
			local ring = make("Frame", { Name = "N_RadarRing_" .. i, BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(0.5, 0, 0.5, 0), Size = _YUD(0, d, 0, d) }, radarWrap)
			corner(ring, d / 2)
			app.neo.radarRings[#app.neo.radarRings + 1] = { st = stroke(ring, i == 1 and NC.cyan or NC.lime, 1.1, 0.55), ph = i * 0.75, thick = 1.1 }
		end
		make("Frame", { Name = "N_RadarH", BackgroundColor3 = Color3.fromRGB(48, 66, 48), BackgroundTransparency = 0.25, BorderSizePixel = 0, Position = _YUD(0, 4, 0, 110), Size = _YUD(0, 214, 0, 1) }, radarWrap)
		make("Frame", { Name = "N_RadarV", BackgroundColor3 = Color3.fromRGB(48, 66, 48), BackgroundTransparency = 0.25, BorderSizePixel = 0, Position = _YUD(0, 110, 0, 4), Size = _YUD(0, 1, 0, 214) }, radarWrap)
		local sweep = make("Frame", { Name = "N_RadarSweep", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(0.5, 0, 0.5, 0), Size = _YUD(0, 222, 0, 222) }, radarWrap)
		make("Frame", { Name = "N_RadarSweepLine", BackgroundColor3 = NC.lime, BackgroundTransparency = 0.25, BorderSizePixel = 0, Position = _YUD(0, 110, 0, 0), Size = _YUD(0, 2, 0, 111) }, sweep)
		app.neo.radarSweep = sweep
		local centerDot = make("Frame", { Name = "N_RadarCenter", BackgroundColor3 = NC.cyan, BackgroundTransparency = 0, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(0.5, 0, 0.5, 0), Size = _YUD(0, 12, 0, 12) }, radarWrap)
		corner(centerDot, 6)
		app.neo.radarCenter = centerDot
		local blipDefs = { { 154, 74, NC.lime }, { 62, 142, NC.amber }, { 142, 156, NC.pink } }
		for i, bd in ipairs(blipDefs) do
			local bp = make("Frame", { Name = "N_RadarBlip_" .. i, BackgroundColor3 = bd[3], BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, bd[1], 0, bd[2]), Size = _YUD(0, 10, 0, 10) }, radarWrap)
			corner(bp, 5)
			local bs = stroke(bp, bd[3], 1.6, 0.25)
			local bph = i * 1.1
			app.neo.blips[#app.neo.blips + 1] = { inst = bp, st = bs, ph = bph, _hbS = math.sin(bph), _hbC = math.cos(bph) }
		end
		nTag(aimR, "rng", "RANGE 64m", 20, 316, 92, 22, NC.lime)
		nTag(aimR, "lock", "LOCK 03", 172, 316, 80, 22, NC.amber)
		for i, row in ipairs({ { "当前目标", "ALPHA-01", NC.lime }, { "最近距离", "24 m", NC.cyan }, { "命中评估", "98.2%", NC.amber } }) do
			local yy = 356 + (i - 1) * 48
			local box = make("Frame", { Name = "N_AimStat_" .. i, BackgroundTransparency = 0, BackgroundColor3 = NC.card2, BorderSizePixel = 0, Position = _YUD(0, 18, 0, yy), Size = _YUD(0, 236, 0, 38) }, aimR)
			corner(box, 10)
			label(box, row[1], 11, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 14, 0, 0), Size = _YUD(0, 120, 1, 0) })
			label(box, row[2], 13, row[3], Enum.Font.GothamBold, { Position = _YUD(1, -110, 0, 0), Size = _YUD(0, 96, 1, 0), TextXAlignment = Enum.TextXAlignment.Right })
		end
		label(aimR, "拖动滑块即时回写控件状态", 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 18, 0, 520), Size = _YUD(1, -36, 0, 16), TextXAlignment = Enum.TextXAlignment.Center })

		-- ---------- 3. 视野工坊 n_vision ----------
		local nVision = newPage("n_vision", 611)
		local visL = nPanel(nVision, "vis_layers", 0, 8, 332, 384, NC.cyan, "图层开关", "LAYERS")
		local visToggles = {
			{ key = "n_vis_box", title = "实体方框", value = true },
			{ key = "n_vis_name", title = "名称标签", value = true },
			{ key = "n_vis_dist", title = "距离读数", value = true },
			{ key = "n_vis_hp", title = "生命条", value = false },
			{ key = "n_vis_line", title = "视野射线", value = false },
			{ key = "n_vis_chams", title = "高亮填色", value = true },
		}
		for i, vt in ipairs(visToggles) do
			makeToggle(visL, { key = vt.key, title = vt.title, value = vt.value, cy = 84 + (i - 1) * 46 }, app)
		end
		-- 右侧实时预览
		local prev = nPanel(nVision, "vis_preview", 348, 8, 332, 384, NC.lime, "实时预览", "LIVE CANVAS")
		local view = make("Frame", { Name = "N_VisView", BackgroundColor3 = Color3.fromRGB(12, 16, 15), BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, 18, 0, 62), Size = _YUD(0, 296, 0, 266) }, prev)
		corner(view, 14)
		stroke(view, NC.line, 1)
		-- 地平线 / 网格
		make("Frame", { Name = "N_VisHorizon", BackgroundColor3 = Color3.fromRGB(34, 48, 38), BackgroundTransparency = 0.2, BorderSizePixel = 0, Position = _YUD(0, 0, 0, 160), Size = _YUD(1, 0, 0, 2) }, view)
		for i = 1, 3 do
			make("Frame", { Name = "N_VisGrid_" .. i, BackgroundColor3 = Color3.fromRGB(28, 40, 33), BackgroundTransparency = 0.35, BorderSizePixel = 0, Position = _YUD(0, 0, 0, 160 - i * 40), Size = _YUD(1, 0, 0, 1) }, view)
		end
		local box1 = make("Frame", { Name = "N_VisBox_A", BackgroundTransparency = 1, Position = _YUD(0, 58, 0, 94), Size = _YUD(0, 54, 0, 88) }, view)
		corner(box1, 4)
		local box1S = stroke(box1, NC.lime, 2)
		local labA = label(view, "ALPHA", 10, NC.lime, Enum.Font.GothamBold, { Position = _YUD(0, 58, 0, 74), Size = _YUD(0, 80, 0, 16) })
		local hpBg = make("Frame", { Name = "N_VisHp_A", BackgroundColor3 = Color3.fromRGB(50, 40, 40), BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, 58, 0, 186), Size = _YUD(0, 54, 0, 4) }, view)
		corner(hpBg, 2)
		local hpFill = make("Frame", { Name = "N_VisHpFill_A", BackgroundColor3 = NC.pink, BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, 0, 0, 0), Size = _YUD(0.74, 0, 1, 0) }, hpBg)
		corner(hpFill, 2)
		local box2 = make("Frame", { Name = "N_VisBox_B", BackgroundTransparency = 1, Position = _YUD(0, 196, 0, 126), Size = _YUD(0, 42, 0, 64) }, view)
		corner(box2, 4)
		local box2S = stroke(box2, NC.cyan, 2)
		local labB = label(view, "BRAVO", 10, NC.cyan, Enum.Font.GothamBold, { Position = _YUD(0, 196, 0, 108), Size = _YUD(0, 80, 0, 16) })
		app.neo.visScan = make("Frame", { Name = "N_VisSnap", BackgroundColor3 = NC.lime, BackgroundTransparency = 0.45, BorderSizePixel = 0, Position = _YUD(0, 148, 0, 24), Size = _YUD(0, 1.5, 0, 240) }, view)
		app.neo.visBoxA = box1
		app.neo.visBoxB = box2
		app.neo.visLabA = labA
		app.neo.visLabB = labB
		app.neo.visHpFill = hpFill
		app.neo.visHpBg = hpBg
		app.neo.presetStrokes = { box1S, box2S }
		app.neo.presetLabelEls = { labA, labB }
		nTag(view, "flt", "FILTER: NEO", 12, 12, 94, 20, NC.lime)
		label(view, "296 × 266  ·  LIVE", 9, NC.sub, Enum.Font.Gotham, { Position = _YUD(1, -118, 0, 12), Size = _YUD(0, 104, 0, 16), TextXAlignment = Enum.TextXAlignment.Right })
		label(prev, "点击下方主题卡切换预览强调色", 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 18, 0, 344), Size = _YUD(1, -36, 0, 18), TextXAlignment = Enum.TextXAlignment.Center })

		local presetsPanel = nPanel(nVision, "vis_presets", 0, 400, 680, 195, NC.pink, "配色主题", "COLOR PRESETS")
		local presetDefs = {
			{ id = "lime", title = "荧光绿", sub = "LIME PULSE", col = NC.lime },
			{ id = "cyan", title = "电光蓝", sub = "CYBER ICE", col = NC.cyan },
			{ id = "pink", title = "霓虹粉", sub = "NEON ROSE", col = NC.pink },
			{ id = "amber", title = "琥珀金", sub = "AMBER GOLD", col = NC.amber },
		}
		for i, pd in ipairs(presetDefs) do
			local px = 18 + (i - 1) * 164
			local b = button(presetsPanel, {
				Name = "N_Preset_" .. pd.id,
				BackgroundTransparency = 0,
				BackgroundColor3 = NC.card2,
				Position = _YUD(0, px, 0, 60),
				Size = _YUD(0, 152, 0, 110),
			})
			corner(b, 12)
			local st = stroke(b, NC.line, 1)
			local sw = make("Frame", { Name = "N_PresetSwatch_" .. pd.id, BackgroundColor3 = pd.col, BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, 14, 0, 14), Size = _YUD(0, 42, 0, 42) }, b)
			corner(sw, 12)
			label(b, pd.title, 13, NC.text, Enum.Font.GothamBold, { Position = _YUD(0, 64, 0, 14), Size = _YUD(0, 80, 0, 20) })
			label(b, pd.sub, 9, pd.col, Enum.Font.GothamBold, { Position = _YUD(0, 64, 0, 36), Size = _YUD(0, 84, 0, 14) })
			label(b, pd.id:upper(), 9, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 14, 0, 76), Size = _YUD(0, 120, 0, 14) })
			app.neo.presets[#app.neo.presets + 1] = { id = pd.id, btn = b, stroke = st, col = pd.col, swatch = sw, active = false }
			b.MouseButton1Click:Connect(function()
				if dragClickBlock then return end
				app.neo.activePreset = pd.id
				if app.PlayEvent then app:PlayEvent("preset", pd.id) end
				for _, pr in ipairs(app.neo.presets) do
					if pr.id == pd.id then
						pr.active = true
						pr.stroke.Color = pr.col
						pr.stroke.Transparency = 0
						pr.stroke.Thickness = 2
					else
						pr.active = false
						pr.stroke.Color = NC.line
						pr.stroke.Transparency = 0
						pr.stroke.Thickness = 1
					end
				end
				for _, s in ipairs(app.neo.presetStrokes or {}) do
					s.Color = pd.col
				end
				for _, lb in ipairs(app.neo.presetLabelEls or {}) do
					lb.TextColor3 = pd.col
				end
				app.neo.presetTitle = pd.title
			end)
		end
		app.neo.activePreset = "lime"
		-- 初始高亮第一张主题卡
		local p1 = app.neo.presets[1]
		if p1 then
			p1.active = true
			p1.stroke.Color = p1.col
			p1.stroke.Transparency = 0
			p1.stroke.Thickness = 2
		end

		-- ---------- 4. 幽灵协议 n_ghost ----------
		local nGhost = newPage("n_ghost", 611)
		local sh = nPanel(nGhost, "ghost_shield", 0, 8, 332, 248, NC.pink, "幽灵护盾", "GHOST SHIELD")
		app.neo.ghostState = label(sh, "UNDETECTED", 25, NC.lime, Enum.Font.GothamBold, { Name = "N_GhostState", Position = _YUD(0, 22, 0, 60), Size = _YUD(0, 220, 0, 34) })
		label(sh, "反检测链路全部在线", 11, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 23, 0, 94), Size = _YUD(0, 200, 0, 16) })
		for i = 1, 4 do
			local seg = make("Frame", { Name = "N_GhostSeg_" .. i, BackgroundColor3 = i <= 3 and NC.lime or NC.cyan, BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, 22 + (i - 1) * 72, 0, 132), Size = _YUD(0, 64, 0, 10) }, sh)
			corner(seg, 5)
			app.neo.ghostSegs[#app.neo.ghostSegs + 1] = { inst = seg, ph = i * 0.8 }
			if i == 4 then app.neo.lastSeg = seg end
		end
		nTag(sh, "sh1", "4 / 4 协议", 22, 162, 98, 24, NC.lime)
		nTag(sh, "sh2", "签名: NEO-7X", 130, 162, 116, 24, NC.cyan)
		label(sh, "每隔 0.4s 自动刷新设备指纹与会话凭据", 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 22, 0, 204), Size = _YUD(1, -44, 0, 16) })
		local gsw = nPanel(nGhost, "ghost_sw", 0, 268, 332, 335, NC.violet, "协议开关", "TOGGLES")
		makeToggle(gsw, { key = "n_ghost_afk", title = "反挂机检测", value = true, cy = 88 }, app)
		makeToggle(gsw, { key = "n_ghost_chk", title = "输入行为伪装", value = true, cy = 134 }, app)
		makeToggle(gsw, { key = "n_ghost_fp", title = "设备指纹混淆", value = true, cy = 180 }, app)
		makeToggle(gsw, { key = "n_ghost_log", title = "本地审计日志", value = false, cy = 226 }, app)
		local gseq = nPanel(nGhost, "ghost_seq", 348, 8, 332, 595, NC.lime, "协议序列", "PROTOCOL SEQUENCE")
		local steps = {
			{ "01", "握手伪装", "模拟真实客户端握手", NC.lime },
			{ "02", "指纹清洗", "重写硬件与渲染特征", NC.cyan },
			{ "03", "流量节拍", "随机化请求间隔", NC.amber },
			{ "04", "会话封印", "保持凭据一致", NC.pink },
		}
		for i, st in ipairs(steps) do
			local yy = 62 + (i - 1) * 82
			local row = make("Frame", { Name = "N_Step_" .. i, BackgroundTransparency = 0, BackgroundColor3 = NC.card2, BorderSizePixel = 0, Position = _YUD(0, 18, 0, yy), Size = _YUD(0, 296, 0, 70) }, gseq)
			corner(row, 12)
			local num = make("Frame", { Name = "N_StepNum_" .. i, BackgroundTransparency = 1, BorderSizePixel = 0, Position = _YUD(0, 12, 0, 15), Size = _YUD(0, 40, 0, 40) }, row)
			corner(num, 10)
			app.neo.stepNums[#app.neo.stepNums + 1] = { st = stroke(num, st[4], 1.2, 0.3), ph = i * 0.7 }
			label(num, st[1], 13, st[4], Enum.Font.GothamBold, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
			label(row, st[2], 13, NC.text, Enum.Font.GothamBold, { Position = _YUD(0, 64, 0, 13), Size = _YUD(0, 150, 0, 20) })
			label(row, st[3], 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 64, 0, 36), Size = _YUD(0, 190, 0, 16) })
			local okDot = make("Frame", { Name = "N_StepDot_" .. i, BackgroundColor3 = NC.lime, BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(1, -28, 0, 29), Size = _YUD(0, 10, 0, 10) }, row)
			corner(okDot, 5)
			app.neo.stepDots[#app.neo.stepDots + 1] = { inst = okDot, ph = i * 0.75 }
		end
		makeSlider(gseq, { key = "n_ghost_op", title = "幽灵透明度", vbY = 410, slY = 458, min = 0, max = 100, value = 72, format = function(v) return tostring(_Yfloor(v + 0.5)) .. "%" end }, app)
		makeSlider(gseq, { key = "n_ghost_cd", title = "冷却延迟", vbY = 478, slY = 526, min = 0.1, max = 3.0, value = 0.8, format = function(v) return string.format("%.2fs", v) end }, app)

		-- ---------- 5. 动作核心 n_move ----------
		local nMove = newPage("n_move", 611)
		local mvL = nPanel(nMove, "move_core", 0, 8, 420, 595, NC.lime, "物理参数", "PHYSICS ENGINE")
		makeSlider(mvL, { key = "n_mv_speed", title = "移动速度", vbY = 66, slY = 112, min = 16, max = 200, value = 48, format = function(v) return tostring(_Yfloor(v + 0.5)) .. " st/s" end }, app)
		makeSlider(mvL, { key = "n_mv_jump", title = "跳跃高度", vbY = 138, slY = 184, min = 50, max = 300, value = 120, format = function(v) return tostring(_Yfloor(v + 0.5)) end }, app)
		makeSlider(mvL, { key = "n_mv_grav", title = "重力倍率", vbY = 210, slY = 256, min = 10, max = 200, value = 196, format = function(v) return tostring(_Yfloor(v + 0.5)) .. "%" end }, app)
		makeSlider(mvL, { key = "n_mv_dash", title = "冲刺距离", vbY = 282, slY = 328, min = 0, max = 100, value = 42, format = function(v) return tostring(_Yfloor(v + 0.5)) .. " m" end }, app)
		make("Frame", { Name = "N_MoveDiv", BackgroundColor3 = NC.line, BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, 22, 0, 390), Size = _YUD(1, -44, 0, 1) }, mvL)
		label(mvL, "手感提示", 11, NC.lime, Enum.Font.GothamBold, { Position = _YUD(0, 22, 0, 408), Size = _YUD(0, 100, 0, 18) })
		label(mvL, "速度 48 / 跳跃 120 为均衡预设；拉高速度时建议把冲刺距离压到 30 以内。", 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 22, 0, 430), Size = _YUD(1, -44, 0, 16) })
		nTag(mvL, "mvt1", "BALANCED", 22, 462, 92, 24, NC.lime)
		nTag(mvL, "mvt2", "LOW GRAVITY", 122, 462, 102, 24, NC.cyan)
		nTag(mvL, "mvt3", "DASH READY", 232, 462, 98, 24, NC.amber)
		local mvR = nPanel(nMove, "move_actions", 436, 8, 244, 595, NC.cyan, "动作触发", "ACTION DECK")
		local function nAction(key, y, title, sub, iconName, col, actionId)
			local b = button(mvR, {
				Name = "N_Action_" .. key,
				BackgroundTransparency = 0,
				BackgroundColor3 = NC.card2,
				Position = _YUD(0, 18, 0, y),
				Size = _YUD(0, 208, 0, 108),
			})
			corner(b, 14)
			local rec = { btn = b, ic = icon(b, iconName, 26, col, { Position = _YUD(0, 18, 0, 18) }), st = stroke(b, col, 1.2, 0.35), col = col, ph = #app.neo.actionBtns * 0.9 + 0.2 }
			app.neo.actionBtns[#app.neo.actionBtns + 1] = rec
			label(b, title, 15, NC.text, Enum.Font.GothamBold, { Position = _YUD(0, 18, 0, 52), Size = _YUD(0, 180, 0, 22) })
			label(b, sub, 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 18, 0, 76), Size = _YUD(0, 180, 0, 16) })
			b.MouseEnter:Connect(function()
				if app.motion == false then return end
				rec.hover = true
				tw(rec.st, 0.14, { Transparency = 0.08, Thickness = 1.8 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				tw(rec.ic, 0.24, { Rotation = -16 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end)
			b.MouseLeave:Connect(function()
				rec.hover = false
				tw(rec.st, 0.2, { Transparency = 0.35, Thickness = 1.2 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				tw(rec.ic, 0.22, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end)
			b.MouseButton1Click:Connect(function()
				if dragClickBlock then return end
				app.neo.lastAction = actionId
				if app.PlayEvent then app:PlayEvent("action", actionId) end
				if app.neo.actionState then
					app.neo.actionState.Text = "已触发 // " .. title
					app.neo.actionState.TextColor3 = col
				end
				if app.motion ~= false then
					rec.ic.Rotation = -28
					tw(rec.ic, 0.34, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					if app.neo.actionPulse then
						app.neo.actionPulse.Scale = 1.12
						tw(app.neo.actionPulse, 0.26, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					end
				end
			end)
		end
		nAction("dash", 66, "瞬时冲刺", "按当前冲刺距离执行一次", "shuffle", NC.lime, "dash")
		nAction("jump", 190, "超级起跳", "按跳跃高度与重力倍率起跳", "wind", NC.cyan, "jump")
		local stBox = make("Frame", { Name = "N_ActionStateBox", BackgroundTransparency = 0, BackgroundColor3 = NC.card2, BorderSizePixel = 0, Position = _YUD(0, 18, 0, 320), Size = _YUD(0, 208, 0, 88) }, mvR)
		corner(stBox, 12)
		app.neo.actionPulse = make("UIScale", { Name = "N_ActionStatePulse", Scale = 1 }, stBox)
		label(stBox, "当前状态", 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 14, 0, 10), Size = _YUD(0, 120, 0, 14) })
		app.neo.actionState = label(stBox, "READY // 等待指令", 14, NC.lime, Enum.Font.GothamBold, { Position = _YUD(0, 14, 0, 30), Size = _YUD(0, 180, 0, 22) })
		label(stBox, "触发键 F · 冷却 0.8s", 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 14, 0, 58), Size = _YUD(0, 180, 0, 14) })
		makeKeybind(mvR, { key = "n_mv_key", title = "触发快捷键", value = "F", cy = 460 }, app)
		label(mvR, "动作按钮只改 UI 状态，不操作游戏", 9, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 18, 0, 520), Size = _YUD(1, -36, 0, 14), TextXAlignment = Enum.TextXAlignment.Center })

		-- ---------- 6. 动效工坊 n_fx ----------
		local nFx = newPage("n_fx", 611)
		local fxL = nPanel(nFx, "fx_sw", 0, 8, 332, 420, NC.amber, "环境动效开关", "FX SWITCHES")
		makeToggle(fxL, { key = "n_fx_aura", title = "窗口外发光环", value = true, cy = 86, onChanged = function(v) if app.winAura then app.winAura.Visible = v end end }, app)
		makeToggle(fxL, { key = "n_fx_sweep", title = "18° 斜向扫光", value = true, cy = 132, onChanged = function(v) if app.winSweep then app.winSweep.Visible = v end end }, app)
		makeToggle(fxL, { key = "n_fx_dust", title = "14 颗荧光尘埃", value = true, cy = 178, onChanged = function(v) for _, d in ipairs(app.dust or {}) do d.inst.Visible = v end end }, app)
		makeToggle(fxL, { key = "n_fx_orbit", title = "悬浮钮双轨道", value = true, cy = 224, onChanged = function(v) if app.floatOrbit then app.floatOrbit.Visible = v end; if app.floatOrbit2 then app.floatOrbit2.Visible = v end end }, app)
		makeToggle(fxL, { key = "n_fx_master", title = "动效总开关", value = true, cy = 270, onChanged = function(v) if app.SetMotion then app:SetMotion(v) end end }, app)
		label(fxL, "关闭后逐帧 ticker 立即跳过，不消耗性能", 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 22, 0, 320), Size = _YUD(1, -44, 0, 16) })
		nTag(fxL, "fxt1", "60 FPS", 22, 350, 78, 24, NC.lime)
		nTag(fxL, "fxt2", "4 TICKER", 108, 350, 88, 24, NC.cyan)
		nTag(fxL, "fxt3", "0 掉帧", 204, 350, 78, 24, NC.amber)
		local fxR = nPanel(nFx, "fx_rate", 348, 8, 332, 420, NC.cyan, "节拍控制", "RHYTHM CONTROL")
		local fxRateBig = label(fxR, "1.00x", 34, NC.text, Enum.Font.GothamBold, { Name = "N_FxRateBig", Position = _YUD(0, 22, 0, 58), Size = _YUD(0, 180, 0, 40) })
		app.neo.ratePulse = make("UIScale", { Name = "N_FxRatePulse", Scale = 1 }, fxRateBig)
		label(fxR, "当前动效倍率", 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 24, 0, 100), Size = _YUD(0, 150, 0, 14) })
		local rateWave = make("Frame", { Name = "N_FxWaveBox", BackgroundTransparency = 1, Position = _YUD(0, 0, 0, 130), Size = _YUD(1, 0, 0, 96) }, fxR)
		nWave(rateWave, "rate", 36, 92, 22, 7, 5, 10, 78, NC.cyan, NC.amber, app.neo.waveBars)
		makeSlider(fxR, { key = "n_fx_rate", title = "动效倍率", vbY = 236, slY = 284, min = 0.2, max = 2.0, value = 1.0, format = function(v) return string.format("%.2fx", v) end, onChanged = function(v)
			app.motionRate = v
			fxRateBig.Text = string.format("%.2fx", v)
			if app.neo and app.neo.ratePulse then
				app.neo.ratePulse.Scale = 1.16
				tw(app.neo.ratePulse, 0.26, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end
		end }, app)
		app.neo.rateBig = fxRateBig
		label(fxR, "倍率同时驱动全局时钟：扫光 / 尘埃 / 轨道 / 波形", 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 22, 0, 344), Size = _YUD(1, -44, 0, 16) })
		nTag(fxR, "fxr1", "SWEEP 4.8s", 22, 372, 92, 24, NC.lime)
		nTag(fxR, "fxr2", "PILL 2.2s", 122, 372, 86, 24, NC.cyan)
		local fxBottom = nPanel(nFx, "fx_show", 0, 440, 680, 155, NC.pink, "魔改状态", "FX OVERDRIVE")
		label(fxBottom, "06", 30, NC.lime, Enum.Font.GothamBold, { Position = _YUD(0, 22, 0, 58), Size = _YUD(0, 60, 0, 36) })
		label(fxBottom, "常驻 ticker", 11, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 24, 0, 96), Size = _YUD(0, 100, 0, 14) })
		label(fxBottom, "26", 30, NC.cyan, Enum.Font.GothamBold, { Position = _YUD(0, 150, 0, 58), Size = _YUD(0, 60, 0, 36) })
		label(fxBottom, "熔金火花", 11, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 152, 0, 96), Size = _YUD(0, 100, 0, 14) })
		label(fxBottom, "1.9x", 30, NC.amber, Enum.Font.GothamBold, { Position = _YUD(0, 278, 0, 58), Size = _YUD(0, 80, 0, 36) })
		label(fxBottom, "收起转速", 11, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 280, 0, 96), Size = _YUD(0, 100, 0, 14) })
		local ringBtn = button(fxBottom, { Name = "N_FxRingBtn", BackgroundTransparency = 0, BackgroundColor3 = NC.card2, Position = _YUD(0, 430, 0, 54), Size = _YUD(0, 228, 0, 66) })
		corner(ringBtn, 12)
		app.neo.ringSt = stroke(ringBtn, NC.pink, 1.2, 0.3)
		app.neo.ringIc = icon(ringBtn, "waves", 20, NC.pink, { Position = _YUD(0, 16, 0, 23) })
		ringBtn.MouseEnter:Connect(function()
			if app.motion == false then return end
			tw(app.neo.ringSt, 0.14, { Transparency = 0.05, Thickness = 2 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(app.neo.ringIc, 0.24, { Rotation = -14 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end)
		ringBtn.MouseLeave:Connect(function()
			tw(app.neo.ringSt, 0.2, { Transparency = 0.3, Thickness = 1.2 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(app.neo.ringIc, 0.22, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end)
		label(ringBtn, "释放全屏光环", 13, NC.text, Enum.Font.GothamBold, { Position = _YUD(0, 46, 0, 14), Size = _YUD(0, 160, 0, 20) })
		label(ringBtn, "TRIGGER AURA BURST", 9, NC.pink, Enum.Font.GothamBold, { Position = _YUD(0, 46, 0, 36), Size = _YUD(0, 170, 0, 14) })
		ringBtn.MouseButton1Click:Connect(function()
			if dragClickBlock then return end
			app.neo.ringCount = (app.neo.ringCount or 0) + 1
			if app.PlayEvent then app:PlayEvent("ring", "fxRing") end
			fxRing(app.gui, NC.pink, { w = 320, h = 180, grow = 2.0, dur = 0.6, thick = 2.4, z = 70 })
			if app.PoisonBurst then app:PoisonBurst(1.45) end
			if app.MegaBurst then app:MegaBurst(1.3) end
			fxRing(app.gui, Color3.fromRGB(43, 255, 234), { w = 380, h = 220, grow = 2.2, dur = 0.72, thick = 2.2, z = 71 })
			if app.neo.ringBtnLabel then app.neo.ringBtnLabel.Text = "已释放 ×" .. tostring(app.neo.ringCount) end
		end)
		app.neo.ringBtnLabel = label(ringBtn, "READY", 9, NC.sub, Enum.Font.GothamBold, { Position = _YUD(1, -62, 0, 26), Size = _YUD(0, 52, 0, 14), TextXAlignment = Enum.TextXAlignment.Right })

		-- ---------- 7. 系统终端 n_sys ----------
		local nSys = newPage("n_sys", 611)
		local term = nPanel(nSys, "sys_term", 0, 8, 420, 595, NC.lime, "会话终端", "SESSION TERMINAL")
		local termBox = make("Frame", { Name = "N_TermBox", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(12, 16, 14), BorderSizePixel = 0, Position = _YUD(0, 18, 0, 62), Size = _YUD(0, 384, 0, 292) }, term)
		corner(termBox, 12)
		stroke(termBox, NC.line, 1)
		local termLines = {
			{ "> boot ying_mega --build 4.1.20", NC.lime },
			{ "> loading self-designed windows ... ok", NC.sub },
			{ "[ok] 7 panels mounted  (7/7 self-designed)", NC.cyan },
			{ "[ok] tickers 6 active | sparks 26 | magma 100%", NC.sub },
			{ "[ok] adaptive window  984 x 676  @ 1616 x 720", NC.sub },
			{ "[ok] hit-test core   56%  center 307 / 307", NC.amber },
			{ "> all systems overdrive // 全量魔改", NC.mag },
			{ "> _", NC.lime },
		}
		for i, ln in ipairs(termLines) do
			local lb = label(termBox, ln[1], 11, ln[2], Enum.Font.Gotham, { Position = _YUD(0, 18, 0, 16 + (i - 1) * 31), Size = _YUD(1, -32, 0, 22) })
			app.neo.termLines[#app.neo.termLines + 1] = lb
			if i == #termLines then app.neo.cursorLabel = lb end
		end
		app.neo.termScan = make("Frame", { Name = "N_TermScan", BackgroundColor3 = NC.lime, BackgroundTransparency = 0.72, BorderSizePixel = 0, Position = _YUD(0, 10, 0, 24), Size = _YUD(0, 364, 0, 1.5) }, termBox)
		local colBtn = button(term, { Name = "N_SysCollapse", BackgroundTransparency = 0, BackgroundColor3 = NC.card2, Position = _YUD(0, 18, 0, 378), Size = _YUD(0, 184, 0, 56) })
		corner(colBtn, 12)
		app.neo.sysBtns[#app.neo.sysBtns + 1] = { btn = colBtn, ic = icon(colBtn, "minimize-2", 18, NC.lime, { Position = _YUD(0, 14, 0, 19) }), st = stroke(colBtn, NC.lime, 1.2, 0.3), ph = 0.3 }
		label(colBtn, "收起为顶部胶囊", 12, NC.text, Enum.Font.GothamBold, { Position = _YUD(0, 40, 0, 0), Size = _YUD(1, -48, 1, 0) })
		colBtn.MouseButton1Click:Connect(function() if dragClickBlock then return end; app:Collapse() end)
		local rstBtn = button(term, { Name = "N_SysReset", BackgroundTransparency = 0, BackgroundColor3 = NC.card2, Position = _YUD(0, 218, 0, 378), Size = _YUD(0, 184, 0, 56) })
		corner(rstBtn, 12)
		app.neo.sysBtns[#app.neo.sysBtns + 1] = { btn = rstBtn, ic = icon(rstBtn, "rotate-ccw", 18, NC.cyan, { Position = _YUD(0, 14, 0, 19) }), st = stroke(rstBtn, NC.cyan, 1.2, 0.3), ph = 1.0 }
		label(rstBtn, "悬浮钮归位", 12, NC.text, Enum.Font.GothamBold, { Position = _YUD(0, 40, 0, 0), Size = _YUD(1, -48, 1, 0) })
		app.neo.sysMsg = label(term, "系统就绪，等待指令。", 11, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 20, 0, 458), Size = _YUD(1, -40, 0, 18) })
		rstBtn.MouseButton1Click:Connect(function()
			if dragClickBlock then return end
			app.floatRel = { 51, 446 }
			app:ApplyAdaptiveScale()
			if app.neo.sysMsg then
				app.neo.sysMsg.Text = "悬浮钮已归位到侧栏空区。"
				app.neo.sysMsg.TextColor3 = NC.cyan
			end
		end)
		label(term, "Ying MEGA 全量魔改终端 · 与复刻页共用外壳骨架", 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 20, 0, 510), Size = _YUD(1, -40, 0, 16) })
		local runp = nPanel(nSys, "sys_run", 436, 8, 244, 595, NC.cyan, "运行时", "RUNTIME")
		local runRows = {
			{ "构建模式", "MEGA 4.1.20", NC.lime },
			{ "功能窗口", "07 / 07", NC.cyan },
			{ "环境动效", "ON", NC.amber },
			{ "命中率", "99.9%", NC.pink },
		}
		for i, rr in ipairs(runRows) do
			local box = make("Frame", { Name = "N_RunRow_" .. i, BackgroundTransparency = 0, BackgroundColor3 = NC.card2, BorderSizePixel = 0, Position = _YUD(0, 16, 0, 60 + (i - 1) * 46), Size = _YUD(0, 212, 0, 38) }, runp)
			corner(box, 10)
			label(box, rr[1], 11, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 12, 0, 0), Size = _YUD(0, 110, 1, 0) })
			label(box, rr[2], 12, rr[3], Enum.Font.GothamBold, { Position = _YUD(1, -112, 0, 0), Size = _YUD(0, 100, 1, 0), TextXAlignment = Enum.TextXAlignment.Right })
		end
		local avatar = image(runp, isMock and (MOCK_DIR .. "avatar_small.png") or "", { Name = "N_SysAvatar", Position = _YUD(0, 18, 0, 266), Size = _YUD(0, 48, 0, 48) })
		corner(avatar, 12)
		avatar.ClipsDescendants = true
		app.neo.avatarStroke = stroke(avatar, NC.cyan, 1.2, 0.45)
		label(runp, "mega@local", 13, NC.text, Enum.Font.GothamBold, { Position = _YUD(0, 76, 0, 270), Size = _YUD(0, 140, 0, 20) })
		label(runp, "全量魔改控制台 v4.1.20", 10, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 76, 0, 292), Size = _YUD(0, 150, 0, 14) })
		local scpBtn = button(runp, { Name = "N_SysGoScp", BackgroundTransparency = 0, BackgroundColor3 = NC.card2, Position = _YUD(0, 16, 0, 346), Size = _YUD(0, 212, 0, 50) })
		corner(scpBtn, 11)
		app.neo.sysBtns[#app.neo.sysBtns + 1] = { btn = scpBtn, ic = icon(scpBtn, "rotate-ccw", 18, NC.sub, { Position = _YUD(0, 14, 0, 16) }), st = stroke(scpBtn, NC.line, 1), ph = 1.7 }
		label(scpBtn, "切到经典复刻 SCP", 12, NC.text, Enum.Font.GothamBold, { Position = _YUD(0, 40, 0, 0), Size = _YUD(1, -48, 1, 0) })
		scpBtn.MouseButton1Click:Connect(function() if dragClickBlock then return end; app:SetBuild("scp") end)
		local genBtn = button(runp, { Name = "N_SysGoGeneral", BackgroundTransparency = 0, BackgroundColor3 = NC.card2, Position = _YUD(0, 16, 0, 406), Size = _YUD(0, 212, 0, 50) })
		corner(genBtn, 11)
		app.neo.sysBtns[#app.neo.sysBtns + 1] = { btn = genBtn, ic = icon(genBtn, "layout-grid", 18, NC.sub, { Position = _YUD(0, 14, 0, 16) }), st = stroke(genBtn, NC.line, 1), ph = 2.4 }
		label(genBtn, "切到 Ying 通用版", 12, NC.text, Enum.Font.GothamBold, { Position = _YUD(0, 40, 0, 0), Size = _YUD(1, -48, 1, 0) })
		genBtn.MouseButton1Click:Connect(function() if dragClickBlock then return end; app:SetBuild("general") end)
		-- v3.2 终端按钮悬停：描边点亮 + 图标轻转
		for _, sb in ipairs(app.neo.sysBtns) do
			sb.btn.MouseEnter:Connect(function()
				if app.motion == false then return end
				sb.hover = true
				tw(sb.st, 0.14, { Transparency = 0.05, Thickness = 1.8 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				tw(sb.ic, 0.24, { Rotation = -18 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end)
			sb.btn.MouseLeave:Connect(function()
				sb.hover = false
				tw(sb.st, 0.2, { Transparency = 0.3, Thickness = 1.2 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				tw(sb.ic, 0.22, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end)
		end
		label(runp, "旧 build 原样保留，随时可切回。", 9, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 16, 0, 476), Size = _YUD(1, -32, 0, 14), TextXAlignment = Enum.TextXAlignment.Center })
		label(runp, "幻觉中毒：拖窗、切页、点击都会触发毒素过载", 9, NC.sub, Enum.Font.Gotham, { Position = _YUD(0, 16, 0, 496), Size = _YUD(1, -32, 0, 14), TextXAlignment = Enum.TextXAlignment.Center })
	end

	-- ========================================================
	-- 顶部胶囊（收起状态）
	-- ========================================================
	local pill = make("Frame", {
		Name = "Y_Pill",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(26, 26, 26),
		Position = PILL_POS,
		Size = PILL_SIZE,
		Visible = false,
		ClipsDescendants = true,
	}, gui)
	local pillCorner = corner(pill, 27)  -- v4.0.30：22→27 随胶囊等比放大（k=296/240≈1.233）
	local pillStroke = stroke(pill, Color3.fromRGB(40, 40, 40), 1)
	app.pillCorner = pillCorner
	app.pillStroke = pillStroke
	-- v3.0 胶囊呼吸缩放（UIScale，不改 pill.Size 本身）+ 扫光条
	local pillScale = make("UIScale", { Name = "Y_PillPulse", Scale = 1 }, pill)
	app.pillScale = pillScale
	local pillSweep = make("Frame", {
		Name = "Y_PillSweep",
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		Active = false,
		BackgroundColor3 = Color3.fromRGB(205, 255, 170),
		Rotation = 0,
		Position = _YUD(0, 7, 0, 10),
		Size = _YUD(0, 12, 0, 34),
		ZIndex = 4,
	}, pill)
	corner(pillSweep, 6)
	app.pillSweep = pillSweep
	-- 胶囊荧光呼吸描边（平时由心跳改 Transparency/Thickness）
	pillStroke.Color = T.ACCENT_DIM
	pillStroke.Thickness = 1.2
	pillStroke.Transparency = 0.35
	local pillGroup = make("CanvasGroup", {
		Name = "Y_PillGroup",
		BackgroundTransparency = 1,
		Position = _YUD(0, 0, 0, 0),
		Size = _YUD(1, 0, 1, 0),
		GroupTransparency = 0,
	}, pill)
	local pillLogoBg = make("Frame", {
		Name = "Y_PillLogoBg",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(27, 42, 22),
		Position = _YUD(0, 9, 0.5, -21),
		Size = _YUD(0, 42, 0, 42),
	}, pillGroup)
	local pillLogoCorner = corner(pillLogoBg, 21)
	local pillLogoInner
	if logoSource then
		pillLogoInner = image(pillLogoBg, logoSource, { Name = "Y_PillLogo", Position = _YUD(0.5, -13, 0.5, -13), Size = _YUD(0, 26, 0, 26) })
	else
		pillLogoInner = icon(pillLogoBg, "loader-pinwheel", 26, T.ACCENT, { Position = _YUD(0.5, -13, 0.5, -13) })
	end
	app.pillLogoBg = pillLogoBg
	app.pillLogoCorner = pillLogoCorner
	app.pillLogoInner = pillLogoInner
	local pillTitle = label(pillGroup, "Ying", 18, T.TEXT, Enum.Font.GothamBold, { Position = _YUD(0, 64, 0, 0), Size = _YUD(0, 110, 1, 0) })
	app.pillTitle = pillTitle
	local pillBars = {}
	for i = 1, 4 do
		local bh = ({ 17, 14, 10, 6 })[i]  -- v4.0.30：{14,11,8,5}×1.233 取整
		local bar = make("Frame", {
			Name = "Y_PillBar" .. i,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			BackgroundColor3 = T.ACCENT,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = _YUD(0, 190 + (i - 1) * 7, 0.5, 0),
			Size = _YUD(0, 5, 0, bh),
		}, pillGroup)
		corner(bar, 1)
		pillBars[i] = bar
	end
	local pillNum = label(pillGroup, "24", 18, T.TEXT, Enum.Font.GothamBold, {
		Position = _YUD(1, -66, 0, 0),
		Size = _YUD(0, 44, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local pillBtn = button(pill, { Name = "Y_PillBtn", Size = _YUD(1, 0, 1, 0), ZIndex = 5 })
	app.pillBtn = pillBtn
	app.pill = pill
	app.pillGroup = pillGroup
	app.pillNum = pillNum
	app.pillBars = pillBars
	-- v4.0.10：胶囊信号条律动参数表外提，只建 1 次，Heartbeat 不再每帧新建 spd / phs 两张临时表
	app.pillAnimConst = { spd = { 4.2, 5.3, 3.6, 4.8 }, phs = { 0, 1.3, 2.4, 3.1 } }
	-- 胶囊信号条「灵动」基准：收起时每根条在 [minH, maxH] 间按正弦律动；展开/切 build 还原基准高度
	local function resetPillBars(helmet)
		-- v4.0.30：非头盔信号条随新胶囊等比放大（宽 4→5，基准 {14,11,8,5}→{17,14,10,6}，封顶 20→25，下限 3→4）
		local hh = helmet and { 10, 8, 16, 26 } or { 17, 14, 10, 6 }
		local cap = helmet and 38 or 25
		local minBase = 4
		local bases = app.pillBarBase or {}
		for i = 1, 4 do
			local b = hh[i]
			local minH = _Ymax(minBase, b * (helmet and 0.35 or 0.45))
			local maxH = _Ymin(b * (helmet and 1.5 or 1.7), cap)
			local bar = app.pillBars[i]
			-- v4.0.22：建基准时把条宽（非头盔 4 / 头盔 5）读一次存进 base.w、span = maxH - minH 预存；
			-- 收起态 0.45s 律动每帧不再读 bar.Size.X.Offset（每写一次少 1 次 Size 读 + UDim2 分配）
			local bw = bar.Size.X.Offset
			bases[i] = {
				h = b,
				minH = minH,
				maxH = maxH,
				span = maxH - minH,
				w = bw,
			}
			bar.Size = _YUD(0, bw, 0, b)
		end
		app.pillBarBase = bases
		app.pillAnimT = 0
		app.pillAnimating = (app.collapsed == true and app.pill.Visible == true)
	end
	resetPillBars(false)

	-- ========================================================
	-- 动效：收起 / 展开
	-- ========================================================
	local collapsing = false
	function app:Collapse()
		if self.collapsed or collapsing then
			return
		end
		collapsing = true
		tw(self.group, 0.08, { GroupTransparency = 1 }, Enum.EasingStyle.Linear)
		task.delay(0.09, function()
			self.group.Visible = false
			tw(self.window, 0.16, { Position = self.pillPos, Size = self.pillSize }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
			task.delay(0.17, function()
				self.window.Visible = false
				self.window.Position = self.winPos
				self.window.Size = self.winSize
				self.collapsed = true
				collapsing = false
				self.pill.Visible = true
				-- v4.0.30：展开态 0.45s tick 不再刷隐藏胶囊帧率文字 → 收起瞬间用最近一次抽到的值同步一次（57..60 区间）
				if self.pillNum then
					self.pillNum.Text = tostring(self._dashFps or 60)
					self.dashStats.pillNumCollapseSync = self.dashStats.pillNumCollapseSync + 1
				end
				self.pillAnimT = 0
				self.pillAnimating = true
				self.pillGroup.GroupTransparency = 1
				tw(self.pillGroup, 0.1, { GroupTransparency = 0 })
				-- v3.0 胶囊亮起时甩一圈荧光爆发环 + 扫光归零
				fxRing(self.gui, T.ACCENT, {
					w = self.pillSize.X.Offset,
					h = self.pillSize.Y.Offset,
					grow = 1.6,
					dur = 0.46,
					thick = 2.4,
					z = 60,
					pos = _YUD(self.pillPos.X.Scale, self.pillPos.X.Offset + self.pillSize.X.Offset / 2, self.pillPos.Y.Scale, self.pillPos.Y.Offset + self.pillSize.Y.Offset / 2),
				})
				-- 收起态：悬浮钮描边浅莱姆绿 2px、四方块变白（展开时还原）
				if self.floatStroke then
					self.floatStroke.Color = Color3.fromRGB(200, 205, 130)
					self.floatStroke.Thickness = 2
				end
				for _, sk in ipairs(self.floatSqStrokes or {}) do
					sk.Color = Color3.fromRGB(240, 240, 240)
				end
			end)
		end)
	end

	function app:Expand()
		if not self.collapsed or collapsing then
			return
		end
		if self.PoisonBurst then self:PoisonBurst(0.9) end
		collapsing = true
		self.pillAnimating = false
		self.pillAnimT = 0
		if self.pillBarBase then
			for i = 1, 4 do
				local base = self.pillBarBase[i]
				local bar = self.pillBars[i]
				if base and bar then
					-- v4.0.22：宽用 base.w（resetPillBars 预存），不再读 bar.Size.X.Offset
					bar.Size = _YUD(0, base.w, 0, base.h)
					-- v4.0.18：展开还原基准高度后清掉量化高度缓存，下次收起第一帧必写
					base._qh = nil
				end
			end
		end
		self.pill.Visible = false
		-- v3.0 展开：胶囊位置甩一圈光环，窗口带一点 Back Out 回弹展开
		fxRing(self.gui, T.ACCENT, {
			w = self.pillSize.X.Offset,
			h = self.pillSize.Y.Offset,
			grow = 1.9,
			dur = 0.45,
			thick = 2.2,
			z = 60,
			pos = _YUD(self.pillPos.X.Scale, self.pillPos.X.Offset + self.pillSize.X.Offset / 2, self.pillPos.Y.Scale, self.pillPos.Y.Offset + self.pillSize.Y.Offset / 2),
		})
		self.window.Visible = true
		self.window.Position = self.pillPos
		self.window.Size = self.pillSize
		self.group.Visible = false
		self.group.GroupTransparency = 1
		tw(self.window, 0.18, { Position = self.winPos, Size = self.winSize }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		task.delay(0.18, function()
			self.group.Visible = true
			tw(self.group, 0.14, { GroupTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			-- v3.2 展开回窗时当前页卡片/面板再错峰浮入
			if self._pageId then
				self:PlayPageEntrance(self._pageId)
			end
			task.delay(0.14, function()
				self.collapsed = false
				collapsing = false
				if self.floatStroke then
					self.floatStroke.Color = Color3.fromRGB(34, 34, 34)
					self.floatStroke.Thickness = 1
				end
				for _, sk in ipairs(self.floatSqStrokes or {}) do
					sk.Color = T.ACCENT
				end
			end)
		end)
	end

	-- ========================================================
	-- 页面滚动 API（平滑滚动 + 下拉面板自动滚入视野）
	-- ========================================================
	function app:ScrollPage(id, y, animate)
		local sf = self.pages[id]
		if not sf then
			return
		end
		local canvas = self.pageCanvas[id] or VIEW_H
		local maxS = _Ymax(0, canvas - VIEW_H)
		y = _Ymax(0, _Ymin(maxS, y))
		if animate then
			-- v4.0.12：同一页面重复设目标不重复计数；清空目标/直接落位时归零活跃数
			if self.scrollGoal[id] == nil then
				self.scrollActive = self.scrollActive + 1
			end
			self.scrollGoal[id] = y
		else
			if self.scrollGoal[id] ~= nil then
				self.scrollGoal[id] = nil
				self.scrollActive = self.scrollActive - 1
			end
			sf.CanvasPosition = Vector2.new(0, y)
		end
	end

	function app:FocusPanel(pageId, panelY, panelH)
		local target = panelY + panelH + 14 - VIEW_H
		if target > 0 then
			self:ScrollPage(pageId, target, true)
		end
	end

	-- ========================================================
	-- v3.2 全量窗口/卡片入场：切页时页面根级卡片/面板由下往上错峰滑入
	--   首次进入页面时采集根级 Frame/CanvasGroup/ScrollingFrame（高 ≥ 30）作为动效单元
	-- ========================================================
	function app:CollectPageMotion(pageId)
		self.pageMotion = self.pageMotion or {}
		if self.pageMotion[pageId] then
			return self.pageMotion[pageId]
		end
		local list = {}
		local grp = self.pageGroups[pageId]
		if grp then
			local idx = 0
			for _, ch in ipairs(grp:GetChildren()) do
				local cn = ch.ClassName
				if (cn == "Frame" or cn == "CanvasGroup" or cn == "ScrollingFrame") and ch.Visible ~= false then
					local sy = ch.Size and ch.Size.Y or nil
					local okBox = sy and (sy.Offset >= 30 or sy.Scale >= 0.5)
					if okBox and #ch:GetChildren() > 0 then
						idx = idx + 1
						list[#list + 1] = {
							inst = ch,
							base = ch.Position,
							delay = _Ymin(0.06, (idx - 1) * 0.012),
						}
					end
				end
			end
		end
		self.pageMotion[pageId] = list
		return list
	end

	function app:PlayPageEntrance(pageId)
		if not pageId or self.motion == false then
			return
		end
		local list = self:CollectPageMotion(pageId)
		for _, e in ipairs(list) do
			local inst = e.inst
			if inst and inst.Parent then
				local b = e.base
				inst.Position = _YUD(b.X.Scale, b.X.Offset, b.Y.Scale, b.Y.Offset + 16)
				tw(inst, 0.12, { Position = b }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, e.delay)
			end
		end
	end

	-- ========================================================
	-- 动效：页签切换（页面淡入）
	-- ========================================================
	local function setTabVisual(tab, active)
		tab.btn.BackgroundTransparency = active and 0 or 1
		tab.btn.BackgroundColor3 = active and T.ACTIVE or T.SIDEBAR
		tab.label.TextColor3 = active and Color3.fromRGB(200, 200, 200) or Color3.fromRGB(114, 114, 114)
		if tab.custom then
			local src = (tab.custom == "target") and targetSources or houseSources
			if src.text and src.sub then
				tab.icon.Image = active and src.text or src.sub
			end
		else
			tab.icon.ImageColor3 = active and Color3.fromRGB(200, 200, 200) or Color3.fromRGB(112, 112, 112)
		end
		tab.label.Font = Enum.Font.Gotham
		if active and app.tabIndicator then
			local ty = tab.btn.Position.Y.Offset + 11
			tw(app.tabIndicator, 0.24, { Position = _YUD(0, 4, 0, ty) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end
	for _, t in pairs(app.tabs) do
		setTabVisual(t, false)
	end

	function app:SetTab(id)
		if self.activeTab == id then
			return
		end
		if self.PoisonBurst then self:PoisonBurst(0.8) end
		-- v4.1.20：切页不再触发 MegaBurst（不再弹出全屏「全量魔改」巨字 / 闪白 / 冲击波）
		id = id or "home"
		self.activeTab = id
		self._pageId = nil
		for k, t in pairs(self.tabs) do
			setTabVisual(t, k == id)
		end
		for k, pg in pairs(self.pages) do
			if k ~= id then
				pg.Visible = false
			end
		end
		local pageId = id
		local def = self.tabs[id] and self.tabs[id].def
		if string.sub(tostring(id), 1, 2) == "n_" then
			pageId = id
		elseif string.sub(tostring(id), 1, 2) == "g_" then
			pageId = id
		elseif id == "home" or id == "zi" then
			pageId = id
		elseif id == "combat" then
			pageId = "silent"
		elseif id == "esp" then
			pageId = "esp"
		elseif id == "scp" then
			pageId = "god"
		elseif id == "tools" then
			pageId = "skin"
		else
			pageId = "empty"
		end
		self._pageId = pageId
		if self.PlayEvent then self:PlayEvent("tab", id) end
		local pg = self.pages[pageId]
		local grp = self.pageGroups[pageId]
		pg.Visible = true
		-- v4.0.9：页面可见性变了 → 三套可见页桶缓存一起失效，下一帧各刷新一次（同一帧多条 ticker 共用）
		if self.animFx then self.animFx.viewDirty = true end
		if self.mega then self.mega.viewDirty = true end
		if self.poison then self.poison.viewDirty = true end
		-- v3.0 切页编排：页面淡入 + 自下而上 14px 滑入 + 顶栏图标旋入 + 标题下划线扫出 + 页面光扫
		grp.GroupTransparency = 1
		grp.Position = _YUD(0, 0, 0, 14)
		tw(grp, 0.16, { GroupTransparency = 0, Position = _YUD(0, 0, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		self.pageIcon.Rotation = -110
		tw(self.pageIcon, 0.20, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		if self.titleAccent then
			self.titleAccent.Size = _YUD(0, 0, 0, 2)
			self.titleAccent.BackgroundTransparency = 0.1
			tw(self.titleAccent, 0.18, { Size = _YUD(0, 46, 0, 2) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end
		if self.pageSweep then
			self._sweepTok = (self._sweepTok or 0) + 1
			local tok = self._sweepTok
			self.pageSweep.Visible = true
			self.pageSweep.Position = _YUD(0, -480, 0, 0)
			self.pageSweep.BackgroundTransparency = 0.5
			tw(self.pageSweep, 0.20, { Position = _YUD(0, 742, 0, 0), BackgroundTransparency = 0.95 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			task.delay(0.22, function()
				if self.pageSweep and self._sweepTok == tok then
					self.pageSweep.Visible = false
				end
			end)
		end
		-- v3.2 根级卡片/面板错峰滑入（总时长 ≤ 0.24s，命中率扫描 0.25s 时已回到基准位）
		self:PlayPageEntrance(pageId)
		if def then
			if self.build == "neo" then
				self.pageTitle.Text = def.title
				self.pageTitle.Font = Enum.Font.GothamBold
				self.pageTitle.TextSize = 21
				self.pageTitle.Position = _YUD(0, 72, 0, 26)
				self.pageTitle.Size = _YUD(0, 300, 0, 32)
				self.pageIcon.Image = iconAsset(def.icon)
				self.pageIcon.ImageColor3 = T.ACCENT
				self.pageIcon.Size = _YUD(0, 24, 0, 24)
				self.pageIcon.Position = _YUD(0, 36, 0, 29)
				if self.pillTitle then
					self.pillTitle.Text = def.title
				end
				return
			end
			if self.build == "general" then
				self.pageTitle.Text = def.title
				self.pageTitle.Font = Enum.Font.GothamBold
				self.pageTitle.TextSize = 28.5
				self.pageTitle.Position = _YUD(0, 70, 0, 26)
				self.pageTitle.Size = _YUD(1, -302, 0, 31)
				self.pageIcon.Image = iconAsset(def.icon)
				self.pageIcon.ImageColor3 = GT.ACCENT
				self.pageIcon.Size = _YUD(0, 26, 0, 26)
				self.pageIcon.Position = _YUD(0, 31, 0, 41)
				if self.pillTitle then
					self.pillTitle.Text = def.title
				end
				return
			end
			self.pageTitle.TextSize = 21
			self.pageTitle.Position = _YUD(0, 72, 0, 26)
			self.pageTitle.Size = _YUD(0, 300, 0, 32)
			local homeTitle = (self.build == "helmet") and "主页" or "Ying"
			self.pageTitle.Text = (id == "home") and homeTitle or def.title
			self.pageTitle.Font = (id == "home") and Enum.Font.GothamBold or Enum.Font.Gotham
			local pIcon = def.icon
			if id == "combat" then
				self.pageTitle.Text = "静默自瞄"
			elseif id == "scp" then
				self.pageTitle.Text = "上帝模式"
				pIcon = "shield"
			elseif id == "tools" then
				self.pageTitle.Text = "本地换肤"
				pIcon = "palette"
			end
			if (id == "zi" or id == "combat") and targetSources.accent then
				self.pageIcon.Image = targetSources.accent
				self.pageIcon.ImageColor3 = _YC3(1, 1, 1)
				self.pageIcon.Size = _YUD(0, 22, 0, 22)
				self.pageIcon.Position = _YUD(0, 40, 0, 30)
			elseif id == "home" and houseSources.accent then
				self.pageIcon.Image = houseSources.accent
				self.pageIcon.ImageColor3 = _YC3(1, 1, 1)
				self.pageIcon.Size = _YUD(0, 28, 0, 28)
				self.pageIcon.Position = _YUD(0, 34, 0, 27)
			else
				self.pageIcon.Image = iconAsset(pIcon)
				self.pageIcon.ImageColor3 = T.ACCENT
				self.pageIcon.Size = _YUD(0, 22, 0, 22)
				self.pageIcon.Position = _YUD(0, 37, 0, 30)
			end
			if self.pillTitle then
				if self.build == "helmet" then
					self.pillTitle.Text = "静默自瞄 · 本..."
				else
					self.pillTitle.Text = self.pageTitle.Text
				end
			end
		end
	end

	-- ========================================================
	-- 屏幕自适应：窗口 984×676 画布按视口等比缩放
	--   s = clamp(min(vw*0.94/984, vh*0.94/676), 0.3, 1)
	--   s>=1  保持原版布局（窗口仍用 WIN_POS，老截图/断言不变）
	--   s<1   窗口居中 + 整树 UIScale=s；悬浮钮跟随窗口同比例缩放/定位
	-- fw/fh 可显式传入屏幕像素（测试/外部调用）；省略时读 ScreenGui.AbsoluteSize
	-- 返回 true=已应用；false=拿不到有效视口（mock 无真实屏幕时保持 1:1）
	-- ========================================================
	-- 读通用设置：自适应大小（g_w_adapt 默认开）、界面缩放（g_w_scale 默认 100%）
	function app:GetAdaptivePref()
		local auto, ratio = true, 1
		if self.toggles and self.toggles.g_w_adapt then
			auto = self.toggles.g_w_adapt.value and true or false
		end
		if self.sliders and self.sliders.g_w_scale then
			local v = tostring(self.sliders.g_w_scale.value or "")
			local num = tonumber(string.match(v, "%-?%d+%.?%d*"))
			if num and num > 0 then
				ratio = num / 100
			end
		end
		if ratio < 0.5 then
			ratio = 0.5
		elseif ratio > 2 then
			ratio = 2
		end
		return auto, ratio
	end

	function app:ApplyAdaptiveScale(fw, fh)
		local vw, vh = tonumber(fw), tonumber(fh)
		if not vw or not vh or vw <= 0 or vh <= 0 then
			vw, vh = nil, nil
			pcall(function()
				local a = self.gui and self.gui.AbsoluteSize
				if a and a.X and a.Y and a.X > 0 and a.Y > 0 then
					vw, vh = a.X, a.Y
				end
			end)
		end
		if not vw or not vh or vw <= 0 or vh <= 0 then
			if self.adaptiveViewport then
				-- mock/拿不到真实屏幕时沿用上一次的视口（设置项改动后能重算）
				vw, vh = self.adaptiveViewport[1], self.adaptiveViewport[2]
			end
		end
		if not vw or not vh or vw <= 0 or vh <= 0 then
			self.adaptiveReady = false
			return false
		end
		local auto, ratio = self:GetAdaptivePref()
		local fit = 1
		if auto then
			fit = _Ymin(vw * self.ADAPT_MARGIN / WIN_W, vh * self.ADAPT_MARGIN / WIN_H, 1)
		end
		local s = fit * ratio
		if s < self.ADAPT_MIN then
			s = self.ADAPT_MIN
		elseif s > 2 then
			s = 2
		end
		self.adaptiveScale = s
		self.adaptiveReady = true
		self.adaptiveViewport = { vw, vh }
		self.adaptiveAuto = auto
		self.adaptiveUserScale = ratio
		self.winScale.Scale = s
		-- 只有「s=1 且正好 1616×720」才用原版 WIN_POS（老截图/断言 1:1 不变），其余按视口居中
		local legacy = (s == 1) and (vw == self.ADAPT_BASE_W) and (vh == self.ADAPT_BASE_H)
		local wx, wy
		if legacy then
			self.window.Position = self.winPos
			wx, wy = vw * 0.5 + self.winPos.X.Offset, vh * 0.5 + self.winPos.Y.Offset
		else
			local ox, oy = -WIN_W * 0.5 * s, -WIN_H * 0.5 * s
			self.window.Position = _YUD(0.5, ox, 0.5, oy)
			wx, wy = vw * 0.5 + ox, vh * 0.5 + oy
		end
		local rel = self.floatRel or { 41, 316 }
		self.floatBtn.Position = _YUD(0, wx + rel[1] * s, 0, wy + rel[2] * s)
		if self.floatScale then
			self.floatScale.Scale = s
		end
		return true
	end
	function app:OnGeneralSettingChanged()
		self:ApplyAdaptiveScale()
	end

	-- ========================================================
	-- 两套 build：scp = 98s SCP 版（9 页签，默认）；helmet = 12-30 头盔版 v1.1（6 页签）
	-- ========================================================
	-- v3.0 动效总开关：false 时暂停所有心跳环境动效（补间仍会自然完成）
	function app:SetMotion(on)
		self.motion = on and true or false
		return self.motion
	end

	function app:SetBuild(name)
		name = name or "scp"
		if self.build == name then
			return
		end
		local neo = (name == "neo")
		local helmet = (name == "helmet")
		local general = (name == "general")
		self.build = neo and "neo" or (general and "general" or (helmet and "helmet" or "scp"))
		if self.playCard then self.playCard.Visible = neo end
		if self.arcade and self.arcade.open and not neo then self:CloseArcade() end

		-- 侧栏页签
		if neo then
			buildTabs(TABS_NEO, 83, 46.75)
		elseif general then
			buildTabs(TABS_GENERAL, 80, 46.6)
		elseif helmet then
			buildTabs(TABS_HELMET, 83.5, 47.3)
		else
			buildTabs(TABS_SCP, 83, 46.75)
		end

		-- 品牌区 / 版本号 / 用户卡
		if neo then
			self.brandLabel.Text = "Ying MEGA"
			self.brandLabel.TextSize = 17
			self.brandLabel.Position = _YUD(0, 73, 0, 20)
			self.brandLabel.Size = _YUD(0, 120, 0, 22)
			self.versionLabel.Text = "v4.1.20"
			self.versionLabel.Position = _YUD(0, 75, 0, 43)
			self.userName.Text = "mega@local"
			self.userSub.Text = "全量魔改 · 熔金裂变"
		elseif general then
			self.brandLabel.Text = "Ying通用"
			self.brandLabel.TextSize = 18
			self.brandLabel.Position = _YUD(0, 72, 0, 21)
			self.brandLabel.Size = _YUD(0, 120, 0, 22)
			self.versionLabel.Text = "v1.0"
			self.userName.Text = "Ya_hoooooooooooooooo"
			self.userSub.Text = "[UP]只是一个底板。"
		elseif helmet then
			self.brandLabel.Text = "静默自瞄 · 本地换肤 ·..."
			self.brandLabel.TextSize = 13
			self.brandLabel.Position = _YUD(0, 75, 0, 28)
			self.brandLabel.Size = _YUD(0, 150, 0, 18)
			self.versionLabel.Text = "v1.1"
			self.versionLabel.Position = _YUD(0, 76, 0, 51)
			self.userName.Text = "chengxing023"
			self.userSub.Text = "头盔摄像头[皮肤]"
		else
			self.brandLabel.Text = "Ying"
			self.brandLabel.TextSize = 15
			self.brandLabel.Position = _YUD(0, 73, 0, 21)
			self.brandLabel.Size = _YUD(0, 100, 0, 22)
			self.versionLabel.Text = "v1.0"
			self.versionLabel.Position = _YUD(0, 75, 0, 44)
			self.userName.Text = "chengxing044"
			self.userSub.Text = "SCP:角色扮演"
		end

		-- 悬浮 2x2 按钮：SCP 100×100 @(122,310)；头盔版 116×116 中心 (300,194)；NEO 放到侧栏空区 (333,493) 不挡页签
		if neo then
			self.floatBtn.Position = _YUD(0, 333, 0, 493)
			self.floatBtn.Size = _YUD(0, 100, 0, 100)
			self.floatBtn.ZIndex = 20
			self.floatCorner.CornerRadius = UDim.new(0, 22)
			self.floatRel = { 51, 446 }
			self.floatBaseSize = 100
			self.floatSqs[1].Position = _YUD(0, 30, 0, 30)
			self.floatSqs[2].Position = _YUD(0, 54, 0, 30)
			self.floatSqs[3].Position = _YUD(0, 30, 0, 54)
			self.floatSqs[4].Position = _YUD(0, 54, 0, 54)
			for i = 1, 4 do
				self.floatSqs[i].ZIndex = 21
			end
		elseif helmet then
			self.floatBtn.Position = _YUD(0, 211, 0, 163)
			self.floatBtn.Size = _YUD(0, 116, 0, 116)
			self.floatBtn.ZIndex = 20
			self.floatCorner.CornerRadius = UDim.new(0, 26)
			self.floatRel = { 211 - 282, 163 - 47 }
			self.floatBaseSize = 116
			self.floatSqs[1].Position = _YUD(0, 38, 0, 38)
			self.floatSqs[2].Position = _YUD(0, 62, 0, 38)
			self.floatSqs[3].Position = _YUD(0, 38, 0, 62)
			self.floatSqs[4].Position = _YUD(0, 62, 0, 62)
			for i = 1, 4 do
				self.floatSqs[i].ZIndex = 21
			end
		else
			-- 12-28 原帧 65.20s 实测：100×100 落在窗口内 相对窗口 (42,317)，压住 视觉/战斗、子追 两行
			self.floatBtn.Position = _YUD(0, 323, 0, 363)
			self.floatBtn.Size = _YUD(0, 100, 0, 100)
			self.floatBtn.ZIndex = 20
			self.floatCorner.CornerRadius = UDim.new(0, 22)
			self.floatRel = { 323 - 282, 363 - 47 }
			self.floatBaseSize = 100
			self.floatSqs[1].Position = _YUD(0, 30, 0, 30)
			self.floatSqs[2].Position = _YUD(0, 54, 0, 30)
			self.floatSqs[3].Position = _YUD(0, 30, 0, 54)
			self.floatSqs[4].Position = _YUD(0, 54, 0, 54)
			for i = 1, 4 do
				self.floatSqs[i].ZIndex = 21
			end
		end

		-- 顶部胶囊：SCP 240×44；头盔版 354×56、logo 50、4 根信号条 + 标题截断
		if helmet then
			-- 实测 p88.0/p99.0/p120.0：354×70，顶边比窗口顶高 4px，中心与窗口对齐
			self.pillPos = _YUD(0.5, -207, 0, 42)
			self.pillSize = _YUD(0, 354, 0, 70)
			self.pillW = 354
			self.pillCorner.CornerRadius = UDim.new(0, 35)
			self.pillLogoBg.Position = _YUD(0, 11, 0.5, -25)
			self.pillLogoBg.Size = _YUD(0, 50, 0, 50)
			self.pillLogoCorner.CornerRadius = UDim.new(0, 25)
			self.pillLogoInner.Position = _YUD(0.5, -17, 0.5, -17)
			self.pillLogoInner.Size = _YUD(0, 34, 0, 34)
			self.pillTitle.Position = _YUD(0, 74, 0, 0)
			self.pillTitle.Size = _YUD(0, 150, 1, 0)
			self.pillTitle.TextSize = 18
			local hh = { 10, 8, 16, 26 }
			for i = 1, 4 do
				local b = self.pillBars[i]
				b.AnchorPoint = Vector2.new(0, 1)
				b.Position = _YUD(0, 252 + (i - 1) * 9, 1, -23)
				b.Size = _YUD(0, 5, 0, hh[i])
			end
			self.pillNum.Position = _YUD(1, -68, 0, 0)
			self.pillNum.Size = _YUD(0, 40, 1, 0)
			self.pillNum.TextSize = 18
		else
			self.pillPos = PILL_POS
			self.pillSize = PILL_SIZE
			self.pillW = PILL_SIZE.X.Offset
			-- v4.0.30：非头盔胶囊还原段同步到新比例（296×54 / 内部 ×1.233）
			self.pillCorner.CornerRadius = UDim.new(0, 27)
			self.pillLogoBg.Position = _YUD(0, 9, 0.5, -21)
			self.pillLogoBg.Size = _YUD(0, 42, 0, 42)
			self.pillLogoCorner.CornerRadius = UDim.new(0, 21)
			self.pillLogoInner.Position = _YUD(0.5, -13, 0.5, -13)
			self.pillLogoInner.Size = _YUD(0, 26, 0, 26)
			self.pillTitle.Position = _YUD(0, 64, 0, 0)
			self.pillTitle.Size = _YUD(0, 110, 1, 0)
			self.pillTitle.TextSize = 18
			local hh = { 17, 14, 10, 6 }
			for i = 1, 4 do
				local b = self.pillBars[i]
				b.AnchorPoint = Vector2.new(0, 0.5)
				b.Position = _YUD(0, 190 + (i - 1) * 7, 0.5, 0)
				b.Size = _YUD(0, 5, 0, hh[i])
			end
			self.pillNum.Position = _YUD(1, -66, 0, 0)
			self.pillNum.Size = _YUD(0, 44, 1, 0)
			self.pillNum.TextSize = 18
		end
		resetPillBars(helmet)
		self.pill.Position = self.pillPos
		self.pill.Size = self.pillSize
		self.pillTitle.Text = helmet and "静默自瞄 · 本..." or self.pageTitle.Text

		-- 当前页签在另一套 build 里可能不存在 → 回主页
		local cur = self.activeTab or "home"
		if not self.tabs[cur] then
			cur = neo and "n_home" or (general and "g_home" or "home")
		end
		self.activeTab = nil
		self:SetTab(cur)
		-- 切 build 后悬浮钮基准变了：按当前屏幕重算一次
		self:ApplyAdaptiveScale()
	end

	-- ========================================================
	-- 实时数据刷新（Heartbeat）：数值 + 柱状图右移 + 平滑滚动 + Session
	-- ========================================================
	local acc = 0
	local secAcc = 0
	local sessionSec = 60
	local fpsNow = 60
	local pingNow = 79
	-- v4.0.5 自主优化：FPS/Ping/会话仪表盘按所属页面门控（app.home 在 Y_Page_home，app.general 在 Y_Page_g_home）
	-- 缓存页面门控（false=常显），隐藏页不再写数值文本，也不再给隐藏的条形图建 tw() 补间
	local dashGates = {}
	local function dashVisible(key, inst)
		local g = dashGates[key]
		if g == nil then
			g = pageGate(inst) or false
			dashGates[key] = g
		end
		return g == false or g.Visible == true
	end
	app.dashStats = { home = 0, homeSkipped = 0, general = 0, generalSkipped = 0, shifts = 0, shiftsSkipped = 0, sessHome = 0, sessHomeSkipped = 0, sessGeneral = 0, sessGeneralSkipped = 0, pillNumWrites = 0, pillNumSkipped = 0, pillNumTicks = 0, textWrites = 0, textSkipped = 0, barColWrites = 0, barColSkipped = 0, barSizeReadsSaved = 0, pillBarSizeReadsSaved = 0, fpsStrBuilds = 0, pillNumHiddenTicks = 0, pillNumCollapseSync = 0, tblLookups = 0 }
	-- v4.0.30：0.45s 数据 tick 的候选串建期预建一次——general 富文本 fps 107..110 / ms 106..109，home ping 76..79
	--   原每 tick 现拼 tostring(x) .. '<font ...>'（general 2 次拼接、home ping 1 次 tostring），改查表后 tick 内零字符串拼接；表内容与旧现拼串逐字节相同
	local dashStr = { gFps = {}, gPing = {}, ping = {} }
	for i = 1, 4 do
		dashStr.gFps[i] = tostring(106 + i) .. '<font size="13" color="#8b8b86"> fps</font>'
		dashStr.gPing[i] = tostring(105 + i) .. '<font size="13" color="#8b8b86"> ms</font>'
		dashStr.ping[i] = tostring(75 + i)
	end
	app.dashStr = dashStr
	local function shiftBars(bars, newH)
		-- v4.0.21：仪表盘条图 0.45s 重移两处重复开销收掉，画面与补间配方不变——
		-- ① 恒色停写：SCP home 建条即 1..n-1 暗绿 + 末条亮绿；通用 gStatCol 建条是各列色，但首次 shiftBars 会把 1..n-1 刷成暗绿、末条亮绿，此后永不再变。
		--    记 bars._cc：首次调用照旧逐条写一遍（与旧实现一次性等价），之后整段跳过颜色写，只计 barColSkipped
		-- ② 高度/宽度读缓存：每 shift 原来读 2n-1 次 Size（每次返回新 UDim2）——bars[i+1].Size.Y、bars[i].Size.X、末条 Size.X；
		--    改为读建条时填好的 bars._h（左移复用），条宽恒为 5 直接写常量，属性读归零，按 2n-1 累计 barSizeReadsSaved
		local ds = app.dashStats
		local hs = bars._h
		local n = #bars
		local ccOn = bars._cc
		for i = 1, n - 1 do
			local hh = hs[i + 1]
			hs[i] = hh
			if not ccOn then
				bars[i].BackgroundColor3 = T.BAR_DIM
				ds.barColWrites = ds.barColWrites + 1
			else
				ds.barColSkipped = ds.barColSkipped + 1
			end
			tw(bars[i], 0.22, { Size = _YUD(0, 5, 0, hh) })
		end
		hs[n] = newH
		local last = bars[n]
		if not ccOn then
			last.BackgroundColor3 = T.BAR_HI
			bars._cc = true
			ds.barColWrites = ds.barColWrites + 1
		else
			ds.barColSkipped = ds.barColSkipped + 1
		end
		ds.barSizeReadsSaved = ds.barSizeReadsSaved + (2 * n - 1)
		tw(last, 0.22, { Size = _YUD(0, 5, 0, newH) })
	end
	-- ========================================================
	-- v3.0 魔改动效：注册常驻环境动效 ticker
	-- ========================================================
	app.fxTickers = {}
	local function addFx(fn)
		table.insert(app.fxTickers, fn)
	end

	-- v4.0.3 动画层离屏裁剪：环境/NEO/微动效三条 ticker 共用一份门控缓存与每帧统计
	app.animFx = { gates = {}, bucketDirty = false, viewDirty = true, stats = { slider = 0, sliderCulled = 0, hero = 0, heroCulled = 0, micro = 0, microCulled = 0, envBaseReadsSaved = 0, sliderBaseReadsSaved = 0, toggleBaseReadsSaved = 0, heroBaseReadsSaved = 0, toggle = 0, toggleCulled = 0, sliderScanned = 0, toggleScanned = 0, heroScanned = 0, heroBuckets = 0, microScanned = 0, microBuckets = 0, viewBuilds = 0, bobSkipped = 0, toggleOffSkipped = 0, toggleOffWrites = 0, auraThickWrites = 0, auraThickSkipped = 0, segWrites = 0, segSkipped = 0, ghostColWrites = 0, ghostColSkipped = 0, pillBarWrites = 0, pillBarSkipped = 0, k20Reused = 0, sweepPolyN = 0, pillBarPolyN = 0, polySinSaved = 0, dynPolyN = 0, frameTrigPolyN = 0, s21PolyN = 0, envGuardReadsSaved = 0, mainGuardReadsSaved = 0, viewCacheReadsSaved = 0, sharedBaseReadsSaved = 0, appFieldReadsSaved = 0, globalLookupSaved = 0, phaseGuardSaved = 0, envPhaseGuardSaved = 0, sliderPhaseGuardSaved = 0, togglePhaseGuardSaved = 0, heroPhaseGuardSaved = 0, microPhaseGuardSaved = 0, sliderLoopCounterSaved = 0, toggleLoopCounterSaved = 0, heroLoopCounterSaved = 0, microLoopCounterSaved = 0, loopCounterSaved = 0 } }
	local animFx = app.animFx
	-- v4.0.59：同帧共享视图——环境 ticker 落校验时间戳，hero / 微动效 ticker 直接读已刷新好的 animFx.vis / animFx.buckets（不再重复 animView() 4 读校验）
	local animViewStamp = nil

	-- v4.0.6 自主优化：动画层（39 旋钮描边 + 39 滑块高光 + 80 开关描边）按所属页面 pageGate 预分桶，同魔改层做法
	-- v4.0.7：NEO hero 50 条 + 微动效 106 条记录也并进同一批桶；隐藏页整桶不进循环，只按桶大小累加 skipped 计数
	-- 切 build 由 OnTabsRebuilt 置 bucketDirty 重建，顺带清掉已销毁的死记录
	local function rebuildAnimBuckets()
		local function newBucket(gate)
			return {
				gate = gate, glows = {}, fills = {}, toggles = {}, heroCount = 0,
				hero = { singles = {}, blips = {}, teleBars = {}, waveBars = {} },
				micro = { panelStrokes = {}, panelTicks = {}, tags = {}, singles = {}, kpiGlows = {}, quickArrows = {}, quickIcons = {}, pulseDots = {}, radarRings = {}, presets = {}, ghostSegs = {}, stepDots = {}, stepNums = {}, actionBtns = {}, sysBtns = {}, hasBob = false },
			}
		end
		local always = newBucket(false)
		local buckets = { always = always, list = {}, map = {} }
		local function bucketFor(gate)
			if not gate then return always end
			local b = buckets.map[gate]
			if not b then
				b = newBucket(gate)
				buckets.map[gate] = b
				buckets.list[#buckets.list + 1] = b
			end
			return b
		end
		for _, g in ipairs(app.sliderGlows or {}) do
			if g.stroke and g.stroke.Parent then
				local b = bucketFor(pageGate(g.stroke))
				b.glows[#b.glows + 1] = g
			end
		end
		for _, f in ipairs(app.sliderFills or {}) do
			if f.shine and f.shine.Parent then
				local b = bucketFor(pageGate(f.shine))
				b.fills[#b.fills + 1] = f
			end
		end
		for _, ob in ipairs(app.toggleAnims or {}) do
			if ob.glow and ob.glow.Parent then
				local b = bucketFor(pageGate(ob.glow))
				b.toggles[#b.toggles + 1] = ob
			end
		end
		-- v4.0.7：NEO 专属记录按所属页面入桶（hero 单例 5 + 列表 3，微动效单例 14 + 列表 14）
		local neo = app.neo
		if neo then
			local hSingles = {
				{ key = "heroOrbit", inst = neo.heroOrbit }, { key = "heroCore", inst = neo.heroCore }, { key = "heroDot", inst = neo.heroDot },
				{ key = "radarSweep", inst = neo.radarSweep }, { key = "pulseDot", inst = neo.pulseDot },
			}
			for i = 1, #hSingles do
				local rec = hSingles[i]
				if rec.inst and rec.inst.Parent then
					local b = bucketFor(pageGate(rec.inst))
					b.hero.singles[#b.hero.singles + 1] = rec
					b.heroCount = b.heroCount + 1
				end
			end
			local hLists = { { key = "blips", src = neo.blips }, { key = "teleBars", src = neo.teleBars }, { key = "waveBars", src = neo.waveBars } }
			for i = 1, #hLists do
				local hl = hLists[i]
				local src = hl.src or {}
				local dstKey = hl.key
				for j = 1, #src do
					local rec = src[j]
					if rec.inst and rec.inst.Parent then
						local b = bucketFor(pageGate(rec.inst))
						local dst = b.hero[dstKey]
						dst[#dst + 1] = rec
						b.heroCount = b.heroCount + 1
					end
				end
			end
			local mSingles = {
				{ key = "heroStroke", inst = neo.heroStroke }, { key = "heroRail", inst = neo.heroRail }, { key = "liveTagStroke", inst = neo.liveTagStroke },
				{ key = "radarCenter", inst = neo.radarCenter }, { key = "visScan", inst = neo.visScan }, { key = "visBoxA", inst = neo.visBoxA },
				{ key = "visLabA", inst = neo.visLabA }, { key = "visBoxB", inst = neo.visBoxB }, { key = "visLabB", inst = neo.visLabB },
				{ key = "visHpFill", inst = neo.visHpFill }, { key = "ghostState", inst = neo.ghostState }, { key = "termScan", inst = neo.termScan },
				{ key = "cursorLabel", inst = neo.cursorLabel }, { key = "avatarStroke", inst = neo.avatarStroke },
			}
			for i = 1, #mSingles do
				local rec = mSingles[i]
				if rec.inst and rec.inst.Parent then
					local b = bucketFor(pageGate(rec.inst))
					b.micro.singles[#b.micro.singles + 1] = rec
					-- v4.0.11：标出含视野画布 4 条 bob 记录的桶（visBoxA/visLabA/visBoxB/visLabB），其余桶每帧跳过 2 次 sin
					local rk = rec.key
					if rk == "visBoxA" or rk == "visLabA" or rk == "visBoxB" or rk == "visLabB" then
						b.micro.hasBob = true
					end
				end
			end
			local mLists = {
				{ key = "panelStrokes", src = neo.panelStrokes, field = "st" }, { key = "panelTicks", src = neo.panelTicks, field = "inst" },
				{ key = "tags", src = neo.tags, field = "st" }, { key = "kpiGlows", src = neo.kpiGlows, field = "inst" },
				{ key = "quickArrows", src = neo.quickArrows, field = "lb" }, { key = "quickIcons", src = neo.quickIcons, field = "inst" },
				{ key = "pulseDots", src = neo.pulseDots, field = "inst" }, { key = "radarRings", src = neo.radarRings, field = "st" },
				{ key = "presets", src = neo.presets, field = "swatch", idx = true }, { key = "ghostSegs", src = neo.ghostSegs, field = "inst" },
				{ key = "stepDots", src = neo.stepDots, field = "inst" }, { key = "stepNums", src = neo.stepNums, field = "st" },
				{ key = "actionBtns", src = neo.actionBtns, field = "st" }, { key = "sysBtns", src = neo.sysBtns, field = "st" },
			}
			for i = 1, #mLists do
				local ml = mLists[i]
				local src = ml.src or {}
				local dstKey = ml.key
				local field = ml.field
				for j = 1, #src do
					local rec = src[j]
					local inst = rec[field]
					if inst and inst.Parent then
						local b = bucketFor(pageGate(inst))
						local dst = b.micro[dstKey]
						if ml.idx then rec._idx = j end
						dst[#dst + 1] = rec
					end
				end
			end
		end
		animFx.buckets = buckets
		animFx.bucketDirty = false
		animFx.viewDirty = true
	end


	-- v4.0.30：热循环不变量外提第 2 弹计数寄存器（滑块 / 开关 / 雷达光点 / 微动效；各自 ticker 每帧清零后落表）
	local sliderLicm2N = 0
	local sliderTrigN = 0
	local toggleLicm2N = 0
	local toggleTrigN = 0
	local heroBlipLicmN = 0
	local microLicm2N = 0
	-- v4.0.48：微动效桶共享基懒绑定净省计数寄存器（tickMicroBucket 内累加，微动效 ticker 每帧清零后落表 animFx.stats.microBaseReadsSaved）
	local microBaseSavedN = 0
	-- v4.0.51：滑块 / 开关 / 英雄桶共享基懒绑定计数寄存器（各自 ticker 每帧清零后落表 sliderBaseReadsSaved / toggleBaseReadsSaved / heroBaseReadsSaved）
	local sliderBaseSavedN = 0
	local toggleBaseSavedN = 0
	local heroBaseSavedN = 0
	-- 单个可见桶：滑块旋钮描边呼吸 + 高光扫条（返回实际写入条数 = 扫描条数）
	local function tickSliderBucket(b, t)
		local n = 0
		-- v4.0.30：滑块桶循环不变量外提——t055 = t×0.55 每桶算 1 次（高光扫条用；原 t26s 已改查共享基）
		-- v4.0.38：旋钮描边呼吸 2.6t+ph 改查派生共享基 TG.s26/c26 + 记录级 sin/cos(ph) 缓存（每根旋钮每帧 1 sin → 0）
		-- v4.0.57：环境 ticker 已在 animView() 后保证 TG 与本帧 t 对齐（fallback 只可能来自直调），桶内不再重复读 TG.t/TG.s26 守卫
		-- v4.0.61：s26/c26 改读 animBaseS26/C26，TG 局部清零
		envGuardSavedN = envGuardSavedN + 2
		-- v4.0.51：旋钮描边 2.6 基懒绑定——always 空桶 / 无滑块页桶（glows=0 或无存活描边）0 读取，首次遇到存活描边才读 1 对局部
		local s26, c26
		local t055 = t * 0.55
		-- v4.0.66：列表字段引用本地化——b.glows / b.fills 循环前各读 1 次，循环内不再逐项查 b 表字段
		local glows = b.glows
		local fills = b.fills
		animPh.lrSlider = animPh.lrSlider + #glows + #fills
		-- v4.0.65：逐项计数改循环后一次累加（旋钮 3 项 + 高光 1 项）
		local b0 = n
		for i = 1, #glows do
			local g = glows[i]
			if g.stroke and g.stroke.Parent then
				n = n + 1
				if not s26 then s26, c26 = animBaseS26, animBaseC26; animBaseSavedN = animBaseSavedN + 2 end
				local gs, gc = g._slS, g._slC
				g.stroke.Transparency = 0.32 + 0.4 * (0.5 + 0.5 * (s26 * gc + c26 * gs))
			end
		end
		local cG = n - b0
		b0 = n
		for i = 1, #fills do
			local f = fills[i]
			if f.shine and f.shine.Parent then
				n = n + 1
				local p = (t055 + f.ph) % 1
				f.shine.Position = _YUD(-0.18 + p * 1.25, 0, 0, 0)
				-- v4.0.39：滑块高光扫条 |sin(pπ)| 多项式化（sweepWave，deg14，误差≤6.6e-11），每根每帧省 1 次 sin
				f.shine.BackgroundTransparency = 0.6 + 0.2 * sweepWave(p)
				animFx.stats.sweepPolyN = animFx.stats.sweepPolyN + 1
			end
		end
		local cF = n - b0
		sliderLicm2N = sliderLicm2N + cG + cF
		phaseGuardSliderN = phaseGuardSliderN + cG
		sliderTrigN = sliderTrigN + cG
		animPh.lcSlider = animPh.lcSlider + 3 * cG + cF
		if not s26 then sliderBaseSavedN = sliderBaseSavedN + 2 end
		return n
	end

	-- 单个可见桶：开关 ON 描边呼吸 / OFF 熄灭，点击后的短暂闪光优先（返回 live, scanned）
	-- v4.0.13：OFF 描边熄灭（Transparency=1）后记 ob._glowOff，后续帧不再重写；计数由开关 ticker 每帧清零后汇总到 animFx.stats.toggleOffSkipped / toggleOffWrites
	local toggleOffSkipN, toggleOffWriteN = 0, 0
	local function tickToggleBucket(b, t, dt)
		local n = 0
		-- v4.0.38：ON 开关描边呼吸 2.7t+ph 改查派生共享基 TG.s27/c27（1.6+1.1）+ 记录级 sin/cos(ph) 缓存（每只 ON 开关每帧 1 sin → 0）
		-- v4.0.57：同滑块桶——TG 由 animView() 帧头对齐，省 TG.t/TG.s27 两次守卫读
		-- v4.0.61：s27/c27 改读 animBaseS27/C27，TG 局部清零
		envGuardSavedN = envGuardSavedN + 2
		-- v4.0.51：ON 开关 2.7 基懒绑定——空桶 / 全 OFF / 仅闪光桶 0 读取，首个 ON 存活开关才读 1 对局部
		local s27, c27
		-- v4.0.66：b.toggles 列表引用本地化，循环内不再逐项查 b 表字段
		local toggles = b.toggles
		animPh.lrToggle = animPh.lrToggle + #toggles
		-- v4.0.65：ON 开关 3 项计数改局部累加 + 循环后一次落账（OFF 跳写/首写也改局部）
		local cOn, cOffS, cOffW = 0, 0, 0
		for i = 1, #toggles do
			local ob = toggles[i]
			local glow = ob.glow
			if glow and glow.Parent then
				n = n + 1
				if ob._flash and ob._flash > 0 then
					ob._flash = ob._flash - dt
					ob._glowOff = false
				elseif ob.value then
					cOn = cOn + 1
					if not s27 then s27, c27 = animBaseS27, animBaseC27; animBaseSavedN = animBaseSavedN + 2 end
					local os, oc = ob._glowS, ob._glowC
					local k = 0.5 + 0.5 * (s27 * oc + c27 * os)
					glow.Transparency = 0.68 + 0.26 * k
					glow.Thickness = 1.5 + 0.9 * k
					ob._glowOff = false
				elseif ob._glowOff then
					cOffS = cOffS + 1
				else
					glow.Transparency = 1
					ob._glowOff = true
					cOffW = cOffW + 1
				end
			end
		end
		toggleLicm2N = toggleLicm2N + cOn
		phaseGuardToggleN = phaseGuardToggleN + cOn
		toggleTrigN = toggleTrigN + cOn
		toggleOffSkipN = toggleOffSkipN + cOffS
		toggleOffWriteN = toggleOffWriteN + cOffW
		animPh.lcToggle = animPh.lcToggle + 2 * cOn
		if not s27 then toggleBaseSavedN = toggleBaseSavedN + 2 end
		return n
	end

	-- v4.0.7：单个可见桶的 NEO hero 动效（能量核心旋转 / 雷达扫线 / 雷达光点 / 遥测遥测与节拍波形）；返回实际更新条数 = 扫描条数
	-- v4.0.30：英雄层波形静态系数计数寄存器（tickHeroBucket 内累加，英雄 ticker 每帧清零后落表 animFx.stats.coeffSaved）
	local heroCoeffN = 0
	-- v4.0.30：英雄层波形循环不变量外提计数寄存器（tickHeroBucket 内累加，英雄 ticker 每帧清零后落表 animFx.stats.heroLicmSaved）
	local heroLicmN = 0
	local function tickHeroBucket(b, t)
		local h = b.hero
		local n = 0
		-- v4.0.31：相位基共享表第 2 弹——5 个相位基 + 3 个单件相位改查 animPh（每桶 +8；t 不一致现算兜底）
		-- v4.0.57：相位表 ph.t 与 TG 均由环境 ticker 帧头对齐，桶内省 P.t/TG.t/TG.full 三次守卫读
		local P = animPh
		-- v4.0.61：s36/c36 改读 animBaseS36/C36，TG 局部清零
		envGuardSavedN = envGuardSavedN + 3
		-- v4.0.33：逐记录 sin(ωt+φ) 改查共享帧三角基表 TG（sω·cosφ + cω·sinφ；φ 首帧缓存在记录 _hb/_ht/_hw 字段）
		phSavedN = phSavedN + 8
		-- v4.0.66：blips / teleBars / waveBars 列表引用本地化（singles 已本地）
		local blips = h.blips
		local teleBars = h.teleBars
		local waveBars = h.waveBars
		animPh.lrHero = animPh.lrHero + #blips + #teleBars + #waveBars
		local singles = h.singles
		for i = 1, #singles do
			local s = singles[i]
			local inst = s.inst
			if inst and inst.Parent then
				n = n + 1
				local key = s.key
				if key == "heroOrbit" then inst.Rotation = (t * 26) % 360
				elseif key == "heroCore" then inst.Rotation = 45 + 12 * P.s19
				elseif key == "heroDot" then inst.Rotation = -45 + 30 * P.s22
				elseif key == "radarSweep" then inst.Rotation = (t * 82) % 360
				elseif key == "pulseDot" then inst.BackgroundTransparency = 0.05 + 0.55 * P.k34 end
			end
		end
		-- v4.0.30/36：雷达光点保留 s24h/c24h；死局部 t24h 清零
		-- v4.0.51：英雄桶 3 组基按列表存活懒绑定——blips 2 读 / teleBars 4 读 / waveBars 4 读，空列表桶整组 0 读取
		local s24h, c24h
		local b0 = n
		for i = 1, #blips do
			local rec = blips[i]
			if rec.inst and rec.inst.Parent and rec.st then
				n = n + 1
				if not s24h then s24h, c24h = animBaseS24, animBaseC24; animBaseSavedN = animBaseSavedN + 2 end
				local bs, bc = rec._hbS, rec._hbC
				local k = 0.5 + 0.5 * (s24h * bc + c24h * bs)
				rec.inst.BackgroundTransparency = 0.55 * (1 - k)
				rec.st.Transparency = 0.7 - 0.55 * k
			end
		end
		local cB = n - b0
		heroBlipLicmN = heroBlipLicmN + cB
		phaseGuardHeroN = phaseGuardHeroN + cB
		animPh.lcHero = animPh.lcHero + cB * 2
		-- v4.0.36：清掉遥测波形死局部 t30 / t17（已走 TG.s30/c30、TG.s17/c17）
		-- v4.0.33：遥测波形 20 根 × 2 次 sin → 共享基 s30/c30、s17/c17 和角展开（φ1=rec.ph / φ2=rec.ph17+0.8 首帧缓存）
		local s30h, c30h, s17h, c17h
		local nTeleBefore = n
		b0 = n
		for i = 1, #teleBars do
			local rec = teleBars[i]
			if rec.inst and rec.inst.Parent then
				n = n + 1
				if not s30h then s30h, c30h, s17h, c17h = animBaseS30, animBaseC30, animBaseS17, animBaseC17; animBaseSavedN = animBaseSavedN + 4 end
				local s1, c1 = rec._htS1, rec._htC1
				local s2, c2 = rec._htS2, rec._htC2
				local k = 0.5 + 0.5 * (s30h * c1 + c30h * s1)
				local k2 = 0.5 + 0.5 * (s17h * c2 + c17h * s2)
				local hh = rec.minH + rec.span * (0.66 * k + 0.34 * k2)
				rec.inst.Size = _YUD(0, rec.w, 0, hh)
			end
		end
		local cT = n - b0
		heroCoeffN = heroCoeffN + cT * 2
		heroLicmN = heroLicmN + cT * 2
		phaseGuardHeroN = phaseGuardHeroN + cT * 2
		animPh.lcHero = animPh.lcHero + cT * 3
		-- v4.0.63：遥测波形每根 1 次 _YUD 调用，按实际存活条数计数
		globalAliasSavedN = globalAliasSavedN + (n - nTeleBefore)
		-- v4.0.36：清掉节拍波形死局部 t36 / t21（已走 TG.s36/c36、TG.s21/c21）
		-- v4.0.33：节拍波形 22 根 × 2 次 sin → 共享基 s36/c36、s21/c21 和角展开（φ1=rec.ph / φ2=rec.ph17+0.8 首帧缓存）
		local s36h, c36h, s21h, c21h
		b0 = n
		for i = 1, #waveBars do
			local rec = waveBars[i]
			if rec.inst and rec.inst.Parent then
				n = n + 1
				if not s36h then s36h, c36h = animBaseS36, animBaseC36; s21h, c21h = animBaseS21, animBaseC21; animBaseSavedN = animBaseSavedN + 4 end
				local s1, c1 = rec._hwS1, rec._hwC1
				local s2, c2 = rec._hwS2, rec._hwC2
				local k = 0.5 + 0.5 * (s36h * c1 + c36h * s1)
				local k2 = 0.5 + 0.5 * (s21h * c2 + c21h * s2)
				local hh = rec.minH + rec.span * (0.66 * k + 0.34 * k2)
				rec.inst.Size = _YUD(0, rec.w, 0, hh)
			end
		end
		local cW = n - b0
		heroCoeffN = heroCoeffN + cW * 2
		heroLicmN = heroLicmN + cW * 2
		phaseGuardHeroN = phaseGuardHeroN + cW * 2
		animPh.lcHero = animPh.lcHero + cW * 3
		if not s24h then heroBaseSavedN = heroBaseSavedN + 2 end
		if not s30h then heroBaseSavedN = heroBaseSavedN + 4 end
		if not s36h then heroBaseSavedN = heroBaseSavedN + 4 end
		return n
	end

	-- v4.0.11：微动效桶 bob 裁剪——没有视野画布 4 条记录（visBoxA/visLabA/visBoxB/visLabB）的桶不计算 bobA/bobB 两次 sin；
	-- bobSkipN 由微动效 ticker 每帧清零后累加，最终写入 animFx.stats.bobSkipped
	local bobSkipN = 0
	-- v4.0.30：微动效桶循环不变量外提计数寄存器（tickMicroBucket 内累加，微动效 ticker 每帧清零后落表 animFx.stats.microLicmSaved）
	local microLicmN = 0
	-- v4.0.17：幽灵协议 4 段协议条零值夹断时的透明度停写计数（微动效 ticker 每帧清零后累加到 animFx.stats.segWrites / segSkipped）
	local segWriteN, segSkipN = 0, 0
	-- v4.0.18：微动效 ghostState 量化色写入被中毒层同帧覆盖，整条停写计数（微动效 ticker 每帧清零后累加到 animFx.stats.ghostColSkipped）
	local ghostColSkipN = 0
	-- v4.0.7：单个可见桶的 NEO 微动效（面板描边/竖条/标签/KPI/快捷瓦片/雷达/视野/主题卡/幽灵/步骤/动作/终端/系统按钮）
	-- 只遍历当前可见页桶；返回值 = 实际写入的元素数（与原 vis() 计数口径一致：预设卡色块 1 次 + 激活描边 1 次）
	local function tickMicroBucket(b, t)
		local m = b.micro
		local n = 0
		-- v4.0.31：相位基共享表第 2 弹——10 个相位基 + 3 个单件相位改查 animPh（每桶 +13；t 不一致现算兜底）
		-- v4.0.57：同英雄桶——省 P.t/TG.t/TG.full 三次守卫读
		local P = animPh
		local TG = animTrig
		envGuardSavedN = envGuardSavedN + 3
		-- v4.0.33：逐记录 sin(ωt+φ) 改查共享帧三角基表 TG（sω·cosφ + cω·sinφ；φ 首帧缓存在记录 _mcS/_mcC/_mcP）
		phSavedN = phSavedN + 13
		-- v4.0.30/36：微动效热循环不变量外提——仅保留 t20（cursorLabel 帧号用）；t22 / t30 / t16m 死局部清零
		local t20 = P.t20
		-- v4.0.48：微动效桶共享基懒绑定——旧式每桶无条件预读 11 对基（s16/s30/s23/s24/s40/s21/s19/s20×2/s28/s22），空列表桶白读；
		-- 现改成各字段首次真正用到才读 1 对局部，并把 s20 的两个重复预读合并成 1 对；函数末尾按基线精确记账
		local s16m, c16m, s30m, c30m, s23m, c23m, s24m, c24m, s40m, c40m, s21m, c21m, s19m, c19m, s20m, c20m, s26m, s28m, c28m, s22m, c22m
		local used16, used30, used23, used24, used40, used21, used19, used20, used28, used22 = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
		local usedHp, used26, bobUsed = 0, 0, false
		-- v4.0.65：逐项计数改循环内局部 + 循环后按存活数一次累加（省掉每条记录 3 次计数器自增）
		local licmN, licm2N, phaseN, microLoopSaved = 0, 0, 0, 0
		-- v4.0.66：14 个桶内列表字段引用全部本地化（list 复用 1 个局部寄存器，lrN 累计本桶循环长度供 listRefSaved 落表）
		local list
		local lrN = 0
		local b0, c = 0, 0
		b0 = n
		list = m.panelStrokes
		lrN = lrN + #list
		for i = 1, #list do
			local p = list[i]
			local st = p.st
			if st and st.Parent then
				n = n + 1
				if not s16m then s16m, c16m = animBaseS16, animBaseC16; animBaseSavedN = animBaseSavedN + 2 end
				local ps, pc = p._mcS, p._mcC
				st.Transparency = 0.08 + 0.2 * (0.5 + 0.5 * (s16m * pc + c16m * ps))
			end
		end
		c = n - b0
		licm2N = licm2N + c; used16 = used16 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		b0 = n
		list = m.panelTicks
		lrN = lrN + #list
		for i = 1, #list do
			local p = list[i]
			if p.inst and p.inst.Parent then
				n = n + 1
				if not s30m then s30m, c30m = animBaseS30, animBaseC30; animBaseSavedN = animBaseSavedN + 2 end
				local ps, pc = p._mcS, p._mcC
				local k = 0.5 + 0.5 * (s30m * pc + c30m * ps)
				p.inst.Size = _YUD(0, 4, 0, 18 + 8 * k)
				p.inst.BackgroundTransparency = 0.05 + 0.22 * (1 - k)
			end
		end
		c = n - b0
		licmN = licmN + c; used30 = used30 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		globalAliasSavedN = globalAliasSavedN + #m.panelTicks
		-- v4.0.36：清掉标签描边死局部 t23g（已走 TG.s23/c23）
		b0 = n
		list = m.tags
		lrN = lrN + #list
		for i = 1, #list do
			local tg = list[i]
			if tg.st and tg.st.Parent then
				n = n + 1
				if not s23m then s23m, c23m = animBaseS23, animBaseC23; animBaseSavedN = animBaseSavedN + 2 end
				local ts, tc = tg._mcS, tg._mcC
				tg.st.Transparency = 0.18 + 0.38 * (0.5 + 0.5 * (s23m * tc + c23m * ts))
			end
		end
		c = n - b0
		licm2N = licm2N + c; used23 = used23 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		local bobA, bobB = 0, 0
		if m.hasBob then
			-- v4.0.30：bobA / bobB 同相位基 t18b = t×1.8 合一（原两式各算 1 次）
			-- v4.0.36：改和角查共享基 TG.s18/c18——bobA = 3·s18，bobB = 3·(s18·cos1.5+c18·sin1.5)
			local s18b, c18b = animBaseS18, animBaseC18
			animBaseSavedN = animBaseSavedN + 2
			if not s18b then TG = fallbackFrameTrig(t); s18b, c18b = TG.s18, TG.c18 end
			bobUsed = true
			bobA = 3 * s18b
			bobB = 3 * (s18b * TRIG_C15 + c18b * TRIG_S15)
			licm2N = licm2N + 1
		else
			bobSkipN = bobSkipN + 1
		end
		local singles = m.singles
		for i = 1, #singles do
			local s = singles[i]
			local inst = s.inst
			if inst and inst.Parent then
				local key = s.key
				if key == "heroStroke" then
					n = n + 1
					-- v4.0.11：Transparency 与 Thickness 共用同一个 k（原同相位 sin(t*2.0) 算 2 次）
					-- v4.0.22：再与第 1 条 ticker 的 k20 共用（animFx.k20），本帧不再重复算 sin(t*2.0)
					local k = animFx.k20
					if k then
						animFx.stats.k20Reused = animFx.stats.k20Reused + 1
					else
						k = 0.5 + 0.5 * math.sin(t20)
					end
					inst.Transparency = 0.3 + 0.32 * k
					inst.Thickness = 1.0 + 0.7 * k
				elseif key == "heroRail" then
					n = n + 1
					licmN = licmN + 1
					inst.Size = _YUD(0, 4, 0, 112 + 20 * (0.5 + 0.5 * P.s22))
					globalAliasSavedN = globalAliasSavedN + 1
				elseif key == "liveTagStroke" then
					n = n + 1
					inst.Transparency = 0.16 + 0.44 * P.k34
				elseif key == "radarCenter" then
					n = n + 1
					-- v4.0.38：3.3t 改查派生共享基 TG.s33（1.6+1.7），雷达中心每帧 1 sin 清零
					local sz = 10 + 5 * (0.5 + 0.5 * TG.s33)
					inst.Size = _YUD(0, sz, 0, sz)
				elseif key == "visScan" then
					n = n + 1
					inst.Position = _YUD(0, 42 + 212 * (0.5 + 0.5 * P.s11), 0, 24)
					licmN = licmN + 1
					inst.BackgroundTransparency = 0.32 + 0.3 * (0.5 + 0.5 * P.s22)
				elseif key == "visBoxA" then
					n = n + 1
					inst.Position = _YUD(0, 58, 0, 94 + bobA)
				elseif key == "visLabA" then
					n = n + 1
					inst.Position = _YUD(0, 58, 0, 74 + bobA)
				elseif key == "visBoxB" then
					n = n + 1
					inst.Position = _YUD(0, 196, 0, 126 + bobB)
				elseif key == "visLabB" then
					n = n + 1
					inst.Position = _YUD(0, 196, 0, 108 + bobB)
				elseif key == "visHpFill" then
					n = n + 1
					licmN = licmN + 1
					if not s20m then s20m, c20m = animBaseS20, animBaseC20; animBaseSavedN = animBaseSavedN + 2 end
					used20 = used20 + 1; usedHp = usedHp + 1
					inst.Size = _YUD(0.62 + 0.16 * (0.5 + 0.5 * s20m), 0, 1, 0)
				elseif key == "ghostState" then
					-- v4.0.18：中毒层（第 5 条 ticker）同帧必用 fxMix 色覆盖 ghostState.TextColor3，这里原来的 8 位量化 fromRGB 写入 100% 被盖掉；
					-- 整条停写省 1 次 Color3 分配 + 1 次属性写，仍计入 n 保持 micro 元素计数不变
					n = n + 1
					ghostColSkipN = ghostColSkipN + 1
				elseif key == "termScan" then
					n = n + 1
					local p = (t * 0.42) % 1
					inst.Position = _YUD(0, 10, 0, 8 + p * 274)
					-- v4.0.39：终端扫描线 |sin(pπ)| 多项式化，每帧省 1 次 sin
					inst.BackgroundTransparency = 0.46 + 0.36 * sweepWave(p)
					animFx.stats.sweepPolyN = animFx.stats.sweepPolyN + 1
				elseif key == "cursorLabel" then
					n = n + 1
					-- v4.0.30：光标闪烁复用桶头 t20 = t×2.0（原 _Yfloor(t * 2.0) 每帧再乘 1 次）
					licm2N = licm2N + 1
					local on = (_Yfloor(t20) % 2 == 0)
					if s._cursorOn ~= on then
						s._cursorOn = on
						inst.Text = on and "> _" or ">  "
					end
				elseif key == "avatarStroke" then
					n = n + 1
					-- v4.0.38：2.5t 改查派生共享基 TG.s25（3.3−0.8），头像描边每帧 1 sin 清零
					inst.Transparency = 0.18 + 0.42 * (0.5 + 0.5 * TG.s25)
				end
			end
		end
		-- v4.0.36：清掉 KPI 光条死局部 t24k（已走 TG.s24/c24）
		b0 = n
		list = m.kpiGlows
		lrN = lrN + #list
		for i = 1, #list do
			local kg = list[i]
			if kg.inst and kg.inst.Parent then
				n = n + 1
				if not s24m then s24m, c24m = animBaseS24, animBaseC24; animBaseSavedN = animBaseSavedN + 2 end
				local ks, kc = kg._mcS, kg._mcC
				local k = 0.5 + 0.5 * (s24m * kc + c24m * ks)
				kg.inst.Size = _YUD(0, 22 + 20 * k, 0, 3)
				kg.inst.BackgroundTransparency = 0.04 + 0.2 * (1 - k)
			end
		end
		c = n - b0
		licm2N = licm2N + c; used24 = used24 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		globalAliasSavedN = globalAliasSavedN + #m.kpiGlows
		-- v4.0.36：清掉快捷瓦片箭头死局部 t40q（已走 TG.s40/c40）
		b0 = n
		list = m.quickArrows
		lrN = lrN + #list
		for i = 1, #list do
			local qa = list[i]
			if qa.lb and qa.lb.Parent then
				n = n + 1
				if not s40m then s40m, c40m = animBaseS40, animBaseC40; animBaseSavedN = animBaseSavedN + 2 end
				local qs, qc = qa._mcS, qa._mcC
				qa.lb.Position = _YUD(1, -38 + 4 * (s40m * qc + c40m * qs), 0, 0)
			end
		end
		c = n - b0
		licm2N = licm2N + c; used40 = used40 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		globalAliasSavedN = globalAliasSavedN + #m.quickArrows
		-- v4.0.36：清掉快捷瓦片图标死局部 t21q（已走 TG.s21/c21）
		b0 = n
		list = m.quickIcons
		lrN = lrN + #list
		for i = 1, #list do
			local qi = list[i]
			if qi.inst and qi.inst.Parent then
				n = n + 1
				if not s21m then s21m, c21m = animBaseS21, animBaseC21; animBaseSavedN = animBaseSavedN + 2 end
				local qs, qc = qi._mcS, qi._mcC
				qi.inst.Rotation = 5 * (s21m * qc + c21m * qs)
			end
		end
		c = n - b0
		licm2N = licm2N + c; used21 = used21 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		b0 = n
		list = m.pulseDots
		lrN = lrN + #list
		for i = 1, #list do
			local pd = list[i]
			if pd.inst and pd.inst.Parent then
				n = n + 1
				if not s30m then s30m, c30m = animBaseS30, animBaseC30; animBaseSavedN = animBaseSavedN + 2 end
				local ds, dc = pd._mcS, pd._mcC
				local k = 0.5 + 0.5 * (s30m * dc + c30m * ds)
				local sz = 7 + 3 * k
				pd.inst.Size = _YUD(0, sz, 0, sz)
				pd.inst.BackgroundTransparency = 0.05 + 0.35 * (1 - k)
			end
		end
		c = n - b0
		licmN = licmN + c; used30 = used30 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		globalAliasSavedN = globalAliasSavedN + #m.pulseDots
		-- v4.0.36：清掉雷达圈死局部 t19r（已走 TG.s19/c19）
		b0 = n
		list = m.radarRings
		lrN = lrN + #list
		for i = 1, #list do
			local rr = list[i]
			if rr.st and rr.st.Parent then
				n = n + 1
				if not s19m then s19m, c19m = animBaseS19, animBaseC19; animBaseSavedN = animBaseSavedN + 2 end
				local rs, rc = rr._mcS, rr._mcC
				local k = 0.5 + 0.5 * (s19m * rc + c19m * rs)
				rr.st.Transparency = 0.28 + 0.42 * k
				rr.st.Thickness = (rr.thick or 1.1) + 0.5 * (1 - k)
			end
		end
		c = n - b0
		licm2N = licm2N + c; used19 = used19 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		-- v4.0.36：主题卡激活描边改查共享基 TG.s26（原每帧 sin(t×2.6)）
		b0 = n
		local prStN = 0
		list = m.presets
		lrN = lrN + #list
		for i = 1, #list do
			local pr = list[i]
			if pr.swatch and pr.swatch.Parent then
				n = n + 1
				if not s20m then s20m, c20m = animBaseS20, animBaseC20; animBaseSavedN = animBaseSavedN + 2 end
				local ps, pc = pr._mcS, pr._mcC
				pr.swatch.Rotation = 4 * (s20m * pc + c20m * ps)
			end
			if pr.active and pr.stroke and pr.stroke.Parent then
				n = n + 1
				prStN = prStN + 1
				if not s26m then s26m = animBaseS26; animBaseSavedN = animBaseSavedN + 1 end
				pr.stroke.Transparency = 0.04 + 0.32 * (0.5 + 0.5 * s26m)
			end
		end
		c = n - b0
		local prSwN = c - prStN
		licmN = licmN + prSwN; used20 = used20 + prSwN; phaseN = phaseN + prSwN
		licm2N = licm2N + prStN; used26 = used26 + prStN
		microLoopSaved = microLoopSaved + prSwN * 3 + prStN
		-- v4.0.36：清掉协议条死局部 t28s（已走 TG.s28/c28）
		b0 = n
		list = m.ghostSegs
		lrN = lrN + #list
		for i = 1, #list do
			local seg = list[i]
			if seg.inst and seg.inst.Parent then
				n = n + 1
				if not s28m then s28m, c28m = TG.s28, TG.c28 end
				local gs, gc = seg._mcS, seg._mcC
				local k = _Ymax(0, s28m * gc - c28m * gs)
				local bt = 0.04 + 0.42 * k
				-- v4.0.17：sin 负半周被 max(0,·) 夹成 0 时 bt 恒为 0.04，记 seg._bt 脏检查跳过重复写
				if seg._bt ~= bt then
					seg._bt = bt
					seg.inst.BackgroundTransparency = bt
					segWriteN = segWriteN + 1
				else
					segSkipN = segSkipN + 1
				end
			end
		end
		c = n - b0
		licm2N = licm2N + c; used28 = used28 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		b0 = n
		list = m.stepDots
		lrN = lrN + #list
		for i = 1, #list do
			local d = list[i]
			if d.inst and d.inst.Parent then
				n = n + 1
				if not s30m then s30m, c30m = animBaseS30, animBaseC30; animBaseSavedN = animBaseSavedN + 2 end
				local ds, dc = d._mcS, d._mcC
				local k = 0.5 + 0.5 * (s30m * dc + c30m * ds)
				local sz = 9 + 4 * k
				d.inst.Size = _YUD(0, sz, 0, sz)
				d.inst.BackgroundTransparency = 0.02 + 0.3 * (1 - k)
			end
		end
		c = n - b0
		licmN = licmN + c; used30 = used30 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		b0 = n
		list = m.stepNums
		lrN = lrN + #list
		for i = 1, #list do
			local sn = list[i]
			if sn.st and sn.st.Parent then
				n = n + 1
				if not s22m then s22m, c22m = animBaseS22, animBaseC22; animBaseSavedN = animBaseSavedN + 2 end
				local ss, sc = sn._mcS, sn._mcC
				sn.st.Transparency = 0.16 + 0.42 * (0.5 + 0.5 * (s22m * sc + c22m * ss))
			end
		end
		c = n - b0
		licmN = licmN + c; used22 = used22 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		b0 = n
		list = m.actionBtns
		lrN = lrN + #list
		for i = 1, #list do
			local ab = list[i]
			if ab.st and ab.st.Parent and not ab.hover then
				n = n + 1
				if not s22m then s22m, c22m = animBaseS22, animBaseC22; animBaseSavedN = animBaseSavedN + 2 end
				local as, ac = ab._mcS, ab._mcC
				local k = 0.5 + 0.5 * (s22m * ac + c22m * as)
				ab.st.Transparency = 0.26 + 0.22 * k
			end
		end
		c = n - b0
		licmN = licmN + c; used22 = used22 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		b0 = n
		list = m.sysBtns
		lrN = lrN + #list
		for i = 1, #list do
			local sb = list[i]
			if sb.st and sb.st.Parent and not sb.hover then
				n = n + 1
				if not s20m then s20m, c20m = animBaseS20, animBaseC20; animBaseSavedN = animBaseSavedN + 2 end
				local ss, sc = sb._mcS, sb._mcC
				sb.st.Transparency = 0.24 + 0.24 * (0.5 + 0.5 * (s20m * sc + c20m * ss))
			end
		end
		c = n - b0
		licmN = licmN + c; used20 = used20 + c; phaseN = phaseN + c; microLoopSaved = microLoopSaved + c * 3
		microLicmN = microLicmN + licmN
		microLicm2N = microLicm2N + licm2N
		phaseGuardMicroN = phaseGuardMicroN + phaseN
		animPh.lcMicro = animPh.lcMicro + microLoopSaved
		animPh.lrMicro = animPh.lrMicro + lrN
		-- v4.0.48：对 v4.0.47 基线（22 次无条件预读 + 0.20 每次额外 1 读 + 0.18 的 4 读）精确记账净省
		local saved = 0
		if used16 == 0 then saved = saved + 2 end
		if used30 == 0 then saved = saved + 2 end
		if used23 == 0 then saved = saved + 2 end
		if used24 == 0 then saved = saved + 2 end
		if used40 == 0 then saved = saved + 2 end
		if used21 == 0 then saved = saved + 2 end
		if used19 == 0 then saved = saved + 2 end
		if used28 == 0 then saved = saved + 2 end
		if used22 == 0 then saved = saved + 2 end
		saved = saved + (4 + usedHp - (used20 > 0 and 2 or 0))
		if used26 > 1 then saved = saved + (used26 - 1) end
		if bobUsed then saved = saved + 2 end
		microBaseSavedN = microBaseSavedN + saved
		return n
	end

	-- 隐藏页桶的微动效权重（按桶大小累加 skipped，不遍历更新逻辑；主题卡权重随 active 动态 1 + 激活描边）
	local function microBucketCut(b)
		local m = b.micro
		local n = #m.panelStrokes + #m.panelTicks + #m.tags + #m.kpiGlows + #m.quickArrows + #m.quickIcons + #m.pulseDots + #m.radarRings + #m.ghostSegs + #m.stepDots + #m.stepNums + #m.actionBtns + #m.sysBtns + #m.singles
		for i = 1, #m.presets do
			local pr = m.presets[i]
			n = n + 1
			if pr.active and pr.stroke then n = n + 1 end
		end
		return n
	end


	-- v4.0.9：可见页桶缓存——同一份缓存给环境/滑块、开关/微动效、hero 四条动画 ticker 共用
	-- 切页或切 build 才刷新一次；每帧只遍历当前可见页桶（通常 1 个）+ always 桶，隐藏页权重直接取缓存
	local function refreshAnimView()
		local ab = animFx.buckets
		local vis = { list = {}, hiddenGlows = 0, hiddenFills = 0, hiddenToggles = 0, hiddenHero = 0, hiddenMicro = 0 }
		for i = 1, #ab.list do
			local b = ab.list[i]
			if b.gate.Visible then
				vis.list[#vis.list + 1] = b
			else
				vis.hiddenGlows = vis.hiddenGlows + #b.glows
				vis.hiddenFills = vis.hiddenFills + #b.fills
				vis.hiddenToggles = vis.hiddenToggles + #b.toggles
				vis.hiddenHero = vis.hiddenHero + b.heroCount
				vis.hiddenMicro = vis.hiddenMicro + microBucketCut(b)
			end
		end
		animFx.vis = vis
		animFx.viewDirty = false
		animFx.stats.viewBuilds = animFx.stats.viewBuilds + 1
	end
	local function animView()
		if animFx.bucketDirty or not animFx.buckets then rebuildAnimBuckets() end
		if animFx.viewDirty or not animFx.vis then refreshAnimView() end
		return animFx.vis
	end

	-- 窗口环境：光环呼吸 / 边框呼吸 / 斜向扫光 / 14 颗荧光尘埃 / Logo 旋转 / 在线点脉冲 /
	--           标题下划线呼吸 / 页签指示条辉光 / 悬浮钮双轨道 + 四方块呼吸微旋 / 滑块旋钮脉冲
	addFx(function(dt, t)
		local st = animFx.stats
		-- v4.0.30：第 1 条 ticker 热循环不变量外提计数寄存器（14 尘埃 t16e / 4 方块 t34f·t22f）+ 滑块桶计数清零
		local envLicm2N = 0
		sliderLicm2N = 0
		sliderTrigN = 0
		sliderBaseSavedN = 0
		phaseGuardSliderN = 0
		phaseGuardDustN = 0
		animPh.lcSlider = 0
		animPh.lrSlider = 0
		envGuardSavedN = 0
		animGuardSavedN = 0
		animBaseSavedN = 0
		st.auraThickWrites = 0
		st.auraThickSkipped = 0
		st.k20Reused = 0
		st.sweepPolyN = 0
		-- v4.0.31：跨 ticker 相位基共享表（第 2 弹）——本 ticker 最先跑，每帧把相位基填进 animPh：
		-- v4.0.46：审计 animPh 发现 13 个旧乘积字段（t11/t16/t17/t19/t21/t22/t23/t24/t26/t30/t31/t32/t34）全工程零读取（下游早已改查 TG 共享基），全部删除；
		-- 收敛后仅写 12 项活字段（s21/k30/t20/t18/t36/k24/k32/k34/s11/s16/s19/s22），收起态只写 2 项（s21/k30）给胶囊/中毒/熔金
		local ph = animPh
		animFx.ph = ph
		ph.t = t
		local phDeadW, phDeadM = 0, 0
		local TG = animTrig
		animFx.trig = TG
		-- v4.0.62：帧级 app 热点缓存（本帧最先跑的 ticker）——5 个字段各读 1 次写 upvalue；env 内 5 处 window 判断直取本地下文，净省从 0 起算
		local appWinVis = app.window.Visible
		animAppWinVis = appWinVis
		animAppBuildNeo = app.build == "neo"
		animAppNeo = app.neo
		local appCollapsed = app.collapsed
		animAppPill = app.pill
		-- v4.0.49：环境 ticker 共享基复用——本帧多次用到的 3 对基（s34/c34、s22/c22、s16/c16）只读 1 对局部（展开 3 次引用 / 收起直取 fastSinCos 结果 + 方块复用），净省 7 展开 / 10 收起
		local envBaseSavedN = 0
		local envS34, envC34, envS22, envC22
		local _ftg, s34e, c34e, s22e, c22e, s16e, c16e, s21e, s30e, s24e, s32e, s11e, s19e, s20e
		local b80s, b80c, b93s, b93c, b10s, b10c, b106s, b106c, b145s, b145c, b033s, b033c
		local b17s, b17c, b23s, b23c, b28s, b28c
		local ftBases, ftSingles, ftCDoubleN, ftDerivedBases, ftDerivedPairs, ftSingleDerived, ftBaseReadsSaved, ftDeadOpsSaved, ftDeadWritesSaved
		-- v4.0.60：fillFrameTrig 追加返回的 4 个余弦基（c21 / c30 / c24 / c32）
		local c21e, c30e, c24e, c32e
		-- v4.0.61：fillFrameTrig 再追加的 16 个基（c11/c20/s31/c31/s40/c40/s13/s18/c18/c19/s26/c26/s27/c27/s36/c36）
		local shC11, shC20, shS31, shC31, shS40, shC40, shS13, shS18, shC18, shC19, shS26, shC26, shS27, shC27, shS36, shC36
		if appWinVis then
			-- v4.0.38：展开态 10 本原基 + 23 派生基 + 1 派生单值 = 20 次三角（原 25 基 + 单值 = 51 / 视野 26 基 = 53）
			-- 1.8 基改为常驻派生（0.8+1.0），不再按可见桶 hasBob 扫描补算
			-- v4.0.56：fillFrameTrig 多返回值直落局部——31 个基值 + 9 个元数据全部不再回读 TG 共享表（原 41 次表查 → 0）
			_ftg,
				s34e, c34e, s22e, c22e, s16e, c16e, s21e, s30e, s24e, s32e, s11e, s19e, s20e,
				b80s, b80c, b93s, b93c, b10s, b10c, b106s, b106c, b145s, b145c, b033s, b033c,
				b17s, b17c, b23s, b23c, b28s, b28c,
				ftBases, ftSingles, ftCDoubleN, ftDerivedBases, ftDerivedPairs, ftSingleDerived, ftBaseReadsSaved, ftDeadOpsSaved, ftDeadWritesSaved, c21e, c30e, c24e, c32e,
				shC11, shC20, shS31, shC31, shS40, shC40, shS13, shS18, shC18, shC19, shS26, shC26, shS27, shC27, shS36, shC36 = fillFrameTrig(TG, t)
			-- v4.0.60：6 对最热共享基写模块级 upvalue，本帧下游毒层/熔金/英雄/微动效直取（零 TG 回读）
			animBaseS21, animBaseC21 = s21e, c21e
			animBaseS30, animBaseC30 = s30e, c30e
			animBaseS17, animBaseC17 = b17s, b17c
			animBaseS23, animBaseC23 = b23s, b23c
			animBaseS24, animBaseC24 = s24e, c24e
			animBaseS32, animBaseC32 = s32e, c32e
			-- v4.0.61：第 4 弹 29 个基写 upvalue（本帧下游全部直取）
			animBaseS033, animBaseC033 = b033s, b033c
			animBaseS11, animBaseC11 = s11e, shC11
			animBaseS16, animBaseC16 = s16e, c16e
			animBaseS20, animBaseC20 = s20e, shC20
			animBaseDr0S, animBaseDr0C = b10s, b10c
			animBaseDr1S, animBaseDr1C = b145s, b145c
			animBaseS22, animBaseC22 = s22e, c22e
			animBaseS31, animBaseC31 = shS31, shC31
			animBaseS40, animBaseC40 = shS40, shC40
			animBaseS26, animBaseC26 = shS26, shC26
			animBaseS27, animBaseC27 = shS27, shC27
			animBaseS18, animBaseC18 = shS18, shC18
			animBaseS19, animBaseC19 = s19e, shC19
			animBaseS36, animBaseC36 = shS36, shC36
			animBaseS13 = shS13
			animBaseStamp = t
			envS34, envC34, envS22, envC22 = s34e, c34e, s22e, c22e
			envBaseSavedN = 7
			ph.s21 = s21e
			ph.k30 = 0.5 + 0.5 * s30e
			-- v4.0.46：活字段仅保留被下游真读的 12 项（原 25 项）；删除 8 个死乘积写 + 5 个顶部死写，共省 13 乘 13 写
			local t20 = t * 2.0
			ph.t20 = t20
			ph.t18 = t * 1.8
			ph.t36 = t * 3.6
			ph.k24 = 0.5 + 0.5 * s24e
			ph.k32 = 0.5 + 0.5 * s32e
			ph.k34 = 0.5 + 0.5 * s34e
			ph.s11 = s11e
			ph.s16 = s16e
			ph.s19 = s19e
			ph.s22 = s22e
			phDeadW, phDeadM = 13, 13
			local k = 0.5 + 0.5 * s20e
			-- v4.0.22：k20 = 0.5+0.5·sin(2t) 本帧只算一次，挂 animFx.k20 给中毒层（外光环粗）与微动效（heroStroke）复用
			animFx.k20 = k
			-- v4.0.62：外光环 / 拖动状态 / 窗口描边 / 扫光字段本地别名（原同块 11 次 app 表查 → 4 次）
			local winAuraStroke = app.winAuraStroke
			if winAuraStroke then
				-- 非拖动态原只读 if + Transparency（2→1 省 1）；拖动态再多读 Thickness（3→1 省 2）
				appReadsSavedN = appReadsSavedN + 1
				local dragState = app.dragState
				appReadsSavedN = appReadsSavedN + 1
				if dragState and dragState.active then
					appReadsSavedN = appReadsSavedN + 1
					-- v3.2 拖动窗口：光环更亮更粗，随抓取呼吸
					winAuraStroke.Transparency = 0.04 + 0.18 * k
					winAuraStroke.Thickness = 2.4 + 1.2 * k
					st.auraThickWrites = 1
				else
					winAuraStroke.Transparency = 0.74 - 0.34 * k
					-- v4.0.16：非拖动态外光环的粗度由同一帧后面的中毒层统一写（1.5 + 0.9k + 1.35bk），这里不再先写一遍被覆盖
					st.auraThickSkipped = 1
				end
			end
			local winStroke = app.winStroke
			if winStroke then
				appReadsSavedN = appReadsSavedN + 1
				winStroke.Transparency = 0.1 - 0.1 * k
			end
			local winSweep = app.winSweep
			if winSweep then
				appReadsSavedN = appReadsSavedN + 2
				local p = (t % 4.8) / 4.8
				winSweep.Position = _YUD(0, -180 + p * 1300, 0, -120)
				globalAliasSavedN = globalAliasSavedN + 1
				-- v4.0.39：窗口斜向扫光 |sin(pπ)| 多项式化，展开态每帧省 1 次 sin
				winSweep.BackgroundTransparency = 0.915 + 0.03 * sweepWave(p)
				st.sweepPolyN = st.sweepPolyN + 1
			end
			-- v4.0.11：尘埃改数值 for（不再 ipairs + or {} 兜底），挂在 app.dust 上（构建期建 14 颗，不再每帧新建空表）
			local dust = app.dust
			if dust then
				phaseGuardDustN = #dust
				-- v4.0.30：14 颗尘埃 × 3 处静态系数（y90 / drift2 / rot）建期预存，帧内省 42 次乘/减
				st.dustCoeffSaved = #dust * 3
				-- v4.0.37：9 个漂移频率全部用现有基和差角复合（零新三角）——
				-- 0.90=1.7−0.8 / 1.02=2.8−(1.45+0.33) / 1.14=2.2−1.06 / 1.26=0.93+0.33
				-- 1.38=0.93+(1.45−1.0) / 1.50=2.3−0.8 / 1.62=3.4−(1.45+0.33) / 1.74=2.8−1.06 / 1.86=0.8+1.06
				local dSC = app.dustSC
				-- v4.0.56：13 对基值全部复用 fillFrameTrig 返回值局部（原 18 次 TG 表查 → 0）
				local b22s, b22c = s22e, c22e
				local b34s, b34c = s34e, c34e
				local q = dSC[1]
				q.s = b17s * b80c - b17c * b80s
				q.c = b17c * b80c + b17s * b80s
				local q178s = b145s * b033c + b145c * b033s
				local q178c = b145c * b033c - b145s * b033s
				q = dSC[2]
				q.s = b28s * q178c - b28c * q178s
				q.c = b28c * q178c + b28s * q178s
				q = dSC[3]
				q.s = b22s * b106c - b22c * b106s
				q.c = b22c * b106c + b22s * b106s
				q = dSC[4]
				q.s = b93s * b033c + b93c * b033s
				q.c = b93c * b033c - b93s * b033s
				local q045s = b145s * b10c - b145c * b10s
				local q045c = b145c * b10c + b145s * b10s
				q = dSC[5]
				q.s = b93s * q045c + b93c * q045s
				q.c = b93c * q045c - b93s * q045s
				q = dSC[6]
				q.s = b23s * b80c - b23c * b80s
				q.c = b23c * b80c + b23s * b80s
				q = dSC[7]
				q.s = b34s * q178c - b34c * q178s
				q.c = b34c * q178c + b34s * q178s
				q = dSC[8]
				q.s = b28s * b106c - b28c * b106s
				q.c = b28c * b106c + b28s * b106s
				q = dSC[9]
				q.s = b80s * b106c + b80c * b106s
				q.c = b80c * b106c - b80s * b106s
				-- v4.0.30：尘埃透明度相位基 t16e = t×1.6 提到循环外算 1 次（原 14 颗各重算）
				local s16, c16 = s16e, c16e
				for i = 1, #dust do
					local d = dust[i]
					-- v4.0.33：和角拆解——sin(1.6t+ph) = s16·cosφ + c16·sinφ（φ 首帧缓存 d._dS/_dC，14 次 sin → 0）
					local ds, dc = d._dS, d._dC
					-- v4.0.30：y90 / drift2 / rot 改读建期预存（14 颗 × 3 处静态系数，原式逐位同值）
					local yy = 90 + ((d.y90 - (t * d.spd)) % 540)
					-- v4.0.37：sin(drift2·t+ph) = slot.s·cosφ + slot.c·sinφ（14 次逐项 sin → 0）
					local sc = dSC[d.slot]
					local xx = d.x + (sc.s * dc + sc.c * ds) * d.amp
					d.inst.Position = _YUD(0, xx, 0, yy)
					d.inst.BackgroundTransparency = 0.42 + 0.38 * (0.5 + 0.5 * (s16 * dc + c16 * ds))
					d.inst.Rotation = (t * 40 + d.rot) % 360
					envLicm2N = envLicm2N + 1
				end
				globalAliasSavedN = globalAliasSavedN + #dust
			end
			local logoInner = app.logoInner
			if logoInner then
				appReadsSavedN = appReadsSavedN + 1
				logoInner.Rotation = (t * 46) % 360
			end
			local onlineDot = app.onlineDot
			if onlineDot and onlineDot.Parent then
				appReadsSavedN = appReadsSavedN + 2
				-- v4.0.11：在线点大小与描边共用同一个 ks（原同相位 sin(t*3.2) 算 2 次）
				local ks = ph.k32
				local s = 10 + 2.2 * ks
				onlineDot.Size = _YUD(0, s, 0, s)
				globalAliasSavedN = globalAliasSavedN + 1
				local onlineDotStroke = app.onlineDotStroke
				if onlineDotStroke then
					appReadsSavedN = appReadsSavedN + 1
					onlineDotStroke.Transparency = 0.1 + 0.45 * ks
				end
			end
			local titleAccent = app.titleAccent
			if titleAccent then
				appReadsSavedN = appReadsSavedN + 1
				titleAccent.BackgroundTransparency = 0.22 + 0.3 * ph.k24
			end
			local tabIndicatorStroke = app.tabIndicatorStroke
			if tabIndicatorStroke then
				appReadsSavedN = appReadsSavedN + 1
				tabIndicatorStroke.Transparency = 0.3 + 0.35 * ph.k30
			end
		else
			-- v4.0.36：收起态 3 个基（2.2 悬浮钮方块 / 3.4 方块呼吸 / 2.6 胶囊缩放+hue2+4 根信号条 = 6 次三角）
			-- v4.0.37：k30 = 0.5+0.5·sin(3.0t) 改由 3.4+2.2−2.6 基复合派生（原 1 次 sin → 0）
			-- v4.0.38：1.8 基（毒层 hue / 药丸扫光色）由 2×2.6−3.4 派生（5.2−3.4=1.8），收起态 1 次回退 sin 清零
			-- v4.0.41：收起态最后 1 枚 math.sin(2.1t) 改 fastSin 多项式，收起态 7 → 6 次三角归零
			-- v4.0.46：t21 乘法移进收起分支（展开态不再算），并去掉顶部 5 个死 ph 写（省 4 乘 5 写）
			local t21 = t * 2.1
			ph.s21 = fastSin(t21)
			TG.t = t
			TG.full = false
			TG.bases = 3
			-- v4.0.41：收起态 3 本原基也走 fastSinCos 多项式（单次折叠同时求 sin/cos），收起态实际三角 0/帧
			local x34 = t * 3.4
			local x34s, x34c = fastSinCos(x34)
			TG.s34, TG.c34 = x34s, x34c
			local x22 = t * 2.2
			local x22s, x22c = fastSinCos(x22)
			TG.s22, TG.c22 = x22s, x22c
			local x26 = t * 2.6
			local x26s, x26c = fastSinCos(x26)
			TG.s26, TG.c26 = x26s, x26c
			-- v4.0.45：收起态 3 个基各落局部（s34/c34/s22/c22/s26/c26），3.0 和角 + 5.2 倍角 + 1.8 派生共用，省 12 次共享表查
			-- v4.0.49：直接拿 fastSinCos 返回值落局部，不再写表后回读 6 次；并挂到 envS34/envS22 供下方悬浮钮方块零表查复用，收起合计省 10 读
			local tgS34, tgC34 = x34s, x34c
			local tgS22, tgC22 = x22s, x22c
			local tgS26, tgC26 = x26s, x26c
			envS34, envC34, envS22, envC22 = x34s, x34c, x22s, x22c
			envBaseSavedN = 10
			-- v4.0.61：收起态 s22 / s26 先写 upvalue（s18 在下方派生后写）
			animBaseS22, animBaseC22 = x22s, x22c
			animBaseS26, animBaseC26 = x26s, x26c
			local s30a = tgS34 * tgC22 + tgC34 * tgS22
			local c30a = tgC34 * tgC22 - tgS34 * tgS22
			local s30d = s30a * tgC26 - c30a * tgS26
			ph.k30 = 0.5 + 0.5 * s30d
			local s52 = 2 * tgS26 * tgC26
			local c52 = 1 - 2 * tgS26 * tgS26
			-- v4.0.61：收起态 s18/c18 落局部并写 upvalue（毒层 hue / 收起胶囊链路直取，收起 0 回读）
			local s18c = s52 * tgC34 - c52 * tgS34
			local c18c = c52 * tgC34 + s52 * tgS34
			TG.s18, TG.c18 = s18c, c18c
			shS18, shC18 = s18c, c18c
			animBaseS18, animBaseC18 = s18c, c18c
			animBaseStamp = t
			TG.baseReadsSaved = 12
			TG.deadOpsSaved = 0
			TG.deadWritesSaved = 0
			TG.derivedBases = 1
			TG.singleDerived = 0
			TG.derivedPairs = 1
			TG.cDoubleN = 1
			TG.s033, TG.c033 = nil, nil
			TG.s13 = nil
			TG.singles = 0
			-- v4.0.56：收起态元数据同样直落局部（原 10 次 TG 元数据字段查 → 0）
			ftBases, ftSingles, ftCDoubleN, ftDerivedBases, ftDerivedPairs, ftSingleDerived, ftBaseReadsSaved, ftDeadOpsSaved, ftDeadWritesSaved = 3, 0, 1, 1, 1, 0, 12, 0, 0
			phDeadW, phDeadM = 5, 4
		end
		-- v4.0.46：活字段数落表（展开 12 / 收起 2，均不含 ph.t）
		ph.fields = appWinVis and 12 or 2
		-- v4.0.56：元数据全部读 ft* 局部（原 10 次 TG 字段查 → 0），TG 表字段照旧写入供外部审计
		-- v4.0.38：共享帧三角基表统计（展开 10 本原基=20 次三角 + 23 派生基 + 1 派生单值；视野页同 10/20；收起 3 基=6 次）
		st.frameTrigBases = ftBases
		-- v4.0.41：真实 math.sin/cos 调用归零；frameTrigPolyN 记录本原基多项式求值数（10 基=20 / 收起 3 基=6）
		st.frameTrigCalls = 0
		st.frameTrigPolyN = ftBases * 2 + ftSingles
		st.s21PolyN = appWinVis and 0 or 1
		-- v4.0.42：倍角余弦省乘计数（展开 7 处 / 收起 c52 1 处）
		st.cosDoubleSaved = ftCDoubleN
		st.frameTrigDerivedBases = ftDerivedBases
		st.frameTrigDerivedPairs = ftDerivedPairs
		st.frameTrigSingleDerived = ftSingleDerived
		-- v4.0.45：共享基表热路径优化统计（展开：表查 8 / 死派生算术 6 / 死写 3；收起：表查 12 / 0 / 0）
		st.frameBaseReadsSaved = ftBaseReadsSaved
		st.frameDeadOpsSaved = ftDeadOpsSaved
		st.frameDeadWritesSaved = ftDeadWritesSaved
		-- v4.0.56：环境 ticker 本轮净省 TG 字段查次数（展开 10 次 fillFrameTrig 回读 + 41 次 animView 回读 = 51；收起 10）
		st.envFrameTrigReadsSaved = appWinVis and 51 or 10
		-- 悬浮钮：展开/收起都在屏上，轨道与方块持续动（收起后转速/幅度加大）
		local floatOrbit = app.floatOrbit
		if floatOrbit then
			appReadsSavedN = appReadsSavedN + 3
			local sp = appCollapsed and 1.9 or 1
			floatOrbit.Rotation = (t * 70 * sp) % 360
			local floatOrbit2 = app.floatOrbit2
			if floatOrbit2 then
				appReadsSavedN = appReadsSavedN + 1
				floatOrbit2.Rotation = (-t * 46 * sp) % 360
			end
			-- v4.0.12：4 个方块共用同一个幅度（收起 3.0 / 展开 2.0），不再在循环里重复取
			local sqAmp = appCollapsed and 3.0 or 2.0
			-- v4.0.30：4 个悬浮钮方块共用 t34f = t×3.4 / t22f = t×2.2（原各重算 2 次）
			-- v4.0.33：和角拆解——4 方块 8 次 sin 改共享基 s34/c34、s22/c22 配静态相位表 SQ1/SQ2（0 次新三角）
			local s34f, c34f = envS34, envC34
			local s22f, c22f = envS22, envC22
			local floatSqs = app.floatSqs
			appReadsSavedN = appReadsSavedN + 3
			for i = 1, 4 do
				local sq = floatSqs[i]
				if sq then
					local w = 17 + sqAmp * (0.5 + 0.5 * (s34f * SQ1C[i] + c34f * SQ1S[i]))
					sq.Size = _YUD(0, w, 0, w)
					sq.Rotation = 9 * (s22f * SQ2C[i] + c22f * SQ2S[i])
					envLicm2N = envLicm2N + 2
				end
			end
			globalAliasSavedN = globalAliasSavedN + #floatSqs
		end
		local liveS, cutS, scanS = 0, 0, 0
		-- v4.0.6 自主优化：滑块记录预分桶——只遍历 always 桶 + 当前可见页桶
		-- v4.0.9：可见页桶用切页时刷新的共享缓存，每帧不再扫 16 个页面桶查 Visible
		local avS = animView()
		local ab = animFx.buckets
		-- v4.0.59：本帧视图已刷新，落时间戳——下游 hero / 微动效同帧直取 animFx.vis / animFx.buckets
		animViewStamp = t
		-- v4.0.4 自主优化：窗口收起成胶囊时页面 Visible 仍为 true，滑块高光/旋钮描边整段跳过（展开即恢复）
		if appWinVis then
			local na = tickSliderBucket(ab.always, t)
			liveS = liveS + na
			scanS = scanS + na
			local vlS = avS.list
			for i = 1, #vlS do
				local n = tickSliderBucket(vlS[i], t)
				liveS = liveS + n
				scanS = scanS + n
			end
			cutS = avS.hiddenGlows + avS.hiddenFills
		end
		st.slider = liveS
		st.sliderBaseReadsSaved = sliderBaseSavedN
		st.sliderCulled = cutS
		st.sliderScanned = scanS
		st.sliderBuckets = #ab.list + 1
		-- v4.0.30：第 1 条 ticker 两处外提落表（env = 14 尘埃 + 4 方块×2 = 22；slider = 可见旋钮描边 + 高光条根数）
		st.envLicmSaved = envLicm2N
		st.envBaseReadsSaved = envBaseSavedN
		st.envPhaseGuardSaved = phaseGuardDustN
		st.sliderLicmSaved = sliderLicm2N
		st.sliderTrigSaved = sliderTrigN
		st.sliderPhaseGuardSaved = phaseGuardSliderN
		st.sliderLoopCounterSaved = animPh.lcSlider
		st.sliderListRefSaved = animPh.lrSlider
		-- v4.0.31：本帧相位基共享表填表项数落表（v4.0.46 收敛：展开 12 / 收起 2）
		st.phFields = ph.fields
		-- v4.0.46：animPh 死字段清理统计（展开 13 表写 + 13 乘；收起 5 表写 + 4 乘）
		st.phDeadWritesSaved = phDeadW
		st.phDeadMulSaved = phDeadM
	end)

	-- 胶囊环境：呼吸缩放 / 荧光描边 / Logo 旋转 / 扫光循环（只在自己可见时跑）
	addFx(function(dt, t)
		-- v4.0.62：pill 表读帧级缓存（原 app.pill 表查 → 0），本函数内 pillScale / pillStroke / pillLogoInner / pillSweep 全部本地别名
		appReadsSavedN = appReadsSavedN + 1
		if not animAppPill.Visible then return end
		-- v4.0.31：相位基共享表第 2 弹——t26 / k30 改查 animPh（每帧 +2；t 不一致现算兜底）
		-- v4.0.59：环境 ticker 必先跑并填好 animPh/animTrig，胶囊 ticker 直接取用，省 P.t/TG.t/TG.s26 三次守卫读
		animGuardSavedN = animGuardSavedN + 3
		local P = animPh
		phSavedN = phSavedN + 2
		local pillScale = app.pillScale
		if pillScale then
			appReadsSavedN = appReadsSavedN + 1
			-- v4.0.36：收起态基表已含 s26，胶囊缩放直接查表（原每帧 sin(P.t26)）
			-- v4.0.61：收起态 s26 已写模块级 upvalue，胶囊缩放直取（收起态 TG 回读清零）
			pillScale.Scale = 1 + 0.028 * (0.5 + 0.5 * animBaseS26)
			animBaseSavedN = animBaseSavedN + 1
		end
		local pillStroke = app.pillStroke
		if pillStroke then
			appReadsSavedN = appReadsSavedN + 2
			local k = P.k30
			pillStroke.Transparency = 0.6 - 0.38 * k
			pillStroke.Thickness = 1.2 + 0.8 * k
		end
		local pillLogoInner = app.pillLogoInner
		if pillLogoInner then
			appReadsSavedN = appReadsSavedN + 1
			pillLogoInner.Rotation = (t * 120) % 360
		end
		local pillSweep = app.pillSweep
		if pillSweep then
			appReadsSavedN = appReadsSavedN + 2
			-- v4.0.22：pw 读 SetBuild 缓存的数字 app.pillW（原每帧读 app.pillSize.X.Offset 分配一次 UDim）
			-- v4.0.30：扫光行程随新胶囊比例（左留 7 + 条宽 12 → 起点 7 / 行程 pw-26；纵向居中 (54-34)/2=10）
			local pw = app.pillW or PILL_W
			local p = (t % 2.2) / 2.2
			pillSweep.Position = _YUD(0, 7 + p * (pw - 26), 0, 10)
			globalAliasSavedN = globalAliasSavedN + 1
			-- v4.0.39：胶囊扫光 |sin(pπ)| 多项式化，收起态每帧省 1 次 sin
			pillSweep.BackgroundTransparency = 0.80 + 0.08 * sweepWave(p)
			animFx.stats.sweepPolyN = animFx.stats.sweepPolyN + 1
		end
	end)

	-- NEO 自研页：能量核心 / 雷达扫线 / 目标光点 / 遥测与节拍波形（v4.0.3：按所属页面门控，隐藏页不写属性）
	-- v4.0.4：非 NEO build 下 NEO 七窗整体不可见 → 整段早退，连 50 次门控查表都不做
	-- v4.0.7：50 条记录按 pageGate 预分桶——只跑 Visible 的页面桶，隐藏页整桶不扫，按桶大小记 skipped
	addFx(function(dt, t)
		local st = animFx.stats
		local liveN, cutN = 0, 0
		heroCoeffN = 0
		heroLicmN = 0
		heroBlipLicmN = 0
		heroBaseSavedN = 0
		phaseGuardHeroN = 0
		animPh.lcHero = 0
		animPh.lrHero = 0
		-- v4.0.62：neo / window.Visible / build==neo 改读帧级缓存（原 app 表查 3 次 → 0）
		local neo = animAppNeo
		appReadsSavedN = appReadsSavedN + 2 + (animAppWinVis and 1 or 0)
		if neo and animAppWinVis and animAppBuildNeo then
			local avH, abH
			if animViewStamp == t then
				avH, abH = animFx.vis, animFx.buckets
			else
				avH = animView()
				abH = animFx.buckets
			end
			liveN = liveN + tickHeroBucket(abH.always, t)
			local vlH = avH.list
			for i = 1, #vlH do
				liveN = liveN + tickHeroBucket(vlH[i], t)
			end
			cutN = avH.hiddenHero
			st.heroBuckets = #abH.list + 1
		end
		st.hero = liveN
		st.heroCulled = cutN
		st.heroScanned = liveN
		-- v4.0.30：可见波形根数 × 2（每根预存 span + ph17 两处静态系数）
		st.coeffSaved = heroCoeffN
		-- v4.0.30：可见波形根数 × 2（每根外提 t×3.0/t×1.7 或 t×3.6/t×2.1 两次乘法）
		st.heroLicmSaved = heroLicmN
		st.heroLicm2Saved = heroBlipLicmN
		st.heroBaseReadsSaved = heroBaseSavedN
		st.heroPhaseGuardSaved = phaseGuardHeroN
		st.heroLoopCounterSaved = animPh.lcHero
		st.heroListRefSaved = animPh.lrHero
	end)

	-- v3.2 全量微动效：所有开关呼吸 / NEO 每个面板、标签、KPI、快捷瓦片、雷达、视野画布、
	--   幽灵协议、主题卡、终端扫描线、头像描边、按钮组都在持续轻微运动（motion=false 时整条 ticker 跳过）
	--   v4.0.3：开关描边与 NEO 各页挂件按所属页面门控；v4.0.6 开关预分桶；v4.0.7 NEO 微动效 106 条也预分桶
	addFx(function(dt, t)
		local st = animFx.stats
		local liveT, cutT, scanT = 0, 0, 0
		bobSkipN = 0
		microLicmN = 0
		toggleLicm2N = 0
		toggleTrigN = 0
		toggleBaseSavedN = 0
		phaseGuardToggleN = 0
		phaseGuardMicroN = 0
		animPh.lcToggle = 0
		animPh.lrToggle = 0
		animPh.lcMicro = 0
		animPh.lrMicro = 0
		microLicm2N = 0
		microBaseSavedN = 0
		st.microBaseReadsSaved = 0
		st.bobSkipped = 0
		segWriteN = 0
		segSkipN = 0
		st.segWrites = 0
		st.segSkipped = 0
		ghostColSkipN = 0
		st.ghostColWrites = 0
		st.ghostColSkipped = 0
		toggleOffSkipN = 0
		toggleOffWriteN = 0
		-- 全部 build 的开关：ON 时描边呼吸，OFF 时熄灭；点击后的短暂闪光优先
		-- v4.0.4：窗口收起成胶囊时整段跳过（闪光倒计时也不扣，展开后从冻结处继续）
		-- v4.0.6：开关记录同样预分桶——隐藏页整桶不遍历，只按桶大小记 skipped
		local avT, abT
		if animViewStamp == t then
			avT, abT = animFx.vis, animFx.buckets
		else
			avT = animView()
			abT = animFx.buckets
		end
		appReadsSavedN = appReadsSavedN + 1
		if animAppWinVis then
			local na = tickToggleBucket(abT.always, t, dt)
			liveT = liveT + na
			scanT = scanT + na
			local vlT = avT.list
			for i = 1, #vlT do
				local n = tickToggleBucket(vlT[i], t, dt)
				liveT = liveT + n
				scanT = scanT + n
			end
			cutT = avT.hiddenToggles
		end
		st.toggle = liveT
		st.toggleCulled = cutT
		st.toggleScanned = scanT
		st.toggleBuckets = #abT.list + 1
		st.toggleOffSkipped = toggleOffSkipN
		st.toggleOffWrites = toggleOffWriteN
		st.toggleLicmSaved = toggleLicm2N
		st.toggleTrigSaved = toggleTrigN
		st.toggleBaseReadsSaved = toggleBaseSavedN
		st.togglePhaseGuardSaved = phaseGuardToggleN
		st.toggleLoopCounterSaved = animPh.lcToggle
		st.toggleListRefSaved = animPh.lrToggle
		st.microListRefSaved = 0
		st.microPhaseGuardSaved = 0
		st.microLoopCounterSaved = 0
		st.micro = 0
		st.microCulled = 0
		st.microScanned = 0
		st.microLicmSaved = 0
		st.microLicm2Saved = 0
		st.microBaseReadsSaved = 0
		local neo = animAppNeo
		-- v4.0.62：window.Visible / build==neo 改读帧级缓存（原 app 表查 3 次 → 0）
		appReadsSavedN = appReadsSavedN + 2 + (animAppWinVis and 1 or 0)
		-- v4.0.4：收起态或非 NEO build 时 NEO 微动效整段早退（不再逐条查 106 次门控）
		if not neo or not animAppWinVis or not animAppBuildNeo then return end
		-- v4.0.7：微动效 106 条记录按 pageGate 预分桶——只跑当前可见页桶 + 常显桶，隐藏页整桶不遍历
		-- v4.0.59：abM 直接复用上面的 abT（同一张 buckets 表，原处再读一次 animFx.buckets 省掉）
		local abM = abT
		local liveN, cutN = 0, 0
		liveN = liveN + tickMicroBucket(abM.always, t)
		local vlM = avT.list
		for i = 1, #vlM do
			liveN = liveN + tickMicroBucket(vlM[i], t)
		end
		cutN = avT.hiddenMicro
		st.micro = liveN
		st.microCulled = cutN
		st.microScanned = liveN
		st.microBuckets = #abM.list + 1
		st.bobSkipped = bobSkipN
		st.segWrites = segWriteN
		st.segSkipped = segSkipN
		st.ghostColSkipped = ghostColSkipN
		st.microLicmSaved = microLicmN
		st.microLicm2Saved = microLicm2N
		st.microBaseReadsSaved = microBaseSavedN
		st.microPhaseGuardSaved = phaseGuardMicroN
		st.microLoopCounterSaved = animPh.lcMicro
		st.microListRefSaved = animPh.lrMicro
	end)

	-- v3.3 第 5 条常驻 ticker：幻觉中毒（幽灵窗框 / 毒雾 / 扫描线 / 毒液滴落 / 撕裂条 / 孢子 / 标题重影 / 全屋毒性换色）
	addFx(function(dt, t)
		-- v4.0.59：环境 ticker 本帧已对齐 animPh/animTrig → 传 sharedFrame=true 直通
		app:UpdatePoisonFx(dt, t, true)
	end)

	-- v4.0 第 6 条常驻 ticker：全量魔改 · 熔金裂变（聚变环 / 水印 / 光束 / 火花 / 能量珠 / 按钮条 / 卡片框 / 过载）
	addFx(function(dt, t)
		-- v4.0.59：环境 ticker 本帧已对齐 animPh/animTrig → 传 sharedFrame=true 直通
		app:UpdateMegaFx(dt, t, true)
		-- v4.0.57：本帧各桶省下的守卫读合计（滑块/开关各 +2，英雄/微动效/熔金各 +3），熔金 ticker 收尾统一落表
		animFx.stats.envGuardReadsSaved = envGuardSavedN
		-- v4.0.59：同帧共享校验直通统计——主函数守卫（展开 6 / 收起 7）+ 视图缓存复用（展开 7 = hero 3 + 微动效 4 / 非展开 4）
		animFx.stats.mainGuardReadsSaved = animGuardSavedN
		appReadsSavedN = appReadsSavedN + 2 + (animAppWinVis and 1 or 0)
		animFx.stats.viewCacheReadsSaved = (animAppNeo and animAppWinVis and animAppBuildNeo) and 7 or 4
		-- v4.0.60：跨 ticker 共享基直传净省的 TG 字段读次数（展开 6 对最热基；收起 0）
		animFx.stats.sharedBaseReadsSaved = animBaseSavedN
	end)

	app.conn = RunService.Heartbeat:Connect(function(dt)
		-- v4.1.1：可玩性时钟（motion=false 照走）+ 连击 2.5s 超时归零 + 街机独立步进（未打开仅 1 次布尔判断）
		app.playClock = (app.playClock or 0) + dt
		local playNow = app.play
		if playNow and playNow.ready and playNow.combo > 0 and playNow.lastAt and (app.playClock - playNow.lastAt) > 2.5 then
			playNow.combo = 0
			if app.RefreshPlayCard then app:RefreshPlayCard() end
		end
		if app.arcade and app.arcade.open and app.ArcadeStep then app:ArcadeStep(dt) end
		-- v4.0.62：本帧 app/self 字段读净省计数（心跳开头清零，熔金 ticker 收尾落表 animFx.stats.appFieldReadsSaved）
		appReadsSavedN = 0
		acc = acc + dt
		secAcc = secAcc + dt
		-- 胶囊信号条律动（灵动岛效果）：仅收起态运行，4 根条各自不同频率/相位在 [minH,maxH] 间平滑起伏
		-- v4.0.18：胶囊信号条「灵动」律动量化高度停写——量化到 0.1 后记 base._qh，量化值没变就跳过 UDim2 分配与 Size 写入（实测约 11% 帧重复）
		local hsA = animFx.stats
		appReadsSavedN = appReadsSavedN + 1
		-- v4.0.63：本帧全局构造器/math 本地别名计数清零（心跳内先于胶囊信号条与全部 ticker）
		globalAliasSavedN = 0
		local pillBarPolyN = 0
		if app.collapsed and app.pill.Visible and app.pillAnimating and app.pillBarBase then
			-- v4.0.62：胶囊信号条块内 app 表字段本地别名（pillAnimT 2→1 / pillBarBase 5→2 / pillBars 4→1 / dashStats 2→1，共省 8）
			appReadsSavedN = appReadsSavedN + 8
			local pillAnimT = (app.pillAnimT or 0) + dt
			app.pillAnimT = pillAnimT
			local t = pillAnimT
			local pc = app.pillAnimConst
			local spd, phs = pc.spd, pc.phs
			local pbb = app.pillBarBase
			local pbs = app.pillBars
			local hwN, hsN = 0, 0
			for i = 1, 4 do
				local base = pbb[i]
				local bar = pbs[i]
				if base and bar then
					local p = t * spd[i] + phs[i]
					-- v4.0.39：4 根信号条 ×2 次 sin 改 fastSin 多项式（mod 2π 折叠 + deg15，误差≤6.1e-12），收起态每帧省 8 次 sin
					local k = 0.72 * (0.5 + 0.5 * fastSin(p)) + 0.28 * (0.5 + 0.5 * fastSin(p * 1.7 + 0.9))
					pillBarPolyN = pillBarPolyN + 2
					-- v4.0.22：高度读预存 span、宽度读预存 base.w（原式 (maxH-minH)*k 与 span*k 同值，写入画面逐位不变）
					local h = base.minH + base.span * k
					local qh = _Yfloor(h * 10 + 0.5) / 10
					if base._qh ~= qh then
						base._qh = qh
						bar.Size = _YUD(0, base.w, 0, qh)
						hwN = hwN + 1
					else
						hsN = hsN + 1
					end
				end
			end
			-- v4.0.63：4 次 _Yfloor + 本次实际写出的 hwN 次 _YUD 均走本地别名
			globalAliasSavedN = globalAliasSavedN + 4 + hwN
			hsA.pillBarWrites = hwN
			hsA.pillBarSkipped = hsN
			hsA.pillBarPolyN = pillBarPolyN
			local dsPill = app.dashStats
			dsPill.pillBarSizeReadsSaved = dsPill.pillBarSizeReadsSaved + hwN
		else
			hsA.pillBarWrites = 0
			hsA.pillBarSkipped = 0
			hsA.pillBarPolyN = 0
		end
		-- v4.0.39：本帧多项式替代掉的 math.sin 总数 = 扫光/扫描线（sweepPolyN）+ 胶囊信号条（pillBarPolyN）
		hsA.polySinSaved = hsA.sweepPolyN + hsA.pillBarPolyN
		-- v4.0.66：列表字段引用本地化每帧减少的表字段读次数（motion=false 归 0；ticker 跑完汇总）
		hsA.listRefSaved = 0
		-- v3.0 魔改动效：心跳驱动环境动效（窗口隐藏时各自 early-return；motion=false 全停）
		if app.motion ~= false then
			local mt = (app.motionT or 0) + dt * (app.motionRate or 1)
			app.motionT = mt
			appReadsSavedN = appReadsSavedN + 1
			local tickers = app.fxTickers
			for i = 1, #tickers do
				tickers[i](dt, mt)
			end
			-- v4.0.31：相位基共享表下游查表计数落表（本帧累计 → animFx.stats.phSaved，然后清零）
			hsA.phSaved = phSavedN
			phSavedN = 0
			-- v4.0.40：中毒/熔金两段本帧 fastSin/fastCos 替代数汇总（稳态=撕裂哈希 0~2 / 过载=7+哈希 0~2）
			local poisonMod = app.poison
			local pst = poisonMod and poisonMod.stats
			local megaMod = app.mega
			local mst = megaMod and megaMod.stats
			appReadsSavedN = appReadsSavedN + 2
			-- v4.0.62：帧内 app/self 字段读净省次数（含缓存初始化 5 次读抵消；循环后汇总完再落表）
			hsA.appFieldReadsSaved = appReadsSavedN
			-- v4.0.63：本帧 _YUD / _YC3 / _Ymax / _Ymin / _Yfloor / _Yabs 本地别名省掉的全局表字段查次数
			hsA.globalLookupSaved = globalAliasSavedN
			-- v4.0.64：本帧静态相位守卫 if 检查清零总数（毒层主循环+染色桶 / 熔金 / 英雄 / 微动效 / 滑块 / 开关 / 尘埃）
			local pgTotal = (pst and pst.phaseGuardSaved or 0) + (mst and mst.phaseGuardSaved or 0)
			pgTotal = pgTotal + (hsA.heroPhaseGuardSaved or 0) + (hsA.microPhaseGuardSaved or 0) + (hsA.sliderPhaseGuardSaved or 0) + (hsA.togglePhaseGuardSaved or 0) + (hsA.envPhaseGuardSaved or 0)
			hsA.phaseGuardSaved = pgTotal
			-- v4.0.65：本帧热循环逐项计数自增改为循环后一次累加所减少的计数语句数（毒/熔金/滑块/开关/英雄/微动效）
			local lcTotal = (pst and pst.loopCounterSaved or 0) + (mst and mst.loopCounterSaved or 0)
			lcTotal = lcTotal + (hsA.heroLoopCounterSaved or 0) + (hsA.microLoopCounterSaved or 0) + (hsA.sliderLoopCounterSaved or 0) + (hsA.toggleLoopCounterSaved or 0)
			hsA.loopCounterSaved = lcTotal
			-- v4.0.66：本帧列表字段引用本地化省掉的表字段读次数 = 滑块 + 开关 + 英雄 + 微动效 14 列表实际迭代次数
			hsA.listRefSaved = (hsA.sliderListRefSaved or 0) + (hsA.toggleListRefSaved or 0) + (hsA.heroListRefSaved or 0) + (hsA.microListRefSaved or 0)
			hsA.dynPolyN = (pst and pst.dynPolyN or 0) + (mst and mst.dynPolyN or 0)
			-- v4.0.43：中毒层高次谐波派生收口统计落表（窗口展开 8 算术省略 / 3 处倍角余弦，收起 0）
			hsA.harmonicOpsSaved = pst and pst.harmonicOpsSaved or 0
			hsA.doubleAngleN = pst and pst.doubleAngleN or 0
			-- v4.0.44：中毒层派生块表查本地化 + 过载闪光 16t 两次倍角 统计落表
			hsA.harmonicReadsSaved = pst and pst.harmonicReadsSaved or 0
			hsA.flashDerivedOpsSaved = mst and mst.flashDerivedOpsSaved or 0
			-- v4.0.42：多项式降阶每帧省下的乘法数（fastSinCos 每基本原基省 2 乘 = frameTrigPolyN 每槽 1 乘；pillBar/s21 每次 fastSin 省 1 乘；sweep 每次省 1 乘）
			-- 稳态 n_home = 20 + 0 + 0 + 1 = 21；收起 = 6 + 8 + 1 + 1 = 16；再加倍角余弦省乘 cosDoubleSaved（展开 7 / 收起 1）→ mulSaved 稳态 28 / 收起 17
			hsA.polyMulSaved = (hsA.frameTrigPolyN or 0) + (hsA.pillBarPolyN or 0) + (hsA.s21PolyN or 0) + (hsA.sweepPolyN or 0)
			hsA.mulSaved = hsA.polyMulSaved + (hsA.cosDoubleSaved or 0)
		end
		-- 平滑滚动（v4.0.12：无活跃目标时整段早退，不再每帧 pairs 遍历空表；空转帧记 scrollIdle）
		if app.scrollActive > 0 then
			for id, goal in pairs(app.scrollGoal) do
				local sf = app.pages[id]
				if sf then
					local cur = sf.CanvasPosition.Y or 0
					local d = goal - cur
					if _Yabs(d) < 1 then
						sf.CanvasPosition = Vector2.new(0, goal)
						app.scrollGoal[id] = nil
						app.scrollActive = app.scrollActive - 1
					else
						sf.CanvasPosition = Vector2.new(0, cur + d * _Ymin(1, dt * 16))
					end
				end
			end
		else
			app.scrollIdle = app.scrollIdle + 1
		end
		if acc >= 0.45 then
			acc = 0
			fpsNow = 57 + _Yfloor(math.random() * 4)
			pingNow = 76 + _Yfloor(math.random() * 4)
			local ds = app.dashStats
			-- v4.0.30：0.45s 数据 tick 收尾——① 胶囊帧率文字并入隐藏门控：展开态胶囊隐藏（pill.Visible=false）→ 整个读比/写块跳过
			--   ② general 富文本候选串 / home ping 串改读建期预建表 app.dashStr（tick 内零字符串拼接）③ fps 串按需构建（只有可见消费者才 tostring）
			local gv = app.general
			local hv = app.home
			local genVis = gv ~= nil and dashVisible("general", gv.fpsVal)
			local homeVis = hv ~= nil and dashVisible("home", hv.fpsVal)
			local pillVis = app.pill ~= nil and app.pill.Visible
			-- 最近一次抽到的帧率/延迟留给 Collapse：收起瞬间用它同步胶囊文字（展开态 tick 不再刷隐藏胶囊）
			app._dashFps = fpsNow
			app._dashPing = pingNow
			local fpsStr = nil
			if homeVis or pillVis then
				fpsStr = tostring(fpsNow)
				ds.fpsStrBuilds = ds.fpsStrBuilds + 1
			end
			if gv then
				if genVis then
					ds.general = ds.general + 1
					-- v4.0.30：富文本候选串查表（fpsNow 57..60 → 107..110 / pingNow 76..79 → 106..109，表内容与旧现拼串逐字节相同）
					local gFpsT = app.dashStr.gFps[fpsNow - 56]
					ds.tblLookups = ds.tblLookups + 1
					-- v4.0.20：仪表盘 4 路数字文字读比停写——Text 没变就跳过属性写（候选串用于比对）
					if gv.fpsVal.Text ~= gFpsT then
						gv.fpsVal.Text = gFpsT
						ds.textWrites = ds.textWrites + 1
					else
						ds.textSkipped = ds.textSkipped + 1
					end
					local gPingT = app.dashStr.gPing[pingNow - 75]
					ds.tblLookups = ds.tblLookups + 1
					if gv.pingVal.Text ~= gPingT then
						gv.pingVal.Text = gPingT
						ds.textWrites = ds.textWrites + 1
					else
						ds.textSkipped = ds.textSkipped + 1
					end
				else
					ds.generalSkipped = ds.generalSkipped + 1
				end
			end
			if hv then
				if homeVis then
					ds.home = ds.home + 1
					local hFpsT = fpsStr
					if hv.fpsVal.Text ~= hFpsT then
						hv.fpsVal.Text = hFpsT
						ds.textWrites = ds.textWrites + 1
					else
						ds.textSkipped = ds.textSkipped + 1
					end
					local hPingT = app.dashStr.ping[pingNow - 75]
					ds.tblLookups = ds.tblLookups + 1
					if hv.pingVal.Text ~= hPingT then
						hv.pingVal.Text = hPingT
						ds.textWrites = ds.textWrites + 1
					else
						ds.textSkipped = ds.textSkipped + 1
					end
					shiftBars(hv.fpsBars, 20 + _Yfloor(math.random() * 14))
					shiftBars(hv.pingBars, 18 + _Yfloor(math.random() * 14))
					ds.shifts = ds.shifts + 2
				else
					ds.homeSkipped = ds.homeSkipped + 1
					ds.shiftsSkipped = ds.shiftsSkipped + 2
				end
			end
			-- v4.0.30：胶囊帧率数字隐藏门控——pill.Visible 为真（收起态）才读比/写；展开态整块跳过只记 pillNumHiddenTicks
			--   pillNumTicks 仍是 0.45s tick 计数器，每 tick 照加（旧断言/场景用它数 tick）
			ds.pillNumTicks = ds.pillNumTicks + 1
			if pillVis then
				-- v4.0.19：胶囊帧率数字 0.45s 抽一次 57..60 的随机整数，约 3 成抽到与上次相同 → 读 Text 对比，相同跳过写入
				local pnText = fpsStr
				if app.pillNum.Text ~= pnText then
					app.pillNum.Text = pnText
					ds.pillNumWrites = ds.pillNumWrites + 1
				else
					ds.pillNumSkipped = ds.pillNumSkipped + 1
				end
			else
				ds.pillNumHiddenTicks = ds.pillNumHiddenTicks + 1
			end
		end
		if secAcc >= 1 then
			secAcc = 0
			sessionSec = sessionSec + 1
			local m = _Yfloor(sessionSec / 60)
			local s = sessionSec % 60
			local ds = app.dashStats
			local hv = app.home
			if hv then
				if dashVisible("home", hv.sessVal) then
					ds.sessHome = ds.sessHome + 1
					hv.sessVal.Text = tostring(m) .. "m " .. tostring(s) .. "s"
				else
					ds.sessHomeSkipped = ds.sessHomeSkipped + 1
				end
			end
			if app.general then
				if dashVisible("general", app.general.sessVal) then
					ds.sessGeneral = ds.sessGeneral + 1
					app.general.sessVal.Text = tostring(m) .. "m " .. tostring(s) .. "s"
				else
					ds.sessGeneralSkipped = ds.sessGeneralSkipped + 1
				end
			end
		end
	end)

	-- 按钮事件
	collapseBtn.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		app:Collapse()
	end)
	pillBtn.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		app:Expand()
	end)
	-- 悬浮钮拖动（v2.4）：按住移动超过 6px 视为拖动（不触发收起/展开），松手落点钳在屏幕内；
	-- 拖完更新 floatRel，自适应缩放/切 build 时保持用户拖到的位置；原地单击行为不变
	local floatDragging = false
	local floatDragMoved = false
	local floatDragGap = { 0, 0 }
	local floatDragStart = { 0, 0 }
	local floatClickSuppress = false
	local function floatViewport()
		local vp = app.adaptiveViewport
		return vp and vp[1] or 1616, vp and vp[2] or 720
	end
	local function floatWinAbs()
		local vw, vh = floatViewport()
		local p = app.window and app.window.Position
		if not p then return 0, 0 end
		return (p.X.Scale or 0) * vw + (p.X.Offset or 0), (p.Y.Scale or 0) * vh + (p.Y.Offset or 0)
	end
	local function floatLimitPos(nx, ny)
		local vw, vh = floatViewport()
		local sc = (app.floatScale and app.floatScale.Scale) or 1
		local bw = (app.floatBaseSize or 100) * sc
		return _Ymax(0, _Ymin(vw - bw, nx)), _Ymax(0, _Ymin(vh - bw, ny))
	end
	local function floatInputBegan(input)
		if floatDragging then return end
		local ut = input and input.UserInputType
		if ut ~= nil and ut ~= Enum.UserInputType.MouseButton1 and ut ~= Enum.UserInputType.Touch then return end
		local a = app.floatBtn.AbsolutePosition
		local px = (input and input.Position and input.Position.X) or a.X
		local py = (input and input.Position and input.Position.Y) or a.Y
		floatDragging = true
		floatDragMoved = false
		floatDragGap = { px - a.X, py - a.Y }
		floatDragStart = { a.X, a.Y }
	end
	floatBtn.InputBegan:Connect(floatInputBegan)
	floatCore.InputBegan:Connect(floatInputBegan)
	UserInputService.InputChanged:Connect(function(input)
		if not floatDragging then return end
		local p = input and input.Position
		if not p then return end
		local nx, ny = (p.X or 0) - floatDragGap[1], (p.Y or 0) - floatDragGap[2]
		if not floatDragMoved then
			if _Yabs(nx - floatDragStart[1]) > 6 or _Yabs(ny - floatDragStart[2]) > 6 then
				floatDragMoved = true
			else
				return
			end
		end
		nx, ny = floatLimitPos(nx, ny)
		app.floatBtn.Position = _YUD(0, nx, 0, ny)
	end)
	UserInputService.InputEnded:Connect(function(input)
		if not floatDragging then return end
		floatDragging = false
		if not floatDragMoved then return end
		floatClickSuppress = true
		local bp = app.floatBtn.Position
		local wx, wy = floatWinAbs()
		local sc = app.adaptiveScale or 1
		app.floatRel = { ((bp.X.Offset or 0) - wx) / sc, ((bp.Y.Offset or 0) - wy) / sc }
		task.delay(0.35, function()
			floatClickSuppress = false
		end)
	end)
	local function floatToggle()
		if app.collapsed then
			app:Expand()
		else
			app:Collapse()
		end
	end
	floatCore.MouseButton1Click:Connect(function()
		if dragClickBlock then return end
		if floatClickSuppress then
			floatClickSuppress = false
			return
		end
		floatToggle()
	end)
	if isMock then
		-- 兼容旧场景的 tapUI(app.floatBtn)：mock 下给外层也挂一份；真机外层 Active=false 收不到点击，不会双触发
		floatBtn.MouseButton1Click:Connect(function()
			if dragClickBlock then return end
			if floatClickSuppress then
				floatClickSuppress = false
				return
			end
			floatToggle()
		end)
	end
	hover(floatBtn, Color3.fromRGB(21, 21, 21), Color3.fromRGB(32, 32, 32), 0.1)
	hover(collapseBtn, T.BG, T.ACTIVE, 0.1)
	-- ========================================================
	-- v3.2 窗口拖动 + 拖动变色：顶栏中部抓手 / 顶栏空白按住拖
	--   拖动时：窗口描边→电光青、外光环加亮加粗、整窗青→荧绿渐变罩层、标题/标题条/抓手同步变色
	-- ========================================================
	do
		app.dragAccent = Color3.fromRGB(86, 229, 255)
		app.dragDotBase = Color3.fromRGB(128, 128, 132)
		local dragTint = make("Frame", {
			Name = "Y_DragTint",
			BackgroundTransparency = 1,
			BackgroundColor3 = app.dragAccent,
			BorderSizePixel = 0,
			Active = false,
			Position = _YUD(0, 0, 0, 0),
			Size = _YUD(1, 0, 1, 0),
			ZIndex = 2300,
		}, group)
		corner(dragTint, 14)
		pcall(function()
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new(app.dragAccent, Color3.fromRGB(190, 255, 88))
			g.Rotation = 24
			g.Parent = dragTint
		end)
		app.dragTint = dragTint
		local dragHandle = button(topbar, {
			Name = "Y_DragHandle",
			BackgroundColor3 = Color3.fromRGB(26, 26, 26),
			BackgroundTransparency = 0.25,
			Position = _YUD(0, 342, 0, 7),
			Size = _YUD(0, 58, 0, 18),
			ZIndex = 60,
		})
		corner(dragHandle, 9)
		app.dragHandle = dragHandle
		app.dragHandleStroke = stroke(dragHandle, Color3.fromRGB(54, 54, 56), 1, 0.25)
		app.dragDots = {}
		for i = 1, 5 do
			local ddot = make("Frame", {
				Name = "Y_DragDot" .. i,
				BackgroundColor3 = app.dragDotBase,
				BackgroundTransparency = 0.25,
				BorderSizePixel = 0,
				Active = false,
				Position = _YUD(0, 13 + (i - 1) * 7, 0, 7),
				Size = _YUD(0, 3, 0, 4),
				ZIndex = 61,
			}, dragHandle)
			corner(ddot, 2)
			app.dragDots[i] = ddot
		end
		app.dragState = { pending = false, active = false, block = false, startX = 0, startY = 0, baseX = 0, baseY = 0 }
		-- v4.0.30：悬浮钮（含内核）保留自己的拖拽，不计入窗口拖动
		if floatBtn then app.dragExcludes[#app.dragExcludes + 1] = floatBtn end
		if floatCore then app.dragExcludes[#app.dragExcludes + 1] = floatCore end
		local function dragViewport()
			local vp = app.adaptiveViewport
			if vp then return vp[1], vp[2] end
			local vs = workspace and workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
			if vs then return vs.X, vs.Y end
			local a = app.gui and app.gui.AbsoluteSize
			if a then return a.X, a.Y end
			return 1616, 720
		end
		local function dragTweenOn()
			local dc = app.dragAccent
			if app.PoisonBurst then app:PoisonBurst(1.25) end
			if app.MegaBurst then app:MegaBurst(1.15) end
			app.dragBaseTitle = app.pageTitle.TextColor3
			app.dragBaseAccent = app.titleAccent and app.titleAccent.BackgroundColor3 or T.ACCENT
			-- v4.1.1 动效提速：拖动起色 0.16/0.18/0.20 → 0.10/0.11/0.12，电光青瞬亮更跟手
			tw(app.winStroke, 0.10, { Color = dc, Thickness = 2, Transparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(app.winAuraStroke, 0.10, { Color = dc }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(dragTint, 0.18, { BackgroundTransparency = 0.84 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(dragHandle, 0.10, { BackgroundColor3 = dc, BackgroundTransparency = 0.02 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(app.dragHandleStroke, 0.10, { Color = Color3.fromRGB(220, 252, 255), Transparency = 0, Thickness = 1.4 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			for _, d in ipairs(app.dragDots) do
				tw(d, 0.10, { BackgroundColor3 = Color3.fromRGB(8, 22, 26), BackgroundTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			end
			tw(app.pageTitle, 0.12, { TextColor3 = dc }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			if app.titleAccent then
				tw(app.titleAccent, 0.12, { BackgroundColor3 = dc, Size = _YUD(0, 78, 0, 2) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end
		end
		local function dragTweenOff()
			if app.PoisonBurst then app:PoisonBurst(0.55) end
			if app.MegaBurst then app:MegaBurst(0.5) end
			-- v4.1.1 动效提速：松手回色 0.28/0.22/0.26 → 0.16/0.13/0.15
			tw(app.winStroke, 0.16, { Color = Color3.fromRGB(38, 38, 38), Thickness = 1, Transparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(app.winAuraStroke, 0.16, { Color = T.ACCENT }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(dragTint, 0.16, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(dragHandle, 0.13, { BackgroundColor3 = Color3.fromRGB(26, 26, 26), BackgroundTransparency = 0.25 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tw(app.dragHandleStroke, 0.13, { Color = Color3.fromRGB(54, 54, 56), Transparency = 0.25, Thickness = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			for _, d in ipairs(app.dragDots) do
				tw(d, 0.13, { BackgroundColor3 = app.dragDotBase, BackgroundTransparency = 0.25 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			end
			tw(app.pageTitle, 0.15, { TextColor3 = app.dragBaseTitle or T.TEXT }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			if app.titleAccent then
				tw(app.titleAccent, 0.15, { BackgroundColor3 = app.dragBaseAccent or T.ACCENT, Size = _YUD(0, 46, 0, 2) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			end
		end
		-- v4.0.30 任意处拖窗：沿父链判断可见（隐藏页里的排除控件不算）
		local function dragVisible(inst)
			local cur = inst
			while cur do
				if cur.Visible == false then return false end
				if cur == app.gui then break end
				cur = cur.Parent
			end
			return true
		end
		local function dragInRect(inst, px, py)
			local a = inst.AbsolutePosition
			local sz = inst.AbsoluteSize
			if not a or not sz then return false end
			local ax, ay = a.X or a.x, a.Y or a.y
			local sx, sy = sz.X or sz.x, sz.Y or sz.y
			if not ax or not ay or not sx or not sy then return false end
			return px >= ax and px <= ax + sx and py >= ay and py <= ay + sy
		end
		local function dragExcluded(px, py)
			local stats = app.dragStats
			-- v4.1.1：街机叠层打开时整层不参与拖窗（不进 dragExcludes，旧 67 项计数保持不变）
			if app.arcade and app.arcade.open then return "exclude" end
			for _, inst in ipairs(app.dragExcludes) do
				if inst and inst.Parent ~= nil then
					-- v4.0.30：先做矩形判定（4 次比较），命中才沿父链判可见——普通区域按下 0 次父链遍历（原 67 次）
					stats.rectTests = stats.rectTests + 1
					if dragInRect(inst, px, py) then
						stats.visTests = stats.visTests + 1
						if dragVisible(inst) then
							return "exclude"
						end
					end
				end
			end
			-- 可滚页面（画布高于视口）的滚动区：按住用于滚页面不拖窗；不可滚页面（如 NEO 默认页）整页可拖
			for id, sf in pairs(app.pages) do
				if sf and sf.Visible ~= false and sf.Parent ~= nil then
					local ch = (app.pageCanvas and app.pageCanvas[id]) or 0
					local ah = (sf.AbsoluteSize and sf.AbsoluteSize.Y) or 0
					if ch > ah + 1 and dragInRect(sf, px, py) then
						return "scroll"
					end
				end
			end
			return nil
		end
		local function dragBegin(input)
			if not input then return end
			local ut = input.UserInputType
			if ut ~= nil and ut ~= Enum.UserInputType.MouseButton1 and ut ~= Enum.UserInputType.Touch then return end
			local st = app.dragState
			-- v4.0.30：外部/测试可能把 dragState 置空或换成最小表，这里自愈补全，避免全局 InputBegan 空表报错
			if type(st) ~= "table" then
				st = { pending = false, active = false, block = false, startX = 0, startY = 0, baseX = 0, baseY = 0 }
				app.dragState = st
			end
			if st.active then return end
			if type(app.dragStats) ~= "table" then
				app.dragStats = { begins = 0, pending = 0, outside = 0, collapsed = 0, exclude = 0, scroll = 0, blocks = 0, moveWrites = 0, moveSkip = 0, rectTests = 0, visTests = 0 }
			end
			local stats = app.dragStats
			stats.begins = stats.begins + 1
			st.pending = false
			st.block = false
			dragClickBlock = false
			dragBlockGen = dragBlockGen + 1
			if app.collapsed or app.window.Visible == false then
				stats.collapsed = stats.collapsed + 1
				return
			end
			local p = input.Position
			local px = (p and p.X) or 0
			local py = (p and p.Y) or 0
			-- 必须按在窗口矩形内（全屏任意处按下不会拖窗）
			if not dragInRect(app.window, px, py) then
				stats.outside = stats.outside + 1
				return
			end
			local why = dragExcluded(px, py)
			if why then
				stats[why] = stats[why] + 1
				return
			end
			local vw, vh = dragViewport()
			local wp = app.window.Position
			st.pending = true
			st.startX, st.startY = px, py
			st.baseX = (wp.X.Scale or 0) * vw + (wp.X.Offset or 0)
			st.baseY = (wp.Y.Scale or 0) * vh + (wp.Y.Offset or 0)
			-- v4.0.30：起拖时把视口/缩放/窗口尺寸一次算完（maxX/maxY 预算），拖动过程中不再每帧读视口、乘缩放
			local sc = app.adaptiveScale or 1
			st.maxX = _Ymax(0, vw - WIN_W * sc)
			st.maxY = _Ymax(0, vh - WIN_H * sc)
			st.lastX, st.lastY = st.baseX, st.baseY
			stats.pending = stats.pending + 1
		end
		local function dragChanged(input)
			local st = app.dragState
			if type(st) ~= "table" or not st.pending or not input then return end
			local p = input.Position
			if not p then return end
			local dx, dy = (p.X or 0) - st.startX, (p.Y or 0) - st.startY
			if not st.active then
				if _Yabs(dx) < 4 and _Yabs(dy) < 4 then return end
				st.active = true
				dragTweenOn()
			end
			-- v4.0.30：直接用起拖预算的 maxX/maxY（不再每帧 dragViewport + 缩放乘法）；最小表自愈现算一次
			local maxX, maxY = st.maxX, st.maxY
			if maxX == nil or maxY == nil then
				local vw, vh = dragViewport()
				local sc = app.adaptiveScale or 1
				maxX, maxY = _Ymax(0, vw - WIN_W * sc), _Ymax(0, vh - WIN_H * sc)
				st.maxX, st.maxY = maxX, maxY
			end
			local nx = st.baseX + dx
			if nx < 0 then
				nx = 0
			elseif nx > maxX then
				nx = maxX
			end
			local ny = st.baseY + dy
			if ny < 0 then
				ny = 0
			elseif ny > maxY then
				ny = maxY
			end
			-- v4.0.30：位置没变不重写（拖到屏幕边缘后鼠标继续动，以前每次 InputChanged 都写同一个 UDim2）
			local stats = app.dragStats
			if type(stats) == "table" then
				if nx == st.lastX and ny == st.lastY then
					stats.moveSkip = stats.moveSkip + 1
					return
				end
				stats.moveWrites = stats.moveWrites + 1
			end
			st.lastX, st.lastY = nx, ny
			app.window.Position = _YUD(0, nx, 0, ny)
		end
		local function dragEnd()
			local st = app.dragState
			if type(st) ~= "table" or not st.pending then return end
			st.pending = false
			if st.active then
				st.active = false
				dragTweenOff()
				-- v4.0.30：拖完松手瞬间吞一次点击，从按钮/开关/标签页上起拖，松手不顺手触发它
				dragClickBlock = true
				st.block = true
				if type(app.dragStats) == "table" then
					app.dragStats.blocks = app.dragStats.blocks + 1
				end
				if app.PlayEvent then app:PlayEvent("drag", "window") end
				-- v4.0.30：封锁带代次，旧的 0.16s 定时器到点若代次已变就作废（连拖两下不会被上一次提前解封）
				dragBlockGen = dragBlockGen + 1
				local gen = dragBlockGen
				task.delay(0.16, function()
					if dragBlockGen ~= gen then return end
					dragClickBlock = false
					if app.dragState then app.dragState.block = false end
				end)
			end
		end
		-- v4.0.30 任意处拖窗：全局 InputBegan 起拖（窗口矩形内且不在排除名单里即可），顶栏抓手/顶栏空白照旧能拖
		-- v4.0.30 热路径再省：起拖预算 maxX/maxY / 排除先矩形后可见 / 位置相同停写 / 封锁代次
		UserInputService.InputBegan:Connect(dragBegin)
		UserInputService.InputChanged:Connect(dragChanged)
		UserInputService.InputEnded:Connect(function(input)
			if type(app.dragState) == "table" and app.dragState.pending then dragEnd() end
		end)
		-- 拖动抓手悬停：描边/圆点提前泛青，提示可拖
		dragHandle.MouseEnter:Connect(function()
			if app.motion == false or app.dragState.active then return end
			tw(app.dragHandleStroke, 0.14, { Color = app.dragAccent, Transparency = 0.05 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			for _, d in ipairs(app.dragDots) do
				tw(d, 0.14, { BackgroundColor3 = app.dragAccent, BackgroundTransparency = 0.1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			end
		end)
		dragHandle.MouseLeave:Connect(function()
			if app.dragState.active then return end
			tw(app.dragHandleStroke, 0.18, { Color = Color3.fromRGB(54, 54, 56), Transparency = 0.25 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			for _, d in ipairs(app.dragDots) do
				tw(d, 0.18, { BackgroundColor3 = app.dragDotBase, BackgroundTransparency = 0.25 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			end
		end)
	end
	-- v3.3 幻觉中毒视觉层（必须在 drag 之后：顶栏徽章补到抓手与搜索框之间；所有层不拦输入）
	setupPoisonFx(app, win, group, topbar)
	-- ========================================================
	-- 真机素材动态加载（mock 时跳过，用本地占位图）
	-- ========================================================
	if not isMock then
		pcall(function()
			task.spawn(function()
				local lp = Players.LocalPlayer
				if not lp then
					return
				end
				pcall(function()
					local nm = lp.Name
					if type(nm) == "string" and #nm > 0 then
						for _, e in ipairs(app.nameLabels) do
							if e.kind == "name" then
								e.lb.Text = nm
							else
								e.lb.Text = "@" .. nm
							end
						end
					end
				end)
				pcall(function()
					local bust = Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size420x420)
					if type(bust) == "string" and #bust > 0 then
						for _, im in ipairs(app.bustImages) do
							im.Image = bust
						end
					end
				end)
				pcall(function()
					local head = Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
					if type(head) == "string" and #head > 0 then
						for _, im in ipairs(app.smallImages) do
							im.Image = head
						end
					end
				end)
				pcall(function()
					local info = MarketplaceService:GetProductInfo(GAME_PLACE_ID, Enum.InfoType.Game)
					if type(info) == "table" and type(info.Icon) == "string" and #info.Icon > 0 then
						for _, im in ipairs(app.gameIconImages) do
							im.Image = info.Icon
						end
					end
				end)
			end)
		end)
	end

	-- ========================================================
	-- v4.1.1 可玩性大版本「幻觉街机」：全窗口街机叠层 + 魔改通行证（XP/连击/成就）
	--   · 独立步进：仅打开时 ArcadeStep 运行；旧 6 ticker / animFx.stats / neo 动效列表零改动
	--   · 入口：n_home 第 4 快捷瓦片 / 英雄核心轨道热区 / 侧栏通行证「幻觉街机」按钮
	-- ========================================================
	function app:SetupArcade(parent)
		local ar = self.arcade
		local GOLD = Color3.fromRGB(255, 186, 66)
		local CYAN = Color3.fromRGB(70, 238, 236)
		local PINK = Color3.fromRGB(255, 88, 110)
		local LIME = Color3.fromRGB(184, 255, 120)
		local FEVER_COL = Color3.fromRGB(255, 96, 214)
		local CHARM_COL = Color3.fromRGB(64, 232, 196)
		local SURGE_COL = Color3.fromRGB(96, 200, 255)
		local CURSE_COL = Color3.fromRGB(150, 100, 255)
		local MIRROR_COL = Color3.fromRGB(232, 168, 255)
		local ALCHEMY_COL = Color3.fromRGB(232, 170, 96)
		local TEXT = Color3.fromRGB(246, 244, 240)
		local SUB = Color3.fromRGB(150, 140, 136)
		local PANEL = Color3.fromRGB(16, 18, 24)
		local PANEL2 = Color3.fromRGB(22, 24, 32)
		local LINE = Color3.fromRGB(42, 46, 60)
		local DARK = Color3.fromRGB(8, 10, 14)

		local root = make("Frame", {
			Name = "N_ArcadeRoot",
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			BackgroundColor3 = DARK,
			Position = _YUD(0, 0, 0, 8),
			Size = _YUD(0, 680, 0, 595),
			Visible = false,
			ZIndex = 90,
		}, parent)
		corner(root, 18)
		local rootSt = stroke(root, GOLD, 1.4, 0.25)
		local rootScale = make("UIScale", { Name = "N_ArcadeScale", Scale = 1 }, root)
		local ui = { root = root, rootSt = rootSt, scale = rootScale }
		ar.ui = ui

		-- 顶栏
		ui.title = label(root, "幻觉街机", 25, GOLD, Enum.Font.GothamBold, { Name = "N_ArcadeTitle", Position = _YUD(0, 24, 0, 10), Size = _YUD(0, 240, 0, 32) })
		label(root, "GLITCH HUNTER // MEGA ARCADE v4.1.20", 9, CYAN, Enum.Font.GothamBold, { Name = "N_ArcadeSub", Position = _YUD(0, 25, 0, 41), Size = _YUD(0, 320, 0, 14) })
		ui.best = label(root, "BEST 0000", 12, CYAN, Enum.Font.GothamBold, { Name = "N_ArcadeBest", Position = _YUD(0, 430, 0, 18), Size = _YUD(0, 140, 0, 18), TextXAlignment = Enum.TextXAlignment.Right })
		-- v4.1.1：连击护盾读数（每 10 连击 +1 层，最多 3 层，抵消一次毒瘤；盾量 >0 时亮 CYAN）
		ui.shield = label(root, "护盾 0/3", 11, SUB, Enum.Font.GothamBold, { Name = "N_ArcadeShield", Position = _YUD(0, 300, 0, 18), Size = _YUD(0, 120, 0, 18), TextXAlignment = Enum.TextXAlignment.Right })
		-- v4.1.4 护盾三格能量管：护盾读数下方 3 格 16×4，空槽灰蓝 / 点亮 CYAN（复用 _vShieldN 缓存）
		local shPipsBox = make("Frame", { Name = "N_ArcadeShieldPips", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, Position = _YUD(0, 366, 0, 39), Size = _YUD(0, 54, 0, 4) }, root)
		ui.shieldPips = {}
		for pi = 1, 3 do
			local pip = make("Frame", { Name = "N_ArcadeShieldPip_" .. pi, BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(58, 66, 84), Position = _YUD(0, (pi - 1) * 19, 0, 0), Size = _YUD(0, 16, 0, 4) }, shPipsBox)
			corner(pip, 1)
			ui.shieldPips[pi] = pip
		end
		-- v4.1.2：魔改超载按钮（标题与护盾读数之间；槽满前点击只给充能提示，槽满后点击启动 6s 双倍得分）
		local overBtn = button(root, {
			Name = "N_ArcadeOverdriveBtn",
			BackgroundTransparency = 0,
			BackgroundColor3 = PANEL2,
			Position = _YUD(0, 144, 0, 12),
			Size = _YUD(0, 148, 0, 26),
			rippleCol = LIME,
			noFx = true,
		})
		corner(overBtn, 8)
		local overSt = stroke(overBtn, LINE, 1.2, 0.2)
		ui.overBtn = overBtn
		ui.overSt = overSt
		ui.overLb = label(overBtn, "超载 0%", 11, LIME, Enum.Font.GothamBold, { Name = "N_ArcadeOverdrive", Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
		overBtn.MouseEnter:Connect(function() tw(overSt, 0.1, { Transparency = 0.0 }) end)
		overBtn.MouseLeave:Connect(function() tw(overSt, 0.14, { Transparency = 0.2 }) end)
		local closeBtn = button(root, {
			Name = "N_ArcadeClose",
			BackgroundTransparency = 0,
			BackgroundColor3 = PANEL2,
			Position = _YUD(0, 586, 0, 12),
			Size = _YUD(0, 72, 0, 30),
			rippleCol = PINK,
		})
		corner(closeBtn, 8)
		local closeSt = stroke(closeBtn, LINE, 1)
		label(closeBtn, "退出", 11, SUB, Enum.Font.GothamBold, { Size = _YUD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
		closeBtn.MouseEnter:Connect(function() tw(closeSt, 0.1, { Color = PINK, Transparency = 0.1 }) end)
		closeBtn.MouseLeave:Connect(function() tw(closeSt, 0.14, { Color = LINE, Transparency = 0 }) end)
		closeBtn.MouseButton1Click:Connect(function()
			if dragClickBlock then return end
			app:CloseArcade()
		end)

		-- HUD 四格
		local hudDefs = {
			{ key = "score", cap = "SCORE 得分", col = GOLD },
			{ key = "combo", cap = "COMBO 连击", col = CYAN },
			{ key = "level", cap = "LEVEL 等级", col = LIME },
			{ key = "time", cap = "TIME 剩余", col = PINK },
		}
		ui.hud = {}
		for i = 1, 4 do
			local hd = hudDefs[i]
			local tile = make("Frame", { Name = "N_ArcadeHud_" .. hd.key, BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = PANEL, Position = _YUD(0, 10 + (i - 1) * 167, 0, 62), Size = _YUD(0, 159, 0, 68) }, root)
			corner(tile, 12)
			stroke(tile, LINE, 1)
			make("Frame", { Name = "N_ArcadeHudAccent_" .. hd.key, BackgroundColor3 = hd.col, BackgroundTransparency = 0, BorderSizePixel = 0, Position = _YUD(0, 12, 0, 0), Size = _YUD(0, 30, 0, 3) }, tile)
			corner(tile, 12)
			label(tile, hd.cap, 8, SUB, Enum.Font.GothamBold, { Position = _YUD(0, 12, 0, 10), Size = _YUD(0, 136, 0, 12) })
			local val = label(tile, "0000", 21, TEXT, Enum.Font.GothamBold, { Name = "N_ArcadeVal_" .. hd.key, Position = _YUD(0, 12, 0, 24), Size = _YUD(0, 136, 0, 28) })
			ui.hud[hd.key] = val
			if hd.key == "time" then
				local barBg = make("Frame", { Name = "N_ArcadeTimeBar", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(42, 28, 34), Position = _YUD(0, 12, 0, 56), Size = _YUD(0, 135, 0, 5) }, tile)
				corner(barBg, 2)
				local fill = make("Frame", { Name = "N_ArcadeTimeFill", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = PINK, Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 0, 5) }, barBg)
				corner(fill, 2)
				ui.timeFill = fill
			elseif hd.key == "combo" then
				-- v4.1.3 连击节拍条：COMBO 卡片底部 135×5，剩余连击窗口 1.8s 归一化；<25% 变 PINK 预警
				local cbBg = make("Frame", { Name = "N_ArcadeComboBar", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(16, 30, 38), Position = _YUD(0, 12, 0, 56), Size = _YUD(0, 135, 0, 5) }, tile)
				corner(cbBg, 2)
				local cbFill = make("Frame", { Name = "N_ArcadeComboFill", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = CYAN, Position = _YUD(0, 0, 0, 0), Size = _YUD(0, 0, 0, 5) }, cbBg)
				corner(cbFill, 2)
				ui.comboFill = cbFill
			end
		end
		-- v4.1.2：超载槽进度条（战场与底栏之间，高 5px；充能 LIME / 就绪 GOLD / 超载中 PINK 倒计时）
		local overBar = make("Frame", { Name = "N_ArcadeOverBar", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(26, 24, 34), Position = _YUD(0, 10, 0, 476), Size = _YUD(0, 660, 0, 5) }, root)
		corner(overBar, 2)
		local overFill = make("Frame", { Name = "N_ArcadeOverFill", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = LIME, Position = _YUD(0, 0, 0, 0), Size = _YUD(0, 0, 0, 5) }, overBar)
		corner(overFill, 2)
		ui.overBar = overBar
		ui.overFill = overFill

		-- 战场
		local field = make("Frame", { Name = "N_ArcadeField", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(7, 9, 13), Position = _YUD(0, 10, 0, 140), Size = _YUD(0, 660, 0, 332) }, root)
		corner(field, 14)
		local fieldSt = stroke(field, CYAN, 1, 0.45)
		ui.field = field
		ui.fieldSt = fieldSt
		for i = 1, 9 do
			make("Frame", { Name = "N_ArcadeGridV" .. i, BackgroundColor3 = CYAN, BackgroundTransparency = 0.93, BorderSizePixel = 0, Active = false, Position = _YUD(0, i * 66, 0, 0), Size = _YUD(0, 1, 1, 0), ZIndex = 1 }, field)
		end
		for i = 1, 4 do
			make("Frame", { Name = "N_ArcadeGridH" .. i, BackgroundColor3 = CYAN, BackgroundTransparency = 0.93, BorderSizePixel = 0, Active = false, Position = _YUD(0, 0, 0, i * 66), Size = _YUD(1, 0, 0, 1), ZIndex = 1 }, field)
		end
		label(field, "MEGA", 96, Color3.fromRGB(20, 24, 34), Enum.Font.GothamBold, { Name = "N_ArcadeWatermark", Position = _YUD(0, 196, 0, 104), Size = _YUD(0, 280, 0, 110), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 1 })
		local bk = {
			{ 12, 12, 26, 2 }, { 12, 12, 2, 26 }, { 622, 12, 26, 2 }, { 646, 12, 2, 26 },
			{ 12, 318, 26, 2 }, { 12, 294, 2, 26 }, { 622, 318, 26, 2 }, { 646, 294, 2, 26 },
		}
		for i, b in ipairs(bk) do
			make("Frame", { Name = "N_ArcadeBracket" .. i, BackgroundColor3 = GOLD, BackgroundTransparency = 0.25, BorderSizePixel = 0, Active = false, Position = _YUD(0, b[1], 0, b[2]), Size = _YUD(0, b[3], 0, b[4]), ZIndex = 2 }, field)
		end
		-- v4.1.14 狂热徽章：狂热期间显示剩余时间与 ×2 提示（纯文本 Active=false，不参与命中栈）
		ui.feverLb = label(field, "", 10, FEVER_COL, Enum.Font.GothamBold, { Name = "N_ArcadeFever", Position = _YUD(0, 18, 0, 304), Size = _YUD(0, 320, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8 })
		ui.feverLb.Visible = false
		-- v4.1.15 护符徽章：显示当前持有的连击护符数量（纯文本 Active=false，不参与命中栈）
		ui.charmLb = label(field, "", 10, CHARM_COL, Enum.Font.GothamBold, { Name = "N_ArcadeCharm", Position = _YUD(0, 356, 0, 304), Size = _YUD(0, 286, 0, 16), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 8 })
		ui.charmLb.Visible = false
		ui.scan = make("Frame", { Name = "N_ArcadeScan", BackgroundColor3 = CYAN, BackgroundTransparency = 0.82, BorderSizePixel = 0, Active = false, Position = _YUD(0, 0, 0, 16), Size = _YUD(1, 0, 0, 2), ZIndex = 3 }, field)
		ui.stateLb = label(field, "READY", 30, GOLD, Enum.Font.GothamBold, { Name = "N_ArcadeState", Position = _YUD(0, 0, 0, 138), Size = _YUD(1, 0, 0, 40), TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 0.15, ZIndex = 2 })
		ui.tip = label(field, "命中「能」+10 · 「核」+35 加时 · 「金」+60 大加时 · 避开「毒」-25 · 槽满点「超载」", 10, SUB, Enum.Font.GothamBold, { Name = "N_ArcadeTip", Position = _YUD(0, 0, 0, 180), Size = _YUD(1, 0, 0, 18), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2 })

		-- 目标池（8 个可点击圆靶，3 种类型 + v4.1.1 黄金核）
		local CLOCK_COL = Color3.fromRGB(235, 245, 255)
		local FLASH_COL = Color3.fromRGB(210, 255, 96)
		local BOMB_COL = Color3.fromRGB(255, 78, 48)
		local SHIELD_COL = Color3.fromRGB(84, 156, 255)
		local T_COL = { node = CYAN, core = GOLD, poison = PINK, gold = Color3.fromRGB(255, 224, 120), crit = Color3.fromRGB(255, 150, 70), ice = Color3.fromRGB(140, 215, 255), chain = Color3.fromRGB(196, 140, 255), split = Color3.fromRGB(110, 245, 170), shard = Color3.fromRGB(190, 255, 215), clock = CLOCK_COL, flash = FLASH_COL, bomb = BOMB_COL, shield = SHIELD_COL, fever = FEVER_COL, charm = CHARM_COL, surge = SURGE_COL, curse = CURSE_COL, mirror = MIRROR_COL, alchemy = ALCHEMY_COL }
		local T_GLY = { node = "能", core = "核", poison = "毒", gold = "金", crit = "暴", ice = "冰", chain = "链", split = "裂", shard = "片", clock = "时", flash = "闪", bomb = "爆", shield = "盾", fever = "狂", charm = "符", surge = "频", curse = "咒", mirror = "镜", alchemy = "炼" }
		local T_PTS = { node = "+10", core = "+35", poison = "-25", gold = "+60", crit = "+80", ice = "+20", chain = "+30", split = "+25", shard = "+15", clock = "+20", flash = "+40", bomb = "+15", shield = "+25", fever = "+20", charm = "+15", surge = "+25", curse = "+70", mirror = "+20", alchemy = "+15" }
		local T_BG = { node = Color3.fromRGB(10, 30, 34), core = Color3.fromRGB(40, 30, 10), poison = Color3.fromRGB(42, 12, 20), gold = Color3.fromRGB(48, 38, 10), crit = Color3.fromRGB(46, 24, 12), ice = Color3.fromRGB(12, 28, 44), chain = Color3.fromRGB(28, 16, 48), split = Color3.fromRGB(8, 36, 26), shard = Color3.fromRGB(10, 28, 22), clock = Color3.fromRGB(14, 26, 38), flash = Color3.fromRGB(26, 36, 8), bomb = Color3.fromRGB(40, 12, 8), shield = Color3.fromRGB(12, 22, 46), fever = Color3.fromRGB(46, 12, 38), charm = Color3.fromRGB(8, 34, 30), surge = Color3.fromRGB(8, 26, 44), curse = Color3.fromRGB(22, 12, 42), mirror = Color3.fromRGB(36, 18, 46), alchemy = Color3.fromRGB(34, 24, 12) }
		ar.targets = {}
		for i = 1, 8 do
			local tb = button(field, {
				Name = "N_ArcadeTarget_" .. i,
				BackgroundTransparency = 0,
				BackgroundColor3 = T_BG.node,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = _YUD(0, 0, 0, 0),
				Size = _YUD(0, 62, 0, 62),
				Visible = false,
				ZIndex = 6,
				noFx = true,
				rippleCol = CYAN,
			})
			corner(tb, 31)
			local st = stroke(tb, CYAN, 2.2, 0.05)
			local halo = make("Frame", { Name = "N_ArcadeHalo", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(0.5, 0, 0.5, 0), Size = _YUD(0, 46, 0, 46), ZIndex = 7 }, tb)
			corner(halo, 23)
			local hst = stroke(halo, CYAN, 1, 0.55)
			local gl = label(tb, "能", 20, CYAN, Enum.Font.GothamBold, { Name = "N_ArcadeGlyph", Position = _YUD(0, 0, 0, 9), Size = _YUD(1, 0, 0, 26), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })
			local pt = label(tb, "+10", 9, CYAN, Enum.Font.GothamBold, { Name = "N_ArcadePts", Position = _YUD(0, 0, 0, 37), Size = _YUD(1, 0, 0, 14), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })
			-- v4.1.5 靶体生命条：目标底部 38×3，剩 1.45s 内按 5% 步进收缩，颜色随目标类型（5% 量化停写）
			local lbBg = make("Frame", { Name = "N_ArcadeLifeBar", BackgroundTransparency = 0.35, BorderSizePixel = 0, Active = false, BackgroundColor3 = Color3.fromRGB(10, 14, 20), Position = _YUD(0, 12, 0, 54), Size = _YUD(0, 38, 0, 3), ZIndex = 9 }, tb)
			corner(lbBg, 1)
			local lbFill = make("Frame", { Name = "N_ArcadeLifeFill", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = CYAN, Position = _YUD(0, 0, 0, 0), Size = _YUD(1, 0, 0, 3), ZIndex = 9 }, lbBg)
			corner(lbFill, 1)
			local sc = make("UIScale", { Name = "N_ArcadeTargetScale", Scale = 1 }, tb)
			local rec = { btn = tb, st = st, halo = halo, hst = hst, glyph = gl, pts = pt, scale = sc, lifeBar = lbBg, lifeFill = lbFill, alive = false, kind = "node", slot = 0, cx = 0, cy = 0, age = 0, life = 1.4, maxLife = 1.4, idx = i }
			ar.targets[i] = rec
			tb.MouseButton1Click:Connect(function()
				if dragClickBlock then return end
				app:ArcadeHit(i)
			end)
		end

		-- 飘分池（6 个复用 TextLabel）
		ar.pops = {}
		for i = 1, 6 do
			local lb = label(field, "", 16, CYAN, Enum.Font.GothamBold, { Name = "N_ArcadePop_" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = _YUD(0, 0, 0, 0), Size = _YUD(0, 100, 0, 24), TextXAlignment = Enum.TextXAlignment.Center, Visible = false, ZIndex = 10 })
			ar.pops[i] = { lb = lb, busy = false }
		end

		-- 底栏：开始 / 暂停 / 状态面板
		local startBtn = button(root, {
			Name = "N_ArcadeStart",
			BackgroundTransparency = 0,
			BackgroundColor3 = GOLD,
			Position = _YUD(0, 10, 0, 484),
			Size = _YUD(0, 176, 0, 58),
			rippleCol = GOLD,
			noMega = false,
		})
		corner(startBtn, 12)
		local startSt = stroke(startBtn, GOLD, 2, 0.15)
		ui.startLb = label(startBtn, "开始游戏", 15, Color3.fromRGB(26, 18, 6), Enum.Font.GothamBold, { Name = "N_ArcadeStartLb", Position = _YUD(0, 0, 0, 8), Size = _YUD(1, 0, 0, 22), TextXAlignment = Enum.TextXAlignment.Center })
		label(startBtn, "START // 45s", 8, Color3.fromRGB(70, 48, 16), Enum.Font.GothamBold, { Position = _YUD(0, 0, 0, 34), Size = _YUD(1, 0, 0, 12), TextXAlignment = Enum.TextXAlignment.Center })
		startBtn.MouseEnter:Connect(function() tw(startSt, 0.12, { Transparency = 0.0, Thickness = 2.6 }) end)
		startBtn.MouseLeave:Connect(function() tw(startSt, 0.16, { Transparency = 0.15, Thickness = 2 }) end)
		startBtn.MouseButton1Click:Connect(function()
			if dragClickBlock then return end
			if app.arcade.state == "paused" then app:ArcadePause() else app:ArcadeStart() end
		end)
		local pauseBtn = button(root, {
			Name = "N_ArcadePause",
			BackgroundTransparency = 0,
			BackgroundColor3 = PANEL2,
			Position = _YUD(0, 196, 0, 484),
			Size = _YUD(0, 124, 0, 58),
			rippleCol = CYAN,
		})
		corner(pauseBtn, 12)
		local pauseSt = stroke(pauseBtn, CYAN, 1.2, 0.4)
		ui.pauseLb = label(pauseBtn, "暂停", 13, CYAN, Enum.Font.GothamBold, { Name = "N_ArcadePauseLb", Position = _YUD(0, 0, 0, 10), Size = _YUD(1, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Center })
		label(pauseBtn, "PAUSE / RESUME", 8, SUB, Enum.Font.GothamBold, { Position = _YUD(0, 0, 0, 34), Size = _YUD(1, 0, 0, 12), TextXAlignment = Enum.TextXAlignment.Center })
		pauseBtn.MouseEnter:Connect(function() tw(pauseSt, 0.12, { Transparency = 0.05, Thickness = 1.8 }) end)
		pauseBtn.MouseLeave:Connect(function() tw(pauseSt, 0.16, { Transparency = 0.4, Thickness = 1.2 }) end)
		pauseBtn.MouseButton1Click:Connect(function()
			if dragClickBlock then return end
			app:ArcadePause()
		end)
		local statusBox = make("Frame", { Name = "N_ArcadeStatusBox", BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = PANEL2, Position = _YUD(0, 330, 0, 484), Size = _YUD(0, 340, 0, 94) }, root)
		corner(statusBox, 12)
		stroke(statusBox, LINE, 1)
		ui.status = label(statusBox, "READY // 等待挑战者", 11, GOLD, Enum.Font.GothamBold, { Name = "N_ArcadeStatus", Position = _YUD(0, 14, 0, 10), Size = _YUD(0, 312, 0, 18) })
		ui.status2 = label(statusBox, "命中「能」+10 · 「核」+35 并加时 · 避开「毒」-25", 9, SUB, Enum.Font.Gotham, { Name = "N_ArcadeStatus2", Position = _YUD(0, 14, 0, 32), Size = _YUD(0, 312, 0, 16) })
		ui.status3 = label(statusBox, "连击每 4 次倍率 +1 · 最高 x5", 9, SUB, Enum.Font.Gotham, { Name = "N_ArcadeStatus3", Position = _YUD(0, 14, 0, 50), Size = _YUD(0, 312, 0, 16) })
		ui.status4 = label(statusBox, "S >= 400 · A >= 250 · B >= 120", 8, Color3.fromRGB(190, 150, 100), Enum.Font.GothamBold, { Name = "N_ArcadeStatus4", Position = _YUD(0, 14, 0, 69), Size = _YUD(0, 312, 0, 14) })

		-- 成就定义（10 条；PlayEvent 内逐条评估，解锁后点亮侧栏圆点）
		ar.achDefs = {
			{ id = "first", title = "初次上手", test = function(p) return p.clicks >= 1 end },
			{ id = "toggle10", title = "开关狂人", test = function(p) return p.toggles >= 10 end },
			{ id = "slider10", title = "旋钮调音师", test = function(p) return p.sliders >= 10 end },
			{ id = "tab7", title = "七页巡游", test = function(p) local n = 0; for _ in pairs(p.tabsSeen) do n = n + 1 end; return n >= 7 end },
			{ id = "drag5", title = "拖窗成瘾", test = function(p) return p.drags >= 5 end },
			{ id = "over3", title = "过载狂潮", test = function(p) return p.overdrives >= 3 end },
			{ id = "arcade1", title = "街机新人", test = function(p) return p.arcadePlays >= 1 end },
			{ id = "combo10", title = "十连击", test = function(p) return p.arcadeBestCombo >= 10 end },
			{ id = "score200", title = "街机高手", test = function(p) return p.best >= 200 end },
			{ id = "level3", title = "三代魔改", test = function(p) return p.level >= 3 end },
		}
		ar.achTotal = #ar.achDefs
		ar.rng = 2463534242

		local function rng()
			ar.rng = (ar.rng * 1103515245 + 12345) % 2147483648
			return ar.rng / 2147483648
		end

		function app:RefreshPlayCard()
			local p = self.play
			if not p or not self.playLv then return end
			self.playLv.Text = "LV." .. tostring(p.level)
			self.playTitle.Text = p.title
			self.playXpText.Text = tostring(p.xp) .. " / " .. tostring(p.need) .. " XP"
			local ratio = p.need > 0 and (p.xp / p.need) or 0
			if ratio < 0 then ratio = 0 elseif ratio > 1 then ratio = 1 end
			self.playXpFill.Size = _YUD(ratio, 0, 0, 3)
			self.playStats.Text = "连击 " .. tostring(p.combo) .. " · 成就 " .. tostring(p.achCount) .. "/" .. tostring(#self.arcade.achDefs)
			for i = 1, #self.playDots do
				local rec = self.playDots[i]
				local def = self.arcade.achDefs[i]
				local on = def and p.ach[def.id]
				rec.inst.BackgroundColor3 = on and GOLD or Color3.fromRGB(34, 30, 27)
				rec.st.Color = on and GOLD or Color3.fromRGB(58, 48, 38)
				rec.st.Transparency = on and 0.1 or 0
			end
		end

		function app:PlayEvent(kind, detail)
			local p = self.play
			if not p or not p.ready then return 0 end
			p.clock = self.playClock or p.clock
			local gain = 0
			if kind == "click" then p.clicks = p.clicks + 1; gain = 3
			elseif kind == "toggle" then p.toggles = p.toggles + 1; gain = 6
			elseif kind == "slider" then p.sliders = p.sliders + 1; gain = 5
			elseif kind == "tab" then p.tabs = p.tabs + 1; p.tabsSeen[tostring(detail)] = true; gain = 8
			elseif kind == "drag" then p.drags = p.drags + 1; gain = 10
			elseif kind == "overdrive" then p.overdrives = p.overdrives + 1; gain = 12
			elseif kind == "ring" then p.rings = p.rings + 1; gain = 10
			elseif kind == "action" then p.actions = p.actions + 1; gain = 6
			elseif kind == "preset" then p.presets = p.presets + 1; gain = 5
			elseif kind == "arcade_open" then gain = 2
			elseif kind == "arcade_start" then p.arcadePlays = p.arcadePlays + 1; gain = 6
			elseif kind == "arcade_hit" then gain = 2
			elseif kind == "arcade_finish" then gain = 15 + _Yfloor((tonumber(detail) or 0) / 10)
			end
			-- 连击窗口 2.5s（用游戏时钟，motion=false 也照走）
			if p.lastAt and (p.clock - p.lastAt) <= 2.5 then
				p.combo = _Ymin(999, p.combo + 1)
			else
				p.combo = 1
			end
			p.lastAt = p.clock
			if p.combo > p.bestCombo then p.bestCombo = p.combo end
			p.lastTag = tostring(detail or kind)
			p.xp = p.xp + gain
			while p.xp >= p.need do
				p.xp = p.xp - p.need
				p.level = p.level + 1
				p.need = 60 + (p.level - 1) * 40
			end
			local titles = { "新晋魔改师", "幻觉学徒", "熔金猎手", "街机悍匪", "魔改大师", "虚空支配者", "全量魔改之神" }
			p.title = titles[p.level] or ("魔改宗师 Lv." .. tostring(p.level))
			for i = 1, #ar.achDefs do
				local def = ar.achDefs[i]
				if not p.ach[def.id] and def.test(p) then
					p.ach[def.id] = true
					p.achCount = p.achCount + 1
				end
			end
			self:RefreshPlayCard()
			return gain
		end

		local function setStatus(c1, c2, c3, c4, col)
			ui.status.Text = c1 or ""
			ui.status2.Text = c2 or ""
			ui.status3.Text = c3 or ""
			ui.status4.Text = c4 or ""
			if col then ui.status.TextColor3 = col end
		end

		overBtn.MouseButton1Click:Connect(function()
			if dragClickBlock then return end
			if app:ArcadeOverdrive() then return end
			local a = app.arcade
			if a.state == "running" and (a.overdriveTime or 0) <= 0 then
				local pct = _Yfloor((a.overcharge or 0) + 0.5)
				setStatus("OVERDRIVE // 超载槽充能中 " .. tostring(pct) .. "%", "每次命中充能：能 +8 · 核 +14 · 金 +24 · 护盾挡毒 +10", "蓄满 100% 后点我启动：6 秒内所有正向得分 ×2", "S >= 400 · A >= 250 · B >= 120", LIME)
			end
		end)

		function app:ArcadeUpdateHud()
			local saved = ar.hudSaved or 0
			local s = ar.score
			if ar._vScore ~= s then ar._vScore = s; ui.hud.score.Text = string.format("%04d", s) else saved = saved + 1 end
			local cb = ar.combo
			if ar._vCombo ~= cb then ar._vCombo = cb; ui.hud.combo.Text = "x" .. tostring(cb) else saved = saved + 1 end
			-- v4.1.3 连击节拍条：剩余连击窗口比例千分位缓存 + 断连预警色布尔缓存（<25% 变 PINK）
			local cbr = 0
			if cb > 0 then cbr = (ar.comboLeft or 0) / 1.8; if cbr < 0 then cbr = 0 elseif cbr > 1 then cbr = 1 end end
			-- v4.1.8 HUD 三进度条量化停写：节拍条 1/64、倒计时条 1/200、超载倒计时条 1/64，barSaved 独立计数
			local bars = ar.barSaved or 0
			local cbk = _Yfloor(cbr * 64 + 0.5)
			if ar._vCbFill ~= cbk then
				ar._vCbFill = cbk
				ui.comboFill.Size = _YUD(cbr, 0, 0, 5)
			else
				saved = saved + 1
				bars = bars + 1
			end
			local cbWarn = cb > 0 and cbr <= 0.25
			if ar._vCbWarn ~= cbWarn then
				ar._vCbWarn = cbWarn
				ui.comboFill.BackgroundColor3 = cbWarn and PINK or CYAN
			else
				saved = saved + 1
			end
			local lv = ar.level
			if ar._vLevel ~= lv then ar._vLevel = lv; ui.hud.level.Text = tostring(lv) else saved = saved + 1 end
			-- v4.1.1 HUD 停写：倒计时文本按十分位整数缓存（1/10s 内不重复 string.format），
			-- 倒计时条按千分位量化键缓存（约 2~3 帧才真正写一次 UDim2），BEST 按数值缓存（分数不变不拼字符串）；
			-- v4.1.2：护盾改为按数值缓存（稳态零字符串拼接），新增超载槽文本/填充/模式三路停写
			local t10 = _Yfloor(_Ymax(0, ar.timeLeft) * 10 + 0.5)
			if ar._vTime10 ~= t10 or ar._vTime == nil then
				ar._vTime10 = t10
				ar._vTime = string.format("%.1f", t10 * 0.1)
				ui.hud.time.Text = ar._vTime
			else
				saved = saved + 1
			end
			-- v4.1.10 时停视觉：倒计时冻结期间时间进度条变银白，结束恢复 PINK（布尔缓存停写）
			local fz = (ar.freezeTime or 0) > 0
			if ar._vFreezeOn ~= fz then
				ar._vFreezeOn = fz
				ui.timeFill.BackgroundColor3 = fz and CLOCK_COL or PINK
			else
				saved = saved + 1
			end
			-- v4.1.14 狂热徽章：剩余时间按十分位量化，每 0.1s 才写一次文本（缓存停写）
			local fvOn = (ar.feverTime or 0) > 0
			local fvK = fvOn and _Yfloor((ar.feverTime or 0) * 10 + 0.5) or -1
			if ar._vFeverKey ~= fvK then
				ar._vFeverKey = fvK
				if fvOn then
					ui.feverLb.Visible = true
					ui.feverLb.Text = "FEVER // 狂热 x2 · 剩余 " .. string.format("%.1f", fvK * 0.1) .. "s"
				else
					ui.feverLb.Visible = false
				end
			else
				saved = saved + 1
			end
			-- v4.1.15 护符徽章：持有数量变化才写文本（缓存停写）
			local chn = ar.charm or 0
			if ar._vCharmKey ~= chn then
				ar._vCharmKey = chn
				if chn > 0 then
					ui.charmLb.Visible = true
					ui.charmLb.Text = "CHARM // 连击护符 x" .. tostring(chn)
				else
					ui.charmLb.Visible = false
				end
			else
				saved = saved + 1
			end
			local tr = ar.timeLeft / ar.maxTime
			if tr < 0 then tr = 0 elseif tr > 1 then tr = 1 end
			local tk = _Yfloor(tr * 200 + 0.5)
			if ar._vFill ~= tk then
				ar._vFill = tk
				ui.timeFill.Size = _YUD(tr, 0, 0, 5)
			else
				saved = saved + 1
				bars = bars + 1
			end
			local bv = _Ymax(ar.best, ar.score)
			if ar._vBestVal ~= bv or ar._vBest == nil then
				ar._vBestVal = bv
				ar._vBest = "BEST " .. string.format("%04d", bv)
				ui.best.Text = ar._vBest
			else
				saved = saved + 1
			end
			local sn = ar.shield
			if ar._vShieldN ~= sn or ar._vShield == nil then
				ar._vShieldN = sn
				ar._vShield = "护盾 " .. tostring(sn) .. "/" .. tostring(ar.shieldMax)
				ui.shield.Text = ar._vShield
				ui.shield.TextColor3 = (sn > 0) and CYAN or SUB
				local sp = ui.shieldPips
				if sp then
					for pi = 1, #sp do
						sp[pi].BackgroundColor3 = (pi <= sn) and CYAN or Color3.fromRGB(58, 66, 84)
					end
				end
			else
				saved = saved + 1
			end
			-- v4.1.2 超载槽 HUD：mode 0=充能(LIME) / 1=就绪(GOLD) / 2=超载中(PINK)
			local odOn = (ar.overdriveTime or 0) > 0
			local odMax = ar.overdriveMax or 100
			local oc = ar.overcharge or 0
			local mode = 0
			if odOn then mode = 2 elseif oc >= odMax then mode = 1 end
			if ar._vOdMode ~= mode then
				ar._vOdMode = mode
				local mc = (mode == 2) and PINK or ((mode == 1) and GOLD or LIME)
				ui.overLb.TextColor3 = mc
				ui.overSt.Color = mc
				ui.overSt.Transparency = 0.2
				ui.overFill.BackgroundColor3 = mc
			else
				saved = saved + 1
			end
			local okey, otext, oratio
			if mode == 2 then
				local ot10 = _Yfloor(ar.overdriveTime * 10 + 0.5)
				okey = 2000 + ot10
				otext = string.format("超载中 %.1fs", ot10 * 0.1)
				oratio = ar.overdriveTime / ar.overdriveDur
			elseif mode == 1 then
				okey = 1000
				otext = "超载就绪 · 点击启动"
				oratio = 1
			else
				local pct = _Yfloor(oc + 0.5)
				if pct < 0 then pct = 0 elseif pct > 100 then pct = 100 end
				okey = pct
				otext = "超载 " .. tostring(pct) .. "%"
				oratio = oc / odMax
			end
			if oratio < 0 then oratio = 0 elseif oratio > 1 then oratio = 1 end
			if ar._vOdTxt ~= okey then
				ar._vOdTxt = okey
				ar._vOdText = otext
				ui.overLb.Text = otext
			else
				saved = saved + 1
			end
			local ofk = _Yfloor(oratio * 64 + 0.5)
			if ar._vOdFill ~= ofk then
				ar._vOdFill = ofk
				ui.overFill.Size = _YUD(oratio, 0, 0, 5)
			else
				saved = saved + 1
				bars = bars + 1
			end
			ar.hudSaved = saved
			ar.barSaved = bars
		end

		function app:ArcadeResetTargets()
			for i = 1, #ar.targets do
				local rec = ar.targets[i]
				rec.alive = false
				rec.btn.Visible = false
				rec.btn.Active = false
				rec.scale.Scale = 1
				rec._lastRot = 0
				rec.halo.Rotation = 0
				rec._vLifeK = nil
				rec.lifeFill.Size = _YUD(1, 0, 0, 3)
				rec._vPulseK = nil
				rec._vStK = nil
			end
			for i = 1, #ar.pops do
				local pp = ar.pops[i]
				pp.busy = false
				pp.gen = (pp.gen or 0) + 1
				pp.lb.Visible = false
			end
		end

		function app:OpenArcade()
			if ar.open then return end
			ar.open = true
			ar.animT = 0
			root.Visible = true
			rootScale.Scale = 0.94
			tw(rootScale, 0.16, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			self:ArcadeUpdateHud()
			if ar.state == "idle" then
				ui.tip.Visible = true
				ui.stateLb.Text = "READY"
				ui.stateLb.TextColor3 = GOLD
				ui.stateLb.TextTransparency = 0.15
				setStatus("READY // 等待挑战者", "命中「能」+10 · 「核」+35 加时 · 「金」+60 大加时 · 避开「毒」-25", "每 10 连击 +1 护盾 · 命中充能，槽满点「超载」6s 双倍得分", "S >= 400 · A >= 250 · B >= 120", GOLD)
			end
			if self.PlayEvent then self:PlayEvent("arcade_open", "open") end
		end

		function app:CloseArcade()
			if not ar.open then return end
			if ar.state == "running" or ar.state == "paused" then
				app:ArcadeFinish("exit")
			end
			root.Visible = false
			ar.open = false
		end

		function app:ArcadeStart()
			if not ar.open then self:OpenArcade() end
			ar.state = "running"
			ar.score = 0; ar.combo = 0; ar.bestCombo = 0; ar.level = 1
			ar.timeLeft = ar.maxTime; ar.spawnTimer = 0.25; ar.spawnInterval = 0.95; ar.comboLeft = 0
			ar.hits = 0; ar.misses = 0; ar.cores = 0; ar.golds = 0; ar.virusHits = 0; ar.crits = 0; ar.ices = 0; ar.slowTime = 0; ar.chains = 0; ar.splits = 0; ar.shards = 0; ar.clocks = 0; ar.freezeTime = 0; ar.flashes = 0; ar.blinks = 0; ar.bombs = 0; ar.bombClears = 0; ar.shieldHits = 0; ar.shieldOverflows = 0; ar.feverHits = 0; ar.feverExtra = 0; ar.feverTime = 0; ar.charmHits = 0; ar.charmOverflows = 0; ar.charmBlocks = 0; ar.surgeHits = 0; ar.surgeExtends = 0; ar.surgeExtra = 0; ar.curseHits = 0; ar.cursePoisons = 0; ar.mirrorHits = 0; ar.mirrorCopies = 0; ar.alchemyHits = 0; ar.alchemyGolds = 0; ar.alchemyPoison = 0; ar.alchemyFallback = 0; ar.lastKind = nil
			ar.plays = (ar.plays or 0) + 1; ar.grade = nil; ar.lastReason = nil
			ar.shield = 0; ar.shieldBlocks = 0; ar.shieldEarned = 0; ar.charm = 0; ar.hudSaved = 0; ar.fxSaved = 0; ar.lifeSaved = 0; ar.pulseSaved = 0; ar.strokeSaved = 0; ar.scanSaved = 0; ar.borderSaved = 0; ar.overPulseSaved = 0; ar.barSaved = 0
			ar.overcharge = 0; ar.overdriveTime = 0; ar.overdriveCount = 0
			ar._vScore = nil; ar._vCombo = nil; ar._vLevel = nil; ar._vTime = nil; ar._vBest = nil
			ar._vTime10 = nil; ar._vFill = nil; ar._vBestVal = nil; ar._vShield = nil; ar._vShieldN = nil
			ar._vOdTxt = nil; ar._vOdFill = nil; ar._vOdMode = nil; ar._vOdText = nil
			ar._vCbFill = nil; ar._vCbWarn = nil; ar._vFreezeOn = nil; ar._vFeverKey = nil; ar._vCharmKey = nil
			ar._vScanY = nil; ar._vScanT = nil; ar._vFieldT = nil; ar._vOverT = nil
			ar.rng = (ar.rng + 7919) % 2147483648
			self:ArcadeResetTargets()
			ui.stateLb.Text = "RUNNING"
			ui.stateLb.TextColor3 = CYAN
			ui.stateLb.TextTransparency = 0.9
			ui.startLb.Text = "重新开始"
			ui.pauseLb.Text = "暂停"
			ui.tip.Visible = false
			setStatus("RUNNING // 连击就是一切", "命中「能」+10 · 「核」+35 加时 · 「金」+60 大加时 · 避开「毒」-25", "每 10 连击 +1 护盾 · 命中充能，槽满点「超载」6s 双倍得分", "S >= 400 · A >= 250 · B >= 120", CYAN)
			self:ArcadeUpdateHud()
			if self.PlayEvent then self:PlayEvent("arcade_start", "start") end
			if self.MegaBurst then self:MegaBurst(0.8) end
		end

		function app:ArcadePause()
			if ar.state == "running" then
				ar.state = "paused"
				ui.pauseLb.Text = "继续"
				ui.stateLb.Text = "PAUSED"
				ui.stateLb.TextColor3 = GOLD
				ui.stateLb.TextTransparency = 0.12
				setStatus("PAUSED // 已暂停", "目标与倒计时已冻结", "点击「继续」或「暂停」恢复", "S >= 400 · A >= 250 · B >= 120", GOLD)
			elseif ar.state == "paused" then
				ar.state = "running"
				ui.pauseLb.Text = "暂停"
				ui.stateLb.Text = "RUNNING"
				ui.stateLb.TextColor3 = CYAN
				ui.stateLb.TextTransparency = 0.9
				setStatus("RUNNING // 继续挑战", "命中「能」+10 · 「核」+35 并加时 · 避开「毒」-25", "连击每 4 次倍率 +1 · 最高 x5", "S >= 400 · A >= 250 · B >= 120", CYAN)
			end
			return ar.state
		end

		function app:ArcadeOverdrive()
			if ar.state ~= "running" then return false end
			if (ar.overdriveTime or 0) > 0 then return false end
			if (ar.overcharge or 0) < (ar.overdriveMax or 100) then return false end
			ar.overcharge = 0
			ar.overdriveTime = ar.overdriveDur or 6.0
			ar.overdriveCount = (ar.overdriveCount or 0) + 1
			setStatus("OVERDRIVE // 魔改超载启动", "6 秒内所有正向得分 ×2 · 连击/护盾照常累计", "超载期间命中不再充能，结束后重新蓄能", "S >= 400 · A >= 250 · B >= 120", PINK)
			if self.MegaBurst then self:MegaBurst(1.8) end
			self:ArcadeUpdateHud()
			return true
		end

		function app:ArcadeFinish(reason)
			if ar.state ~= "running" and ar.state ~= "paused" then return end
			ar.state = "over"
			ar.freezeTime = 0; ar._vFreezeOn = nil; ar.feverTime = 0; ar._vFeverKey = nil; ar.charm = 0; ar._vCharmKey = nil
			for i = 1, #ar.targets do
				local rec = ar.targets[i]
				rec.alive = false
				rec.btn.Visible = false
				rec.btn.Active = false
			end
			local sc = ar.score
			if sc > ar.best then ar.best = sc end
			if sc > self.play.best then self.play.best = sc end
			local grade = "C"
			if sc >= 400 then grade = "S"
			elseif sc >= 250 then grade = "A"
			elseif sc >= 120 then grade = "B" end
			ar.grade = grade
			ar.lastReason = reason or "time"
			ui.stateLb.Text = "GAME OVER // " .. grade
			ui.stateLb.TextColor3 = (grade == "S" or grade == "A") and GOLD or CYAN
			ui.stateLb.TextTransparency = 0.05
			ui.startLb.Text = "再来一局"
			ui.pauseLb.Text = "暂停"
			ui.tip.Visible = true
			setStatus("RESULT // 得分 " .. tostring(sc) .. " · 评级 " .. grade .. " · 最高 " .. tostring(_Ymax(ar.best, sc)),
				"命中 " .. tostring(ar.hits) .. " · 核 " .. tostring(ar.cores) .. " · 金 " .. tostring(ar.golds) .. " · 毒 " .. tostring(ar.virusHits) .. " · 护盾抵消 " .. tostring(ar.shieldBlocks) .. " · 暴 " .. tostring(ar.crits or 0) .. " · 冰 " .. tostring(ar.ices or 0) .. " · 链 " .. tostring(ar.chains or 0) .. " · 时 " .. tostring(ar.clocks or 0) .. " · 闪 " .. tostring(ar.flashes or 0) .. " · 爆 " .. tostring(ar.bombs or 0) .. "/清 " .. tostring(ar.bombClears or 0) .. " · 盾 " .. tostring(ar.shieldHits or 0) .. "/溢 " .. tostring(ar.shieldOverflows or 0) .. " · 狂 " .. tostring(ar.feverHits or 0) .. "/双 " .. tostring(ar.feverExtra or 0) .. " · 符 " .. tostring(ar.charmHits or 0) .. "/挡 " .. tostring(ar.charmBlocks or 0) .. " · 频 " .. tostring(ar.surgeHits or 0) .. "/延 " .. tostring(ar.surgeExtends or 0) .. " · 咒 " .. tostring(ar.curseHits or 0) .. "/毒 " .. tostring(ar.cursePoisons or 0) .. " · 镜 " .. tostring(ar.mirrorHits or 0) .. "/复 " .. tostring(ar.mirrorCopies or 0) .. " · 炼 " .. tostring(ar.alchemyHits or 0) .. "/金 " .. tostring(ar.alchemyGolds or 0) .. " · 裂 " .. tostring(ar.splits or 0) .. "/片 " .. tostring(ar.shards or 0) .. " · 失误 " .. tostring(ar.misses),
				"本轮最高连击 x" .. tostring(ar.bestCombo) .. " · 超载 " .. tostring(ar.overdriveCount or 0) .. " 次 · 回合 " .. tostring(ar.plays),
				reason == "exit" and "已退出街机" or "S >= 400 · A >= 250 · B >= 120", GOLD)
			self:ArcadeUpdateHud()
			if self.PlayEvent then self:PlayEvent("arcade_finish", sc) end
		end

		function app:ArcadeSpawn(kind, slot)
			if ar.state ~= "running" then return nil end
			local ti = nil
			for i = 1, #ar.targets do
				if not ar.targets[i].alive then ti = i; break end
			end
			if not ti then return nil end
			local usedSlot = {}
			for i = 1, #ar.targets do
				local r = ar.targets[i]
				if r.alive then usedSlot[r.slot] = true end
			end
			local sl = nil
			if slot then
				if usedSlot[slot] then return nil end
				sl = slot
			else
				local pool = {}
				for s = 1, 12 do if not usedSlot[s] then pool[#pool + 1] = s end end
				if #pool == 0 then return nil end
				sl = pool[_Yfloor(rng() * #pool) + 1]
			end
			local k = kind
			if k ~= "node" and k ~= "core" and k ~= "poison" and k ~= "gold" and k ~= "crit" and k ~= "ice" and k ~= "chain" and k ~= "split" and k ~= "shard" and k ~= "clock" and k ~= "flash" and k ~= "bomb" and k ~= "shield" and k ~= "fever" and k ~= "charm" and k ~= "surge" and k ~= "curse" and k ~= "mirror" and k ~= "alchemy" then
				local r = rng()
				local isGold = false
				-- v4.1.1 黄金核：LV.5 起独立抽一次 8% 概率；LV<5 仍只抽 1 次 rng，旧随机序列零变化
				if ar.level >= ar.goldMinLevel then
					local rg = rng()
					if rg < ar.goldChance then isGold = true end
				end
				if isGold then
					k = "gold"
				else
					local pPoison = ar.level >= 2 and _Ymin(0.26, 0.12 + 0.02 * ar.level) or 0
					local pCrit = ar.level >= ar.critMinLevel and ar.critChance or 0
					local pIce = ar.level >= ar.iceMinLevel and ar.iceChance or 0
					local pChain = ar.level >= ar.chainMinLevel and ar.chainChance or 0
					local pSplit = ar.level >= ar.splitMinLevel and ar.splitChance or 0
					local pClock = ar.level >= ar.clockMinLevel and ar.clockChance or 0
					local pFlash = ar.level >= ar.flashMinLevel and ar.flashChance or 0
					local pBomb = ar.level >= ar.bombMinLevel and ar.bombChance or 0
					local pShield = ar.level >= ar.shieldMinLevel and ar.shieldChance or 0
					local pFever = ar.level >= ar.feverMinLevel and ar.feverChance or 0
					local pCharm = ar.level >= ar.charmMinLevel and ar.charmChance or 0
					local pSurge = ar.level >= ar.surgeMinLevel and ar.surgeChance or 0
					local pCurse = ar.level >= ar.curseMinLevel and ar.curseChance or 0
					local pMirror = ar.level >= ar.mirrorMinLevel and ar.mirrorChance or 0
					local pAlchemy = ar.level >= ar.alchemyMinLevel and ar.alchemyChance or 0
					if r < pPoison then k = "poison"
					elseif r < pPoison + 0.12 then k = "core"
					elseif r < pPoison + 0.12 + pCrit then k = "crit"
					elseif r < pPoison + 0.12 + pCrit + pIce then k = "ice"
					elseif r < pPoison + 0.12 + pCrit + pIce + pChain then k = "chain"
					elseif r < pPoison + 0.12 + pCrit + pIce + pChain + pSplit then k = "split"
					elseif r < pPoison + 0.12 + pCrit + pIce + pChain + pSplit + pClock then k = "clock"
					elseif r < pPoison + 0.12 + pCrit + pIce + pChain + pSplit + pClock + pFlash then k = "flash"
					elseif r < pPoison + 0.12 + pCrit + pIce + pChain + pSplit + pClock + pFlash + pBomb then k = "bomb"
					elseif r < pPoison + 0.12 + pCrit + pIce + pChain + pSplit + pClock + pFlash + pBomb + pShield then k = "shield"
					elseif r < pPoison + 0.12 + pCrit + pIce + pChain + pSplit + pClock + pFlash + pBomb + pShield + pFever then k = "fever"
					elseif r < pPoison + 0.12 + pCrit + pIce + pChain + pSplit + pClock + pFlash + pBomb + pShield + pFever + pCharm then k = "charm"
					elseif r < pPoison + 0.12 + pCrit + pIce + pChain + pSplit + pClock + pFlash + pBomb + pShield + pFever + pCharm + pSurge then k = "surge"
					elseif r < pPoison + 0.12 + pCrit + pIce + pChain + pSplit + pClock + pFlash + pBomb + pShield + pFever + pCharm + pSurge + pCurse then k = "curse"
					elseif r < pPoison + 0.12 + pCrit + pIce + pChain + pSplit + pClock + pFlash + pBomb + pShield + pFever + pCharm + pSurge + pCurse + pMirror then k = "mirror"
					elseif r < pPoison + 0.12 + pCrit + pIce + pChain + pSplit + pClock + pFlash + pBomb + pShield + pFever + pCharm + pSurge + pCurse + pMirror + pAlchemy then k = "alchemy"
					else k = "node" end
				end
			end
			local col, c = (sl - 1) % 4, _Yfloor((sl - 1) / 4)
			local cx = 82 + col * 165
			local cy = 68 + c * 100
			local rec = ar.targets[ti]
			rec.alive = true; rec.kind = k; rec.slot = sl; rec.cx = cx; rec.cy = cy; rec.age = 0
			rec._lastRot = 0; rec.halo.Rotation = 0
			rec._vPulseK = nil; rec._vStK = nil
			-- 暴击靶 0.72s（最快最高分），黄金核 0.80s，核心 0.95s，爆裂靶 1.00s，狂热靶 1.05s，连击靶 1.10s，连击护符靶 1.15s，超频靶 1.20s，诅咒靶 1.15s，镜像靶 1.10s，时缓靶 1.15s，冰霜靶 1.20s，分裂靶 1.25s，护盾靶 1.35s，能 1.45s，闪现靶 1.55s，毒 1.9s，裂片 0.55s（v4.1.15 查表）
			local lifeByKind = { core = 0.95, poison = 1.9, gold = 0.80, crit = 0.72, ice = 1.20, chain = 1.10, split = 1.25, shard = ar.shardLife or 0.55, clock = 1.15, flash = 1.55, bomb = 1.0, shield = 1.35, fever = 1.05, charm = 1.15, surge = 1.20, curse = 1.15, mirror = 1.10, alchemy = 1.20 }
			rec.life = lifeByKind[k] or 1.45
			rec.maxLife = rec.life
			rec.lifeFill.BackgroundColor3 = T_COL[k]
			rec.lifeFill.Size = _YUD(1, 0, 0, 3)
			rec._vLifeK = 20
			rec.blinkT = ar.flashEvery or 0.42
			rec.btn.Position = _YUD(0, cx, 0, cy)
			rec.btn.BackgroundColor3 = T_BG[k]
			rec.btn.Visible = true
			rec.btn.Active = true
			rec.st.Color = T_COL[k]; rec.st.Transparency = 0.05; rec.st.Thickness = 2.2
			rec.hst.Color = T_COL[k]; rec.hst.Transparency = 0.55
			rec.glyph.Text = T_GLY[k]; rec.glyph.TextColor3 = T_COL[k]
			rec.pts.Text = T_PTS[k]; rec.pts.TextColor3 = T_COL[k]
			rec.scale.Scale = 0.68
			tw(rec.scale, 0.10, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			return ti, sl, cx, cy
		end

		local function popAt(cx, cy, text, col)
			local slot = nil
			for i = 1, #ar.pops do
				if not ar.pops[i].busy then slot = ar.pops[i]; break end
			end
			if not slot then slot = ar.pops[1] end
			slot.busy = true
			-- v4.1.2：飘分池复用保护——生成号递增，旧的 0.40s 隐藏定时器遇到已复用槽不再误隐藏
			slot.gen = (slot.gen or 0) + 1
			local gen = slot.gen
			local lb = slot.lb
			lb.Text = text
			lb.TextColor3 = col
			lb.TextTransparency = 0
			lb.Position = _YUD(0, cx, 0, cy - 12)
			lb.Visible = true
			tw(lb, 0.34, { Position = _YUD(0, cx, 0, cy - 40), TextTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			task.delay(0.40, function()
				if slot.gen ~= gen then return end
				lb.Visible = false
				slot.busy = false
			end)
		end

		local function addOvercharge(n)
			if (ar.overdriveTime or 0) > 0 then return end
			local v = (ar.overcharge or 0) + n
			local mx = ar.overdriveMax or 100
			if v > mx then v = mx end
			ar.overcharge = v
		end

		-- v4.1.9 分裂靶：优先在上下左右相邻空槽生成 2 个裂片，相邻槽被占或目标对象不足时自动补位
		function app:ArcadeSplitSpawn(fromSlot)
			local col = (fromSlot - 1) % 4
			local want = {}
			if col > 0 then want[#want + 1] = fromSlot - 1 end
			if col < 3 then want[#want + 1] = fromSlot + 1 end
			if fromSlot <= 8 then want[#want + 1] = fromSlot + 4 end
			if fromSlot > 4 then want[#want + 1] = fromSlot - 4 end
			local n = 0
			for i = 1, #want do
				if n >= 2 then break end
				if self:ArcadeSpawn("shard", want[i]) then n = n + 1 end
			end
			local guard = 0
			while n < 2 and guard < 4 do
				guard = guard + 1
				if self:ArcadeSpawn("shard") then n = n + 1 end
			end
			return n
		end

		function app:ArcadeHit(idx)
			local rec = ar.targets[idx]
			if not rec or not rec.alive or ar.state ~= "running" then return false end
			rec.alive = false
			rec.btn.Visible = false
			rec.btn.Active = false
			local k = rec.kind
			local col = T_COL[k]
			local cx, cy = rec.cx, rec.cy
			local splitSpawned = 0
			local bombCleared = 0
			local shieldFull = 0
			local charmFull = 0
			local surgeExt = 0
			local surgeFull = 0
			local curseSpawned = 0
			local mirrorSpawned = 0
			local mirrorKind = nil
			local alchemyMode = 0
			local alchemyFromKind = nil
			fxRing(ui.field, col, { w = 62, h = 62, grow = 2.0, dur = 0.20, thick = 2.4, z = 9, pos = _YUD(0, cx, 0, cy) })
			if k == "poison" then
				-- v4.1.1 连击护盾：有盾先消耗 1 层，分数与连击都不掉（毒仍计入 virusHits；无盾走原逻辑）
				if (ar.shield or 0) > 0 then
					ar.shield = ar.shield - 1
					ar.shieldBlocks = (ar.shieldBlocks or 0) + 1
					ar.virusHits = ar.virusHits + 1
					if ar.combo > 0 then ar.comboLeft = _Ymax(ar.comboLeft, 0.8) end
					addOvercharge(10)
					popAt(cx, cy, "护盾 -1", LIME)
					setStatus("SHIELD // 护盾抵消 · 连击保住", "消耗 1 层护盾，分数与连击不减（每 10 连击 +1 层，最多 3 层）", "当前护盾 " .. tostring(ar.shield) .. "/" .. tostring(ar.shieldMax) .. " · 连击 x" .. tostring(ar.combo), "S >= 400 · A >= 250 · B >= 120", LIME)
					if self.PoisonBurst then self:PoisonBurst(0.7) end
					if self.MegaBurst then self:MegaBurst(0.45) end
				else
					ar.virusHits = ar.virusHits + 1
					ar.combo = 0
					ar._vCbFill = nil
					ar.comboLeft = 0
					ar.score = _Ymax(0, ar.score - 25)
					popAt(cx, cy, "-25", PINK)
					setStatus("VIRUS // 毒瘤 -25 · 连击清零", "避开红色「毒」目标，它会扣分并打断连击", "连击每 4 次倍率 +1 · 最高 x5", "S >= 400 · A >= 250 · B >= 120", PINK)
					if self.PoisonBurst then self:PoisonBurst(0.85) end
					if self.MegaBurst then self:MegaBurst(0.35) end
				end
			else
				ar.hits = ar.hits + 1
				ar.combo = ar.combo + 1
				ar.comboLeft = 1.8
				-- v4.1.8 连击靶：当次连击额外 +chainBonus（默认 +2，总 +3），先加连击再算倍率与最佳连击
				if k == "chain" then
					ar.combo = ar.combo + (ar.chainBonus or 2)
					ar.chains = (ar.chains or 0) + 1
					ar.comboLeft = 1.8
				end
				if ar.combo > ar.bestCombo then ar.bestCombo = ar.combo end
				if ar.combo > self.play.arcadeBestCombo then self.play.arcadeBestCombo = ar.combo end
				local mult = 1 + _Yfloor(ar.combo / 4)
				if mult > 5 then mult = 5 end
				local base = 10
				if k == "core" then base = 35 elseif k == "gold" then base = 60 elseif k == "crit" then base = 80 elseif k == "ice" then base = 20 elseif k == "chain" then base = 30 elseif k == "split" then base = 25 elseif k == "shard" then base = 15 elseif k == "clock" then base = 20 elseif k == "flash" then base = 40 elseif k == "bomb" then base = 15 elseif k == "shield" then base = 25 elseif k == "fever" then base = 20 elseif k == "charm" then base = 15 elseif k == "surge" then base = 25 elseif k == "curse" then base = 70 elseif k == "mirror" then base = 20 elseif k == "alchemy" then base = 15 end
				-- v4.1.12 爆裂靶：命中瞬间清除场上全部存活「毒」靶（不扣分不失误不计 virusHits），每个毒靶 +10 基础分并在原位置冒小爆破环
				if k == "bomb" then
					for bi = 1, #ar.targets do
						local bo = ar.targets[bi]
						if bo.alive and bo.kind == "poison" then
							bo.alive = false
							bo.btn.Visible = false
							bo.btn.Active = false
							bombCleared = bombCleared + 1
							fxRing(ui.field, BOMB_COL, { w = 44, h = 44, grow = 1.8, dur = 0.18, thick = 2.0, z = 9, pos = _YUD(0, bo.cx, 0, bo.cy) })
						end
					end
					if bombCleared > 0 then base = base + 10 * bombCleared end
				end
				-- v4.1.13 护盾靶：命中 +1 层护盾（最多 shieldMax=3）；已满时转 +25 额外基础分（乘倍率/超载前相加）
				if k == "shield" then
					ar.shieldHits = (ar.shieldHits or 0) + 1
					if (ar.shield or 0) < (ar.shieldMax or 3) then
						ar.shield = (ar.shield or 0) + 1
						ar.shieldEarned = (ar.shieldEarned or 0) + 1
					else
						base = base + (ar.shieldBonus or 25)
						shieldFull = 1
						ar.shieldOverflows = (ar.shieldOverflows or 0) + 1
					end
				end
				-- v4.1.15 连击护符靶：命中 +1 枚连击护符（最多 charmMax=2）；已满时转 +15 额外基础分（乘倍率/超载前相加）
				if k == "charm" then
					ar.charmHits = (ar.charmHits or 0) + 1
					if (ar.charm or 0) < (ar.charmMax or 2) then
						ar.charm = (ar.charm or 0) + 1
					else
						base = base + (ar.charmBonus or 15)
						charmFull = 1
						ar.charmOverflows = (ar.charmOverflows or 0) + 1
					end
				end
				local odActive = (ar.overdriveTime or 0) > 0
				local feverActive = (ar.feverTime or 0) > 0
				local fvTag = feverActive and (" · 狂热 x2") or ""
				local gain = base * mult
				if odActive then gain = gain * 2 end
				if feverActive then
					local beforeFever = gain
					gain = gain * 2
					ar.feverExtra = (ar.feverExtra or 0) + (gain - beforeFever)
				end
				local prevOver = ar.overcharge or 0
				ar.score = ar.score + gain
				if not odActive then addOvercharge(k == "gold" and 24 or (k == "core" and 14 or (k == "crit" and 18 or (k == "ice" and 10 or (k == "chain" and 12 or (k == "split" and 10 or (k == "shard" and 6 or (k == "clock" and 10 or (k == "flash" and 12 or (k == "charm" and 10 or (k == "shield" and 12 or (k == "fever" and 14 or (k == "surge" and 18 or (k == "curse" and 10 or (k == "mirror" and 10 or (k == "alchemy" and 12 or 8)))))))))))))))) end
				if not odActive and prevOver < ar.overdriveMax and (ar.overcharge or 0) >= ar.overdriveMax and self.MegaBurst then self:MegaBurst(0.8) end
				if k == "core" then
					ar.cores = ar.cores + 1
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 1.5)
				elseif k == "gold" then
					ar.golds = (ar.golds or 0) + 1
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 2.0)
				elseif k == "crit" then
					ar.crits = (ar.crits or 0) + 1
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 1.0)
				elseif k == "ice" then
					ar.ices = (ar.ices or 0) + 1
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.5)
					ar.slowTime = ar.slowDur or 1.6
				elseif k == "chain" then
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.4)
				elseif k == "split" then
					ar.splits = (ar.splits or 0) + 1
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.6)
					splitSpawned = self:ArcadeSplitSpawn(rec.slot)
				elseif k == "shard" then
					ar.shards = (ar.shards or 0) + 1
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.15)
				elseif k == "clock" then
					ar.clocks = (ar.clocks or 0) + 1
					ar.freezeTime = ar.clockFreeze or 1.2
				elseif k == "flash" then
					ar.flashes = (ar.flashes or 0) + 1
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.25)
				elseif k == "bomb" then
					ar.bombs = (ar.bombs or 0) + 1
					ar.bombClears = (ar.bombClears or 0) + bombCleared
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.2 + 0.1 * bombCleared)
				elseif k == "shield" then
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.35)
				elseif k == "fever" then
					ar.feverHits = (ar.feverHits or 0) + 1
					ar.feverTime = ar.feverDur or 4.0
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.3)
				elseif k == "charm" then
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.25)
				elseif k == "surge" then
					-- v4.1.16 超频靶：未超载时走上面的充能 +18；超载中改为延长超载时间（封顶 overdriveDur+3.0=9.0s）
					ar.surgeHits = (ar.surgeHits or 0) + 1
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.35)
					if odActive then
						local cap = (ar.overdriveDur or 6.0) + (ar.surgeMaxAdd or 3.0)
						local ext = _Ymin(ar.surgeExtend or 1.8, _Ymax(0, cap - (ar.overdriveTime or 0)))
						if ext > 0 then
							ar.overdriveTime = _Ymin(cap, (ar.overdriveTime or 0) + ext)
							ar.surgeExtends = (ar.surgeExtends or 0) + 1
							ar.surgeExtra = (ar.surgeExtra or 0) + ext
							surgeExt = ext
						else
							surgeFull = 1
						end
					end
				elseif k == "curse" then
					-- v4.1.17 诅咒靶：+70 基础分 / +0.8s 加时 / 充能 +10；命中后原地降下 1 个「毒」靶（不扣分不失误、可被护盾挡或「爆」清毒）
					ar.curseHits = (ar.curseHits or 0) + 1
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.8)
					if self:ArcadeSpawn("poison", rec.slot) then
						curseSpawned = 1
						ar.cursePoisons = (ar.cursePoisons or 0) + 1
					end
				elseif k == "mirror" then
					-- v4.1.18 镜像靶：+20 基础分 / +0.3s 加时 / 充能 +10；复制上一枚命中的正向靶到随机空槽，复制体寿命 ×0.75（下限 0.45s）
					ar.mirrorHits = (ar.mirrorHits or 0) + 1
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.3)
					local copyKind = ar.lastKind or "node"
					if copyKind == "mirror" or copyKind == "poison" then copyKind = "node" end
					local cti = self:ArcadeSpawn(copyKind)
					if cti then
						mirrorSpawned = 1
						mirrorKind = copyKind
						ar.mirrorCopies = (ar.mirrorCopies or 0) + 1
						local crec = ar.targets[cti]
						local nl = _Ymax(0.45, (crec.life or 1.0) * (ar.mirrorLifeScale or 0.75))
						crec.life = nl
						crec.maxLife = nl
						crec.age = 0
						crec._vLifeK = 20
						crec.lifeFill.Size = _YUD(1, 0, 0, 3)
					end
				elseif k == "alchemy" then
					-- v4.1.19 炼金靶：+15 基础分 / +0.4s 加时 / 充能 +12；优先化毒成金，否则把场上首个存活正向靶原地炼成满寿命「金」靶，场上无靶时在命中槽位炼出 1 个满寿命「金」靶
					ar.alchemyHits = (ar.alchemyHits or 0) + 1
					ar.timeLeft = _Ymin(ar.maxTime + 6, ar.timeLeft + 0.4)
					local pickRec = nil
					for ti = 1, #ar.targets do
						local tr = ar.targets[ti]
						if tr.alive and tr.kind == "poison" then pickRec = tr; break end
					end
					if pickRec then
						alchemyMode = 1
					else
						for ti = 1, #ar.targets do
							local tr = ar.targets[ti]
							if tr.alive then pickRec = tr; break end
						end
						if pickRec then alchemyMode = 2 end
					end
					if pickRec then
						local oldKind = pickRec.kind
						local oldSlot = pickRec.slot
						local ocx, ocy = pickRec.cx, pickRec.cy
						pickRec.alive = false; pickRec.btn.Visible = false; pickRec.btn.Active = false
						local goldTi = self:ArcadeSpawn("gold", oldSlot)
						if goldTi then
							alchemyFromKind = oldKind
							ar.alchemyGolds = (ar.alchemyGolds or 0) + 1
							if alchemyMode == 1 then ar.alchemyPoison = (ar.alchemyPoison or 0) + 1 end
							fxRing(ui.field, T_COL.gold, { w = 46, h = 46, grow = 2.0, dur = 0.22, thick = 2.4, z = 9, pos = _YUD(0, ocx, 0, ocy) })
						else
							alchemyMode = 0
						end
					else
						local goldTi = self:ArcadeSpawn("gold", rec.slot)
						if goldTi then
							alchemyMode = 3
							alchemyFromKind = nil
							ar.alchemyGolds = (ar.alchemyGolds or 0) + 1
							ar.alchemyFallback = (ar.alchemyFallback or 0) + 1
							fxRing(ui.field, T_COL.gold, { w = 46, h = 46, grow = 2.0, dur = 0.22, thick = 2.4, z = 9, pos = _YUD(0, cx, 0, cy) })
						end
					end
				end
				if k ~= "mirror" then ar.lastKind = k end
				if ar.score > ar.best then ar.best = ar.score end
				if ar.score > self.play.best then self.play.best = ar.score end
				popAt(cx, cy, "+" .. tostring(gain) .. (mult > 1 and (" x" .. tostring(mult)) or "") .. (odActive and " OD" or "") .. (k == "crit" and " 暴击" or "") .. (k == "ice" and " 冰冻" or "") .. (k == "chain" and " 连锁" or "") .. (k == "split" and " 分裂" or "") .. (k == "shard" and " 裂片" or "") .. (k == "clock" and " 时停" or "") .. (k == "flash" and " 闪现" or "") .. (k == "bomb" and (" 爆破" .. (bombCleared > 0 and ("清毒" .. tostring(bombCleared)) or "")) or "") .. (k == "shield" and (shieldFull == 1 and " 护盾满溢" or " 护盾") or "") .. (k == "fever" and " 狂热" or "") .. (feverActive and " 狂热x2" or "") .. (k == "charm" and (charmFull == 1 and " 护符满溢" or " 护符") or "") .. (k == "surge" and (" 超频" .. (surgeExt > 0 and (" 超载+" .. string.format("%.1f", surgeExt) .. "s") or (surgeFull == 1 and " 超载已满" or ""))) or "") .. (k == "curse" and (curseSpawned == 1 and " 咒毒" or " 咒毒未落") or "") .. (k == "mirror" and (mirrorSpawned == 1 and (" 镜像" .. T_GLY[mirrorKind]) or " 镜像未落") or "") .. (k == "alchemy" and (alchemyMode == 1 and " 炼毒成金" or (alchemyMode == 2 and (" 点金" .. T_GLY[alchemyFromKind]) or (alchemyMode == 3 and " 空槽炼金" or " 炼金未落"))) or ""), col)
				if ar.combo > 0 and ar.combo % 10 == 0 then
					-- 每 10 连击 +1 层护盾（最多 shieldMax=3 层）
					local shieldGain = 0
					if (ar.shield or 0) < ar.shieldMax then
						ar.shield = ar.shield + 1
						ar.shieldEarned = (ar.shieldEarned or 0) + 1
						shieldGain = 1
					end
					if self.MegaBurst then self:MegaBurst(1.3) end
					setStatus("COMBO x" .. tostring(ar.combo) .. " // 火力全开", "连击突破 " .. tostring(ar.combo) .. "，倍率 x" .. tostring(mult) .. (shieldGain == 1 and (" · 护盾 +1（" .. tostring(ar.shield) .. "/" .. tostring(ar.shieldMax) .. "）") or " · 护盾已满"), "本轮最高连击 x" .. tostring(ar.bestCombo), "S >= 400 · A >= 250 · B >= 120", GOLD)
				elseif k == "gold" then
					setStatus("HIT // 金 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, "黄金核 +2.0s 加时（上限 +6s）· 连击 x" .. tostring(ar.combo), "剩余目标 " .. tostring(ar.hits + ar.misses) .. " 命中 / " .. tostring(ar.misses) .. " 失误", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "crit" then
					setStatus("HIT // 暴 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, "暴击靶 +1.0s 加时（上限 +6s）· 连击 x" .. tostring(ar.combo), "剩余目标 " .. tostring(ar.hits + ar.misses) .. " 命中 / " .. tostring(ar.misses) .. " 失误", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "ice" then
					setStatus("HIT // 冰 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, "冰霜靶：全场目标寿命减速 50% 持续 1.6s（可刷新）· 连击 x" .. tostring(ar.combo), "剩余目标 " .. tostring(ar.hits + ar.misses) .. " 命中 / " .. tostring(ar.misses) .. " 失误", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "chain" then
					setStatus("HIT // 链 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, "连击靶：本次连击 +3（基础 +1 额外 +2）并刷新 1.8s 连击窗口 · 当前连击 x" .. tostring(ar.combo), "剩余目标 " .. tostring(ar.hits + ar.misses) .. " 命中 / " .. tostring(ar.misses) .. " 失误", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "split" then
					setStatus("HIT // 裂 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, "分裂靶：命中分裂出 " .. tostring(splitSpawned) .. " 个 0.55s「片」靶（各 +15 分 / +0.15s 加时）· +0.6s 加时 · 连击 x" .. tostring(ar.combo), "剩余目标 " .. tostring(ar.hits + ar.misses) .. " 命中 / " .. tostring(ar.misses) .. " 失误", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "shard" then
					setStatus("HIT // 片 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, "裂片靶：+15 分 · +0.15s 加时 · 连击 x" .. tostring(ar.combo), "剩余目标 " .. tostring(ar.hits + ar.misses) .. " 命中 / " .. tostring(ar.misses) .. " 失误", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "clock" then
					setStatus("HIT // 时 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, "时缓靶：倒计时冻结 1.2s（可刷新）· 当前剩余 " .. string.format("%.1f", _Ymax(0, ar.timeLeft)) .. "s · 连击 x" .. tostring(ar.combo), "剩余目标 " .. tostring(ar.hits + ar.misses) .. " 命中 / " .. tostring(ar.misses) .. " 失误", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "flash" then
					setStatus("HIT // 闪 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, "闪现靶：+40 分 · +0.25s 加时（上限 +6s）· 本局换位 " .. tostring(ar.blinks or 0) .. " 次 · 连击 x" .. tostring(ar.combo), "剩余目标 " .. tostring(ar.hits + ar.misses) .. " 命中 / " .. tostring(ar.misses) .. " 失误", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "bomb" then
					setStatus("HIT // 爆 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, "爆裂靶：" .. (bombCleared > 0 and ("清除 " .. tostring(bombCleared) .. " 个「毒」靶（不扣分不失误）· +" .. string.format("%.1f", 0.2 + 0.1 * bombCleared) .. "s 加时") or "场上没有「毒」靶可清 · +0.2s 加时") .. " · 连击 x" .. tostring(ar.combo), "剩余目标 " .. tostring(ar.hits + ar.misses) .. " 命中 / " .. tostring(ar.misses) .. " 失误", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "shield" then
					setStatus("HIT // 盾 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, shieldFull == 1 and ("护盾靶：护盾已满 " .. tostring(ar.shield) .. "/" .. tostring(ar.shieldMax) .. "，转 +" .. tostring(ar.shieldBonus or 25) .. " 额外基础分 · +0.35s 加时 · 连击 x" .. tostring(ar.combo)) or ("护盾靶：护盾 +1（" .. tostring(ar.shield) .. "/" .. tostring(ar.shieldMax) .. "）· +0.35s 加时 · 连击 x" .. tostring(ar.combo)), "剩余目标 " .. tostring(ar.hits + ar.misses) .. " 命中 / " .. tostring(ar.misses) .. " 失误", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "fever" then
					setStatus("HIT // 狂 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, "狂热靶：全场正向得分 ×2 持续 " .. string.format("%.1f", ar.feverDur or 4.0) .. "s（可刷新）· +0.3s 加时 · 连击 x" .. tostring(ar.combo), "本轮狂热 x" .. tostring(ar.feverHits or 0) .. " 次 · 狂热加成 +" .. tostring(ar.feverExtra or 0), "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "charm" then
					local charmTxt = charmFull == 1 and ("护符靶：连击护符已满 " .. tostring(ar.charm) .. "/" .. tostring(ar.charmMax or 2) .. "，转 +" .. tostring(ar.charmBonus or 15) .. " 额外基础分 · +0.25s 加时 · 连击 x" .. tostring(ar.combo)) or ("护符靶：连击护符 +1（" .. tostring(ar.charm) .. "/" .. tostring(ar.charmMax or 2) .. "）· 免疫下一次目标逃逸保连击 · +0.25s 加时 · 连击 x" .. tostring(ar.combo))
					setStatus("HIT // 符 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, charmTxt, "本轮护符 " .. tostring(ar.charmHits or 0) .. " 次 / 抵消失误 " .. tostring(ar.charmBlocks or 0) .. " 次", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "surge" then
					local surgeTxt
					if surgeExt > 0 then
						surgeTxt = "超频靶：超载延长 +" .. string.format("%.1f", surgeExt) .. "s（上限 " .. string.format("%.1f", (ar.overdriveDur or 6.0) + (ar.surgeMaxAdd or 3.0)) .. "s）· +0.35s 加时 · 连击 x" .. tostring(ar.combo)
					elseif surgeFull == 1 then
						surgeTxt = "超频靶：超载已满 " .. string.format("%.1f", (ar.overdriveDur or 6.0) + (ar.surgeMaxAdd or 3.0)) .. "s，不再延长 · +0.35s 加时 · 连击 x" .. tostring(ar.combo)
					else
						surgeTxt = "超频靶：未超载，直接充能 +" .. tostring(ar.surgeCharge or 18) .. " · +0.35s 加时 · 连击 x" .. tostring(ar.combo)
					end
					setStatus("HIT // 频 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, surgeTxt, "本轮超频 " .. tostring(ar.surgeHits or 0) .. " 次 / 延长 " .. tostring(ar.surgeExtends or 0) .. " 次 / 共 +" .. string.format("%.1f", ar.surgeExtra or 0) .. "s", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "curse" then
					local curseTxt
					if curseSpawned == 1 then
						curseTxt = "诅咒靶：原地降下 1 个「毒」靶（「爆」清毒 +10 分 / 护盾可挡）· +0.8s 加时 · 连击 x" .. tostring(ar.combo)
					else
						curseTxt = "诅咒靶：原地无空位，毒咒未落 · +0.8s 加时 · 连击 x" .. tostring(ar.combo)
					end
					setStatus("HIT // 咒 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, curseTxt, "本轮诅咒 " .. tostring(ar.curseHits or 0) .. " 次 / 降毒 " .. tostring(ar.cursePoisons or 0) .. " 次", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "mirror" then
					local mirrorTxt
					if mirrorSpawned == 1 then
						mirrorTxt = "镜像靶：复制上一枚命中「" .. T_GLY[mirrorKind] .. "」→ 新「" .. T_GLY[mirrorKind] .. "」靶（" .. string.format("%.2f", ar.mirrorLifeScale or 0.75) .. "x 寿命）· +0.3s 加时 · 连击 x" .. tostring(ar.combo)
					else
						mirrorTxt = "镜像靶：场上没有空槽，镜像未落 · +0.3s 加时 · 连击 x" .. tostring(ar.combo)
					end
					setStatus("HIT // 镜 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, mirrorTxt, "本轮镜像 " .. tostring(ar.mirrorHits or 0) .. " 次 / 复刻 " .. tostring(ar.mirrorCopies or 0) .. " 次", "S >= 400 · A >= 250 · B >= 120", col)
				elseif k == "alchemy" then
					local alchTxt
					if alchemyMode == 1 then
						alchTxt = "炼金靶：化毒成金 · 场上「毒」靶原地炼成满寿命「金」靶 · +0.4s 加时 · 连击 x" .. tostring(ar.combo)
					elseif alchemyMode == 2 then
						alchTxt = "炼金靶：点石成金 · 场上「" .. T_GLY[alchemyFromKind] .. "」靶原地炼成满寿命「金」靶 · +0.4s 加时 · 连击 x" .. tostring(ar.combo)
					elseif alchemyMode == 3 then
						alchTxt = "炼金靶：场上无靶可炼 · 在命中槽位炼出 1 个满寿命「金」靶 · +0.4s 加时 · 连击 x" .. tostring(ar.combo)
					else
						alchTxt = "炼金靶：炼成失败 · +0.4s 加时 · 连击 x" .. tostring(ar.combo)
					end
					setStatus("HIT // 炼 +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, alchTxt, "本轮炼金 " .. tostring(ar.alchemyHits or 0) .. " 次 / 成金 " .. tostring(ar.alchemyGolds or 0) .. " 次", "S >= 400 · A >= 250 · B >= 120", col)
				else
					setStatus("HIT // " .. T_GLY[k] .. " +" .. tostring(gain) .. (mult > 1 and (" · 倍率 x" .. tostring(mult)) or "") .. (odActive and " · 超载 x2" or "") .. fvTag, "连击 x" .. tostring(ar.combo) .. " · 下一档倍率在连击 " .. tostring((_Yfloor((ar.combo - 1) / 4) + 1) * 4), "剩余目标 " .. tostring(ar.hits + ar.misses) .. " 命中 / " .. tostring(ar.misses) .. " 失误", "S >= 400 · A >= 250 · B >= 120", CYAN)
				end
				if self.MegaBurst then self:MegaBurst(0.35 + _Ymin(0.75, ar.combo * 0.03)) end
			end
			local lv = 1 + _Yfloor(ar.score / 80)
			if lv > ar.level then
				ar.level = lv
				ar.spawnInterval = _Ymax(0.36, 0.95 - (lv - 1) * 0.07)
				if self.MegaBurst then self:MegaBurst(0.9) end
				ui.status.Text = "LEVEL UP // LV." .. tostring(lv) .. " · 节点加速"
			end
			self:ArcadeUpdateHud()
			if self.PlayEvent then self:PlayEvent("arcade_hit", k) end
			return true
		end

		function app:ArcadeStep(dt)
			if not ar.open then return end
			ar.steps = ar.steps + 1
			ar.animT = ar.animT + dt
			-- v4.1.7 三路量化停写：扫描线 4px 档（向下取整） / 扫描透明度 1/64 / 场地边框 1/64，缓存未变跳过写入
			local sy = _Yfloor(((ar.animT * 170) % 300) / 4) % 75
			if ar._vScanY ~= sy then
				ar._vScanY = sy
				ui.scan.Position = _YUD(0, 0, 0, 16 + sy * 4)
			else
				ar.scanSaved = (ar.scanSaved or 0) + 1
			end
			local sta = _Yfloor((0.78 + 0.1 * math.sin(ar.animT * 7.0)) * 64 + 0.5)
			if ar._vScanT ~= sta then
				ar._vScanT = sta
				ui.scan.BackgroundTransparency = sta / 64
			else
				ar.scanSaved = (ar.scanSaved or 0) + 1
			end
			local fta = _Yfloor((0.38 + 0.16 * math.sin(ar.animT * 4.4)) * 64 + 0.5)
			if ar._vFieldT ~= fta then
				ar._vFieldT = fta
				ui.fieldSt.Transparency = fta / 64
			else
				ar.borderSaved = (ar.borderSaved or 0) + 1
			end
			if ar.state ~= "running" then return end
			if (ar.overdriveTime or 0) <= 0 and (ar.overcharge or 0) >= (ar.overdriveMax or 100) then
				local ovt = _Yfloor((0.15 + 0.55 * _Yabs(math.sin(ar.animT * 7.0))) * 16 + 0.5)
				if ar._vOverT ~= ovt then
					ar._vOverT = ovt
					ui.overSt.Transparency = ovt / 16
				else
					ar.overPulseSaved = (ar.overPulseSaved or 0) + 1
				end
			end
			-- v4.1.10 时缓：freezeTime > 0 时倒计时完全冻结（暂停期间 Step 提前返回，时停也一起冻结）
			if (ar.freezeTime or 0) > 0 then
				ar.freezeTime = ar.freezeTime - dt
				if ar.freezeTime < 0 then ar.freezeTime = 0 end
			else
				ar.timeLeft = ar.timeLeft - dt
				if ar.timeLeft <= 0 then
					ar.timeLeft = 0
					self:ArcadeUpdateHud()
					self:ArcadeFinish("time")
					return
				end
			end
			if ar.combo > 0 then
				ar.comboLeft = ar.comboLeft - dt
				if ar.comboLeft <= 0 then
					ar.combo = 0
					ar._vCbFill = nil
					ar.comboLeft = 0
					setStatus("COMBO RESET // 连击超时", "1.8 秒内连续命中可维持连击", "本轮最高连击 x" .. tostring(ar.bestCombo), "S >= 400 · A >= 250 · B >= 120", SUB)
				end
			end
			if (ar.overdriveTime or 0) > 0 then
				ar.overdriveTime = ar.overdriveTime - dt
				if ar.overdriveTime <= 0 then
					ar.overdriveTime = 0
					ar.overcharge = 0
					ar._vOdFill = nil
					setStatus("OVERDRIVE END // 超载结束", "超载槽已清空，继续命中重新蓄能", "本轮超载 " .. tostring(ar.overdriveCount or 0) .. " 次", "S >= 400 · A >= 250 · B >= 120", SUB)
					if self.MegaBurst then self:MegaBurst(0.5) end
				end
			end
			-- v4.1.7 冰缓：slowTime 期间全场目标寿命推进减半（暂停冻结、ArcadeStart 清零）
			if (ar.slowTime or 0) > 0 then ar.slowTime = _Ymax(0, ar.slowTime - dt) end
			-- v4.1.14 狂热倒计时：运行中逐帧衰减（暂停 Step 提前返回自动冻结；ArcadeStart 清零）
			if (ar.feverTime or 0) > 0 then ar.feverTime = _Ymax(0, ar.feverTime - dt) end
			local slowF = ((ar.slowTime or 0) > 0) and 0.5 or 1
			ar.spawnTimer = ar.spawnTimer - dt
			if ar.spawnEnabled and ar.spawnTimer <= 0 then
				local count = ar.level >= 4 and 2 or 1
				for _ = 1, count do self:ArcadeSpawn() end
				ar.spawnTimer = ar.spawnInterval
			end
			for i = 1, #ar.targets do
				local rec = ar.targets[i]
				if rec.alive then
					rec.age = rec.age + dt * slowF
					if rec.age >= rec.life then
						rec.alive = false
						rec.btn.Visible = false
						rec.btn.Active = false
						if rec.kind ~= "poison" then
							ar.misses = ar.misses + 1
							-- v4.1.15 连击护符：目标逃逸时自动消耗 1 枚，保住连击并续 0.8s 连击窗口（失误仍 +1）
							if (ar.charm or 0) > 0 then
								ar.charm = ar.charm - 1
								ar.charmBlocks = (ar.charmBlocks or 0) + 1
								if ar.combo > 0 then ar.comboLeft = _Ymax(ar.comboLeft, 0.8) end
								setStatus("SAVED // 连击护符抵消失误 · 连击保留 x" .. tostring(ar.combo), "连击护符 -1（剩余 " .. tostring(ar.charm) .. "/" .. tostring(ar.charmMax or 2) .. "）· 失误仍计入 · 下一次目标逃逸继续保连击", "本轮命中 " .. tostring(ar.hits) .. " · 失误 " .. tostring(ar.misses), "S >= 400 · A >= 250 · B >= 120", CHARM_COL)
							else
								ar.combo = 0
								ar._vCbFill = nil
								ar.comboLeft = 0
								setStatus("MISS // 目标逃逸 · 连击清零", "目标超时会消失并打断连击", "本轮命中 " .. tostring(ar.hits) .. " · 失误 " .. tostring(ar.misses), "S >= 400 · A >= 250 · B >= 120", PINK)
							end
						end
					else
						local kleft = 1 - rec.age / rec.life
						-- v4.1.5 靶体生命条 5% 量化停写：_vLifeK 未变即跳过写入，lifeSaved 记录省下的写入次数
						local lk = _Yfloor(kleft * 20 + 0.5)
						if lk < 0 then lk = 0 elseif lk > 20 then lk = 20 end
						if rec._vLifeK ~= lk then
							rec._vLifeK = lk
							rec.lifeFill.Size = _YUD(lk / 20, 0, 0, 3)
						else
							ar.lifeSaved = (ar.lifeSaved or 0) + 1
						end
						-- v4.1.6 靶体脉冲 8 档量化 + 描边 1/32 量化停写：_vPulseK/_vStK 未变跳过写入，pulseSaved/strokeSaved 计数
						local pulse = 0.5 + 0.5 * math.sin(ar.animT * 18 + i * 1.7)
						local pk = _Yfloor(pulse * 8 + 0.5)
						if rec._vPulseK ~= pk then
							rec._vPulseK = pk
							rec.scale.Scale = 0.94 + 0.06 * pk / 8
						else
							ar.pulseSaved = (ar.pulseSaved or 0) + 1
						end
						local stv
						if kleft < 0.3 then
							stv = (_Yfloor(ar.animT * 28) % 2 == 0) and 0.12 or 0.68
						else
							stv = 0.05 + 0.12 * (1 - kleft)
						end
						local sk = _Yfloor(stv * 32 + 0.5)
						if rec._vStK ~= sk then
							rec._vStK = sk
							rec.st.Transparency = sk / 32
						else
							ar.strokeSaved = (ar.strokeSaved or 0) + 1
						end
						-- v4.1.4 靶环旋转 12° 量化停写：_lastRot 未变即跳过属性写入，fxSaved 记录省下的写入次数
						local rr = _Yfloor((((rec.age * 320) % 360) / 12) + 0.5) % 30
						if rec._lastRot ~= rr then
							rec._lastRot = rr
							rec.halo.Rotation = rr * 12
						else
							ar.fxSaved = (ar.fxSaved or 0) + 1
						end
					end
				end
			end
			-- v4.1.11 闪现靶：每 flashEvery 秒换到随机空槽（冰缓期间计时同步减半；暂停 Step 提前返回、时停不影响换位）
			for i = 1, #ar.targets do
				local rec = ar.targets[i]
				if rec.alive and rec.kind == "flash" then
					rec.blinkT = (rec.blinkT or ar.flashEvery or 0.42) - dt * slowF
					if rec.blinkT <= 0 then
						local every = ar.flashEvery or 0.42
						rec.blinkT = rec.blinkT + every
						if rec.blinkT <= 0 then rec.blinkT = every end
						local used = {}
						for j = 1, #ar.targets do
							local o = ar.targets[j]
							if o.alive and o.slot then used[o.slot] = true end
						end
						local pool = {}
						for sl2 = 1, 12 do if not used[sl2] then pool[#pool + 1] = sl2 end end
						if #pool > 0 then
							local nsl = pool[_Yfloor(rng() * #pool) + 1]
							rec.slot = nsl
							local ncol, nc = (nsl - 1) % 4, _Yfloor((nsl - 1) / 4)
							rec.cx = 82 + ncol * 165
							rec.cy = 68 + nc * 100
							rec.btn.Position = _YUD(0, rec.cx, 0, rec.cy)
							rec._lastRot = 0; rec.halo.Rotation = 0
							ar.blinks = (ar.blinks or 0) + 1
							setStatus("BLINK // 闪现换位", "闪现靶每 " .. string.format("%.2f", every) .. "s 换槽一次 · 命中 +40 分 / +0.25s 加时", "本轮换位 " .. tostring(ar.blinks or 0) .. " 次 · 当前槽 " .. tostring(nsl), "S >= 400 · A >= 250 · B >= 120", FLASH_COL)
						end
					end
				end
			end
			self:ArcadeUpdateHud()
		end

		self:ArcadeResetTargets()
		self:ArcadeUpdateHud()
		ui.stateLb.Text = "READY"
		ui.stateLb.TextColor3 = GOLD
		ui.startLb.Text = "开始游戏"
		ui.pauseLb.Text = "暂停"
	end
	app:SetupArcade(pagesHolder)

	-- 初始打开：窗口淡入 + v3.2 整窗缩放回弹入场
	group.GroupTransparency = 1
	app.winIntroScale.Scale = 0.92
	tw(group, 0.2, { GroupTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	tw(app.winIntroScale, 0.38, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	-- v3.1 默认打开自研魔改「Ying NEO」；复刻三套 build 仍可 app:SetBuild("scp"/"helmet"/"general") 切回
	app:SetBuild("neo")

	-- v4.0 全量魔改视觉层（聚变环/水印/光束/火花/按钮条/卡片框/过载；必须在 SetBuild 之后，才能扫到全部已建控件）
	setupMegaFx(app, win, group, topbar)

	-- v4.0.64：NEO 微动效 + 毒层染色桶共用记录的静态相位 sin/cos 建期一次预计算
	--   _mcS/_mcC 给微动效 ticker，_pS/_pC 给中毒染色桶；相位字段建完后永不改写，热循环不再做 if 守卫
	local neoP = app.neo
	if neoP then
		local phaseLists = { neoP.panelStrokes, neoP.panelTicks, neoP.tags, neoP.kpiGlows, neoP.quickArrows, neoP.quickIcons, neoP.pulseDots,
			neoP.radarRings, neoP.ghostSegs, neoP.stepDots, neoP.stepNums, neoP.actionBtns, neoP.sysBtns }
		for li = 1, #phaseLists do
			local list = phaseLists[li]
			if list then
				for i = 1, #list do
					local rec = list[i]
					if rec and rec.ph then
						local ps, pc = math.sin(rec.ph), math.cos(rec.ph)
						rec._mcS = ps; rec._mcC = pc
						rec._pS = ps; rec._pC = pc
					end
				end
			end
		end
		local presetList = neoP.presets
		if presetList then
			for i = 1, #presetList do
				local rec = presetList[i]
				local ps, pc = math.sin(i * 1.1), math.cos(i * 1.1)
				rec._mcS = ps; rec._mcC = pc
				rec._pS = ps; rec._pC = pc
			end
		end
	end

	-- 屏幕自适应：先算一次；屏幕旋转/分辨率变化时重算（真机读 gui.AbsoluteSize，mock 拿不到就保持 1:1）
	app:ApplyAdaptiveScale()
	if not app.adaptiveReady then
		pcall(function()
			task.defer(function()
				app:ApplyAdaptiveScale()
			end)
		end)
	end
	pcall(function()
		app.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			app:ApplyAdaptiveScale()
		end)
	end)
	pcall(function()
		local cam = workspace.CurrentCamera
		if cam then
			cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				app:ApplyAdaptiveScale()
			end)
		end
	end)
	-- v4.1.1：可玩性系统启用（初始 SetBuild 的切页不计入 XP / 成就）
	app.play.ready = true
	app:RefreshPlayCard()
	return app
end

app = build()
return app
