local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local DebugModuleFolder = ReplicatedStorage.Debug
local DebugFacade = require(DebugModuleFolder.DebugFacade)
local DebugBuilder = require(DebugModuleFolder.DebugBuilder)
local RKMNControllerFacade = require(RKMNControllerFolder.RKMNControllerFacade)
local KinematicSimulation = require(ReplicatedStorage.Gameplay.KinematicSimulation)
local CombatSimulation = require(ReplicatedStorage.Gameplay.Combat.CombatSimulation)
local PauseRequester = require(ReplicatedStorage.Gameplay.Pause.PauseRequester)
local DebugInput = require(ReplicatedStorage.Debug.DebugInput)
local RKMNCameraFacade = require(ReplicatedStorage.Gameplay.RKMNCamera.RKMNCameraFacade)
local CollisionBody = require(RKMNControllerFolder.CollisionBody)
local CollisionTolerances = require(RKMNControllerFolder.CollisionTolerances)
local MovementStats = require(RKMNControllerFolder.MovementStats)
local TimerRegistry = require(RKMNControllerFolder.TimerRegistry)
local CollisionQueryFacade = require(RKMNControllerFolder.CollisionQuery.CollisionQueryFacade)
local PlayerInputFolder = ReplicatedStorage.Gameplay.Input.PlayerInput
local InputAction = require(PlayerInputFolder.InputAction)
local InputMapper = require(PlayerInputFolder.InputMapper)
local InputActionMerger = require(PlayerInputFolder.InputActionMerger)
local HardwareInputSource = require(PlayerInputFolder.HardwareInputSource)
local VirtualButtonInputSource = require(PlayerInputFolder.VirtualButtonInputSource)
local ControlProfile = require(PlayerInputFolder.ControlProfile)
local KeyboardSchemes = require(PlayerInputFolder.KeyboardSchemes)
local GamepadSchemes = require(PlayerInputFolder.GamepadSchemes)
local DeviceDetector = require(PlayerInputFolder.DeviceDetector)
local PlayerInputFacade = require(PlayerInputFolder.PlayerInputFacade)
local BindingCapture = require(PlayerInputFolder.BindingCapture)
local ExclusiveScreenMediator = require(ReplicatedStorage.Core.ExclusiveScreenMediator)
local ScreenPauser = require(ReplicatedStorage.Gameplay.Pause.ScreenPauser)
local MainMenuView = require(ReplicatedStorage.Gameplay.Menu.MainMenuView)
local MainMenuPresenter = require(ReplicatedStorage.Gameplay.Menu.MainMenuPresenter)
local SettingsScreen = require(ReplicatedStorage.Gameplay.Settings.SettingsScreen)
local SettingsPresenter = require(ReplicatedStorage.Gameplay.Settings.SettingsPresenter)
local SubtitlePreferences = require(ReplicatedStorage.Gameplay.Dialogue.SubtitlePreferences)
local VolumePreferences = require(ReplicatedStorage.Gameplay.Settings.VolumePreferences)
local InputDevice = require(ReplicatedStorage.Core.Data.InputDevice)
local ControlCustomizationFolder = ReplicatedStorage.Gameplay.Input.ControlCustomization
local ControlCustomizationUI = require(ControlCustomizationFolder.ControlCustomizationUI)
local ControlCustomizationView = require(ControlCustomizationFolder.ControlCustomizationView)
local TouchLayoutEditor = require(ControlCustomizationFolder.TouchLayoutEditor)
local TouchLayoutCanvas = require(ControlCustomizationFolder.UIComponents.TouchLayoutCanvas)
local TouchLayoutScreen = require(ControlCustomizationFolder.UIComponents.TouchLayoutScreen)
local TouchGamepadFolder = ReplicatedStorage.Gameplay.Input.TouchGamepad
local TouchGamepadPresenter = require(TouchGamepadFolder.TouchGamepadPresenter)
local TouchGamepadUI = require(TouchGamepadFolder.UserInterface.TouchGamepadUI)
local MobileButtonPositioner = require(TouchGamepadFolder.MobileButtonPositioner)
local TouchGamepadLayoutRegistry = require(TouchGamepadFolder.TouchGamepadLayoutRegistry)
local TouchLayoutPresets = require(TouchGamepadFolder.TouchLayoutPresets)
local TouchLayoutProfile = require(TouchGamepadFolder.TouchLayoutProfile)
local TelemetryFolder = ReplicatedStorage.Telemetry
local BugReportFolder = TelemetryFolder.BugReport
local ControlPreferencesFolder = TelemetryFolder.ControlPreferences
local InputActionLog = require(TelemetryFolder.InputActionLog)
local ControlPreferencePacket = require(ControlPreferencesFolder.ControlPreferencePacket)
local ControlPreferenceReporter = require(ControlPreferencesFolder.ControlPreferenceReporter)
local BugReportDraft = require(BugReportFolder.BugReportDraft)
local BugReportPacket = require(BugReportFolder.BugReportPacket)
local BugReportScreen = require(BugReportFolder.UserInterface.BugReportScreen)
local BugReportPresenter = require(BugReportFolder.BugReportPresenter)
local PlatformDetector = require(BugReportFolder.PlatformDetector)
local PlayerMovementStateMachine = require(RKMNControllerFolder.PlayerMovementStateMachine)
local PhysicsResolverFacade = require(RKMNControllerFolder.PhysicsResolver.PhysicsResolverFacade)
local AnimationControllerFacade = require(RKMNControllerFolder.AnimationController.AnimationControllerFacade)
local MovementStateID = require(RKMNControllerFolder.MovementStateIDs)
local SFXEmitterFolder = ReplicatedStorage.Gameplay.SFXEmitter
local SFXEmitterFacade = require(SFXEmitterFolder.SFXEmitterFacade)
local SFXIDs = require(SFXEmitterFolder.SFXIDs)
local StateMachineContext = require(RKMNControllerFolder.StateMachineContext)
local DiagnosticControllerQuery = require(DebugModuleFolder.DiagnosticCollisionQuery)

