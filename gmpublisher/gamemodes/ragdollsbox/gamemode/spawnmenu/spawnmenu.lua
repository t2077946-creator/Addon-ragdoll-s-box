local CSpawnMenu = {}
AddCSLuaFile()

CSpawnMenu.Size = {800,500} -- Wide, Height
CSpawnMenu.Title = "Epic SpawnMenu!"
CSpawnMenu.Sizeable = false
CSpawnMenu.Moveable = false

// ENTITIES
list.Set( "RS_ContentCategoryIcons", "Half-Life: Source", "games/16/hl1.png" )
list.Set( "RS_ContentCategoryIcons", "Half-Life 2", "games/16/hl2.png" )
list.Set( "RS_ContentCategoryIcons", "Portal", "games/16/portal.png" )

// WEAPONS
list.Set( "RS_ContentCategoryIcons", "Other", "icon16/world.png" )
list.Set( "RS_ContentCategoryIcons", "Melee", "icon16/wrench.png" )
list.Set( "RS_ContentCategoryIcons", "Guns", "icon16/gun.png" )

function CSpawnMenu:Init(parent)
    self:SetSize(self.Size[1], self.Size[2])
    self:SetTitle(self.Title)
    --self:SetMoveable(self.Moveable)
    --self:SetSizeable(self.Sizeable) // я не знал что это вырезали (cpp source moment)
    self:Center()
    self:MakePopup()

    self:PopulateTabs()
end

function CSpawnMenu:PopulateTabs()

    self.CSettingsTab = vgui.Create("DPanel", self, "RS_SM_SettingsTab")
    self.CSettingsTab:Dock(RIGHT)
    self.CSettingsTab:SetWide(256)
    self.CSettingsTab.propertySheet = vgui.Create("DPropertySheet", self.CSettingsTab)
	self.CSettingsTab.propertySheet:Dock(FILL)
    self:SettingsSub_PlayerModels()
    self:SettingsSub_ClientSettings()
    if LocalPlayer():IsAdmin() then
     self:SettingsSub_ServerSettings()
    end

    self.CMainTab = vgui.Create("DPanel", self, "RS_SM_MainTab")
    self.CMainTab:Dock(FILL)
    self.CMainTab:DockMargin(5,0,6,0)
    self.CMainTab.propertySheet = vgui.Create("DPropertySheet", self.CMainTab)
	self.CMainTab.propertySheet:Dock(FILL)
	self:MainSub_Props()
    self:MainSub_Weapons()
    self:MainSub_NPC()
    self:MainSub_Entities()
