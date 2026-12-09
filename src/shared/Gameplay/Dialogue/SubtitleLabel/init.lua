--!strict

local SubtitleLabel = {}
SubtitleLabel.__index = SubtitleLabel

type SubtitleLabelData = {
	_label: TextLabel,
}

type SubtitleLabelPrototype = typeof(SubtitleLabel)

export type SubtitleLabel = typeof(setmetatable(
	{} :: SubtitleLabelData,
	{} :: SubtitleLabelPrototype
))

local function createLabel(name: string, layoutOrder: number, font: Enum.Font, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.LayoutOrder = layoutOrder
	label.Size = UDim2.fromScale(1, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.BackgroundTransparency = 1
	label.Font = font
	label.TextColor3 = color
	label.TextWrapped = true
	return label
end

function SubtitleLabel.new(name: string, layoutOrder: number, font: Enum.Font, color: Color3): SubtitleLabel
	local data: SubtitleLabelData = {
		_label = createLabel(name, layoutOrder, font, color),
	}

	return setmetatable(data, SubtitleLabel)
end

function SubtitleLabel.MountTo(self: SubtitleLabel, parent: Instance): ()
	self._label.Parent = parent
end

function SubtitleLabel.SetText(self: SubtitleLabel, text: string): ()
	self._label.Text = text
end

function SubtitleLabel.SetTextSize(self: SubtitleLabel, textSize: number): ()
	self._label.TextSize = textSize
end

function SubtitleLabel.Destroy(self: SubtitleLabel): ()
	self._label:Destroy()
	setmetatable(self :: any, nil)
end

return SubtitleLabel
