local function urgent(start: number?, duration: number?, now: number, travel: number): number?
	if not start or not duration or duration <= 0 then
		return 0
	end
	local remaining = math.max(0, start + duration - now)
	if remaining > 4 + travel then
		return nil
	end
	return remaining / duration
end

local function better(score: number?, distance: number, best: number?, bestDistance: number?): boolean
	return score ~= nil and (best == nil or score < best or score == best and (not bestDistance or distance < bestDistance))
end

return { Urgent = urgent, Better = better }
