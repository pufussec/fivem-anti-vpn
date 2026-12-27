local raw = LoadResourceFile(GetCurrentResourceName(), "config.json")
local conf = raw and json.decode(raw)

if not conf or not conf.key or conf.key == "YOUR_API_KEY" then
    print("^1config.json is missing or has no key. Nobody is being checked.^7")
    return
end


local block = {}
for _, kind in ipairs(conf.block or { "vpn", "tor", "datacenter" }) do
    block[kind] = true
end


local keep = (conf.cache_hours or 6) * 3600
local known = {}
local waiting = {}



local function is_local(ip)
    local a, b = ip:match("^(%d+)%.(%d+)%.")
    a, b = tonumber(a), tonumber(b)

    return a == 10 or a == 127
        or (a == 192 and b == 168)
        or (a == 172 and b >= 16 and b <= 31)
end


local function finish(ip, kind)
    local list = waiting[ip]
    if not list then return end

    waiting[ip] = nil
    for _, done in ipairs(list) do
        done(kind)
    end
end


local function check(ip, done)
    local old = known[ip]
    if old and old.till > os.time() then return done(old.kind) end

    if waiting[ip] then
        table.insert(waiting[ip], done)
        return
    end

    local list = { done }
    waiting[ip] = list


    SetTimeout(8000, function()
        if waiting[ip] == list then
            print("^3The VPN check took too long, so the player got in.^7")
            finish(ip, false)
        end
    end)


    PerformHttpRequest("https://api.pufus.win/api/vpn/" .. ip, function(status, body)
        local ok, data = pcall(json.decode, body or "")

        if status == 200 and ok and data and data.ok then
            local kind = data.detected and data.type or false
            known[ip] = { kind = kind, till = os.time() + keep }
            if waiting[ip] == list then finish(ip, kind) end
        elseif waiting[ip] == list then
            print(("^3The VPN check answered %s, so the player got in.^7"):format(status))
            finish(ip, false)
        end
    end, "GET", "", { ["Authorization"] = "Bearer " .. conf.key })
end



AddEventHandler("playerConnecting", function(name, _, deferrals)
    local src = source
    local ip = GetPlayerEndpoint(src)

    if not ip or is_local(ip) or IsPlayerAceAllowed(src, "antivpn.bypass") then return end

    deferrals.defer()
    Wait(0)
    deferrals.update(conf.checking or "Checking your connection...")

    check(ip, function(kind)
        if kind and block[kind] then
            if conf.log then print(("%s was refused: %s"):format(name, kind)) end
            deferrals.done(conf.message or "Turn off your VPN or proxy and join again.")
        else
            deferrals.done()
        end
    end)
end)


CreateThread(function()
    while true do
        Wait(600000)

        local now = os.time()
        for ip, item in pairs(known) do
            if item.till <= now then known[ip] = nil end
        end
    end
end)
