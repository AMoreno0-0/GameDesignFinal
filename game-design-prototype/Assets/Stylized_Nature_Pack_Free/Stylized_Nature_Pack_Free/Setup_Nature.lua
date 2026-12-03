-- Stylized Nature Pack - run once in Roblox Studio after importing the pack's FBX files:
-- copy everything, paste it into the Command Bar (View > Command Bar) and press Enter.
-- It is safe to run again (after importing more files, or after ungrouping the import).
--
-- 1. LEAVES. The importer turns DoubleSided on for the leaf parts. The crowns of the broadleaf
--    trees, birches and saplings are made to be seen one-sided: with it on, the backs of the
--    leaves are lit upside down and the whole crown goes dark and heavy. This turns it off and
--    gives those crowns their light tint. Wisterias and pines are left as imported.
-- 2. PIECES TOGETHER. A tree that comes as a trunk and leaves (pines, birches, saplings,
--    wisterias) and a bush with berries or blossoms are put in one Model each, so they move
--    as one thing.
-- 3. PIVOTS. Studio gives an imported Model the pivot of the whole file, far from the tree,
--    and leaves every part's pivot lying on its side (the move and rotate handles come out
--    tilted). Every part's pivot is stood upright where it is (on the ground, in the middle
--    of the asset), and every tree Model gets its trunk as PrimaryPart, so its pivot is at
--    the foot of the trunk.
-- 4. ANCHORED. Imported parts are not anchored: press Play and every tree falls apart, the
--    trunk one way and the leaves another. Every part of the pack is anchored, and the leaf
--    parts of the trees get CanCollide off, so players walk under a crown, not into it.

