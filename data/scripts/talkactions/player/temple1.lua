local temple = TalkAction("!temple")

function temple.onSay(player, words, param)
	player:teleportTo(Position(32367, 32241, 7))
	return true
end

temple:groupType("normal")
temple:register()