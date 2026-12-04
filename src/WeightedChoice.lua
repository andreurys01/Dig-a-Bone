--!strict
-- WeightedChoice.lua
-- Selects one entry from a list using non-negative weights.
-- Place this ModuleScript in a shared location such as ReplicatedStorage.

local WeightedChoice = {}

export type Entry<T> = {
	value: T,
	weight: number,
}

local function isFiniteNumber(value: number): boolean
	return value == value and value > -math.huge and value < math.huge
end

function WeightedChoice.pick<T>(entries: { Entry<T> }, random: Random?): T?
	assert(type(entries) == "table", "entries must be a table")

	local totalWeight = 0

	for index, entry in ipairs(entries) do
		assert(type(entry) == "table", string.format("entry %d must be a table", index))
		assert(type(entry.weight) == "number", string.format("entry %d weight must be a number", index))
		assert(isFiniteNumber(entry.weight), string.format("entry %d weight must be finite", index))
		assert(entry.weight >= 0, string.format("entry %d weight cannot be negative", index))

		totalWeight += entry.weight
	end

	if totalWeight == 0 then
		return nil
	end

	local generator = random or Random.new()
	local roll = generator:NextNumber(0, totalWeight)
	local cumulativeWeight = 0

	for _, entry in ipairs(entries) do
		cumulativeWeight += entry.weight
		if roll < cumulativeWeight then
			return entry.value
		end
	end

	-- Protect against floating-point edge cases at the upper boundary.
	for index = #entries, 1, -1 do
		if entries[index].weight > 0 then
			return entries[index].value
		end
	end

	return nil
end

return WeightedChoice