type TimerRegistry = TimerRegistry.TimerRegistry
type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type InputActionMerger = InputActionMerger.InputActionMerger
type DeviceDetector = DeviceDetector.DeviceDetector
type BugReportPresenter = BugReportPresenter.BugReportPresenter
type ExclusiveScreenMediator = ExclusiveScreenMediator.ExclusiveScreenMediator
type ControlPreferenceReporter = ControlPreferenceReporter.ControlPreferenceReporter
type PlayerInputFacade = PlayerInputFacade.PlayerInputFacade
type TouchGamepadPresenter = TouchGamepadPresenter.TouchGamepadPresenter
type ControlCustomizationUI = ControlCustomizationUI.ControlCustomizationUI
type ControlID = TouchGamepadLayoutRegistry.ControlID
type TouchLayoutEditor = TouchLayoutEditor.TouchLayoutEditor
type TouchLayoutCanvas = TouchLayoutCanvas.TouchLayoutCanvas
type TouchLayoutScreen = TouchLayoutScreen.TouchLayoutScreen
type TouchGamepadUI = TouchGamepadUI.TouchGamepadUI
type MobileButtonPositioner = MobileButtonPositioner.MobileButtonPositioner
type PlayerMovementStateMachine = PlayerMovementStateMachine.PlayerMovementStateMachine
type PhysicsResolverFacade = PhysicsResolverFacade.PhysicsResolverFacade
type RKMNControllerFacade = RKMNControllerFacade.RKMNControllerFacade
type RKMNControllerFacadeDependencies = RKMNControllerFacade.RKMNControllerFacadeDependencies
type SFXEmitterFacade = SFXEmitterFacade.SFXEmitterFacade
type StateMachineContext = StateMachineContext.StateMachineContext
type StateMachineContextDependencies = StateMachineContext.StateMachineContextDependencies
type DiagnosticControllerQuery = DiagnosticControllerQuery.DiagnosticCollisionQuery

local RKMNControllerBuilder = {}

type KinematicSimulation = KinematicSimulation.KinematicSimulation
type CombatSimulation = CombatSimulation.CombatSimulation
type PauseRequester = PauseRequester.PauseRequester
type DebugInput = DebugInput.DebugInput
type RKMNCameraFacade = RKMNCameraFacade.RKMNCameraFacade
type DebugFacade = DebugFacade.DebugFacade
type ScreenPauser = ScreenPauser.ScreenPauser
type MainMenuPresenter = MainMenuPresenter.MainMenuPresenter
type SettingsPresenter = SettingsPresenter.SettingsPresenter

