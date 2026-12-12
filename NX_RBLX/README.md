# NX_RBLX

Roblox executor bridge: execute, explorer, dumping.

## Files

- `agent.lua` - run inside the executor (Volt). Connects to the local bridge and shows the NX_RBLX pill UI.
- `server.js` - local bridge on `127.0.0.1:3847` (token `NX_BRIDGE`).
- `send.js` - queue Lua code from the PC.
- `DUMPING/` - saved trees, decompiled scripts, remote lists.
- `LOGS/` - bridge log, results, agent heartbeat.
- `RUN/` - code to execute (`cmd.lua`, `--file` scripts).

## Start

1. Run the agent in the game:
   - paste `agent.lua` into Volt
   - Execute
2. Start the bridge on PC:

```
node NX_RBLX/server.js
```

3. Send code:

```
node NX_RBLX/send.js "return game.PlaceId"
node NX_RBLX/send.js --status
node NX_RBLX/send.js --file some_script.lua
```

## Explorer / dumping (inside the game, via the bridge)

```
return _G.NXR.tree(workspace, 3)
return _G.NXR.scripts(game:GetService("ReplicatedStorage"), 10)
return _G.NXR.remoteList()
```

`tree` = instance explorer, `scripts` = decompiled scripts, `remoteList` = all remote events/functions.

If HTTP is blocked by the executor, the agent falls back to `cmd.lua` -> `result.txt` in this folder.
