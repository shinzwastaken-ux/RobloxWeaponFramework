local RunService = game:GetService("RunService")
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local aimPart = character:WaitForChild("CharacterAimPart")
local camera = workspace.CurrentCamera

RunService.RenderStepped:Connect(function()
	if aimPart and camera then
		aimPart.CFrame = camera.CFrame
	end
end)