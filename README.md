# Nexus Executor

Nexus Executor is an in-experience Luau debugging console for Roblox experiences you own or are authorized to develop.

## Features
- Floating, draggable in-game console UI.
- Command input and output log.
- Server-side command validation.
- Allowlisted diagnostic commands: `help`, `ping`, `time`.
- No arbitrary code injection, external process injection, or access to other creators' experiences.

## Project layout
```
src/
  ReplicatedStorage/
    NexusRemotes/
      CommandRequest (created by server at runtime)
  ServerScriptService/
    NexusConsole.server.lua
  StarterPlayer/
    StarterPlayerScripts/
      NexusConsole.client.lua
default.project.json
```

## Install
1. Install Rojo.
2. Run `rojo serve` in this directory.
3. Connect Roblox Studio to the Rojo server.
4. Publish/run the experience you own.
5. Set your Roblox user ID in the server script's `AUTHORIZED_USER_IDS` table.

## Security model
The client only submits command names and arguments. The server checks the player's UserId and validates each command against a fixed allowlist. Do not add a general-purpose `loadstring` or remote script loader.
