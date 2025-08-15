local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer

-- Sound Effects
local function playSound(soundId)
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://" .. soundId
	sound.Parent = SoundService
	sound:Play()
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
end

-- Play initial sound
playSound("2865227271")

-- GUI Creation
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SuperRingPartsGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 300) -- Increased height to 300
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -150) -- Adjusted position for the new size
MainFrame.BorderSizePixel = 0
MainFrame.BackgroundColor3 = Color3.fromRGB(35, 39, 42) -- Dark, original background
MainFrame.Parent = ScreenGui

-- Make the GUI round
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 15)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.Text = "THE GREAT EVIL!!!!!"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.BackgroundColor3 = Color3.fromRGB(54, 57, 63) -- Dark header
Title.Font = Enum.Font.Roboto
Title.TextSize = 22
Title.Parent = MainFrame

-- Round the title's top corners
local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 15)
TitleCorner.Parent = Title

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0.8, 0, 0, 40)
ToggleButton.Position = UDim2.new(0.1, 0, 0.15, 0) -- Adjusted position
ToggleButton.Text = "Evil Off"
ToggleButton.BackgroundColor3 = Color3.fromRGB(224, 50, 50) -- Red for Off
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Font = Enum.Font.Roboto
ToggleButton.TextSize = 18
ToggleButton.Parent = MainFrame

-- Round the toggle button
local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 8)
ToggleCorner.Parent = ToggleButton

-- Configuration table (no saving/loading, just default values)
local config = {
	height = 12.5, -- The new fixed height for the parts to gravitate to
	radius = 10,   -- The radius of the spinning cloud
	spinSpeed = 50 -- How fast the parts orbit the player
}
local MAX_PARTS = 25 -- The maximum number of parts that can be collected

-- Function to create control buttons and textboxes
local function createControl(name, positionY, labelText, defaultValue, callback)
	local DecreaseButton = Instance.new("TextButton")
	DecreaseButton.Size = UDim2.new(0.2, 0, 0, 40)
	DecreaseButton.Position = UDim2.new(0.1, 0, positionY, 0)
	DecreaseButton.Text = "-"
	DecreaseButton.BackgroundColor3 = Color3.fromRGB(64, 68, 75) -- Dark gray button
	DecreaseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	DecreaseButton.Font = Enum.Font.Roboto
	DecreaseButton.TextSize = 18
	DecreaseButton.Parent = MainFrame

	local IncreaseButton = Instance.new("TextButton")
	IncreaseButton.Size = UDim2.new(0.2, 0, 0, 40)
	IncreaseButton.Position = UDim2.new(0.7, 0, positionY, 0)
	IncreaseButton.Text = "+"
	IncreaseButton.BackgroundColor3 = Color3.fromRGB(64, 68, 75) -- Dark gray button
	IncreaseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	IncreaseButton.Font = Enum.Font.Roboto
	IncreaseButton.TextSize = 18
	IncreaseButton.Parent = MainFrame

	local Display = Instance.new("TextLabel")
	Display.Size = UDim2.new(0.4, 0, 0, 40)
	Display.Position = UDim2.new(0.3, 0, positionY, 0)
	Display.Text = labelText .. ": " .. defaultValue
	Display.BackgroundColor3 = Color3.fromRGB(88, 101, 242) -- Glowing blue for info
	Display.TextColor3 = Color3.fromRGB(255, 255, 255)
	Display.Font = Enum.Font.Roboto
	Display.TextSize = 18
	Display.Parent = MainFrame

	local TextBox = Instance.new("TextBox")
	TextBox.Size = UDim2.new(0.8, 0, 0, 35)
	TextBox.Position = UDim2.new(0.1, 0, positionY + 0.15, 0) -- Adjusted position
	TextBox.PlaceholderText = "Enter " .. labelText
	TextBox.BackgroundColor3 = Color3.fromRGB(54, 57, 63) -- Darker gray input field
	TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
	TextBox.Font = Enum.Font.Roboto
	TextBox.TextSize = 18
	TextBox.Parent = MainFrame

	local TextBoxCorner = Instance.new("UICorner")
	TextBoxCorner.CornerRadius = UDim.new(0, 8)
	TextBoxCorner.Parent = TextBox

	DecreaseButton.MouseButton1Click:Connect(function()
		local value = tonumber(Display.Text:match("%d+"))
		value = math.max(0, value - 1)
		Display.Text = labelText .. ": " .. value
		callback(value)
		playSound("12221967")
	end)

	IncreaseButton.MouseButton1Click:Connect(function()
		local value = tonumber(Display.Text:match("%d+"))
		value = math.min(100, value + 1)
		Display.Text = labelText .. ": " .. value
		callback(value)
		playSound("12221967")
	end)

	TextBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			local newValue = tonumber(TextBox.Text)
			if newValue then
				newValue = math.clamp(newValue, 0, 100)
				Display.Text = labelText .. ": " .. newValue
				TextBox.Text = ""
				callback(newValue)
				playSound("12221967")
			else
				TextBox.Text = ""
			end
		end
	end)
