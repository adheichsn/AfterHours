# AFTERHOURS | Phase 1A

Initial code-only source project, designed to live-sync into the existing clean Studio place. The map, GUI, assets, lighting and experience settings remain Studio-owned. Do NOT run a new-game template or replace the original place with a Rojo build.

## Windows setup

1. Back up `afterhours(7).rbxl` separately as `AFTERHOURS_CLEAN_BASELINE.rbxl`. Create a working copy `AFTERHOURS_DEV.rbxl`, open that in Studio, and remain in Edit Mode.
2. Extract the ZIP, open the `AFTERHOURS_SOURCE` folder in VS Code. Install recommended extensions if desired. If Rokit is missing, download `rokit.exe` from https://github.com/rojo-rbx/rokit/releases and run it, then restart the terminal. Existing Rojo tools can be reused if their versions match. From the project root run:

   ```powershell
   rokit install
   rojo --version
   rojo plugin install
   stylua --version
   selene --version
   ```

   Restart Studio if you installed/updated its Rojo plugin. Use the matching plugin and CLI (7.6.1). Review Rokit trust prompts for the pinned repositories before accepting.
3. Optional tooling check: `powershell -NoProfile -File .\tests\Check-Project.ps1`. This produces a **code-only** diagnostic build. Never open it as your map or publish it. If formatting checks fail, inspect `stylua src` changes and rerun. 
4. Start `rojo serve` in the project root. Connect the Studio Rojo plugin to `localhost:34872` while the DEV copy is open. Review the initial diff; accept only the three code namespaces described below. Cancel if map, GUI, lighting, service properties, or existing unrelated content will be removed or modified. Do not connect to the Pawlands or production place. No place IDs were supplied, so an automatic place whitelist is not configured.
5. Run `tests/VERIFY_STUDIO_BASELINE.lua` by copying the whole script to Studio Command Bar in Edit Mode. Expect PASS and exactly four scripts.
6. Play (F5). Check Server and Client Output. Both should log `Foundation ready | v0.1.0 | Phase 1A`, once per server/client. Test with 2 players and verify map, seats and spawn. Stop before saving; save the DEV place.
7. Git (only if starting a new local repository):

   ```powershell
   git init
   git add .
   git commit -m "feat(core): initialize afterhours rojo development foundation"
   ```

   The `.gitignore` excludes place backups and generated files. Do not publish purchased assets to a public repository without checking the license.

## Ownership boundary

- `ReplicatedStorage.AfterhoursShared` = `src/shared`
- `ServerScriptService.AfterhoursServer` = `src/server`
- `StarterPlayer.StarterPlayerScripts.AfterhoursClient` = `src/client`

Each namespace is exclusively source-owned. Unknown children in those three folders may be removed by Rojo; do not store Studio assets there. Root and mapped service ancestors explicitly preserve unknown children. Workspace, StarterGui, Lighting, MaterialService, ServerStorage and other service settings are not mapped. Runtime-created instances should not be saved into code-owned namespaces. See `docs/ARCHITECTURE.md`.

No gameplay, remotes, persistence, UI, network calls, or commerce are implemented yet. R15 and 40 players are planning defaults, not applied experience settings. Phase 1B introduces real service/controller lifecycle and network security.

References: https://rojo.space/docs/v7/project-format/ and https://create.roblox.com/docs/projects/rojo/partially-managed
