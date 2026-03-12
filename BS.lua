-- Bid System

-- services
local ss = game:GetService("ServerStorage")
local w = game:GetService("Workspace")
local rs = game:GetService("ReplicatedStorage")

-- models
local bz = w:WaitForChild("Map"):WaitForChild("BidZone")
local bp = bz:WaitForChild("BidPad")

-- tables
local images = {[1] = "rbxassetid://113303095327144"}
local rarities = {[1] = "Epic"}
local rarityColors = {
	["Common"] = Color3.new(0.415686,0.415686,0.415686),
	["Uncommon"] = Color3.new(0.0627451,0.619608,0.0627451),
	["Rare"] = Color3.new(0.113725,0.270588,0.847059),
	["Epic"] = Color3.new(0.552941,0.156863,0.87451),
	["Legendary"] = Color3.new(0.709804,0.709804,0.145098),
	["Mythic"] = Color3.new(0.490196,0,0),
	["Secret"] = Color3.new(0.14902,0,0)
}
local chances1 = {[1] = 1000}
local chances2 = {
	[1] = {
		[1] = 500,
		[3] = 750,
		[5] = 900,
		[10] = 1001
	}
}
local offers = {[1] = "OT"}
local offers2 = {}
local offers3 = {}
local offersInPath = {[1] = "Ocean Token(s)"}
local startingPrices = {[1] = 100000}
local itemPaths = {[1] = {"intValue","plr","leaderstats","Ocean Token(s)"}}

-- numbers
local offer = 1
local bidIncrease = .2
local bidedXTimes = 0
local cd1Original = 1500
local cd2Original = 15
local cd3Original = 15
local cd = cd1Original
local timePassedSinceStarted = os.time() % 1800
local phase = 1
local s = cd % 60
local m = math.floor((cd % 3600) / 60)
local h = math.floor((cd % 24000) / 3600)
local d = math.floor(cd / 24000)

-- strings
local fmsb = "" -- For Making Seconds Better
local fmmb = "" -- For Making Minutes Better
local fmhb = "" -- For Making Hours Better
local fmdb = "" -- For Making Days Better

-- booleans
local visible = false

-- nils
local lastBider
local lastBid
local amount
local luck
local offerer
local offered
local path1
local plr1
local bidEntrants = {}
local offerIsXInstance
local offererPlr
local biddersExist

------------------------------------------------------------------------------------

