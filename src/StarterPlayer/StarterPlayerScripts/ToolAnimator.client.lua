local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

local function onCharacterAdded(char)
	char.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			-- Connect activation for procedural animation
			local db = false
			child.Activated:Connect(function()
				if db then return end
				db = true
				
				-- Original grip
				local ogGrip = child.Grip
				
				-- Swing forward
				local swingGrip = ogGrip * CFrame.Angles(math.rad(-60), 0, 0) * CFrame.new(0, 1, -1)
				
				local ti = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				
				-- Create a temporary CFrameValue to tween
				local cv = Instance.new("CFrameValue")
				cv.Value = ogGrip
				cv.Changed:Connect(function(newGrip)
					child.Grip = newGrip
				end)
				
				local t1 = TweenService:Create(cv, ti, {Value = swingGrip})
				t1:Play()
				t1.Completed:Wait()
				
				local ti2 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				local t2 = TweenService:Create(cv, ti2, {Value = ogGrip})
				t2:Play()
				t2.Completed:Wait()
				
				cv:Destroy()
				task.wait(0.1)
				db = false
			end)
		end
	end)
end

if player.Character then
	onCharacterAdded(player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)
