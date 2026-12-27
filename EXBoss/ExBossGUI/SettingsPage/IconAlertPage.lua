





local ExwindTools = _G.ExwindTools
if not ExwindTools then return end
local EXUI = ExwindTools.UI or _G.ExwindToolsUI
if not EXUI then return end

local L = (ExBoss and ExBoss.L) or setmetatable({}, { __index = function(_, key) return key end })
ExBoss.UI.Panel.IconAlertPage = ExBoss.UI.Panel.IconAlertPage or {}
local Page = ExBoss.UI.Panel.IconAlertPage

local MODULE_KEY = "ExBoss.IconAlert"

local function GetIconAlert()
    return ExBoss.UI and ExBoss.UI.IconAlert
end

local ICON_COMMON_FIELDS = {
    { path = "enabled", type = "checkbox", label = L["启用"] },
}

local COMMON_OPTS = {
    bindRoot = true,
    poolType = "IconAlertModuleCommonSettingsGroup",
    fields = ICON_COMMON_FIELDS,
}



local iconAlert = GetIconAlert()
if not iconAlert or type(iconAlert.GetStandardAnchorGroupOptions) ~= "function" then
    error("IconAlertPage requires IconAlert standard anchor contract", 2)
end
local ANCHOR_OPTS = iconAlert:GetStandardAnchorGroupOptions()

local LAYOUT_OPTS = {


    allowedDirections = { "LEFT", "RIGHT", "UP", "DOWN", "CENTER_HORIZONTAL", "CENTER_VERTICAL" },
    includeMaxPerRow = false,
    maxVisibleMin = 1,
    maxVisibleMax = 8,
    defaultMaxVisible = 5,
}


local LAYOUT = {
    version = 2,
    cards = {
        { kind = "card", id = "module-common", title = L["通用"],
            children = {
                { kind = "component", id = "moduleCommon", component = "modulecommonsettings", path = "moduleCommon", opts = COMMON_OPTS },
            } },
        { kind = "card", id = "layout-card", title = L["排列设置"],
            children = {
                { kind = "component", id = "layout", component = "widgetlayout", path = "layout", opts = LAYOUT_OPTS },
            } },
        { kind = "card", id = "anchor", title = L["锚点"],
            children = {
                { kind = "component", id = "anchorGroup", component = "anchorgroup", path = "anchorGroup", optionsRef = "anchor" },
            } },
        { kind = "card", id = "icon-card", title = L["外观"],
            children = {
                { kind = "component", id = "icon", component = "icongroup", path = "icon", opts = {} },
            } },
        { kind = "card", id = "glow-card", title = L["发光子元素"],
            children = {
                { kind = "component", id = "glow", component = "glow_settings", path = "glow", opts = {} },
            } },
        { kind = "card", id = "name-font", title = L["名称子元素"],
            children = {
                { kind = "component", id = "font_text", component = "fontgroup", path = "font_text", opts = {} },
            } },
        { kind = "card", id = "time-font", title = L["倒数文本"],
            children = {
                { kind = "component", id = "font_time", component = "fontgroup", path = "font_time", opts = {} },
            } },
        { kind = "card", id = "stacks-font", title = L["层数文本"],
            children = {
                { kind = "component", id = "font_stacks", component = "fontgroup", path = "font_stacks", opts = {} },
            } },
    },
}

local function CreatePageOwner()
    return { options = { anchor = ANCHOR_OPTS } }
end



local function RenderStandardPreview(dock)
    local iconAlert = GetIconAlert()
    if not iconAlert or type(iconAlert.ShowPanelPreview) ~= "function" then
        error("IconAlert standard preview renderer is unavailable", 2)
    end
    iconAlert:ShowPanelPreview(dock)
end

local function ReleaseStandardPreview()
    local iconAlert = GetIconAlert()
    if iconAlert and type(iconAlert.ReleasePanelPreview) == "function" then
        iconAlert:ReleasePanelPreview()
    end
end


local StandardPage = EXUI:CreateStandardModulePage({
    moduleKey = MODULE_KEY,
    page = Page,
    title = L["图标设置"],
    layout = LAYOUT,
    ownerFactory = CreatePageOwner,
    preview = {
        height = 160,
        render = RenderStandardPreview,
        refresh = RenderStandardPreview,
        release = ReleaseStandardPreview,
    },
    applyScrollSkin = function(scrollFrame)
        if ExBoss.UI and type(ExBoss.UI.ApplyModernScrollBarSkin) == "function" then
            ExBoss.UI.ApplyModernScrollBarSkin(scrollFrame)
        end
    end,
    sliderContract = function()
        local iconAlert = GetIconAlert()
        local contract = iconAlert and iconAlert.StandardSliderContract
        if type(contract) ~= "table" then error("IconAlert standard Slider contract is unavailable", 2) end
        return {
            groupPaths = contract.groupPaths,
        }
    end,
})

function Page:Render(contentFrame)
    return StandardPage:Render(contentFrame)
end

function Page:Hide()
    return StandardPage:Hide()
end
