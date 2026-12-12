local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer

local NX = {
    connected = false,
    activity = "idle",
}

function NX.setConnected(value)
    NX.connected = value and true or false
    _G.NX_CONNECTED = NX.connected
end

function NX.setActivity(text)
    NX.activity = tostring(text)
end

_G.NX = NX

local function getParent()
    local ok, hui = pcall(function()
        return gethui()
    end)
    if ok and hui then
        return hui
    end
    local ok2, gui = pcall(function()
        return player:WaitForChild("PlayerGui", 10)
    end)
    if ok2 then
        return gui
    end
    return nil
end

local parent = getParent()

local TEXT = Color3.new(1, 1, 1)
local GREEN = Color3.fromRGB(88, 232, 148)
local RED = Color3.fromRGB(236, 92, 92)

local dot = nil
local pillLabel = nil

pcall(function()
    if parent then
        for _, name in ipairs({ "NX_RBLX", "NX_", "NX_Interface" }) do
            local old = parent:FindFirstChild(name)
            if old then
                old:Destroy()
            end
        end

        local screen = Instance.new("ScreenGui")
        screen.Name = "NX_RBLX"
        screen.IgnoreGuiInset = true
        screen.ResetOnSpawn = false
        screen.DisplayOrder = 2147483647
        screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screen.Parent = parent

        local banner = Instance.new("Frame")
        banner.Name = "NX_"
        banner.BackgroundColor3 = Color3.new(0, 0, 0)
        banner.BorderSizePixel = 0
        banner.Position = UDim2.new(0, 0, 0, 0)
        banner.Size = UDim2.new(1, 0, 0, 140)
        banner.ZIndex = 10
        banner.Parent = screen

        local gradient = Instance.new("UIGradient")
        gradient.Name = "NX_"
        gradient.Rotation = 90
        gradient.Parent = banner

        local pill = Instance.new("Frame")
        pill.Name = "NX_"
        pill.AnchorPoint = Vector2.new(0.5, 0)
        pill.BackgroundColor3 = Color3.new(0, 0, 0)
        pill.BackgroundTransparency = 0.15
        pill.BorderSizePixel = 0
        pill.Position = UDim2.new(0.5, 0, 0, 16)
        pill.Size = UDim2.new(0, 190, 0, 30)
        pill.ZIndex = 20
        pill.Parent = screen

        local pillCorner = Instance.new("UICorner")
        pillCorner.Name = "NX_"
        pillCorner.CornerRadius = UDim.new(1, 0)
        pillCorner.Parent = pill

        local pillStroke = Instance.new("UIStroke")
        pillStroke.Name = "NX_"
        pillStroke.Color = Color3.new(1, 1, 1)
        pillStroke.Transparency = 0.6
        pillStroke.Thickness = 1
        pillStroke.Parent = pill

        dot = Instance.new("Frame")
        dot.Name = "NX_"
        dot.AnchorPoint = Vector2.new(0, 0.5)
        dot.BackgroundColor3 = Color3.new(1, 1, 1)
        dot.BorderSizePixel = 0
        dot.Position = UDim2.new(0, 14, 0.5, 0)
        dot.Size = UDim2.new(0, 8, 0, 8)
        dot.ZIndex = 21
        dot.Parent = pill

        local dotCorner = Instance.new("UICorner")
        dotCorner.Name = "NX_"
        dotCorner.CornerRadius = UDim.new(1, 0)
        dotCorner.Parent = dot

        pillLabel = Instance.new("TextLabel")
        pillLabel.Name = "NX_"
        pillLabel.BackgroundTransparency = 1
        pillLabel.Position = UDim2.new(0, 30, 0, 0)
        pillLabel.Size = UDim2.new(1, -40, 1, 0)
        pillLabel.Font = Enum.Font.GothamBold
        pillLabel.Text = "NX_RBLX  •  Down"
        pillLabel.TextColor3 = Color3.new(1, 1, 1)
        pillLabel.TextSize = 13
        pillLabel.TextXAlignment = Enum.TextXAlignment.Left
        pillLabel.ZIndex = 21
        pillLabel.Parent = pill

        local pulse = 0

        RunService.Heartbeat:Connect(function(dt)
            pulse = pulse + dt
            local fade = 0.12 + math.sin(pulse * 2.2) * 0.08
            gradient.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, fade),
                NumberSequenceKeypoint.new(0.35, math.clamp(fade + 0.25, 0, 1)),
                NumberSequenceKeypoint.new(0.7, 0.9),
                NumberSequenceKeypoint.new(1, 1),
            })
            dot.BackgroundTransparency = 0.5 + math.sin(pulse * 4) * 0.5
            dot.BackgroundColor3 = NX.connected and GREEN or RED
            if NX.connected then
                pillLabel.Text = "NX_RBLX  •  ACTIVE"
            else
                pillLabel.Text = "NX_RBLX  •  Down"
            end
        end)
    end
end)

local NXR = {}

