--!strict
-- Names are public, not secrets. Never trust client-side validation.
return table.freeze({
	Version = 1,
	Folder = "AfterhoursRuntime",
	Request = "CorePing",
	Response = "CorePong",
	ReadyTimeout = 15,
})
