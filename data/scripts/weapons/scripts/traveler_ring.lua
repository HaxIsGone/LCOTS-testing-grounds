local travelerRing = MoveEvent()

-- constants
local TRAVELER_RING_ID = 51258
local BUFF_SPEED = 999

function travelerRing.onEquip(player, item, slot, isCheck)
    if not isCheck then
        -- when equipped, give buff if not fighting
        if not player:isInCombat() then
            player:setSpeed(BUFF_SPEED)
        end
    end
    return true
end

function travelerRing.onDeEquip(player, item, slot)
    -- remove any speed bonus and restore default
    player:setSpeed(player:getBaseSpeed())
    return true
end

-- every time player steps while wearing equipped ring, ensure correct speed
function travelerRing.onStepIn(player, item, position, fromPosition)
    if player:isInCombat() then
        player:setSpeed(player:getBaseSpeed())
    else
        player:setSpeed(BUFF_SPEED)
    end
    return true
end

travelerRing:type("equip")
travelerRing:slot("ring")
travelerRing:id(TRAVELER_RING_ID)
travelerRing:register()