export type Preferences = {
    SubtitlePreferences: SubtitlePreferences.SubtitlePreferences,
    VolumePreferences: VolumePreferences.VolumePreferences,
}

local function mountScreenGui(name: string): ScreenGui
    local PlayerGui = LocalPlayer.PlayerGui
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = name
    screenGui.Parent = PlayerGui
    return screenGui
end

-- OnStateChanged hands over (newStateId, previousStateId), so each sound says which transition it belongs to.
-- A wall jump is a Jump entered from WallSlide, so the plain jump sound excludes that case.
local function makeMovementSFXEmitter(movementStateMachine: PlayerMovementStateMachine): SFXEmitterFacade
    local emitter = SFXEmitterFacade.new()
    local stateChanged = movementStateMachine.OnStateChanged

    emitter:Bind(stateChanged, SFXIDs.Dash, function(newStateId: string)
        return newStateId == MovementStateID.Dash
    end)
    emitter:Bind(stateChanged, SFXIDs.WallJump, function(newStateId: string, previousStateId: string?)
        return newStateId == MovementStateID.Jump and previousStateId == MovementStateID.WallSlide
    end)
    emitter:Bind(stateChanged, SFXIDs.Jump, function(newStateId: string, previousStateId: string?)
        return newStateId == MovementStateID.Jump and previousStateId ~= MovementStateID.WallSlide
    end)
    emitter:Bind(stateChanged, SFXIDs.Land, function(newStateId: string, previousStateId: string?)
        local isGrounded = newStateId == MovementStateID.Idle or newStateId == MovementStateID.Walk
        local wasAirborne = previousStateId == MovementStateID.Freefall
            or previousStateId == MovementStateID.Jump
            or previousStateId == MovementStateID.WallSlide
        return isGrounded and wasAirborne
    end)

    return emitter
end

type SessionInput = {
    PlayerInput: PlayerInputFacade,
    TimerRegistry: TimerRegistry,
}

local function makeDependencies(character: Model, collisionQuery: CollisionQueryFacade, sessionInput: SessionInput): RKMNControllerFacadeDependencies
    local movementStats = MovementStats.new()
    local timerRegistry = sessionInput.TimerRegistry
    local playerInput = sessionInput.PlayerInput
    local physicsResolver = PhysicsResolverFacade.new(character, movementStats, collisionQuery)

    local stateMachineContextDependencies: StateMachineContextDependencies = {
        PlayerInput = playerInput,
        CollisionQuery = collisionQuery,
        PhysicsResolver = physicsResolver,
        TimerRegistry = timerRegistry
    }
    local stateMachineContext = StateMachineContext.new(stateMachineContextDependencies)
    local movementStateMachine = PlayerMovementStateMachine.new(stateMachineContext)
    local animationController = AnimationControllerFacade.new(character, movementStateMachine, physicsResolver)
    local sfxEmitter = makeMovementSFXEmitter(movementStateMachine)

    local dependencies: RKMNControllerFacadeDependencies = {
        TimerRegistry = timerRegistry,
        CollisionQuery = collisionQuery,
        PlayerInput = playerInput,
        PlayerMovementStateMachine = movementStateMachine,
        PhysicsResolver = physicsResolver,
        AnimationController = animationController,
        SFXEmitter = sfxEmitter
    }

    return dependencies
end

local function makeDebugDependencies(character: Model, sessionInput: SessionInput): RKMNControllerFacadeDependencies
    local world = game.Workspace
    local body = CollisionBody.new(character)
    local collisionQuery = CollisionQueryFacade.new(world, character, body, CollisionTolerances.Default)
    local diagnosticQuery = DiagnosticControllerQuery.new(collisionQuery, body, CollisionTolerances.Default)
    -- The decorator exposes the facade's whole API, but is a different class, so the type checker needs the cast.
    return makeDependencies(character, (diagnosticQuery :: any) :: CollisionQueryFacade, sessionInput)
end

local function _makeProdDependencies(character: Model, sessionInput: SessionInput): RKMNControllerFacadeDependencies
    local world = game.Workspace
    local body = CollisionBody.new(character)
    local collisionQuery = CollisionQueryFacade.new(world, character, body, CollisionTolerances.Default)
    return makeDependencies(character, collisionQuery, sessionInput)
end

