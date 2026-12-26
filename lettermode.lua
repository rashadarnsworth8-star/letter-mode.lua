-- LETTER MODE | Roblox Studio | Own experience
-- Place this Script in ServerScriptService.
-- Players can type a word and press Spell to arrange floating parts into letters.
-- This creates a simple block-letter display in Workspace.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = ReplicatedStorage:FindFirstChild("LetterModeEvent")
if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = "LetterModeEvent"
    remote.Parent = ReplicatedStorage
end

local folder = workspace:FindFirstChild("LetterModeParts")
if not folder then
    folder = Instance.new("Folder")
    folder.Name = "LetterModeParts"
    folder.Parent = workspace
end

local CELL = 2
local PART_SIZE = 1.6
local MAX_CHARS = 12

-- 5x7 pixel-style block alphabet (1 = place a part)
local alphabet = {
    A={"01110","10001","10001","11111","10001","10001","10001"},
    B={"11110","10001","10001","11110","10001","10001","11110"},
    C={"01111","10000","10000","10000","10000","10000","01111"},
    D={"11110","10001","10001","10001","10001","10001","11110"},
    E={"11111","10000","10000","11110","10000","10000","11111"},
    F={"11111","10000","10000","11110","10000","10000","10000"},
    G={"01111","10000","10000","10111","10001","10001","01111"},
    H={"10001","10001","10001","11111","10001","10001","10001"},
    I={"11111","00100","00100","00100","00100","00100","11111"},
    J={"00111","00010","00010","00010","10010","10010","01100"},
    K={"10001","10010","10100","11000","10100","10010","10001"},
    L={"10000","10000","10000","10000","10000","10000","11111"},
    M={"10001","11011","10101","10101","10001","10001","10001"},
    N={"10001","11001","10101","10011","10001","10001","10001"},
    O={"01110","10001","10001","10001","10001","10001","01110"},
    P={"11110","10001","10001","11110","10000","10000","10000"},
    Q={"01110","10001","10001","10001","10101","10010","01101"},
    R={"11110","10001","10001","11110","10100","10010","10001"},
    S={"01111","10000","10000","01110","00001","00001","11110"},
    T={"11111","00100","00100","00100","00100","00100","00100"},
    U={"10001","10001","10001","10001","10001","10001","01110"},
    V={"10001","10001","10001","10001","10001","01010","00100"},
    W={"10001","10001","10001","10101","10101","10101","01010"},
    X={"10001","10001","01010","00100","01010","10001","10001"},
    Y={"10001","10001","01010","00100","00100","00100","00100"},
    Z={"11111","00001","00010","00100","01000","10000","11111"},
    ["0"]={"01110","10001","10011","10101","11001","10001","01110"},
    ["1"]={"00100","01100","00100","00100","00100","00100","01110"},
    ["2"]={"01110","10001","00001","00010","00100","01000","11111"},
    ["3"]={"11110","00001","00001","01110","00001","00001","11110"},
    ["4"]={"00010","00110","01010","10010","11111","00010","00010"},
    ["5"]={"11111","10000","10000","11110","00001","00001","11110"},
    ["6"]={"01110","10000","10000","11110","10001","10001","01110"},
    ["7"]={"11111","00001","00010","00100","01000","01000","01000"},
    ["8"]={"01110","10001","10001","01110","10001","10001","01110"},
    ["9"]={"01110","10001","10001","01111","00001","00001","01110"},
}

local function makeWord(text, origin)
    folder:ClearAllChildren()
    text = string.upper(string.sub(text, 1, MAX_CHARS))
    local positions = {}
    local cursorX = 0

    for i = 1, #text do
        local char = text:sub(i, i)
        local glyph = alphabet[char]
        if glyph then
            for row = 1, 7 do
                for col = 1, 5 do
                    if glyph[row]:sub(col, col) == "1" then
                        table.insert(positions, Vector3.new(
                            cursorX + (col - 1) * CELL,
                            (7 - row) * CELL,
                            0
                        ))
                    end
                end
            end
            cursorX += 6 * CELL
        else
            cursorX += 3 * CELL -- space / unsupported character gap
        end
    end

    -- Center the word above the chosen display point.
    local centerX = cursorX / 2
    for _, offset in ipairs(positions) do
        local part = Instance.new("Part")
        part.Name = "LetterPixel"
        part.Size = Vector3.new(PART_SIZE, PART_SIZE, PART_SIZE)
        part.Anchored = true
        part.CanCollide = false
        part.Material = Enum.Material.Neon
        part.Color = Color3.fromRGB(255, 45, 45)
        part.Position = origin + Vector3.new(offset.X - centerX, offset.Y, offset.Z)
        part.Parent = folder
    end
end

remote.OnServerEvent:Connect(function(player, text)
    if typeof(text) ~= "string" then return end
    text = string.sub(text, 1, MAX_CHARS)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    -- Display the word a few studs in front of the player.
    local origin = root.Position + root.CFrame.LookVector * 18 + Vector3.new(0, 8, 0)
    makeWord(text, origin)
end)

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(1)
        -- GUI is created locally by the LocalScript below.
    end)
end)

