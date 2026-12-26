-- Nat's Tall Tales - Minimap: the minimap button
local ADDON, ns = ...

------------------------------------------------------------------------
-- Minimap button: left-click opens the journal, right-click the options,
-- drag it around the minimap. Same look and size as other add-ons' buttons.
------------------------------------------------------------------------
local ICON   = "Interface\\AddOns\\NatsTallTales\\Media\\icon"   -- the logo, drawn round for this button
local RADIUS = 5   -- how far outside the minimap edge the button sits
local atan2  = math.atan2 or function(y, x) return math.atan(y, x) end

-- For each minimap shape, which quarters are round (true) or square (false),
-- in this order: bottom-right, bottom-left, top-right, top-left.
local SHAPES = {
    ["ROUND"]                 = { true,  true,  true,  true  },
    ["SQUARE"]                = { false, false, false, false },
    ["CORNER-TOPLEFT"]        = { false, false, false, true  },
    ["CORNER-TOPRIGHT"]       = { false, false, true,  false },
    ["CORNER-BOTTOMLEFT"]     = { false, true,  false, false },
    ["CORNER-BOTTOMRIGHT"]    = { true,  false, false, false },
    ["SIDE-LEFT"]             = { false, true,  false, true  },
    ["SIDE-RIGHT"]            = { true,  false, true,  false },
    ["SIDE-TOP"]              = { false, false, true,  true  },
    ["SIDE-BOTTOM"]           = { true,  true,  false, false },
    ["TRICORNER-TOPLEFT"]     = { false, true,  true,  true  },
    ["TRICORNER-TOPRIGHT"]    = { true,  false, true,  true  },
    ["TRICORNER-BOTTOMLEFT"]  = { true,  true,  false, true  },
    ["TRICORNER-BOTTOMRIGHT"] = { true,  true,  true,  false },
}

local button

local function PlaceButton()
    local angle = math.rad(ns.db.minimapAngle or 240)
    local x, y = math.cos(angle), math.sin(angle)
    local quarter = 1 + (x < 0 and 1 or 0) + (y > 0 and 2 or 0)
    local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
    local round = (SHAPES[shape] or SHAPES.ROUND)[quarter]
    local halfW = Minimap:GetWidth() / 2 + RADIUS
    local halfH = Minimap:GetHeight() / 2 + RADIUS
    if round then
        x, y = x * halfW, y * halfH
    else
        -- Square corner: push the button along the diagonal, then clamp it to the edge.
        local diagW, diagH = math.sqrt(2 * halfW ^ 2) - 10, math.sqrt(2 * halfH ^ 2) - 10
        x = math.max(-halfW, math.min(x * diagW, halfW))
        y = math.max(-halfH, math.min(y * diagH, halfH))
    end
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function FollowCursor()
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    cx, cy = cx / scale, cy / scale
    ns.db.minimapAngle = math.deg(atan2(cy - my, cx - mx)) % 360
    PlaceButton()
end

local function CreateButton()
    local b = CreateFrame("Button", "NatsTallTalesMinimapButton", Minimap)
    b:SetSize(31, 31)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local background = b:CreateTexture(nil, "BACKGROUND")
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    background:SetSize(24, 24)
    background:SetPoint("CENTER", 0, 1)   -- the middle of the ring, one unit above the button's

    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(ICON)
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER", 0, 1)
    b.icon = icon

    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(50, 50)
    border:SetPoint("TOPLEFT")

    b:SetScript("OnClick", function(_, mouseButton)
        if mouseButton == "RightButton" then ns.OpenOptions() else ns.ToggleJournal() end
    end)
    b:SetScript("OnMouseDown", function() icon:SetPoint("CENTER", 1, 0) end)
    b:SetScript("OnMouseUp", function() icon:SetPoint("CENTER", 0, 1) end)
    b:SetScript("OnEnter", function(self) ns.ShowSummaryTooltip(self, "ANCHOR_LEFT") end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnDragStart", function(self)
        GameTooltip:Hide()
        self:LockHighlight()
        self:SetScript("OnUpdate", FollowCursor)
    end)
    b:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        self:UnlockHighlight()
        icon:SetPoint("CENTER", 0, 1)
    end)
    return b
end

function ns.UpdateMinimapButton()
    if not Minimap then return end
    if ns.db.showMinimap then
        button = button or CreateButton()
        PlaceButton()
        button:Show()
    elseif button then
        button:Hide()
    end
end

function ns.InitMinimap()
    ns.UpdateMinimapButton()
end
