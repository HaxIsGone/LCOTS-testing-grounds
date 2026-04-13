local depo = TalkAction("!depo")

function depo.onSay(player, words, param)
	player:teleportTo(Position(32345, 32225, 7))
	return true
end

depo:groupType("normal")
depo:register()