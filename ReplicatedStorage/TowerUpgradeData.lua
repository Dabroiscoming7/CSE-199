-- @ScriptType: ModuleScript
return {
	BasicTower = {
		[1] = {
			Cost = 120,
			DamageIncrease = 2,
			RangeIncrease = 0,
		},
		[2] = {
			Cost = 250,
			DamageIncrease = 2,
			RangeIncrease = 2,
		},
		[3] = {
			Cost = 300,
			DamageIncrease = 0,
			RangeIncrease = 2,
			FireRateIncrease = 0.1,
		},
		[4] = {
			Cost = 1000,
			DamageIncrease = 12,
			RangeIncrease = 0,
			FireRateIncrease = 0,
		},
	},
	
	SniperTower = {
		[1] = {
			Cost = 250,
			DamageIncrease = 5,
			RangeIncrease = 0,
		},
		[2] = {
			Cost = 500,
			DamageIncrease = 0,
			RangeIncrease = 15,
		},
		[3] = {
			Cost = 1000,
			DamageIncrease = 10,
			RangeIncrease = 0,
		},
		[4] = {
			Cost = 2000,
			DamageIncrease = 15,
			RangeIncrease = 10,
		},
	},
	
	InfantryTower = {
		[1] = {
			Cost = 300,
			DamageIncrease = 0,
			RangeIncrease = 4,
			FireRateIncrease = 0.1,
		},
		[2] = {
			Cost = 750,
			DamageIncrease = 2,
			RangeIncrease = 2,
			FireRateIncrease = 0,
		},
		[3] = {
			Cost = 1250,
			DamageIncrease = 2,
			RangeIncrease = 6,
			FireRateIncrease = 0.1,
		},
		[4] = {
			Cost = 2000,
			DamageIncrease = 10,
			RangeIncrease = 10,
			FireRateIncrease = -0.5,
		},
	},
}
