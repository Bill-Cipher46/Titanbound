-- Server entry point: starts each service.
local services = script.Parent:WaitForChild("Services")

require(services.CharacterService).Start()
require(services.PlayerService).Start()
require(services.LootService).Start()
require(services.EnemyService).Start()
