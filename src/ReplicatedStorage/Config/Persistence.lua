return {
	StoreName = "BoxPlayerData_v1",
	-- Apagar antes de publicar. Solo en Studio, dentro del lugar de pruebas.
	OwnerTestEnabled = false,
	OwnerTestCoins = 1000000,
	SchemaVersion = 1,
	AutosaveSeconds = 60,
	SessionLeaseSeconds = 180,
	Attempts = 3,
	RetrySeconds = 2,
	LockRetrySeconds = 2,
	LockWaitSeconds = 30,
	LoadGiveUpExtraSeconds = 20, -- tope total de carga: LockWaitSeconds + esto; luego «Error» (se juega sin guardar)
	CloseWaitSeconds = 25,
	PollSeconds = 0.1,
}