local touchLayoutProfile = TouchLayoutProfile.new(TouchGamepadLayoutRegistry.Standard)

local function makeTouchGamepad(deviceDetector: DeviceDetector, playerInput: PlayerInputFacade): TouchGamepadPresenter
    local gamepadUI = TouchGamepadUI.new(LocalPlayer:WaitForChild("PlayerGui"))
    local positioner = MobileButtonPositioner.new()
    return TouchGamepadPresenter.new(deviceDetector, playerInput, gamepadUI, positioner, touchLayoutProfile)
end

-- The player's controls outlive any one character, so the profile is created once rather than per Build.
local controlProfile = ControlProfile.new(KeyboardSchemes.Standard, GamepadSchemes.Standard)

-- Created once for the same reason, so a log attached to the merger survives respawns. Each character's
-- DeviceDetector loads the player's scheme into this mapper.
local inputMapper = InputMapper.new()
local inputActionMerger = InputActionMerger.new(
    HardwareInputSource.new(inputMapper, UserInputService),
    VirtualButtonInputSource.new()
)

-- Also once, so a report filed right after a death still has the inputs that led to it.
local bugReportInputLog = InputActionLog.new(
    inputActionMerger,
    BugReportDraft.MAX_INPUT_LOG_ENTRIES,
    BugReportDraft.MAX_INPUT_LOG_AGE_SECONDS
)

local sessionTimerRegistry = TimerRegistry.new()
local sessionInput: SessionInput = {
    TimerRegistry = sessionTimerRegistry,
    PlayerInput = PlayerInputFacade.new(sessionTimerRegistry, inputActionMerger),
}

local function makeBugReport(deviceDetector: DeviceDetector, playerInput: PlayerInputFacade): BugReportPresenter
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    return BugReportPresenter.new({
        Screen = BugReportScreen.new(playerGui),
        InputLog = bugReportInputLog,
        DeviceDetector = deviceDetector,
        PlayerInput = playerInput,
        GetPlatform = function()
            return PlatformDetector.GetPlatform(UserInputService, GuiService)
        end,
        Submit = function(draft)
            return BugReportPacket:Fire(draft)
        end,
        Delay = task.delay,
    })
end

type Menu = {
    MainMenu: MainMenuPresenter,
    Settings: SettingsPresenter,
}

local function makeSettings(playerInput: PlayerInputFacade, preferences: Preferences): SettingsPresenter
    return SettingsPresenter.new({
        Screen = SettingsScreen.new(LocalPlayer:WaitForChild("PlayerGui")),
        SubtitlePreferences = preferences.SubtitlePreferences,
        VolumePreferences = preferences.VolumePreferences,
        PlayerInput = playerInput,
    })
end

local function makeMainMenu(playerInput: PlayerInputFacade, entries: {MainMenuPresenter.MenuEntry}): MainMenuPresenter
    return MainMenuPresenter.new({
        View = MainMenuView.new(LocalPlayer:WaitForChild("PlayerGui"), entries),
        PlayerInput = playerInput,
        Entries = entries,
    })
end

local function makeControlCustomization(screenGui: ScreenGui, deviceDetector: DeviceDetector, playerInput: PlayerInputFacade): ControlCustomizationUI
    local bindingCapture = BindingCapture.new(UserInputService)
    local view = ControlCustomizationView.new(screenGui)
    return ControlCustomizationUI.new(deviceDetector, controlProfile, playerInput, bindingCapture, view, task.defer)
end

-- The player cannot move these in the touch editor, and a preset leaves them where they are.
local FIXED_TOUCH_CONTROLS: {ControlID} = { InputAction.Menu }

local function makePresetOptions(): {{Id: string, Name: string}}
    local options = {}
    for _, preset in ipairs(TouchLayoutPresets.All) do
        table.insert(options, { Id = preset.Id, Name = preset.Name })
    end
    return options
end

-- Everything the editor needs that is not the editor itself, kept together so the lot can be torn down as one.
type TouchLayoutEditing = {
    Editor: TouchLayoutEditor,
    Screen: TouchLayoutScreen,
    Canvas: TouchLayoutCanvas,
    Positioner: MobileButtonPositioner,
    GamepadUI: TouchGamepadUI
}