local ASSETS = { -- every asset of the pack (the setup only touches parts with these names)
	"Acorns_A", "Bamboo_Clump_A", "Bamboo_Clump_A_Cool", "Bamboo_Clump_A_Dark", "Bamboo_Clump_A_Deep",
	"Bamboo_Clump_A_Light", "Bamboo_Clump_A_Orange", "Bamboo_Clump_A_Pink", "Bamboo_Clump_A_Purple",
	"Bamboo_Clump_A_Red", "Bamboo_Clump_A_Spring", "Bamboo_Clump_A_Warm", "Bamboo_Clump_A_Yellow", "Bamboo_Clump_B",
	"Bamboo_Clump_B_Cool", "Bamboo_Clump_B_Dark", "Bamboo_Clump_B_Deep", "Bamboo_Clump_B_Light",
	"Bamboo_Clump_B_Orange", "Bamboo_Clump_B_Pink", "Bamboo_Clump_B_Purple", "Bamboo_Clump_B_Red",
	"Bamboo_Clump_B_Spring", "Bamboo_Clump_B_Warm", "Bamboo_Clump_B_Yellow", "Bamboo_Stalk_A", "Bamboo_Stalk_A_Cool",
	"Bamboo_Stalk_A_Dark", "Bamboo_Stalk_A_Deep", "Bamboo_Stalk_A_Light", "Bamboo_Stalk_A_Orange",
	"Bamboo_Stalk_A_Pink", "Bamboo_Stalk_A_Purple", "Bamboo_Stalk_A_Red", "Bamboo_Stalk_A_Spring",
	"Bamboo_Stalk_A_Warm", "Bamboo_Stalk_A_Yellow", "Bamboo_Young_A", "Bamboo_Young_A_Cool", "Bamboo_Young_A_Dark",
	"Bamboo_Young_A_Deep", "Bamboo_Young_A_Light", "Bamboo_Young_A_Orange", "Bamboo_Young_A_Pink",
	"Bamboo_Young_A_Purple", "Bamboo_Young_A_Red", "Bamboo_Young_A_Spring", "Bamboo_Young_A_Warm",
	"Bamboo_Young_A_Yellow", "Branch_A", "Branch_B", "Bush_Autumn_A", "Bush_Berry_A", "Bush_Berry_Cool",
	"Bush_Berry_Dark", "Bush_Berry_Deep", "Bush_Berry_Light", "Bush_Berry_Orange", "Bush_Berry_Pink",
	"Bush_Berry_Purple", "Bush_Berry_Red", "Bush_Berry_Spring", "Bush_Berry_Warm", "Bush_Berry_Yellow", "Bush_Flower_A",
	"Bush_Flower_Cool", "Bush_Flower_Dark", "Bush_Flower_Deep", "Bush_Flower_Light", "Bush_Flower_Orange",
	"Bush_Flower_Pink", "Bush_Flower_Purple", "Bush_Flower_Red", "Bush_Flower_Spring", "Bush_Flower_Warm",
	"Bush_Flower_Yellow", "Bush_Plain_A", "Bush_Plain_Cool", "Bush_Plain_Dark", "Bush_Plain_Deep", "Bush_Plain_Light",
	"Bush_Plain_Orange", "Bush_Plain_Pink", "Bush_Plain_Purple", "Bush_Plain_Red", "Bush_Plain_Spring",
	"Bush_Plain_Warm", "Bush_Plain_Yellow", "Cattail_A", "Cattail_B", "Cliff_Wall_A", "Cliff_Wall_B", "Clover_Field_A",
	"Clover_Field_A_Cool", "Clover_Field_A_Dark", "Clover_Field_A_Deep", "Clover_Field_A_Light",
	"Clover_Field_A_Orange", "Clover_Field_A_Pink", "Clover_Field_A_Purple", "Clover_Field_A_Red",
	"Clover_Field_A_Spring", "Clover_Field_A_Warm", "Clover_Field_A_Yellow", "Clover_Field_B", "Clover_Field_B_Cool",
	"Clover_Field_B_Dark", "Clover_Field_B_Deep", "Clover_Field_B_Light", "Clover_Field_B_Orange",
	"Clover_Field_B_Pink", "Clover_Field_B_Purple", "Clover_Field_B_Red", "Clover_Field_B_Spring",
	"Clover_Field_B_Warm", "Clover_Field_B_Yellow", "Clover_Patch_A", "Clover_Patch_A_Cool", "Clover_Patch_A_Dark",
	"Clover_Patch_A_Deep", "Clover_Patch_A_Light", "Clover_Patch_A_Orange", "Clover_Patch_A_Pink",
	"Clover_Patch_A_Purple", "Clover_Patch_A_Red", "Clover_Patch_A_Spring", "Clover_Patch_A_Warm",
	"Clover_Patch_A_Yellow", "Crystal_Cluster_A", "Crystal_Cluster_B", "Crystal_Cluster_C", "Crystal_Rock_A",
	"Fence_Post_A", "Fence_Section_A", "Fern_A", "Fern_A_Cool", "Fern_A_Dark", "Fern_A_Deep", "Fern_A_Light",
	"Fern_A_Orange", "Fern_A_Pink", "Fern_A_Purple", "Fern_A_Red", "Fern_A_Spring", "Fern_A_Warm", "Fern_A_Yellow",
	"Fern_B", "Fern_B_Cool", "Fern_B_Dark", "Fern_B_Deep", "Fern_B_Light", "Fern_B_Orange", "Fern_B_Pink",
	"Fern_B_Purple", "Fern_B_Red", "Fern_B_Spring", "Fern_B_Warm", "Fern_B_Yellow", "Flower_Bluebell_A",
	"Flower_Crocus_Purple", "Flower_Crocus_White", "Flower_Daisy_A", "Flower_Dandelion_A", "Flower_Field_A",
	"Flower_Field_A_Cool", "Flower_Field_A_Dark", "Flower_Field_A_Deep", "Flower_Field_A_Light",
	"Flower_Field_A_Orange", "Flower_Field_A_Pink", "Flower_Field_A_Purple", "Flower_Field_A_Red",
	"Flower_Field_A_Spring", "Flower_Field_A_Warm", "Flower_Field_A_Yellow", "Flower_Field_B", "Flower_Field_B_Cool",
	"Flower_Field_B_Dark", "Flower_Field_B_Deep", "Flower_Field_B_Light", "Flower_Field_B_Orange",
	"Flower_Field_B_Pink", "Flower_Field_B_Purple", "Flower_Field_B_Red", "Flower_Field_B_Spring",
	"Flower_Field_B_Warm", "Flower_Field_B_Yellow", "Flower_Lavender_A", "Flower_Poppy_A", "Flower_Sunflower_A",
	"Flower_Tulip_Pink", "Flower_Tulip_Red", "Flower_Tulip_Yellow", "Grass_Field_A", "Grass_Field_A_Cool",
	"Grass_Field_A_Dark", "Grass_Field_A_Deep", "Grass_Field_A_Light", "Grass_Field_A_Orange", "Grass_Field_A_Pink",
	"Grass_Field_A_Purple", "Grass_Field_A_Red", "Grass_Field_A_Spring", "Grass_Field_A_Warm", "Grass_Field_A_Yellow",
	"Grass_Field_B", "Grass_Field_B_Cool", "Grass_Field_B_Dark", "Grass_Field_B_Deep", "Grass_Field_B_Light",
	"Grass_Field_B_Orange", "Grass_Field_B_Pink", "Grass_Field_B_Purple", "Grass_Field_B_Red", "Grass_Field_B_Spring",
	"Grass_Field_B_Warm", "Grass_Field_B_Yellow", "Grass_Patch_A", "Grass_Patch_A_Cool", "Grass_Patch_A_Dark",
	"Grass_Patch_A_Deep", "Grass_Patch_A_Light", "Grass_Patch_A_Orange", "Grass_Patch_A_Pink", "Grass_Patch_A_Purple",
	"Grass_Patch_A_Red", "Grass_Patch_A_Spring", "Grass_Patch_A_Warm", "Grass_Patch_A_Yellow", "Grass_Short_A",
	"Grass_Short_A_Cool", "Grass_Short_A_Dark", "Grass_Short_A_Deep", "Grass_Short_A_Light", "Grass_Short_A_Orange",
	"Grass_Short_A_Pink", "Grass_Short_A_Purple", "Grass_Short_A_Red", "Grass_Short_A_Spring", "Grass_Short_A_Warm",
	"Grass_Short_A_Yellow", "Grass_Tall_A", "Grass_Tall_A_Cool", "Grass_Tall_A_Dark", "Grass_Tall_A_Deep",
	"Grass_Tall_A_Light", "Grass_Tall_A_Orange", "Grass_Tall_A_Pink", "Grass_Tall_A_Purple", "Grass_Tall_A_Red",
	"Grass_Tall_A_Spring", "Grass_Tall_A_Warm", "Grass_Tall_A_Yellow", "Grass_Tuft_A", "Grass_Tuft_A_Cool",
	"Grass_Tuft_A_Dark", "Grass_Tuft_A_Deep", "Grass_Tuft_A_Light", "Grass_Tuft_A_Orange", "Grass_Tuft_A_Pink",
	"Grass_Tuft_A_Purple", "Grass_Tuft_A_Red", "Grass_Tuft_A_Spring", "Grass_Tuft_A_Warm", "Grass_Tuft_A_Yellow",
	"Ivy_Hanging_A", "Ivy_Hanging_A_Cool", "Ivy_Hanging_A_Dark", "Ivy_Hanging_A_Deep", "Ivy_Hanging_A_Light",
	"Ivy_Hanging_A_Orange", "Ivy_Hanging_A_Pink", "Ivy_Hanging_A_Purple", "Ivy_Hanging_A_Red", "Ivy_Hanging_A_Spring",
	"Ivy_Hanging_A_Warm", "Ivy_Hanging_A_Yellow", "Ivy_Patch_A", "Ivy_Patch_A_Cool", "Ivy_Patch_A_Dark",
	"Ivy_Patch_A_Deep", "Ivy_Patch_A_Light", "Ivy_Patch_A_Orange", "Ivy_Patch_A_Pink", "Ivy_Patch_A_Purple",
	"Ivy_Patch_A_Red", "Ivy_Patch_A_Spring", "Ivy_Patch_A_Warm", "Ivy_Patch_A_Yellow", "Lantern_Post_A",
	"Leaves_Fallen_A", "Lily_Flower_A", "Lily_Flower_B", "Lily_Pad_A", "Lily_Pads_A", "Log_A", "Log_Short_A",
	"Marsh_Grass_A", "Mushroom_Brown_A", "Mushroom_Glow_Blue_A", "Mushroom_Glow_Green_A", "Mushroom_Glow_Pink_A",
	"Mushroom_Glow_Violet_A", "Mushroom_Red_A", "Mushroom_Shelf_A", "Path_Slab_A", "Path_Slabs_A", "Pinecone_A",
	"Pinecones_A", "Plant_Droop_A", "Plant_Droop_A_Cool", "Plant_Droop_A_Dark", "Plant_Droop_A_Deep",
	"Plant_Droop_A_Light", "Plant_Droop_A_Orange", "Plant_Droop_A_Pink", "Plant_Droop_A_Purple", "Plant_Droop_A_Red",
	"Plant_Droop_A_Spring", "Plant_Droop_A_Warm", "Plant_Droop_A_Yellow", "Plant_Glow_A", "Plant_Glow_B",
	"Plant_Leafy_A", "Plant_Leafy_A_Cool", "Plant_Leafy_A_Dark", "Plant_Leafy_A_Deep", "Plant_Leafy_A_Light",
	"Plant_Leafy_A_Orange", "Plant_Leafy_A_Pink", "Plant_Leafy_A_Purple", "Plant_Leafy_A_Red", "Plant_Leafy_A_Spring",
	"Plant_Leafy_A_Warm", "Plant_Leafy_A_Yellow", "Plant_Leafy_B", "Plant_Leafy_B_Cool", "Plant_Leafy_B_Dark",
	"Plant_Leafy_B_Deep", "Plant_Leafy_B_Light", "Plant_Leafy_B_Orange", "Plant_Leafy_B_Pink", "Plant_Leafy_B_Purple",
	"Plant_Leafy_B_Red", "Plant_Leafy_B_Spring", "Plant_Leafy_B_Warm", "Plant_Leafy_B_Yellow", "Plant_Round_A",
	"Plant_Round_A_Cool", "Plant_Round_A_Dark", "Plant_Round_A_Deep", "Plant_Round_A_Light", "Plant_Round_A_Orange",
	"Plant_Round_A_Pink", "Plant_Round_A_Purple", "Plant_Round_A_Red", "Plant_Round_A_Spring", "Plant_Round_A_Warm",
	"Plant_Round_A_Yellow", "Plant_Spiky_A", "Plant_Spiky_A_Cool", "Plant_Spiky_A_Dark", "Plant_Spiky_A_Deep",
	"Plant_Spiky_A_Light", "Plant_Spiky_A_Orange", "Plant_Spiky_A_Pink", "Plant_Spiky_A_Purple", "Plant_Spiky_A_Red",
	"Plant_Spiky_A_Spring", "Plant_Spiky_A_Warm", "Plant_Spiky_A_Yellow", "Reeds_A", "Reeds_B", "Rock_Boulder_A",
	"Rock_Boulder_Dark_A", "Rock_Boulder_Pale_A", "Rock_Boulder_Red_A", "Rock_Boulder_Sand_A", "Rock_Flat_A",
	"Rock_Flat_Dark_A", "Rock_Flat_Pale_A", "Rock_Flat_Red_A", "Rock_Flat_Sand_A", "Rock_Huge_A", "Rock_Huge_Dark_A",
	"Rock_Huge_Pale_A", "Rock_Huge_Red_A", "Rock_Huge_Sand_A", "Rock_Large_A", "Rock_Large_B", "Rock_Large_Dark_A",
	"Rock_Large_Dark_B", "Rock_Large_Pale_A", "Rock_Large_Pale_B", "Rock_Large_Red_A", "Rock_Large_Red_B",
	"Rock_Large_Sand_A", "Rock_Large_Sand_B", "Rock_Medium_A", "Rock_Medium_Dark_A", "Rock_Medium_Pale_A",
	"Rock_Medium_Red_A", "Rock_Medium_Sand_A", "Rock_Pile_A", "Rock_Pile_Dark_A", "Rock_Pile_Pale_A", "Rock_Pile_Red_A",
	"Rock_Pile_Sand_A", "Rock_Ridge_A", "Rock_Ridge_Dark_A", "Rock_Ridge_Pale_A", "Rock_Ridge_Red_A",
	"Rock_Ridge_Sand_A", "Rock_Slab_A", "Rock_Slab_Dark_A", "Rock_Slab_Pale_A", "Rock_Slab_Red_A", "Rock_Slab_Sand_A",
	"Rock_Spire_A", "Rock_Spire_Dark_A", "Rock_Spire_Pale_A", "Rock_Spire_Red_A", "Rock_Spire_Sand_A", "Rock_Stack_A",
	"Rock_Stack_Dark_A", "Rock_Stack_Pale_A", "Rock_Stack_Red_A", "Rock_Stack_Sand_A", "Rock_Tall_A",
	"Rock_Tall_Dark_A", "Rock_Tall_Pale_A", "Rock_Tall_Red_A", "Rock_Tall_Sand_A", "Root_Arch_A", "Roots_A",
	"Sapling_A", "Sapling_A_Cool", "Sapling_A_Dark", "Sapling_A_Deep", "Sapling_A_Light", "Sapling_A_Orange",
	"Sapling_A_Pink", "Sapling_A_Purple", "Sapling_A_Red", "Sapling_A_Spring", "Sapling_A_Warm", "Sapling_A_Yellow",
	"Sapling_B", "Sapling_B_Cool", "Sapling_B_Dark", "Sapling_B_Deep", "Sapling_B_Light", "Sapling_B_Orange",
	"Sapling_B_Pink", "Sapling_B_Purple", "Sapling_B_Red", "Sapling_B_Spring", "Sapling_B_Warm", "Sapling_B_Yellow",
	"Seat_Stump_A", "Sign_Arrow_A", "Sign_Post_A", "Snag_A", "Stepping_Stone_A", "Stepping_Stones_A", "Stone_Arch_A",
	"Stone_Steps_A", "Stump_A", "Stump_Axe_A", "Stump_Broken_A", "Stump_Mushroom_A", "Tree_Birch_A", "Tree_Birch_B",
	"Tree_Birch_C", "Tree_Dead_A", "Tree_Dead_B", "Tree_Dead_C", "Tree_Forked_A", "Tree_Forked_Cool",
	"Tree_Forked_Dark", "Tree_Forked_Deep", "Tree_Forked_Light", "Tree_Forked_Orange", "Tree_Forked_Pink",
	"Tree_Forked_Purple", "Tree_Forked_Red", "Tree_Forked_Spring", "Tree_Forked_Warm", "Tree_Forked_Yellow",
	"Tree_Leaning_A", "Tree_Leaning_Cool", "Tree_Leaning_Dark", "Tree_Leaning_Deep", "Tree_Leaning_Light",
	"Tree_Leaning_Orange", "Tree_Leaning_Pink", "Tree_Leaning_Purple", "Tree_Leaning_Red", "Tree_Leaning_Spring",
	"Tree_Leaning_Warm", "Tree_Leaning_Yellow", "Tree_Medium_A", "Tree_Medium_Cool", "Tree_Medium_Dark",
	"Tree_Medium_Deep", "Tree_Medium_Light", "Tree_Medium_Orange", "Tree_Medium_Pink", "Tree_Medium_Purple",
	"Tree_Medium_Red", "Tree_Medium_Spring", "Tree_Medium_Warm", "Tree_Medium_Yellow", "Tree_Pine_B",
	"Tree_Pine_B_Autumn", "Tree_Pine_B_Dark", "Tree_Pine_B_Green", "Tree_Pine_D", "Tree_Pine_D_Autumn",
	"Tree_Pine_D_Dark", "Tree_Pine_D_Green", "Tree_Pine_E", "Tree_Pine_E_Autumn", "Tree_Pine_E_Dark",
	"Tree_Pine_E_Green", "Tree_Pine_F", "Tree_Pine_F_Autumn", "Tree_Pine_F_Dark", "Tree_Pine_F_Green",
	"Tree_Spreading_A", "Tree_Spreading_Cool", "Tree_Spreading_Dark", "Tree_Spreading_Deep", "Tree_Spreading_Light",
	"Tree_Spreading_Orange", "Tree_Spreading_Pink", "Tree_Spreading_Purple", "Tree_Spreading_Red",
	"Tree_Spreading_Spring", "Tree_Spreading_Warm", "Tree_Spreading_Yellow", "Tree_Tall_A", "Tree_Tall_Cool",
	"Tree_Tall_Dark", "Tree_Tall_Deep", "Tree_Tall_Light", "Tree_Tall_Orange", "Tree_Tall_Pink", "Tree_Tall_Purple",
	"Tree_Tall_Red", "Tree_Tall_Spring", "Tree_Tall_Warm", "Tree_Tall_Yellow", "Tree_Wisteria_A",
	"Tree_Wisteria_Pink_A", "Tree_Wisteria_White_A", "Tree_Young_A", "Tree_Young_Cool", "Tree_Young_Dark",
	"Tree_Young_Deep", "Tree_Young_Light", "Tree_Young_Orange", "Tree_Young_Pink", "Tree_Young_Purple",
	"Tree_Young_Red", "Tree_Young_Spring", "Tree_Young_Warm", "Tree_Young_Yellow", "Twigs_A",
}
local PACK = {}
for _, n in ipairs(ASSETS) do
	PACK[n] = true
