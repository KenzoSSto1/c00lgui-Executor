--[[ Sirius Mode Executor Fake V3 Ultra Obfuscated ]]--

local base64chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'

local function b64decode(data)
    local b = 0
    local b_count = 0
    local out = {}
    for i=1,#data do
        local c = data:sub(i,i)
        local v = base64chars:find(c)
        if v then
            b = (b << 6) | (v-1)
            b_count = b_count + 6
            if b_count >= 8 then
                b_count = b_count - 8
                local byte = (b >> b_count) & 0xFF
                table.insert(out,string.char(byte))
            end
        end
    end
    return table.concat(out)
end

local function xorstr(s,k)
    local res = {}
    for i=1,#s do
        local c = s:byte(i)
        local kc = k:byte((i-1)%#k+1)
        res[i] = string.char(bit32.bxor(c,kc))
    end
    return table.concat(res)
end

-- Encoded strings (XOR 0x7A + base64)
local enc = {
    a="GjYdBz0qBx4nFRckJxEgOxE=", -- "SiriusUltraFake"
    b="LSkCFRsVGxUQChQaFA==", -- "XBtn"
    c="GiMgFxEHGQsFHgs6KA==", -- "Status: "
    d="ExknJCMuJjwQJSIoJA==", -- "Idle"
    e="Gy4MJCMZHw0gHygrJg==", -- "Execute"
    f="Fj0qGQsaKRMHJQU6JQ==", -- "Error: "
    g="Hx9VFxINJwkaJA==", -- "Script executed (fake)."
    h="LygVJRkeLRkTHQ==", -- "Masukkan Script Lua"
    i="GSsnOB4IFQo=", -- "Sirius Mode Executor"
    j="FiIsJBkNHg==", -- "X"
}

-- Decode helper with lazy caching
local _cache = {}
local function _d(k)
    if _cache[k] then return _cache[k] end
    local b64 = enc[k]
    local xored = xorstr(b64, "7a")
    local decoded = b64decode(xored)
    _cache[k] = decoded
    return decoded
end

-- Generate random variable names (4 letters)
local function rndName()
    local c = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local s = {}
    for i=1,4 do
        s[i] = c:sub(math.random(1,#c), math.random(1,#c))
    end
    return table.concat(s)
end

math.randomseed(tick()*1000)

local _P = game:GetService("Players").LocalPlayer
local _PG = _P:WaitForChild("PlayerGui")

local function _mk(t)
    return Instance.new(t)
end

local _GName = _d("a")
local _XBtnName = _d("b")
local _statPrefix = _d("c")
local _idleTxt = _d("d")
local _execTxt = _d("e")
local _errTxt = _d("f")
local _doneTxt = _d("g")
local _placeHolder = _d("h")
local _titleTxt = _d("i")
local _closeTxt = _d("j")

local _gui = _mk("ScreenGui")
_gui.Name = _GName
_gui.ResetOnSpawn = false
_gui.Parent = _PG

local _frm = _mk("Frame")
_frm.Size = UDim2.new(0,420,0,280)
_frm.Position = UDim2.new(0.5,-210,0.5,-140)
_frm.BackgroundColor3 = Color3.fromRGB(20,20,38)
_frm.BorderSizePixel = 0
_frm.Active = true
_frm.Parent = _gui

local _title = _mk("TextLabel")
_title.Size = UDim2.new(1,0,0,45)
_title.BackgroundColor3 = Color3.fromRGB(12,12,22)
_title.TextColor3 = Color3.fromRGB(200,200,255)
_title.Font = Enum.Font.GothamBold
_title.TextSize = 24
_title.Text = _titleTxt
_title.Parent = _frm

local _close = _mk("TextButton")
_close.Size = UDim2.new(0,45,0,45)
_close.Position = UDim2.new(1,-45,0,0)
_close.BackgroundColor3 = Color3.fromRGB(220,50,50)
_close.TextColor3 = Color3.new(1,1,1)
_close.Font = Enum.Font.GothamBold
_close.TextSize = 26
_close.Text = _closeTxt
_close.Name = _XBtnName
_close.Parent = _frm

local _inp = _mk("TextBox")
_inp.Size = UDim2.new(1,-20,0,160)
_inp.Position = UDim2.new(0,10,0,50)
_inp.BackgroundColor3 = Color3.fromRGB(35,35,60)
_inp.TextColor3 = Color3.new(1,1,1)
_inp.ClearTextOnFocus = false
_inp.MultiLine = true
_inp.PlaceholderText = _placeHolder
_inp.Font = Enum.Font.Code
_inp.TextSize = 16
_inp.Parent = _frm

local _btn = _mk("TextButton")
_btn.Size = UDim2.new(1,-20,0,50)
_btn.Position = UDim2.new(0,10,1,-60)
_btn.BackgroundColor3 = Color3.fromRGB(55,145,255)
_btn.TextColor3 = Color3.new(1,1,1)
_btn.Text = _execTxt
_btn.Font = Enum.Font.GothamBold
_btn.TextSize = 22
_btn.Parent = _frm

local _stat = _mk("TextLabel")
_stat.Size = UDim2.new(1,-20,0,30)
_stat.Position = UDim2.new(0,10,1,-25)
_stat.BackgroundTransparency = 1
_stat.TextColor3 = Color3.fromRGB(190,190,255)
_stat.TextXAlignment = Enum.TextXAlignment.Left
_stat.Font = Enum.Font.Gotham
_stat.TextSize = 15
_stat.Text = _statPrefix .. _idleTxt
_stat.Parent = _frm

-- Draggable Implementation
do
    local dragging, dragInput, dragStart, startPos
    _frm.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = _frm.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    _frm.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            _frm.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Animated Status Text (Coroutine)
local function animStatus(text)
    coroutine.wrap(function()
        _stat.Text = _statPrefix
        for i = 1, #text do
            _stat.Text = _statPrefix .. text:sub(1, i)
            wait(0.025)
        end
    end)()
end

-- Safe Execute function
local function safeExec(code)
    local f, e = loadstring(code)
    if not f then
        animStatus(_errTxt .. e)
        return false
    end
    local ok, err = pcall(f)
    if not ok then
        animStatus(_errTxt .. err)
        return false
    end
    animStatus(_doneTxt)
    return true
end

_btn.MouseButton1Click:Connect(function()
    if _inp.Text == nil or _inp.Text:match("^%s*$") then
        animStatus("Tidak ada script untuk dijalankan.")
        return
    end
    animStatus("Menjalankan script...")
    wait(1.4)
    safeExec(_inp.Text)
    wait(2)
    animStatus(_idleTxt)
end)

_close.MouseButton1Click:Connect(function()
    _gui:Destroy()
end)