-- The editor's ghost controls are a second TouchGamepadUI that is never given to the player's input.
local function makeTouchLayoutEditing(deviceDetector: DeviceDetector, playerInput: PlayerInputFacade): TouchLayoutEditing
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local gamepadUI = TouchGamepadUI.new(playerGui)
    local positioner = MobileButtonPositioner.new()
    local canvas = TouchLayoutCanvas.new({
        GamepadUI = gamepadUI,
        Positioner = positioner,
        GetViewportSize = function()
            return gamepadUI:GetViewportSize()
        end,
        FixedControls = FIXED_TOUCH_CONTROLS,
    })
    local screen = TouchLayoutScreen.new(playerGui, canvas, makePresetOptions())
    local editor = TouchLayoutEditor.new({
        DeviceDetector = deviceDetector,
        LayoutProfile = touchLayoutProfile,
        PlayerInput = playerInput,
        Canvas = canvas,
        Screen = screen,
        Presets = TouchLayoutPresets.All,
        FixedControls = FIXED_TOUCH_CONTROLS,
    })

    return { Editor = editor, Screen = screen, Canvas = canvas, Positioner = positioner, GamepadUI = gamepadUI }
end

-- Build runs per character, so the previous character's device tracking and touch controls are torn down first.
-- The touch controls must go before their PlayerInputFacade does.
local activeDeviceDetector: DeviceDetector? = nil
local activeTouchGamepad: TouchGamepadPresenter? = nil
local activeControlCustomization: ControlCustomizationUI? = nil
local activeTouchLayoutEditing: TouchLayoutEditing? = nil
local activeBugReport: BugReportPresenter? = nil
local activeDebugFacade: DebugFacade? = nil
local activeController: RKMNControllerFacade? = nil
local activeScreenMediator: ExclusiveScreenMediator? = nil
local activeScreenPauser: ScreenPauser? = nil
local activeMenu: Menu? = nil
local activeControlPreferenceReporter: ControlPreferenceReporter? = nil

-- It goes before the screens it watches, which fire a closing signal as they are torn down.
local function destroyScreenMediator(): ()
    if activeScreenPauser then
        activeScreenPauser:Destroy()
        activeScreenPauser = nil
    end
    if activeScreenMediator then
        activeScreenMediator:Destroy()
        activeScreenMediator = nil
    end
end

-- Menu screens hold the player's input suspended while open, so they go before that input is replaced.
local function destroyMenu(): ()
    if activeMenu then
        activeMenu.MainMenu:Destroy()
        activeMenu.Settings:Destroy()
        activeMenu = nil
    end
end

-- It replaces the old reporter only after the old screens are gone, so an edit still open at respawn is sent as they close.
local function replaceControlPreferenceReporter(reporter: ControlPreferenceReporter): ()
    if activeControlPreferenceReporter then
        activeControlPreferenceReporter:Destroy()
    end
    activeControlPreferenceReporter = reporter
end

local function replaceBugReport(bugReport: BugReportPresenter): ()
    if activeBugReport then
        activeBugReport:Destroy()
    end
    activeBugReport = bugReport
end

local function replaceControlCustomization(controlCustomization: ControlCustomizationUI): ()
    if activeControlCustomization then
        activeControlCustomization:Destroy()
    end
    activeControlCustomization = controlCustomization
end

-- The editor hands the previous character's input back when it closes, so it goes before that character's controls.
local function destroyTouchLayoutEditing(): ()
    local editing = activeTouchLayoutEditing
    if not editing then
        return
    end

    editing.Editor:Destroy()
    editing.Screen:Destroy()
    editing.Canvas:Destroy()
    editing.Positioner:Destroy()
    editing.GamepadUI:Destroy()
    activeTouchLayoutEditing = nil
end

local function replaceTouchControls(deviceDetector: DeviceDetector, touchGamepad: TouchGamepadPresenter): ()
    if activeTouchGamepad then
        activeTouchGamepad:Destroy()
    end
    if activeDeviceDetector then
        activeDeviceDetector:Destroy()
    end
    activeDeviceDetector = deviceDetector
    activeTouchGamepad = touchGamepad
end

-- The debug tools read the controller, so they go first. The shared input is left clean for the next one.
local function destroyController(simulation: KinematicSimulation): ()
    if activeDebugFacade then
        activeDebugFacade:Destroy()
        activeDebugFacade = nil
    end
    if activeController then
        activeController:SetInputEnabled(false)
        simulation:UnregisterPlayer(activeController)
        activeController:Destroy()
        activeController = nil
    end
    sessionInput.TimerRegistry:FlushAll()
