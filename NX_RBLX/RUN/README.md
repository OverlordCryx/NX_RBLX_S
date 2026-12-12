# RUN

Code to execute.

- `cmd.lua` - file-mode command queue: the agent reads it, clears it and runs it when HTTP is unavailable.

Normal execution goes through the bridge:

```
node NX_RBLX/send.js "return game.PlaceId"
node NX_RBLX/send.js --file NX_RBLX/RUN/my_script.lua
```