end
-- https://stackoverflow.com/questions/15706270/sort-a-table-in-lua
local function spairs(t, order)
    -- collect the keys
    local keys = {}
    for k in pairs(t) do keys[#keys+1] = k end

    -- if order function given, sort by it by passing the table and keys a, b,
    -- otherwise just sort the keys 
    if order then
        table.sort(keys, function(a,b) return order(t, a, b) end)
    else
        table.sort(keys)
    end

    -- return the iterator function
    local i = 0
    return function()
        i = i + 1
        if keys[i] then
            return keys[i], t[keys[i]]
        end
    end
end

local tCats = list.Get("RS_Weapons")

local function getCategories()
    local tRealCats = {}
    local result = {}

    for _, tab in pairs(tCats) do
        table.insert(tRealCats, tab.Category)
    end

    for key,value in ipairs(tRealCats) do
        if value ~=tRealCats[key+1] then
            table.insert(result,value)
        end
    end

    return result
end


function CSpawnMenu:MainSub_Weapons()
    self.CMainTab.weaponSheet = vgui.Create("DPropertySheet", self.CMainTab.propertySheet)
    self.CMainTab.weaponSheet:Dock(FILL)
    local Weapons = list.Get("RS_Weapons")
    local Categorised = {}

	-- Build into categories
	for k, weapon in pairs( Weapons ) do

		--if ( !weapon.Spawnable ) then continue end

		local Category = weapon.Category or "Other"
		if ( !isstring( Category ) ) then Category = tostring( Category ) end

		Categorised[ Category ] = Categorised[ Category ] or {}
		table.insert( Categorised[ Category ], weapon )

	end

    for CategoryName, v in SortedPairs( Categorised ) do

        local scroll = vgui.Create( "DScrollPanel", self.CMainTab.weaponSheet ) 
        scroll:Dock( FILL )
        
        self.CMainTab.weaponSheet[CategoryName] = vgui.Create("DIconLayout", scroll)
        self.CMainTab.weaponSheet[CategoryName]:Dock(FILL)
        self.CMainTab.weaponSheet[CategoryName]:SetSpaceX(5)
        self.CMainTab.weaponSheet[CategoryName]:SetSpaceY(5) 

        local CustomIcons = list.Get( "RS_ContentCategoryIcons" )
        for k, ent in SortedPairsByMemberValue( v, "PrintName" ) do

            local icon = self.CMainTab.weaponSheet[CategoryName]:Add("SpawnIcon")
            icon:SetSize(80, 80)
            local mdl = ent.WeaponModel
            if mdl == nil then mdl = "models/maxofs2d/companion_doll.mdl" end
            icon:SetModel(mdl)
            icon:SetToolTip(ent.PrintName or ent.ClassName)
	        icon:SetColor( Color( 135, 206, 250, 255 ) )
            local label = vgui.Create("DLabel", icon)
            label:SetText(ent.PrintName or ent.ClassName)
            label:Dock( BOTTOM )
	        label:SetTall( 18 )
	        label:SetContentAlignment( 5 )
	        label:DockMargin( 4, 0, 4, 6 )
	        label:SetTextColor( color_white )
	        label:SetExpensiveShadow( 1, Color( 0, 0, 0, 200 ) )

            icon.DoClick = function()
                net.Start("GiveWeapon")
                net.WriteString( tostring(ent.ClassName) )
                net.SendToServer()

                surface.PlaySound( "ui/buttonclickrelease.wav" )
            end

         
        end

        self.CMainTab.weaponSheet:AddSheet(CategoryName, scroll, CustomIcons[ CategoryName ] or "icon16/gun.png")
    end

    self.CMainTab.propertySheet:AddSheet("Weapons", self.CMainTab.weaponSheet, "icon16/gun.png")
end

local function ReadSpawnlistFile(path)
    local models = {}

    local fileContent = file.Read(path, "GAME")
    if not fileContent then
        return models
    end


    local data = util.KeyValuesToTable(fileContent)
    if data and data.contents then
        for key, entry in pairs(data.contents) do
            if type(entry) == "table" and entry.type == "model" and entry.model then
                table.insert(models, entry.model)
            end
        end
    end

    return models
end

local comicProps = ReadSpawnlistFile("settings/spawnlist_default/002-comic props.txt")

local buildingProps = ReadSpawnlistFile("settings/spawnlist_default/001-construction props.txt")

local otherProps = ReadSpawnlistFile("settings/spawnlist_default/003-garry_s mod.txt")

function CSpawnMenu:MainSub_Props()
    self.CMainTab.propsSheet = vgui.Create("DPropertySheet", self.CMainTab.propertySheet)
    self.CMainTab.propsSheet:Dock(FILL)

    local function CreatePropCategoryTab(name, models)
        local scroll = vgui.Create("DScrollPanel")
        scroll:Dock(FILL)

        local layout = vgui.Create("DIconLayout", scroll)
        layout:Dock(FILL)
        layout:SetSpaceX(5)
        layout:SetSpaceY(5)

        for _, mdl in ipairs(models) do
            local icon = layout:Add("SpawnIcon")
            icon:SetModel(mdl)
            icon:SetSize(45, 45)
            icon:SetToolTip(mdl)
            icon:SetColor(Color(135, 206, 250, 255))

            icon.DoClick = function()
                net.Start("SpawnProp")
                net.WriteString(mdl)
                net.SendToServer()

                surface.PlaySound("ui/buttonclickrelease.wav")
            end
        end

        self.CMainTab.propsSheet:AddSheet(name, scroll, "icon16/bricks.png")
    end
	CreatePropCategoryTab("Construction Props", buildingProps)
    CreatePropCategoryTab("Comic Props", comicProps)
    CreatePropCategoryTab("Other Props", otherProps)

    self.CMainTab.propertySheet:AddSheet("Props", self.CMainTab.propsSheet, "icon16/bricks.png")
end

local tNPCButtons = {
    aiDisabled = {Name="#menubar.npcs.disableai",Callback="ai_disabled"},
    ignorePlayer = {Name="#menubar.npcs.ignoreplayers",Callback="ai_ignoreplayers"},
    serverRagdolls = {Name="#menubar.npcs.keepcorpses",Callback="ai_serverragdolls"},
    playerSquad = {Name="#menubar.npcs.autoplayersquad",Callback="npc_citizen_auto_player_squad"},
}

function CSpawnMenu:MainSub_NPC()
    self.CMainTab.npcSheet = vgui.Create("DPropertySheet", self.CMainTab.propertySheet)
    self.CMainTab.npcSheet:Dock(FILL)

    self.CMainTab.npcSheet.Settings = vgui.Create("DPanel", self.CMainTab.npcSheet)
    self.CMainTab.npcSheet.Settings:Dock(BOTTOM)
    self.CMainTab.npcSheet.Settings:SetHeight(110)

    self.CMainTab.npcSheet.SettingsList = vgui.Create("DPanelList", self.CMainTab.npcSheet.Settings)
    self.CMainTab.npcSheet.SettingsList:Dock(FILL)
	self.CMainTab.npcSheet.SettingsList:SetSpacing(5)

    for button, data in pairs(tNPCButtons) do
        self.CMainTab.npcSheet.Settings[button] = vgui.Create( "DCheckBoxLabel" )
        self.CMainTab.npcSheet.Settings[button]:SetText(data.Name)
        self.CMainTab.npcSheet.Settings[button]:SetConVar(data.Callback)
        self.CMainTab.npcSheet.Settings[button]:SetDark( true )
        self.CMainTab.npcSheet.Settings[button]:SizeToContents()	

        self.CMainTab.npcSheet.SettingsList:AddItem( self.CMainTab.npcSheet.Settings[button] )
    end

	local DComboBox = vgui.Create( "DComboBox")
	DComboBox:Dock( BOTTOM )
    DComboBox:DockMargin( 0, 5, 0, 0 )
	DComboBox:SetConVar( "gmod_npcweapon" )
	DComboBox:SetSortItems( false )

	DComboBox:AddChoice( "#menubar.npcs.defaultweapon", "" )
	DComboBox:AddChoice( "#menubar.npcs.noweapon", "none" )

    -- Sort the items by name, and group by category
	local groupedWeps = {}
	for _, v in pairs( list.Get( "NPCUsableWeapons" ) ) do
		local cat = (v.category or ""):lower()
		groupedWeps[ cat ] = groupedWeps[ cat ] or {}
		groupedWeps[ cat ][ v.class ] = language.GetPhrase( v.title )
	end

	for group, items in SortedPairs( groupedWeps ) do
		DComboBox:AddSpacer()
		for class, title in SortedPairsByValue( items ) do
			DComboBox:AddChoice( title, class )
		end
	end

	function DComboBox:OnSelect( index, value )
        self:ConVarChanged( self.Data[ index ] )
	end

    self.CMainTab.npcSheet.SettingsList:AddItem( DComboBox )

    local Entities = list.Get("NPC")
    local Categories = {}

	-- Build into categories
	for k, v in pairs( Entities ) do

		local Category = v.Category or "Other"
		if ( !isstring( Category ) ) then Category = tostring( Category ) end

		local Tab = Categories[ Category ] or {}
		Tab[ k ] = v
		Categories[ Category ] = Tab

	end

    for CategoryName, v in SortedPairs( Categories ) do

        local scroll = vgui.Create( "DScrollPanel", self.CMainTab.npcSheet ) 
        scroll:Dock( FILL )
        
        self.CMainTab.npcSheet[CategoryName] = vgui.Create("DIconLayout", scroll)
        self.CMainTab.npcSheet[CategoryName]:Dock(FILL)
        self.CMainTab.npcSheet[CategoryName]:SetSpaceX(5)
        self.CMainTab.npcSheet[CategoryName]:SetSpaceY(5) 

        local CustomIcons = list.Get( "RS_ContentCategoryIcons" )
        for name, ent in SortedPairsByMemberValue( v, "Name" ) do
            local icon = self.CMainTab.npcSheet[CategoryName]:Add("ContentIcon")
            icon:SetSize(120, 120)
            local mdl = ent.Model
            if mdl == nil then mdl = "models/maxofs2d/companion_doll.mdl" end
            icon:SetModel(mdl)
            icon:SetToolTip(ent.PrintName or ent.Class)
            icon:SetContentType( "weapon" )
	        icon:SetSpawnName( ent.Class )
	        icon:SetName( ent.Name )    
            local material
            if ent.Material ~= nil then
                material = ent.Material
            else
                material = "materials/entities/"..ent.Class..".png"
            end
	        icon:SetMaterial( material )
	        icon:SetColor( Color( 135, 206, 250, 255 ) )
        

            icon.DoClick = function()
                net.Start("SpawnEntity")
                net.WriteString( ent.Class )
                net.WriteBool( true )
                net.WriteTable(ent)
                net.SendToServer()

                surface.PlaySound( "ui/buttonclickrelease.wav" )
            end
        end

        self.CMainTab.npcSheet:AddSheet(CategoryName, scroll, CustomIcons[ CategoryName ] or "icon16/monkey.png")
    end

    self.CMainTab.propertySheet:AddSheet("NPC's", self.CMainTab.npcSheet, "icon16/monkey.png")
end

function CSpawnMenu:MainSub_Entities()
    self.CMainTab.entitySheet = vgui.Create("DPropertySheet", self.CMainTab.propertySheet)
    self.CMainTab.entitySheet:Dock(FILL)

    local Entities = list.Get("SpawnableEntities")
    local Categorised = {}

	-- Build into categories
	for k, entity in pairs( Entities ) do

		--if ( !weapon.Spawnable ) then continue end

		local Category = entity.Category or "Other"
		if ( !isstring( Category ) ) then Category = tostring( Category ) end

		Categorised[ Category ] = Categorised[ Category ] or {}
		table.insert( Categorised[ Category ], entity )

	end

    for CategoryName, v in SortedPairs( Categorised ) do

        local scroll = vgui.Create( "DScrollPanel", self.CMainTab.entitySheet ) 
        scroll:Dock( FILL )
        
        self.CMainTab.entitySheet[CategoryName] = vgui.Create("DIconLayout", scroll)
        self.CMainTab.entitySheet[CategoryName]:Dock(FILL)
        self.CMainTab.entitySheet[CategoryName]:SetSpaceX(5)
        self.CMainTab.entitySheet[CategoryName]:SetSpaceY(5) 

        local CustomIcons = list.Get( "RS_ContentCategoryIcons" )
        for k, ent in SortedPairsByMemberValue( v, "PrintName" ) do

            local icon = self.CMainTab.entitySheet[CategoryName]:Add("ContentIcon")
            icon:SetSize(120, 120)
            local mdl = ent.Model
            if mdl == nil then mdl = "models/maxofs2d/companion_doll.mdl" end
            icon:SetModel(mdl)
            icon:SetToolTip(ent.PrintName or ent.ClassName)
            icon:SetContentType( "weapon" )
	        icon:SetSpawnName( ent.ClassName )
	        icon:SetName( ent.PrintName )
	        local material
            if ent.Material ~= nil then
                material = ent.Material
            else
                material = "materials/entities/"..ent.ClassName..".png"
            end
	        icon:SetMaterial( material )
	        icon:SetColor( Color( 135, 206, 250, 255 ) )

            icon.DoClick = function()
                
                net.Start("SpawnEntity")
                net.WriteString( tostring(ent.ClassName) )
                net.SendToServer()

                surface.PlaySound( "ui/buttonclickrelease.wav" )
            end
        end

        self.CMainTab.entitySheet:AddSheet(CategoryName, scroll, CustomIcons[ CategoryName ] or "icon16/bricks.png")
    end

    self.CMainTab.propertySheet:AddSheet("Entities", self.CMainTab.entitySheet, "icon16/bricks.png")
end

local default_animations = { "idle_all_01", "menu_walk" }

function CSpawnMenu:SettingsSub_PlayerModels()

    self.CSettingsTab.playerModelPanel = vgui.Create("DPropertySheet", self.CSettingsTab.propertySheet)
    self.CSettingsTab.playerModelPanel:Dock(FILL)
    self.CSettingsTab.playerModelPanel:DockPadding(5,0,0,0)

    self.CSettingsTab.playerModelPanel.models = vgui.Create("DPanelList")
	self.CSettingsTab.playerModelPanel.models:Dock(FILL)
	self.CSettingsTab.playerModelPanel.models:SetSpacing(5)
	self.CSettingsTab.playerModelPanel.models:EnableHorizontal(true)
	self.CSettingsTab.playerModelPanel.models:EnableVerticalScrollbar(true)
    self:InitPlayerModels()
    self:CreatePlayerModels()

    /*self.CSettingsTab.playerModelPanel.misc_color = vgui.Create("DPanelList")
	self.CSettingsTab.playerModelPanel.misc_color:Dock(FILL)
	self.CSettingsTab.playerModelPanel.misc_color:SetSpacing(5)
	self.CSettingsTab.playerModelPanel.misc_color:EnableHorizontal(true)
	self.CSettingsTab.playerModelPanel.misc_color:EnableVerticalScrollbar(true)

    local lbl = self.CSettingsTab.playerModelPanel.misc_color:Add( "DLabel" )
    lbl:SetText( "#smwidget.color_plr" )
    lbl:SetTextColor( Color( 0, 0, 0, 255 ) )
    lbl:Dock( TOP )

    local plycol = self.CSettingsTab.playerModelPanel.misc_color:Add( "DColorMixer" )
    plycol:SetAlphaBar( false )
    plycol:SetPalette( false )
    plycol:Dock( TOP )
    plycol:SetSize( 200, math.min( self:GetTall() / 3, 260 ) )

    local lbl = self.CSettingsTab.playerModelPanel.misc_color:Add( "DLabel" )
    lbl:SetText( "#smwidget.color_wep" )
    lbl:SetTextColor( Color( 0, 0, 0, 255 ) )
    lbl:DockMargin( 0, 32, 0, 0 )
    lbl:Dock( TOP )

    local wepcol = self.CSettingsTab.playerModelPanel.misc_color:Add( "DColorMixer" )
    wepcol:SetAlphaBar( false )
    wepcol:SetPalette( false )
    wepcol:Dock( TOP )
    wepcol:SetSize( 200, math.min( self:GetTall() / 3, 260 ) )
    wepcol:SetVector( Vector( GetConVarString( "cl_weaponcolor" ) ) )*/

    self.CSettingsTab.playerModelPanel.misc_body = vgui.Create("DPanelList")
	self.CSettingsTab.playerModelPanel.misc_body:Dock(FILL)
	self.CSettingsTab.playerModelPanel.misc_body:SetSpacing(5)
	self.CSettingsTab.playerModelPanel.misc_body:EnableHorizontal(true)
	self.CSettingsTab.playerModelPanel.misc_body:EnableVerticalScrollbar(true)

    local mdl = self.CSettingsTab.playerModelPanel.misc_body:Add( "DModelPanel" )
	mdl:Dock( TOP )
    mdl:SetTall(192)
	mdl:SetFOV( 56 )
	mdl:SetCamPos( vector_origin )
	mdl:SetDirectionalLight( BOX_RIGHT, Color( 255, 160, 80, 255 ) )
	mdl:SetDirectionalLight( BOX_LEFT, Color( 80, 160, 255, 255 ) )
	mdl:SetAmbientLight( Vector( -64, -64, -64 ) )
	mdl:SetAnimated( true )
	mdl.Angles = angle_zero
	mdl:SetLookAt( Vector( -100, 0, -22 ) )

    -- Helper functions

    local function MakeNiceName( str )
        local nicename = {}

        for i, word in ipairs( string.Explode( "_", str ) ) do
            if ( #word == 1 ) then
                nicename[i] = string.upper( string.sub( word, 1, 1 ) )
                continue
            end

            nicename[i] = string.upper( string.sub( word, 1, 1 ) ) .. string.sub( word, 2 )
        end

        return table.concat( nicename, " " )
    end

    local function PlayPreviewAnimation( panel, playermodel )

        if ( !panel or !IsValid( panel.Entity ) ) then return end

        local anims = list.Get( "PlayerOptionsAnimations" )

        local anim = default_animations[ math.random( 1, #default_animations ) ]
        if ( anims[ playermodel ] ) then
            anims = anims[ playermodel ]
            anim = anims[ math.random( 1, #anims ) ]
        end

        local iSeq = panel.Entity:LookupSequence( anim )
        if ( iSeq > 0 ) then panel.Entity:ResetSequence( iSeq ) end

    end


    local function UpdateFromControls()

       -- RunConsoleCommand( "cl_playercolor", tostring( plycol:GetVector() ) )
       -- RunConsoleCommand( "cl_weaponcolor", tostring( wepcol:GetVector() ) )

    end

    --plycol.ValueChanged = UpdateFromControls
	--wepcol.ValueChanged = UpdateFromControls

 

    self.CSettingsTab.playerModelPanel:AddSheet("#smwidget.model", self.CSettingsTab.playerModelPanel.models, "icon16/user.png")
    --self.CSettingsTab.playerModelPanel:AddSheet("#smwidget.colors", self.CSettingsTab.playerModelPanel.misc_color, "icon16/color_wheel.png")

    self.CSettingsTab.propertySheet:AddSheet("Player models", self.CSettingsTab.playerModelPanel, "icon16/user.png")
end

function CSpawnMenu:InitPlayerModels()
    self.CSettingsTab.playerModelPanel.modelList = player_manager.AllValidModels()

	self.CSettingsTab.playerModelPanel.modelNames = {}
	for name, _ in pairs(self.CSettingsTab.playerModelPanel.modelList) do
		table.insert(self.CSettingsTab.playerModelPanel.modelNames, name)
	end

    table.sort(self.CSettingsTab.playerModelPanel.modelList)
    table.sort(self.CSettingsTab.playerModelPanel.modelNames)
end

function CSpawnMenu:CreatePlayerModels()
    local numColumns = 6
	local iconSize = 64
	local iconSpacing = 5

    for _, modelName in ipairs(self.CSettingsTab.playerModelPanel.modelNames) do
        local icon = vgui.Create("SpawnIcon")
        icon:SetModel(self.CSettingsTab.playerModelPanel.modelList[modelName])
        icon:SetTooltip(modelName)
        icon:SetSize(iconSize, iconSize)
        icon.DoClick = function()
            local selectedModel = self.CSettingsTab.playerModelPanel.modelList[modelName]
            RunConsoleCommand("change_ragdoll_model", selectedModel)
        end
        self.CSettingsTab.playerModelPanel.models:AddItem(icon)

        if _ % numColumns ~= 0 then
            icon:SetWide(iconSize)
        else
            icon:SetWide(iconSize - iconSpacing) 
        end
    end
end

local tServerButtons = {
    clearMapButton = {Name="Clear Map",Callback="ClearMap"},
    toggleMenuAccessButton = {Name="ToggleMenuAccess",Callback="ToggleMenuAccess"},
}

local tClientButtons = {
}
local tClientBinders = {
    bindSpawnMenu = {Name="SpawnMenu",Callback="RS_ToggleSM"},
}
local tClientChecks = {
    enableThirdPerson = {Name="Camera Thirdperson",Callback="RS_thirdperson"},
}
local tClientSliders = {
    setFov = {Name="Eye FOV",Callback="RS_eyefov", Min = 30, Max = 165}
}
local tClientSlidersCam = {
	setCameraFov = {Name="Camera(swep) FOV",Callback="RS_camerafov", Min = 35, Max = 160}
}

function CSpawnMenu:SettingsSub_ServerSettings()
    self.CSettingsTab.serverPanel = vgui.Create("DPanelList")
	self.CSettingsTab.serverPanel:Dock(FILL)
	self.CSettingsTab.serverPanel:SetSpacing(5)
	self.CSettingsTab.serverPanel:EnableVerticalScrollbar(true)

    for button,callback in pairs(tServerButtons) do
        self.CSettingsTab.serverPanel[button] = vgui.Create("DButton") 
		self.CSettingsTab.serverPanel[button]:SetText(callback.Name) 
		self.CSettingsTab.serverPanel[button]:Dock(TOP) 
		self.CSettingsTab.serverPanel[button].DoClick = function() 
			net.Start(callback.Callback) 
			net.SendToServer()
		end

        self.CSettingsTab.serverPanel:AddItem(self.CSettingsTab.serverPanel[button])
    end

    self.CSettingsTab.propertySheet:AddSheet("SERVER", self.CSettingsTab.serverPanel, "icon16/server.png")
end

function CSpawnMenu:SettingsSub_ClientSettings()
    self.CSettingsTab.clientPanel = vgui.Create("DPanelList")
	self.CSettingsTab.clientPanel:Dock(FILL)
	self.CSettingsTab.clientPanel:SetSpacing(5)
	self.CSettingsTab.clientPanel:EnableVerticalScrollbar(true)

    for check,data in pairs(tClientChecks) do
        self.CSettingsTab.clientPanel[check] = vgui.Create( "DCheckBoxLabel" )
        self.CSettingsTab.clientPanel[check]:SetText(data.Name)
        self.CSettingsTab.clientPanel[check]:SetConVar(data.Callback)
        self.CSettingsTab.clientPanel[check]:SetDark( true )
        self.CSettingsTab.clientPanel[check]:SizeToContents()	

        self.CSettingsTab.clientPanel:AddItem(self.CSettingsTab.clientPanel[check])
    end

    for slider,data in pairs(tClientSliders) do
        self.CSettingsTab.clientPanel[slider] = vgui.Create( "DNumSlider" )
        self.CSettingsTab.clientPanel[slider]:SetText(data.Name)
        self.CSettingsTab.clientPanel[slider]:SetMin(data.Min)
        self.CSettingsTab.clientPanel[slider]:SetMax(data.Max)
        self.CSettingsTab.clientPanel[slider]:SetConVar(data.Callback)
        self.CSettingsTab.clientPanel[slider]:SetDark( true )
        self.CSettingsTab.clientPanel[slider]:SetDecimals( 0 )
        self.CSettingsTab.clientPanel[slider]:SizeToContents()	

        self.CSettingsTab.clientPanel:AddItem(self.CSettingsTab.clientPanel[slider])
    end
	
	for slider,data in pairs(tClientSlidersCam) do
        self.CSettingsTab.clientPanel[slider] = vgui.Create( "DNumSlider" )
        self.CSettingsTab.clientPanel[slider]:SetText(data.Name)
        self.CSettingsTab.clientPanel[slider]:SetMin(data.Min)
        self.CSettingsTab.clientPanel[slider]:SetMax(data.Max)
        self.CSettingsTab.clientPanel[slider]:SetConVar(data.Callback)
        self.CSettingsTab.clientPanel[slider]:SetDark( true )
        self.CSettingsTab.clientPanel[slider]:SetDecimals( 0 )
        self.CSettingsTab.clientPanel[slider]:SizeToContents()	

        self.CSettingsTab.clientPanel:AddItem(self.CSettingsTab.clientPanel[slider])
    end

    self.CSettingsTab.propertySheet:AddSheet("CLIENT", self.CSettingsTab.clientPanel, "icon16/monitor.png")
end

vgui.Register("RS_SpawnMenu", CSpawnMenu, "DFrame")