function NXR.tree(root, depth)
    root = root or workspace
    depth = depth or 3
    local lines = {}
    local function walk(node, level, prefix)
        if level > depth then
            return
        end
        for _, child in ipairs(node:GetChildren()) do
            lines[#lines + 1] = prefix .. child.Name .. " [" .. child.ClassName .. "]"
            if #lines >= 600 then
                return
            end
            walk(child, level + 1, prefix .. "  ")
        end
    end
    walk(root, 1, "")
    return table.concat(lines, "\n")
end

function NXR.scripts(root, limit)
    root = root or game
    limit = limit or 20
    local out = {}
    for _, item in ipairs(root:GetDescendants()) do
        if item:IsA("BaseScript") then
            local ok, src = pcall(function()
                return decompile(item)
            end)
            if ok and type(src) == "string" then
                out[#out + 1] = "-- " .. item:GetFullName() .. "\n" .. src
            end
            if #out >= limit then
                break
            end
        end
    end
    return table.concat(out, "\n\n")
end

function NXR.remoteList()
    local out = {}
    for _, item in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        if item:IsA("RemoteEvent") or item:IsA("RemoteFunction") then
            out[#out + 1] = item:GetFullName()
        end
    end
    return table.concat(out, "\n")
end

function NXR.save(name, text)
    if typeof(writefile) ~= "function" then
        return false
    end
    return (pcall(writefile, "C:/Users/Administrator/Music/NAH_SLS_TST/NX_RBLX/DUMPING/" .. name, text))
end

_G.NXR = NXR

local BASE = "http://127.0.0.1:3847"
local TOKEN = "NX_BRIDGE"
local DIR = "C:/Users/Administrator/Music/NAH_SLS_TST/NX_RBLX/"
local RUN_DIR = DIR .. "RUN/"
local LOG_DIR = DIR .. "LOGS/"

local function findRequest()
    if typeof(request) == "function" then
        return request
    end
    if typeof(http_request) == "function" then
        return http_request
    end
    if syn and typeof(syn.request) == "function" then
        return function(options)
            return syn.request(options)
        end
    end
    if http and typeof(http.request) == "function" then
        return function(options)
            return http.request(options)
        end
    end
    return nil
end

local requestFn = findRequest()
local hasFiles = typeof(readfile) == "function" and typeof(writefile) == "function"

local function httpCall(method, route, body)
    if not requestFn then
        return nil
    end
    local options = {
        Url = BASE .. route .. "?token=" .. TOKEN,
        Method = method,
        Headers = { ["Content-Type"] = "application/json" },
    }
    if body then
        options.Body = HttpService:JSONEncode(body)
    end
    local ok, response = pcall(requestFn, options)
    if not ok then
        return nil
    end
    if type(response) == "string" then
        return 200, response
    end
    if type(response) ~= "table" then
        return nil
    end
    local code = response.StatusCode or response.Status or response.status or 0
    local text = response.Body or response.body or ""
    return tonumber(code) or 0, text
end

local function dump(value, depth)
    depth = depth or 0
    local kind = type(value)
    if kind == "string" then
        return string.format("%q", value)
    end
    if kind == "table" and depth < 3 then
        local parts = {}
        local count = 0
        for key, item in pairs(value) do
            count = count + 1
            if count > 40 then
                parts[#parts + 1] = "..."
                break
            end
            parts[#parts + 1] = "[" .. dump(key, depth + 1) .. "]=" .. dump(item, depth + 1)
        end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    return tostring(value)
end

local function run(code)
    local loader = loadstring or load
    local chunk, err = loader(code)
    if not chunk then
        return false, tostring(err)
    end
    local packed = table.pack(pcall(chunk))
    if not packed[1] then
        return false, tostring(packed[2])
    end
    local out = {}
    for index = 2, packed.n do
        out[#out + 1] = dump(packed[index])
    end
    return true, table.concat(out, "\n")
end

local httpOk = false

task.spawn(function()
    while true do
        if requestFn then
            local ping = httpCall("GET", "/ping")
            httpOk = ping == 200
        end

        if httpOk then
            local code, text = httpCall("GET", "/next")
            if code == 200 and text and text ~= "" then
                local ok, command = pcall(function()
                    return HttpService:JSONDecode(text)
                end)
                if ok and command and command.code then
                    NX.setConnected(true)
                    NX.setActivity(command.code)
                    local success, output = run(command.code)
                    httpCall("POST", "/result", {
                        id = command.id,
                        ok = success,
                        output = output,
                    })
                end
            end
            NX.setConnected(true)
            if NX.activity == "idle" then
                NX.setActivity("waiting")
            end
        elseif hasFiles then
            local ok, code = pcall(readfile, RUN_DIR .. "cmd.lua")
            if ok and code and code ~= "" then
                pcall(writefile, RUN_DIR .. "cmd.lua", "")
                NX.setConnected(true)
                NX.setActivity(code)
                local success, output = run(code)
                pcall(writefile, LOG_DIR .. "result.txt", (success and "OK\n" or "ERR\n") .. output)
            else
                NX.setConnected(false)
            end
            pcall(writefile, LOG_DIR .. "agent_status.txt", tostring(os.time()))
        else
            NX.setConnected(false)
        end

        task.wait(0.5)
    end
end)
