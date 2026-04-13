local utanihur = TalkAction("!hur")

local UTANIHUR_STORAGE = 45090
local BUFF_SPEED = 60000

function utanihur.onSay(player, words, param)
	-- Check if already has buff
	if player:getStorageValue(UTANIHUR_STORAGE) == 1 then
		--player:sendTextMessage(MESSAGE_INFO, "You already have the Bzium Bzium! speed buff active.")
		return true
	end

	-- Set speed to 999
	player:setSpeed(BUFF_SPEED)
	
	-- Flag that buff is active
	player:setStorageValue(UTANIHUR_STORAGE, 1)
	
	--player:sendTextMessage(MESSAGE_INFO, "You cast Bzium Bzium! Your speed is increased to 999.")
	return true
end

utanihur:groupType("normal")
utanihur:register()
