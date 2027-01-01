const Policy = require("../src/utils/config_policy")

for _, name in ipairs({ "default", "Blue Hive", "red_2", "profil-é" }) do
	assert(Policy.ValidateName(name), name)
end

for _, name in ipairs({ "", " ", "_autoload", "../outside", "a/b", "a\\b", "profile.JSON", "trailing.", " name", "name ", "CON", "lpt1.foo", "a\n" }) do
	assert(not Policy.ValidateName(name), name)
end

for _, id in ipairs({ "webhook_url", "webhook_graph_url", "dashboard_key" }) do
	assert(Policy.IsPrivate(id), id)
end

assert(not Policy.IsPrivate("color"))
assert(not Policy.IsPrivate("autofarm"))

print("Config policy tests passed")
