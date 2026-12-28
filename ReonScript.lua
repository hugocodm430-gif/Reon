-- Inside your RenderStepped loop, replace the drain block with this:
local hasUnlimitedEnergy = INFINITE_ENERGY or (player:GetAttribute("UnlimitedEnergy") == true)

if wantsSprint and (hasUnlimitedEnergy or energy > 0) then
	humanoid.WalkSpeed = SPRINT_SPEED
	if not hasUnlimitedEnergy then
		energy = math.max(0, energy - DRAIN_PER_SEC * dt)
		lastDrainTime = os.clock()
	end
else
	humanoid.WalkSpeed = WALK_SPEED
	if os.clock() - lastDrainTime >= REGEN_DELAY and energy < MAX_ENERGY then
		energy = math.min(MAX_ENERGY, energy + REGEN_PER_SEC * dt)
	end
end