end
local function ours(name) -- is this the name of one of the pack's parts?
	if PACK[name] then
		return true
	end
	local base = name:gsub("_Leaves_%d+$", ""):gsub("_Leaves$", ""):gsub("_Trunk$", ""):gsub("_Flowers$", ""):gsub("_Berries$", "")
	return PACK[base] == true
end

local TINT = Color3.fromRGB(245, 255, 230)
local leaves, grouped, pivots, upright, anchored = 0, 0, 0, 0, 0

-- 1. leaves
for _, p in ipairs(workspace:GetDescendants()) do
	if p:IsA("MeshPart") and ours(p.Name) and p.Name:find("_Leaves") and not p.Name:find("Wisteria") and not p.Name:find("Pine") then
		p.DoubleSided = false
		local sa = p:FindFirstChildOfClass("SurfaceAppearance")
		if sa then
			sa.Color = TINT
		end
		leaves += 1
	end
end

-- 2. pieces together (only loose pieces: a piece already in its own Model is left there)
local function belongs(name, base)
	if name == base .. "_Leaves" or name == base .. "_Flowers" or name == base .. "_Berries" then
		return true
	end
	return name:sub(1, #base + 8) == base .. "_Leaves_"
end

local function gather(main, base)
	local parent = main.Parent
	if parent:IsA("Model") and parent.Name == base then
		return
	end
	local rest = {}
	for _, s in ipairs(parent:GetChildren()) do
		if s ~= main and s:IsA("MeshPart") and belongs(s.Name, base) then
			table.insert(rest, s)
		end
	end
	if #rest == 0 then
		return
	end
	local model = Instance.new("Model")
	model.Name = base
	main.Parent = model
	for _, s in ipairs(rest) do
		s.Parent = model
	end
	model.PrimaryPart = main
	model.Parent = parent
	grouped += 1
end

for _, p in ipairs(workspace:GetDescendants()) do
	if p:IsA("MeshPart") and p.Parent and ours(p.Name) then
		if p.Name:sub(-6) == "_Trunk" then
			gather(p, p.Name:sub(1, -7))
		elseif p.Name:sub(1, 5) == "Bush_" and not p.Name:find("_Berries") and not p.Name:find("_Flowers") then
			gather(p, p.Name)
		end
	end
end

-- 3. pivots: every part's pivot upright, where the importer put it
for _, p in ipairs(workspace:GetDescendants()) do
	if p:IsA("MeshPart") and ours(p.Name) then
		local at = p.PivotOffset.Position
		if p.PivotOffset ~= CFrame.new(at) then
			p.PivotOffset = CFrame.new(at)
			upright += 1
		end
	end
end
--    and a tree Model stands on its trunk's pivot (the foot of the trunk)
for _, m in ipairs(workspace:GetDescendants()) do
	if m:IsA("Model") then
		local trunk = m:FindFirstChild(m.Name .. "_Trunk")
		if trunk and trunk:IsA("BasePart") and ours(trunk.Name) and m.PrimaryPart ~= trunk then
			m.PrimaryPart = trunk
			pivots += 1
		end
	end
end

-- 4. anchored: nothing falls over or apart when the game runs
for _, p in ipairs(workspace:GetDescendants()) do
	if p:IsA("MeshPart") and ours(p.Name) then
		if not p.Anchored then
			p.Anchored = true
			anchored += 1
		end
		if p.Name:find("_Leaves") then
			p.CanCollide = false
		end
	end
end

print(("Stylized Nature Pack setup: %d leaf parts, %d trees and bushes grouped, %d pivots stood upright, %d tree pivots set, %d parts anchored"):format(leaves, grouped, upright, pivots, anchored))
