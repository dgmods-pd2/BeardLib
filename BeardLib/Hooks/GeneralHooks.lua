local F = table.remove(RequiredScript:split("/"))
local Hooks = Hooks

if F == "gamesetup" then
	Hooks:PreHook(GameSetup, "paused_update", "GameSetupPausedUpdateBase", function(self, t, dt)
        Hooks:Call("GameSetupPrePausedUpdate", t, dt)
	end)
	Hooks:PostHook(GameSetup, "paused_update", "GameSetupPausedUpdateBase", function(self, t, dt)
        Hooks:Call("GameSetupPauseUpdate", t, dt)
	end)
	Hooks:PostHook(GameSetup, "init_managers", "BeardLibAddMissingDLCPackagesGameSetup", function(self)
		if managers.dlc.give_missing_package then
			managers.dlc:give_missing_package()
		end
		Hooks:Call("GameSetupInitManagers", self)
	end)
elseif F == "menusetup" then
	Hooks:PostHook(MenuSetup, "init_managers", "BeardLibAddMissingDLCPackagesMenuSetup", function(self)
		if managers.dlc.give_missing_package then
			managers.dlc:give_missing_package()
		end
		Hooks:Call("MenuSetupInitManagers", self)
	end)
elseif F == "setup" then
	Hooks:PreHook(Setup, "update", "BeardLibSetupPreUpdate", function(self, t, dt)
        Hooks:Call("SetupPreUpdate", t, dt)
	end)

	Hooks:PostHook(Setup, "init_managers", "BeardLibAddMissingDLCPackages", function(self)
		Hooks:Call("SetupInitManagers", self)
	end)

	Hooks:PostHook(Setup, "init_finalize", "BeardLibInitFinalize", function(self)
		BeardLib.Managers.Sound:Open()
		Hooks:Call("BeardLibSetupInitFinalize", self)

		local ok_ud, CoreUnitDamageMod = pcall(function() return core:module("CoreUnitDamage") end)
		local ud_cls = (ok_ud and CoreUnitDamageMod and CoreUnitDamageMod.CoreUnitDamage) or _G.CoreUnitDamage
		if ud_cls and ud_cls.damage_damage and not ud_cls._dg_guarded then
			ud_cls._dg_guarded = true
			local orig_dmg = ud_cls.damage_damage
			ud_cls.damage_damage = function(dmg_self, ...)
				if not alive(dmg_self._unit) then
					return
				end
				local ok, a, b, c = pcall(orig_dmg, dmg_self, ...)
				if not ok then
					BeardLib:Warn("[CoreUnitDamage] Guarded sequence crash on unit %s: %s", tostring(dmg_self._unit), tostring(a))
					return
				end
				return a, b, c
			end
		end
	end)

	Hooks:PostHook(Setup, "unload_packages", "BeardLibUnloadPackages", function(self)
		BeardLib.Managers.Sound:Close()
		BeardLib.Managers.Package:Unload()
		Hooks:Call("BeardLibSetupUnloadPackages", self)
	end)

	-- Since beardlib unloads its custom heist packages in worlddef unload packages, this is called *after* dyn resource does its last unload
	Hooks:PostHook(Setup, "unload_packages", "BeardLibEnsureDynResourceUnloads", function(self)
		if managers.dyn_resource and not managers.dyn_resource:is_ready_to_close() then
			Application:cleanup_thread_garbage()
			managers.dyn_resource:update()
		end
	end)
elseif F == "localizationmanager" then
	-- Don't you love when you crash just for asking if this shit exist?
	function LocalizationManager:modded_exists(str)
		return self._custom_localizations[str] ~= nil
	end
elseif F == "networkpeer" then
	local NetworkPeerSend = NetworkPeer.send

	function NetworkPeer:send(func_name, ...)
		if not self._ip_verified or not self._rpc then
			return
		end
		local params = table.pack(...)
		for i = 1, params.n do
			local p = params[i]
			local t = type(p)
			if t == "number" then
				if p ~= p or p == math.huge or p == -math.huge then
					params[i] = 0
				end
			elseif t == "userdata" then
				if p.alive and not p:alive() then
					return
				end
				if p.id and p:id() == -1 then
					return
				end
			end
		end
		Hooks:Call("NetworkPeerSend", self, func_name, params)
		NetworkPeerSend(self, func_name, unpack(params, 1, params.n))
	end
elseif F == "tweakdata" then
	TweakDataHelper:Apply()
elseif F == "networktweakdata" then
	if BeardLib:GetGame() ~= "pd2" then
		for _, framework in pairs(BeardLib.Frameworks) do framework:RegisterHooks() end
	end
	--Makes sure that rect can be returned as a null if it's a custom icon
	local get_icon = HudIconsTweakData.get_icon_data
	function HudIconsTweakData:get_icon_data(id, rect, ...)
		local icon, texture_rect = get_icon(self, id, rect, ...)
		local data = self[id]
		if not rect and data and data.custom and not data.texture_rect then
			texture_rect = nil
		end
		return icon, texture_rect
	end
elseif F == "musicmanager" then -- Hooked to this because it's a bit after dyn resources init
	Hooks:PreHook(MusicManager, "init", "BeardLibDynResourceIsReady", function()
		BeardLib.Managers.File:LoadUnloadAssets()
	end)
end
