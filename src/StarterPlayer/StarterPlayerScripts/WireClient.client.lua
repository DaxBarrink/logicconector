--!strip
--!nocheck
-- WireClient: handle mouse clicks to connect pins.
-- Drop into StarterPlayerScripts as a LocalScript named "WireClient".

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local playerMouse = player:GetMouse()

local WireModule = require(ReplicatedStorage.Shared:WaitForChild("WireModule"))

-- Track the currently selected pin (first click)
local selectedPin = nil
local selectedVisual = nil

local SELECT_COLOR = Color3.fromRGB(255, 255, 100)

local function findPinFromPart(part)
	-- Walk up the ancestry to find a pin visual
	local current = part
	while current do
		for _, node in ipairs(workspace.Nodes:GetChildren()) do
			for pinName, pin in pairs(node.Pins or {}) do
				if pin.Visual == current then
					return pin
				end
			end
		end
		current = current.Parent
	end
	return nil
end

-- Note: pin data lives server-side. This client script is a stub
-- for the interaction flow. In a real multiplayer game, pin selection
-- and connection requests would go through RemoteEvents.
-- For a single-player or server-authoritative calculator,
-- handle clicks directly on the server instead.

playerMouse.Button1Down:Connect(function()
	local hit = playerMouse.Target
	if not hit then
		if selectedVisual then
			selectedVisual.Color = selectedVisual.Color -- reset
			selectedPin = nil
			selectedVisual = nil
		end
		return
	end

	-- In a real implementation, you'd raycast or use a solver to
	-- find which pin was clicked and send a RemoteEvent to the server.
	-- This is left as a integration point for your game.
end)