end

function RKMNControllerBuilder.Build(
    character: Model,
    simulation: KinematicSimulation,
    combatSimulation: CombatSimulation,
    pauseRequester: PauseRequester,
    debugInput: DebugInput,
    camera: RKMNCameraFacade,
    dialogueEntryPoint: ExclusiveScreenMediator.EntryPoint,
    preferences: Preferences
): RKMNControllerFacade
    destroyScreenMediator()
    destroyMenu()
    destroyTouchLayoutEditing()
    destroyController(simulation)

    local screenGui = mountScreenGui("GameScreenGui")
    local world = game.Workspace

    -- The detector loads the profile's scheme for the device in use into the mapper.
    local deviceDetector = DeviceDetector.new(UserInputService, inputMapper, controlProfile)

    local dependencies: RKMNControllerFacadeDependencies = makeDebugDependencies(character, sessionInput)
    local kinematicController = RKMNControllerFacade.new(dependencies)
    kinematicController:SetInputEnabled(true)

    local touchGamepad = makeTouchGamepad(deviceDetector, dependencies.PlayerInput)
    replaceTouchControls(deviceDetector, touchGamepad)
    touchGamepad:Enable()

    local touchLayoutEditing = makeTouchLayoutEditing(deviceDetector, dependencies.PlayerInput)
    activeTouchLayoutEditing = touchLayoutEditing
    touchLayoutEditing.Editor:Enable()

    local controlCustomization = makeControlCustomization(screenGui, deviceDetector, dependencies.PlayerInput)
    replaceControlCustomization(controlCustomization)
    controlCustomization:Enable()

    replaceControlPreferenceReporter(ControlPreferenceReporter.new({
        ControlProfile = controlProfile,
        TouchLayoutProfile = touchLayoutProfile,
        EditingScreens = { controlCustomization, touchLayoutEditing.Editor },
        Submit = function(report)
            ControlPreferencePacket:Fire(report)
        end,
    }))

    local bugReport = makeBugReport(deviceDetector, dependencies.PlayerInput)
    replaceBugReport(bugReport)
    bugReport:Enable()

    local settings = makeSettings(dependencies.PlayerInput, preferences)
    local menuEntries: {MainMenuPresenter.MenuEntry} = {
        {
            Id = "Controls",
            Label = "Controls",
            Open = function()
                local isTouch = deviceDetector:GetCurrentDevice() == InputDevice.Touch
                if isTouch then
                    touchLayoutEditing.Editor:Open()
                else
                    controlCustomization:Open()
                end
            end,
        },
        { Id = "Settings", Label = "Settings", Open = function() settings:Open() end },
        { Id = "BugReport", Label = "Report a bug", Open = function() bugReport:Open() end },
    }
    local mainMenu = makeMainMenu(dependencies.PlayerInput, menuEntries)
    activeMenu = { MainMenu = mainMenu, Settings = settings }

    -- Only one of these screens is ever open; while one is, the others refuse to open and every entry point hides.
    local screenMediator = ExclusiveScreenMediator.new()
    screenMediator:AddScreen(controlCustomization)
    screenMediator:AddScreen(touchLayoutEditing.Editor)
    screenMediator:AddScreen(bugReport)
    screenMediator:AddScreen(settings)
    screenMediator:AddScreen(mainMenu)
    screenMediator:AddEntryPoint(mainMenu)
    screenMediator:AddEntryPoint(touchGamepad)
    screenMediator:AddEntryPoint(dialogueEntryPoint)
    activeScreenMediator = screenMediator

    -- The game stays paused from the first screen opening until the last one closes.
    activeScreenPauser = ScreenPauser.new(
        { controlCustomization, touchLayoutEditing.Editor, bugReport, settings, mainMenu },
        pauseRequester,
        task.defer
    )

    local debugScreenGui = mountScreenGui("DebugScreenGui")
    local debugTool = DebugBuilder.Build(world, debugScreenGui, kinematicController, combatSimulation, camera, debugInput)
    activeDebugFacade = debugTool
    simulation:RegisterPlayer(kinematicController)
    activeController = kinematicController
    debugTool:Enable()

    return kinematicController
end

return RKMNControllerBuilder
