local internalNpcName = "Tom the Changer"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 128,
	lookHead = 95,
	lookBody = 95,
	lookLegs = 95,
	lookFeet = 95,
	lookAddons = 0,
}

npcConfig.flags = {
	floorchange = false,
}

npcConfig.voices = {
	interval = 15000,
	chance = 50,
	{ text = "Need a new path? I can change your profession." },
	{ text = "I can switch you to a basic vocation: knight, paladin, druid, sorcerer or monk." },
}

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)

npcType.onThink = function(npc, interval)
	npcHandler:onThink(npc, interval)
end

npcType.onAppear = function(npc, creature)
	npcHandler:onAppear(npc, creature)
end

npcType.onDisappear = function(npc, creature)
	npcHandler:onDisappear(npc, creature)
end

npcType.onMove = function(npc, creature, fromPosition, toPosition)
	npcHandler:onMove(npc, creature, fromPosition, toPosition)
end

npcType.onSay = function(npc, creature, type, message)
	npcHandler:onSay(npc, creature, type, message)
end

npcType.onCloseChannel = function(npc, creature)
	npcHandler:onCloseChannel(npc, creature)
end

keywordHandler:addKeyword({ "name" }, StdModule.say, {
	npcHandler = npcHandler,
	text = "I am Tom the Changer.",
})

keywordHandler:addKeyword({ "job" }, StdModule.say, {
	npcHandler = npcHandler,
	text = "I only change professions. Nothing else.",
})

local topicToVocation = {
	[1] = VOCATION.ID.KNIGHT,
	[2] = VOCATION.ID.PALADIN,
	[3] = VOCATION.ID.DRUID,
	[4] = VOCATION.ID.SORCERER,
	[5] = VOCATION.ID.MONK,
}

local topicToName = {
	[1] = "knight",
	[2] = "paladin",
	[3] = "druid",
	[4] = "sorcerer",
	[5] = "monk",
}

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not player then
		return false
	end

	local playerId = player:getId()

	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local topic = npcHandler:getTopic(playerId)

	if MsgContains(message, "change") or MsgContains(message, "profession") or MsgContains(message, "class") or MsgContains(message, "vocation") then
		npcHandler:say("I can change you to a basic vocation: {knight}, {paladin}, {druid}, {sorcerer} or {monk}. Which one do you choose?", npc, creature)
		npcHandler:setTopic(playerId, 0)
		return true
	end

	if MsgContains(message, "knight") then
		npcHandler:say("Do you want to become a basic {knight}?", npc, creature)
		npcHandler:setTopic(playerId, 1)
		return true
	elseif MsgContains(message, "paladin") then
		npcHandler:say("Do you want to become a basic {paladin}?", npc, creature)
		npcHandler:setTopic(playerId, 2)
		return true
	elseif MsgContains(message, "druid") then
		npcHandler:say("Do you want to become a basic {druid}?", npc, creature)
		npcHandler:setTopic(playerId, 3)
		return true
	elseif MsgContains(message, "sorcerer") then
		npcHandler:say("Do you want to become a basic {sorcerer}?", npc, creature)
		npcHandler:setTopic(playerId, 4)
		return true
	elseif MsgContains(message, "monk") then
		npcHandler:say("Do you want to become a basic {monk}?", npc, creature)
		npcHandler:setTopic(playerId, 5)
		return true
	end

	if topic >= 1 and topic <= 5 then
		if MsgContains(message, "yes") then
			local newVocationId = topicToVocation[topic]
			player:setVocation(newVocationId)
			npcHandler:say("Done. You are now a basic " .. topicToName[topic] .. ".", npc, creature)
			npcHandler:setTopic(playerId, 0)
			return true
		elseif MsgContains(message, "no") then
			npcHandler:say("All right. Tell me which vocation you want: {knight}, {paladin}, {druid}, {sorcerer} or {monk}.", npc, creature)
			npcHandler:setTopic(playerId, 0)
			return true
		end
	end

	return true
end

local function greetCallback(npc, creature)
	npcHandler:setMessage(MESSAGE_GREET, "Welcome. I only change profession to a basic vocation. Say {change} if you want to switch.")
	return true
end

npcHandler:setCallback(CALLBACK_GREET, greetCallback)
npcHandler:setMessage(MESSAGE_FAREWELL, "Good bye.")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)