if s < 10 then fmsb = "0" end
if m < 10 then fmmb = "0" end
if h < 10 then fmhb = "0" end
if d < 10 then fmdb = "0" end
cd -= timePassedSinceStarted
if cd < 1 then cd += 1800 elseif cd > 1800 then cd -= 1800 end
bz.Zone.BillboardGui.TextLabel.Text = fmdb..d.."d:"..fmhb..h.."h:"..fmmb..m.."m:"..fmsb..s.."s"
bp.Offer.Part0.SurfaceGui.Frame.OffererDetails.Offerer.Text = "Offerer: No one"
bp.Offer.Part0.SurfaceGui.Frame.OffererDetails.Offered.Text = "Offered: None"
bp.Offer.Part0.SurfaceGui.Frame.Offer.Details.OfferName.Text = "Offer: Nothin'"
bp.Offer.Part0.SurfaceGui.Frame.Offer.Details.Amount.Text = "Amount: None"
bp.Offer.Part0.SurfaceGui.Frame.Offer.Details.NextBid.Text = "Next Bid: None"
bp.Parent = ss
bz.Zone.Transparency = .85
rs.RemoteEvents.bid.OnServerEvent:Connect(function(plr)
	if bidEntrants[plr.Name] and tonumber(string.match(bp.Offer.Part0.SurfaceGui.Frame.Offer.Details.NextBid.Text,"Next Bid: (%d+)ST")) > plr.leaderstats["Sea Token(s)"].Value then return end
	lastBider = plr.Name
	bidEntrants[plr.Name]["lastBid"] = math.round(((amount / 2) + .5) * startingPrices[offer] * ((bidedXTimes * bidIncrease) + 1))
	lastBid = bidEntrants[plr.Name]["lastBid"]
	bidedXTimes += 1
	bp.Offer.Part0.SurfaceGui.Frame.Offer.Details.NextBid.Text = "Next Bid: "..math.round(((amount / 2) + .5) * startingPrices[offer] * ((bidedXTimes * bidIncrease) + 1)).."ST"
	bp.Offer.Part0.SurfaceGui.Frame.OffererDetails.Offerer.Text = "Offerer: @"..lastBider
	bp.Offer.Part0.SurfaceGui.Frame.OffererDetails.Offered.Text = "Offered: "..lastBid.."ST"
end)
while true do
	repeat
		task.wait(1)
		cd -= 1
		s = cd % 60
		m = math.floor((cd % 3600) / 60)
		h = math.floor((cd % 24000) / 3600)
		d = math.floor(cd / 24000)
		fmsb = ""
		fmmb = ""
		fmhb = ""
		fmdb = ""
		if s < 10 then fmsb = "0" end
		if m < 10 then fmmb = "0" end
		if h < 10 then fmhb = "0" end
		if d < 10 then fmdb = "0" end
		-- It's for making it look better. Like: 00:00:01, instead of 0:0:1
		
		bz.Zone.BillboardGui.TextLabel.Text = fmdb..d.."d:"..fmhb..h.."h:"..fmmb..m.."m:"..fmsb..s.."s"
	until cd == 0
	if phase == 1 then
		phase = 2
		cd = cd2Original
		bp.Parent = bz
		luck1 = math.random(1,1000)
		print("Visible | Luck: "..luck1)
		if luck1 < chances2[offer][1] then amount = 1 elseif luck1 < chances2[offer][3] then amount = 3 elseif luck1 < chances2[offer][5] then amount = 5 elseif luck1 < chances2[offer][10] then amount = 10 end
		bp.Offer.Part0.SurfaceGui.Frame.Offer.Details.OfferName.Text = "Name: "..offers[offer]
		bp.Offer.Part0.SurfaceGui.Frame.Offer.Details.Amount.Text = "Amount: "..amount
		bp.Offer.Part0.SurfaceGui.Frame.Offer.Details.NextBid.Text = "Next Bid: "..startingPrices[offer].."ST"
		bp.Offer.Part0.SurfaceGui.Frame.Offer.ImageLabel.Image = images[offer]
		bp.Offer.Part0.SurfaceGui.Frame.Offer.ImageLabel.BackgroundColor3 = rarityColors[rarities[offer]]
	elseif phase == 2 then
		phase = 3
		cd = cd3Original
		for i,v in bp.Chairs:GetChildren() do
			if not v.Seat.Occupant then v.Seat.Disabled = true elseif v.Seat.Occupant.Parent and game.Players:GetPlayerFromCharacter(v.Seat.Occupant.Parent) then
				plr1 = game.Players:GetPlayerFromCharacter(v.Seat.Occupant.Parent)
				local newTTNTBGTPABEFolder = Instance.new("Folder")
				newTTNTBGTPABEFolder.Name = plr1.Name
				newTTNTBGTPABEFolder.Parent = ss.TTNTBGTPABE
				for i2,v2 in plr1.Backpack:GetChildren() do v2.Parent = newTTNTBGTPABEFolder end
				for i4,v4 in plr1.Character:GetChildren() do if v4:IsA("Tool") then v4.Parent = newTTNTBGTPABEFolder end end
				plr1.Character.HumanoidRootPart.Anchored = true
				for i3,v3 in plr1.Character:GetChildren() do if v3:IsA("Tool") then v3.Parent = newTTNTBGTPABEFolder end end
				bidEntrants[plr1.Name] = {
					["health"] = plr1.Character.Humanoid.MaxHealth,
					["lastBid"] = 0
				}
				plr1.Character.Humanoid.MaxHealth = 1000000000000000000000
				plr1.Character.Humanoid.Health = 1000000000000000000000
				plr1.PlayerGui.Bid.TextButton.Visible = true
			end
		end
	elseif phase == 3 then
		phase = 1
		cd = cd1Original
		bp.Parent = ss
		offerer = string.match(bp.Offer.Part0.SurfaceGui.Frame.OffererDetails.Offerer.Text,"Offerer: @(.-)$")
		if not offerer and bp.Offer.Part0.SurfaceGui.Frame.OffererDetails.Offerer.Text == "Offerer: No one" then offerer = "No one" end
		offered = tonumber(string.match(bp.Offer.Part0.SurfaceGui.Frame.OffererDetails.Offered.Text,"Offered: (%d+)ST"))
		if not offerer then print("Something went wrong: offerer is nil") continue elseif not offered and bp.Offer.Part0.SurfaceGui.Frame.OffererDetails.Offered.Text ~= "Offered: None" then print("Something went wrong: offered is nil") continue end
		offererPlr = game.Players:FindFirstChild(offerer) or "No one"
		for i,v in bidEntrants do if game.Players:FindFirstChild(i) then game.Players:FindFirstChild(i).PlayerGui.Bid.TextButton.Visible = false end end
		if offerer ~= "No one" then
			biddersExist = false
			for i,v in bidEntrants do
				if game.Players:FindFirstChild(i) then
					if v.lastBid > 0 then
						offers2[v["lastBid"]] = i
						table.insert(offers3,v["lastBid"])
						biddersExist = true
					end
				else bidEntrants[i] = nil end
			end
			if biddersExist == false then
				continue
			end
			print(table.unpack(offers3))
			print(offers3)
			offererPlr = offers2[math.max(table.unpack(offers3))]
		end
		for i,v in game.ServerStorage.TTNTBGTPABE:GetChildren() do
			if game.Players:FindFirstChild(v.Name) then
				for i2,v2 in v:GetChildren() do v2.Parent = game.Players:FindFirstChild(v.Name).Backpack end
				game.Players:FindFirstChild(v.Name).Character.HumanoidRootPart.Anchored = false
				game.Players:FindFirstChild(v.Name).Character.Humanoid.MaxHealth = bidEntrants[v.Name]["health"]
			end
			v:Destroy()
		end
		for i,v in bp.Chairs:GetChildren() do v.Seat.Disabled = false end
		bidEntrants = {}
		if biddersExist then
			for i,v in itemPaths[1] do
				if i == 1 then
					offerIsXInstance = v
				elseif i == 2 then if v == "plr" then
					path1 = game.Players:FindFirstChild(offerer) end
				else
					path1 = path1:FindFirstChild(v)
				end
			end
			path1.Value += amount
			game.Players:FindFirstChild(offerer).leaderstats["Sea Token(s)"].Value -= lastBid
			if not path1 then print("Somethin' went wrong: path1 is nil") continue elseif offerIsXInstance == "intValue" then path1.Value += amount end
			print("🎄 Success 🎄 | Player Found🔷 (@"..offerer..") | Gave Reward🔷 ("..amount.." "..offers[1]..") | Decreased Money🔷 ("..offered.."ST"..") | Removed all players from bidEntrants🔷")
		else
			print("🎄 Success 🎄 | No bidder exist🔶")
		end
	end
end
