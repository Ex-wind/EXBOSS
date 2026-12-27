






local ExwindTools = _G.ExwindTools
if not ExwindTools then return end
local EXUI = ExwindTools.UI or _G.ExwindToolsUI
if not EXUI then return end

local L = (ExBoss and ExBoss.L) or setmetatable({}, { __index = function(_, key) return key end })
ExBoss.UI.Panel.CountdownPage = ExBoss.UI.Panel.CountdownPage or {}
local Page = ExBoss.UI.Panel.CountdownPage

local MODULE_KEY = "ExBoss.Countdown"

local function GetCountdown()
    local countdown = ExBoss.UI and ExBoss.UI.Countdown
    if not countdown
        or type(countdown.GetDB) ~= "function"
        or type(countdown.ShowPanelPreview) ~= "function"
        or type(countdown.RefreshPanelPreview) ~= "function"
        or type(countdown.ReleasePanelPreview) ~= "function" then
        error("CountdownPage requires Countdown standard renderer API", 2)
    end
    return countdown
end




local countdown = GetCountdown()
if type(countdown.GetStandardAnchorGroupOptions) ~= "function" then
    error("CountdownPage requires Countdown standard anchor contract", 2)
end
local ANCHOR_OPTS = countdown:GetStandardAnchorGroupOptions()

local function TestCountdown()
    local countdown = ExBoss.UI and ExBoss.UI.Countdown
    if countdown and type(countdown.Show) == "function" then

        countdown:Show({
            displayName = L["坦克尖刺"],
            spellID = 46968,
            duration = 5,
            textMode = "NORMAL",
            iconMode = "NORMAL",
        })
    end
end

local COMMON_OPTS = {
    bindRoot = true,
    poolType = "CountdownModuleCommonSettingsGroup",
    fields = {
        { path = "enabled", type = "checkbox", label = L["启用"] },
        { path = "showDecimal", type = "checkbox", label = L["显示小数点"] },
        { path = "stackMax_1205", type = "slider", label = L["最大条数"], min = 1, max = 3, step = 1 },
        { path = "stackGap", type = "slider", label = L["上下间距"], min = 0, max = 20, step = 1 },
        { path = "growDir", type = "dropdown", label = L["生长方向"], items = { { L["向上生长"], "UP" }, { L["向下生长"], "DOWN" } } },
        { key = "test", type = "button", label = L["测试倒计时"], onClick = TestCountdown },
    },
}


local LAYOUT = {
    version = 2,
    cards = {
        { kind = "card", id = "module-common", title = L["通用设置"],
            children = {
                { kind = "component", id = "moduleCommon", component = "modulecommonsettings", path = "moduleCommon", optionsRef = "moduleCommon" },
            } },
        { kind = "card", id = "anchor-card", title = L["锚点设置"],
            children = {
                { kind = "component", id = "anchor", component = "anchorgroup", path = "anchor", optionsRef = "anchor" },
            } },
        { kind = "card", id = "icon-card", title = L["外观"],
            children = {
                { kind = "component", id = "icon", component = "icongroup", path = "icon", opts = {} },
            } },
        { kind = "card", id = "text-font", title = L["提示文字"],
            children = {
                { kind = "component", id = "font_text", component = "fontgroup", path = "font_text", opts = {} },
            } },
        { kind = "card", id = "time-font", title = L["倒计时数字"],
            children = {
                { kind = "component", id = "font_time", component = "fontgroup", path = "font_time", opts = {} },
            } },
    },
}

local function CreatePageOwner()
    return {
        options = { moduleCommon = COMMON_OPTS, anchor = ANCHOR_OPTS },
    }
end

local function RebindCountdownModuleCommon(context)
    local common = context.modulePage and context.modulePage:Find("moduleCommon")
    if common and type(common.RebindDB) == "function" then common:RebindDB(context.config) end
end

local function RenderStandardPreview(dock)
    GetCountdown():ShowPanelPreview(dock)
end

local function RefreshStandardPreview(dock)
    GetCountdown():RefreshPanelPreview(dock)
end

local function ReleaseStandardPreview()
    GetCountdown():ReleasePanelPreview()
end


local StandardPage = EXUI:CreateStandardModulePage({
    moduleKey = MODULE_KEY,
    page = Page,
    title = L["屏幕倒计时"],
    layout = LAYOUT,
    ownerFactory = CreatePageOwner,
    preview = {
        height = 160,
        render = RenderStandardPreview,
        refresh = RefreshStandardPreview,
        release = ReleaseStandardPreview,
    },
    applyScrollSkin = function(scrollFrame)
        if ExBoss.UI and type(ExBoss.UI.ApplyModernScrollBarSkin) == "function" then
            ExBoss.UI.ApplyModernScrollBarSkin(scrollFrame)
        end
    end,
    sliderContract = function()
        local contract = GetCountdown().StandardSliderContract
        if type(contract) ~= "table" then error("Countdown standard Slider contract is unavailable", 2) end
        return {
            groupPaths = contract.groupPaths,
        }
    end,
    afterLayout = function(context)
        RebindCountdownModuleCommon(context)
    end,
})

function Page:Render(contentFrame)
    return StandardPage:Render(contentFrame)
end

function Page:Hide()
    return StandardPage:Hide()
end