end

-- Only keep the height control, renamed for clarity
createControl("Height", 0.35, "Gravitation Height", config.height, function(value)
	config.height = value
end)

-- Add the new "Recall Parts" button
local RecallButton = Instance.new("TextButton")
RecallButton.Size = UDim2.new(0.8, 0, 0, 40)
RecallButton.Position = UDim2.new(0.1, 0, 0.6, 0) -- Adjusted position
RecallButton.Text = "Recall Parts"
RecallButton.BackgroundColor3 = Color3.fromRGB(88, 101, 242) -- Blue button
RecallButton.TextColor3 = Color3.fromRGB(255, 255, 255)
RecallButton.Font = Enum.Font.Roboto
RecallButton.TextSize = 18
RecallButton.Parent = MainFrame

-- Round the recall button
local RecallCorner = Instance.new("UICorner")
RecallCorner.CornerRadius = UDim.new(0, 8)
RecallCorner.Parent = RecallButton

-- Add minimize button
local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Size = UDim2.new(0, 30, 0, 30)
MinimizeButton.Position = UDim2.new(1, -35, 0, 5)
MinimizeButton.Text = "-"
MinimizeButton.BackgroundColor3 = Color3.fromRGB(64, 68, 75) -- Dark gray button
MinimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeButton.Font = Enum.Font.Roboto
MinimizeButton.TextSize = 15
MinimizeButton.Parent = MainFrame

-- Round the minimize button
local MinimizeCorner = Instance.new("UICorner")
MinimizeCorner.CornerRadius = UDim.new(0, 15)
MinimizeCorner.Parent = MinimizeButton

-- Minimize functionality
local minimized = false
MinimizeButton.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		MainFrame:TweenSize(UDim2.new(0, 300, 0, 40), "Out", "Quad", 0.3, true)
		MinimizeButton.Text = "+"
		for _, child in pairs(MainFrame:GetChildren()) do
			if child:IsA("GuiObject") and child ~= Title and child ~= MinimizeButton then
				child.Visible = false
			end
		end
	else
		MainFrame:TweenSize(UDim2.new(0, 300, 0, 300), "Out", "Quad", 0.3, true)
		MinimizeButton.Text = "-"
		for _, child in pairs(MainFrame:GetChildren()) do
			if child:IsA("GuiObject") then
				child.Visible = true
			end
		end
	end
	playSound("12221967")
end)

-- Make GUI draggable
local dragging
local dragInput
local dragStart
local startPos

local function update(input)
	local delta = input.Position - dragStart
	MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

MainFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = MainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

MainFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		update(input)
	end
end)

-- The NEW Code: Stack and Shoot logic
local Workspace = game:GetService("Workspace")
local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

local stackedParts = {}
local activeProjectiles = {} -- A table to track parts that have been shot
local evilEnabled = false
local lastClickTime = 0
local lastShootTime = 0
local shootCooldown = 0.5

-- Part filtering function
local function RetainPart(part)
	if part:IsA("BasePart") and not part.Anchored and part:IsDescendantOf(workspace) then
		if part.Parent == LocalPlayer.Character or part:IsDescendantOf(LocalPlayer.Character) then
			return false
		end
		return true
	end
	return false
