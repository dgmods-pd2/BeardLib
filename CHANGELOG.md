# Changelog — BeardLib [DG Fork]

## [5.X.1] - 2026-11-27
### Adicionado
- **Guarda Global Anti-Crash de Rede (`Hooks/GeneralHooks.lua`):** Interceptação em `NetworkPeer:send` que valida `_rpc`, filtra unidades mortas ou com `id() == -1` e sanitiza valores numéricos `NaN`/`inf` antes do envio pela rede.
- **Proteção na Criação de Unidades Estáticas (`Hooks/Maps/CoreWorldDefinition.lua`):** `WorldDefinition:_create_statics_unit` encapsulado em `pcall` para evitar crash completo ao carregar mapas com unidades problemáticas.
- **Auto-Updater:** Configurado com sufixo `[DG Fork]` e suporte ao Download Manager do SuperBLT (`dgmods-pd2/BeardLib`).
