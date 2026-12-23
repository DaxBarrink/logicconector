# logicconector

A wire-connecting system for building a graphical calculator inside Roblox.

## What's included

- **WireModule** (`src/ReplicatedStorage/Shared/WireModule.lua`) — core logic for nodes, pins, and connections
- **WireRenderer** (`src/ReplicatedStorage/Shared/WireRenderer.lua`) — renders nodes and wires as Roblox parts
- **ExampleCalculator** (`src/ServerScriptService/ExampleCalculator.lua`) — a working addition calculator demo
- **WireClient** (`src/StarterPlayer/StarterPlayerScripts/WireClient.client.lua`) — stub for mouse interaction

## Setup in Roblox Studio

1. Create a new Roblox project (or open an existing place)
2. Create these folders in the Explorer:
   - `ReplicatedStorage/Shared`
   - `ServerScriptService`
   - `StarterPlayer/StarterPlayerScripts`
3. Add the files:
   - Drop `WireModule.lua` and `WireRenderer.lua` into `ReplicatedStorage/Shared` as **ModuleScripts**
   - Drop `ExampleCalculator.lua` into `ServerScriptService` as a **Script**
   - Drop `WireClient.client.lua` into `StarterPlayerScripts` as a **LocalScript**
4. Press Play. You should see three nodes (NumberA, NumberB, Add, Result) connected by blue wires in the workspace.

## How it works

- **Nodes** have named **pins**, each either an `input` or `output`
- **Wires** connect an output pin to an input pin
- Each node can define an `Evaluate` function that pulls values from connected inputs
- The renderer turns each connection into a visible neon part

## Example

The included calculator adds two numbers:

```
NumberA (10) --\
               [Add] -- Result (30)
NumberB (20) --/
```

To extend it, create new node types with your own `Evaluate` logic (multiplication, subtraction, etc.) and connect them the same way.