end

-- Function to check if a part is being managed by the script
local function isManagedPart(part)
	-- Traverse up the hierarchy to check if any ancestor is a part being managed
	local currentPart = part
	while currentPart do
		if table.find(stackedParts, currentPart) or table.find(activeProjectiles, currentPart) then
			return true
		end
		currentPart = currentPart.Parent
	end
	return false
end

-- Function to add a part to the stack, with a max limit, based on proximity
local function updateStackedParts()
	-- Only add parts if the total is less than the max
	if (#stackedParts + #activeProjectiles) >= MAX_PARTS then
		return
	end

	local playerPosition = humanoidRootPart.Position
	local partsInWorkspace = {}

	-- Get all valid parts in the workspace that are NOT currently being managed
	for _, part in pairs(workspace:GetDescendants()) do
		if RetainPart(part) and not isManagedPart(part) then
			table.insert(partsInWorkspace, part)
		end
	end

	-- Sort the parts by distance to the player
	table.sort(partsInWorkspace, function(partA, partB)
		return (partA.Position - playerPosition).Magnitude < (partB.Position - playerPosition).Magnitude
	end)

	-- Add the closest parts to the orb, up to the MAX_PARTS limit
	for i = 1, math.min(#partsInWorkspace, MAX_PARTS - (#stackedParts + #activeProjectiles)) do
		local part = partsInWorkspace[i]
		if not table.find(stackedParts, part) then
			table.insert(stackedParts, part)
			part.CanCollide = false
		end
	end
end

-- Function to remove a part from the stack
local function removePart(part)
	local index = table.find(stackedParts, part)
	if index then
		table.remove(stackedParts, index)
	end
end

-- The "gravitate and spin" physics loop
RunService.Heartbeat:Connect(function()
	if not evilEnabled then return end

	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end

	-- Continuously update the parts in the orb based on proximity
	updateStackedParts()

	-- Clean up any parts in the stackedParts table that no longer exist
	for i = #stackedParts, 1, -1 do
		local part = stackedParts[i]
		-- If the part is no longer a valid instance or its parent is nil, remove it.
		if not part or not part.Parent then
			table.remove(stackedParts, i)
		end
	end

	local basePosition = humanoidRootPart.Position + Vector3.new(0, config.height, 0)

	for i, part in ipairs(stackedParts) do
		-- Calculate the orbiting position
		local angle = os.clock() * config.spinSpeed + i * (math.pi * 2 / #stackedParts)
		local orbitOffset = Vector3.new(math.cos(angle) * config.radius, 0, math.sin(angle) * config.radius)
		local targetPos = basePosition + orbitOffset

		-- Use BodyVelocity to move the part towards the target position
		local bodyVelocity = part:FindFirstChild("StackVelocity")
		if not bodyVelocity then
			bodyVelocity = Instance.new("BodyVelocity")
			bodyVelocity.Name = "StackVelocity"
			bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
			bodyVelocity.Parent = part
		end

		-- Calculate a velocity vector that moves the part towards its target position
		local direction = (targetPos - part.Position)
		if direction.Magnitude > 1 then
			bodyVelocity.Velocity = direction.unit * 50
		else
			bodyVelocity.Velocity = Vector3.new(0,0,0)
		end

		-- Add violent spinning to the parts in the orb
		local bodyAngularVelocity = part:FindFirstChild("StackAngularVelocity")
		if not bodyAngularVelocity then
			bodyAngularVelocity = Instance.new("BodyAngularVelocity")
			bodyAngularVelocity.Name = "StackAngularVelocity"
			bodyAngularVelocity.AngularVelocity = Vector3.new(300, 300, 300) -- Very fast spin
			bodyAngularVelocity.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
			bodyAngularVelocity.Parent = part
		end
	end
end)

-- The "shooting" input and logic
UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
	if gameProcessedEvent then return end

	if evilEnabled and input.UserInputType == Enum.UserInputType.MouseButton1 then
		local currentTime = os.clock()
		if currentTime - lastClickTime < 0.25 and #stackedParts > 0 and (currentTime - lastShootTime > shootCooldown) then
			local partToShoot = stackedParts[#stackedParts]
			table.remove(stackedParts, #stackedParts)

			-- Remove the BodyVelocity that was holding it in place
			if partToShoot:FindFirstChild("StackVelocity") then
				partToShoot:FindFirstChild("StackVelocity"):Destroy()
			end
			-- Remove the BodyAngularVelocity from the orb
			if partToShoot:FindFirstChild("StackAngularVelocity") then
				partToShoot:FindFirstChild("StackAngularVelocity"):Destroy()
			end

			local mouse = LocalPlayer:GetMouse()
			local mousePosition = mouse.Hit.Position

			-- Enable collision on the part once it's shot
			partToShoot.CanCollide = true

			-- Create a BodyVelocity to shoot the part in a straight line
			local shootDirection = (mousePosition - partToShoot.Position).unit
			local shootVelocity = Instance.new("BodyVelocity")
			shootVelocity.Name = "ProjectileVelocity"
			shootVelocity.Velocity = shootDirection * 200 -- INCREASED SPEED
			shootVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
			shootVelocity.Parent = partToShoot

			table.insert(activeProjectiles, partToShoot) -- Track the part as a projectile

			-- Play the shooting sound
			playSound("8198179939")

			-- Add a Touched event to the part to make it spin upon impact
			local hitConnection
			hitConnection = partToShoot.Touched:Connect(function(otherPart)
				-- Check if the part is one of our own managed parts (in the orb or another projectile). If so, ignore the collision.
				if isManagedPart(otherPart) then
					return
				end

				-- Now, any impact with an unmanaged part (including walls or the ground) will trigger the orb of doom effect

				-- Clean up the projectile velocity
				local projectileVelocity = partToShoot:FindFirstChild("ProjectileVelocity")
				if projectileVelocity then projectileVelocity:Destroy() end

				-- Disconnect the Touched event so it only fires once
				hitConnection:Disconnect()

				-- Stop its linear motion and apply gravitation to the hit point
				local bodyPosition = partToShoot:FindFirstChild("BodyPosition")
				if not bodyPosition then
					bodyPosition = Instance.new("BodyPosition")
					bodyPosition.Name = "BodyPosition"
					bodyPosition.D = 500 -- Damping factor
					bodyPosition.P = 100000 -- Proportional force
					bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
					bodyPosition.Parent = partToShoot
				end
				bodyPosition.Position = partToShoot.Position -- Set its target position to its current position

				-- Create a BodyAngularVelocity to make the part spin violently
				local bodyAngularVelocity = partToShoot:FindFirstChild("BodyAngularVelocity")
				if not bodyAngularVelocity then
					bodyAngularVelocity = Instance.new("BodyAngularVelocity")
					bodyAngularVelocity.Name = "BodyAngularVelocity"
					bodyAngularVelocity.AngularVelocity = Vector3.new(300, 300, 300) -- Very fast spin
					bodyAngularVelocity.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
					bodyAngularVelocity.Parent = partToShoot
				end

				-- Add a second Touched event to the spinning part to fling objects
				local flingConnection
				flingConnection = partToShoot.Touched:Connect(function(flungPart)
					-- This flinging logic now only runs if the spinning part hits a player's character.
					local hitCharacter = flungPart.Parent
					if hitCharacter and hitCharacter:FindFirstChildOfClass("Humanoid") then
						-- Ensure we are not flinging ourselves or a part of our character
						if flungPart and flungPart.Parent ~= partToShoot.Parent and flungPart.Parent ~= LocalPlayer.Character then
							local flingDirection = (flungPart.Position - partToShoot.Position).unit
							if flungPart:IsA("BasePart") and not flungPart.Anchored then
								flungPart.Velocity = flingDirection * 5000 -- Fling it thousands of studs away
							end
						end
					end
				end)
			end)

			-- The projectile will now persist until recalled.
			-- I have removed the Debris:AddItem() call.

			lastShootTime = currentTime
		end
		lastClickTime = currentTime
	end
end)

-- Recall Button functionality
RecallButton.MouseButton1Click:Connect(function()
	for i = #activeProjectiles, 1, -1 do
		local part = activeProjectiles[i]

		-- Make sure the part still exists before trying to recall it
		if not part or not part.Parent then
			table.remove(activeProjectiles, i)
			continue -- Skip to the next part
		end

		-- Remove the physics objects that keep it still and spinning
		local bodyPosition = part:FindFirstChild("BodyPosition")
		if bodyPosition then bodyPosition:Destroy() end
		local bodyAngularVelocity = part:FindFirstChild("BodyAngularVelocity")
		if bodyAngularVelocity then bodyAngularVelocity:Destroy() end
		local projectileVelocity = part:FindFirstChild("ProjectileVelocity")
		if projectileVelocity then projectileVelocity:Destroy() end

		-- Immediately move the part to the player's position to prevent it from flying off
		part.CFrame = humanoidRootPart.CFrame
		part.CanCollide = false

		-- Make it a part of the stacked orb again
		table.remove(activeProjectiles, i)
		table.insert(stackedParts, part)
	end
	playSound("12221967")
end)

-- Button functionality
ToggleButton.MouseButton1Click:Connect(function()
	evilEnabled = not evilEnabled

	if evilEnabled then
		-- Evil is now ON. Repopulate the table with new parts.
		updateStackedParts()
		ToggleButton.Text = "Evil On"
		ToggleButton.BackgroundColor3 = Color3.fromRGB(75, 179, 72)
	else
		-- Evil is now OFF. Clear the table and reset the parts.
		for i = #stackedParts, 1, -1 do
			local part = stackedParts[i]
			-- Remove physics modifiers
			local bodyVelocity = part:FindFirstChild("StackVelocity")
			if bodyVelocity then bodyVelocity:Destroy() end
			local bodyAngularVelocity = part:FindFirstChild("StackAngularVelocity")
			if bodyAngularVelocity then bodyAngularVelocity:Destroy() end

			-- Re-enable collision
			part.CanCollide = true

			-- Remove the part from the table
			table.remove(stackedParts, i)
		end
		-- NEW: Also clean up all active projectiles when the button is turned off
		for i = #activeProjectiles, 1, -1 do
			local part = activeProjectiles[i]
			if part and part.Parent then
				part:Destroy()
			end
		end
		activeProjectiles = {}

		ToggleButton.Text = "Evil Off"
		ToggleButton.BackgroundColor3 = Color3.fromRGB(224, 50, 50)
	end

	playSound("12221967")
end)

-- NEW: Add an event listener to destroy the GUI and clean up parts on player death
LocalPlayer.CharacterAdded:Connect(function(character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.Died:Connect(function()
		-- Destroy the GUI
		if ScreenGui and ScreenGui.Parent then
			ScreenGui:Destroy()
		end

		-- Clean up all managed parts to prevent memory leaks
		for _, part in ipairs(stackedParts) do
			if part and part.Parent then
				part:Destroy()
			end
		end
		for _, part in ipairs(activeProjectiles) do
			if part and part.Parent then
				part:Destroy()
			end
		end
		stackedParts = {}
		activeProjectiles = {}
	end)
end)


-- Get player thumbnail
local userId = Players:GetUserIdFromNameAsync("Robloxlukasgames")
local thumbType = Enum.ThumbnailType.HeadShot
local thumbSize = Enum.ThumbnailSize.Size420x420
local content, isReady = Players:GetUserThumbnailAsync(userId, thumbType, thumbSize)

StarterGui:SetCore("SendNotification", {
	Title = "Hey",
	Text = "Enjoy the Script!",
	Icon = content,
	Duration = 5
})

StarterGui:SetCore("SendNotification", {
	Title = "TIPS",
	Text = "Click Textbox to edit any value. Double-click to shoot a part!",
	Icon = content,
	Duration = 5
})

StarterGui:SetCore("SendNotification", {
	Title = "Credits",
	Text = "On scriptblox!",
	Icon = content,
	Duration = 5
})
