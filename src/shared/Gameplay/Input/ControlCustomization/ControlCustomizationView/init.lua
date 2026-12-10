--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ControlCustomizationView = {}
ControlCustomizationView.__index = ControlCustomizationView

local UIComponents = script.Parent.UIComponents
local Components = ReplicatedStorage.Core.UserInterface.Components
local BindingsScreen = require(UIComponents.BindingsScreen)
local Label = require(Components.Label)
local Panel = require(Components.Panel)
local PanelTone = require(Components.PanelTone)
local LabelStyle = require(Components.LabelStyle)

type BindingsScreen = BindingsScreen.BindingsScreen
type Label = Label.Label
type Panel = Panel.Panel

type ControlCustomizationViewData = {
    _panel: Panel,
    _titleLabel: Label,
    _content: Frame,
    _bindingsScreen: BindingsScreen
}

export type ControlCustomizationView = typeof(setmetatable({} :: ControlCustomizationViewData, ControlCustomizationView))

local TITLE_HEIGHT = 56
local PANEL_PADDING = 16

local function createPanel(): Panel
    local panelProps: Panel.PanelProps = {
        Tone = PanelTone.Window,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(520, 420),
        Visible = false,
    }
    return Panel.new(panelProps)
end

local function createTitleLabel(): Label
    local labelProps: Label.LabelProps = {
        Name = "Title",
        Text = "Controls",
        Style = LabelStyle.Title,
        Size = UDim2.new(1, 0, 0, TITLE_HEIGHT),
        Alignment = Enum.TextXAlignment.Center,
    }
    return Label.new(labelProps)
end

local function createContent(): Frame
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.BackgroundTransparency = 1
    content.Position = UDim2.new(0, PANEL_PADDING, 0, TITLE_HEIGHT)
    content.Size = UDim2.new(1, -PANEL_PADDING * 2, 1, -TITLE_HEIGHT - PANEL_PADDING)
    return content
end

function ControlCustomizationView.new(parent: LayerCollector): ControlCustomizationView
    local self = setmetatable({}, ControlCustomizationView)

    self._panel = createPanel()
    self._titleLabel = createTitleLabel()
    self._content = createContent()

    local panelObject = self._panel:GetGuiObject()
    self._titleLabel:MountTo(panelObject)
    self._panel:AddChild(self._content)
    self._panel:MountTo(parent)

    self._bindingsScreen = BindingsScreen.new(self._content)

    return self :: ControlCustomizationView
end

function ControlCustomizationView.GetBindingsScreen(self: ControlCustomizationView): BindingsScreen
    return self._bindingsScreen
end

function ControlCustomizationView.SetVisible(self: ControlCustomizationView, isVisible: boolean): ()
    self._panel:SetVisible(isVisible)
end

function ControlCustomizationView.Destroy(self: ControlCustomizationView): ()
    self._bindingsScreen:Destroy()
    self._titleLabel:Destroy()
    self._panel:Destroy()

    setmetatable(self :: any, nil)
    table.freeze(self)
end

table.freeze(ControlCustomizationView)
return ControlCustomizationView
