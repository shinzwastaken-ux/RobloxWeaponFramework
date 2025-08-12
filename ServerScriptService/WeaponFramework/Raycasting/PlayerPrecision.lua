local ActivityChecker = {}
local TaggedPlayers = {}

function ActivityChecker.Check(player, tags)
	local userId = player.UserId
	local playerTag = TaggedPlayers[userId] or 0
	playerTag += tags
	TaggedPlayers[userId] = playerTag

	if playerTag >= 3 then
		player:Kick("You have been kicked due to suspicious activity.")
		TaggedPlayers[userId] = nil
	end
	--TODO: Ban Player if tags >= 10. Store tags in DataStorage. DataStorage resets every 36 hours
end

return ActivityChecker