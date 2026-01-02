--
--  -------------
--  -- Cream The Rabbit CS API --
--  -------------
--
--  This personal API is intended for:
--  > Detecting if Cream CS is on, checking the active version of Cream CS
--  > Adding extra skin packs for each Cream character (be new or base character)
--  > Providing other mods access to Cream CS (if they want, but beware of breakage)
--
--  Beware if you use this personal API as it can break at any time when updating skin packs

_G.CreamBunCsExists = true
_G.CreamBunCsVersion = CREAM_CS_MOD_VERSION

---@param altName string
---@param altModel integer|ModelExtendedId
---@param altModelFly integer|ModelExtendedId
local function cream_add_alt(altName, altModel, altModelFly)
    altModelFly = altModelFly or altModel
    _G.charSelect.character_add_costume(CT_CREAM, "Cream - " .. altName, nil, nil, nil, altModel, CT_MARIO)
    init_cream_models(altModel, altModelFly)
end

_G.CreamBunCsApi = {
    cream_add_alt = cream_add_alt,
}