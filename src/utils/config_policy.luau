const private_fields: { [string]: boolean? } = {
	webhook_url = true,
	webhook_graph_url = true,
	dashboard_key = true,
}

const function IsPrivate(id: string): boolean
	return private_fields[id] == true
end

const function ValidateName(name: string): (boolean, string?)
	if name == "" or name:match("^%s*$") then
		return false, "Config name cannot be empty"
	elseif name:sub(1, 1) == "_" then
		return false, "Config name cannot start with an underscore"
	elseif name:match('[<>:"/\\|?*%c]') then
		return false, "Config name contains invalid characters"
	elseif name:match("^%s") or name:match("[%s.]$") then
		return false, "Config name cannot start or end with whitespace or end with a dot"
	elseif name:lower():match("%.json$") then
		return false, "Config name cannot end with .json"
	end

	const stem = (name:match("^[^.]+") or name):upper()
	if
		stem == "CON"
		or stem == "PRN"
		or stem == "AUX"
		or stem == "NUL"
		or stem:match("^COM[1-9]$")
		or stem:match("^LPT[1-9]$")
	then
		return false, "Config name is reserved"
	end

	return true, nil
end

return {
	IsPrivate = IsPrivate,
	ValidateName = ValidateName,
}
