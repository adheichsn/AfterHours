--!strict
-- Token bucket, one bucket per key; only server-controlled keys are accepted by callers.
type Bucket = { tokens: number, updated: number }
export type Limiter = {
	Allow: (self: Limiter, key: number) -> boolean,
	Remove: (self: Limiter, key: number) -> (),
	Clear: (self: Limiter) -> (),
}
local RateLimiter = {}

function RateLimiter.new(capacity: number, refillPerSecond: number, clock: (() -> number)?): Limiter
	assert(capacity >= 1 and capacity < math.huge and refillPerSecond > 0 and refillPerSecond < math.huge, "Invalid rate policy")
	local now = clock or os.clock
	local buckets: { [number]: Bucket } = {}
	return {
		Allow = function(_self, key)
			local t = now()
			local bucket = buckets[key]
			if not bucket then
				bucket = { tokens = capacity, updated = t }
				buckets[key] = bucket
			else
				bucket.tokens = math.min(capacity, bucket.tokens + math.max(0, t - bucket.updated) * refillPerSecond)
				bucket.updated = math.max(t, bucket.updated)
			end
			if bucket.tokens < 1 then return false end
			bucket.tokens -= 1
			return true
		end,
		Remove = function(_self, key) buckets[key] = nil end,
		Clear = function(_self) table.clear(buckets) end,
	}
end

return table.freeze(RateLimiter)
