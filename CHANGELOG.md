# Changelog — BeardLib [DG Fork]

## [5.X.4] - 2026-11-28
### Corrigido
- **Hook direto em `core/lib/units/coreunitdamage` (`Hooks/GeneralHooks.lua`, `mod.txt`):** Movida a proteção `pcall` de `CoreUnitDamage:damage_damage` para o hook direto do módulo (pois `core:module("CoreUnitDamage")` em `init_finalize` não capturava a classe global `CoreUnitDamage`), garantindo que o cliente não crashe em `coresequencemanager.lua:6263`.

## [5.X.3] - 2026-11-28
### Corrigido
- **Proteção contra crash em sequências de dano (`Hooks/GeneralHooks.lua`):** Encapsulado `CoreUnitDamage:damage_damage` em `pcall` (com checagem `alive(self._unit)`), evitando crashes por `attempt to index a nil value` em `coresequencemanager.lua` quando um cliente recebe dano de rede em objetos já destruídos.

## [5.X.2] - 2026-11-27
### Corrigido
- **Proteção `pcall` no carregamento de assets (`Classes/Managers/FileManager.lua`):** Encapsulado `managers.dyn_resource:load(...)` e `Application:reload_textures(...)` em `pcall` dentro de `BeardLibFileManager:_LoadAsset`, evitando crash por C++ exception quando um mapa ou pacote tenta carregar um recurso inválido/corrompido.

## [5.X.1] - 2026-11-27
### Adicionado
- **Guarda Global Anti-Crash de Rede (`Hooks/GeneralHooks.lua`):** Interceptação em `NetworkPeer:send` que valida `_rpc`, filtra unidades mortas ou com `id() == -1` e sanitiza valores numéricos `NaN`/`inf` antes do envio pela rede.
- **Proteção na Criação de Unidades Estáticas (`Hooks/Maps/CoreWorldDefinition.lua`):** `WorldDefinition:_create_statics_unit` encapsulado em `pcall` para evitar crash completo ao carregar mapas com unidades problemáticas.
- **Auto-Updater:** Configurado com sufixo `[DG Fork]` e suporte ao Download Manager do SuperBLT (`dgmods-pd2/BeardLib`).
