-- @ScriptType: ModuleScript
return {
	BasicTower = {
		[1] = {
			Cost = 125,
			DamageIncrease = 5,
			RangeIncrease = 0,
		},
		[2] = {
			Cost = 250,
			DamageIncrease = 0,
			RangeIncrease = 5,
		},
		[3] = {
			Cost = 300,
			DamageIncrease = 3,
			RangeIncrease = 2,
			FireRateIncrease = 0.1,
		},
		[4] = {
			Cost = 1000,
			DamageIncrease = 10,
			RangeIncrease = 5,
			FireRateIncrease = 0.1,
		},
	},
	
	SniperTower = {
		[1] = {
			Cost = 250,
			DamageIncrease = 10,
			RangeIncrease = 0,
		},
		[2] = {
			Cost = 500,
			DamageIncrease = 5,
			RangeIncrease = 5,
		},
		[3] = {
			Cost = 1000,
			DamageIncrease = 20,
			RangeIncrease = 0,
		},
		[4] = {
			Cost = 2000,
			DamageIncrease = 50,
			RangeIncrease = 5,
		},
	},
	
	InfantryTower = {
		[1] = {
			Cost = 300,
			DamageIncrease = 0,
			RangeIncrease = 2,
			FireRateIncrease = 0.05,
		},
		[2] = {
			Cost = 750,
			DamageIncrease = 3,
			RangeIncrease = 2,
			FireRateIncrease = 0,
		},
		[3] = {
			Cost = 1250,
			DamageIncrease = 4,
			RangeIncrease = 2,
			FireRateIncrease = 0.1,
		},
		[4] = {
			Cost = 2000,
			DamageIncrease = 12,
			RangeIncrease = 2,
			FireRateIncrease = -0.35,
		},
	},
}
