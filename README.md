# BeardLib [DG Fork]

Fork personalizada do **BeardLib** para **PAYDAY 2 (SuperBLT)** com proteções globais anti-crash de rede e carregamento de mapas.

## Diferenças desta Fork
- Sanitização de RPCs em `NetworkPeer:send` (`Hooks/GeneralHooks.lua`) para evitar envio de `NaN`/`inf` ou unidades inválidas.
- Proteção `pcall` em `WorldDefinition:_create_statics_unit` (`Hooks/Maps/CoreWorldDefinition.lua`).
- Auto-updater via SuperBLT (`dgmods-pd2/BeardLib`).
