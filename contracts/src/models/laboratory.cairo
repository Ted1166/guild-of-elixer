use starknet::ContractAddress;

/// Player's laboratory - can be upgraded for better brewing
#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct Laboratory {
    #[key]
    pub owner: ContractAddress,
    pub lab_level: u8,
    pub equipment_quality: u8,        // 1-100
    pub safety_rating: u8,            // 1-100, reduces explosion chance
    pub max_brewing_slots: u8,
    pub current_brewing_count: u8,
    pub total_upgrades: u16,
    pub has_advanced_tools: bool,
    pub has_safety_equipment: bool,
    pub has_rare_equipment: bool,
}

#[generate_trait]
pub impl LaboratoryImpl of LaboratoryTrait {
    #[inline(always)]
    fn new(owner: ContractAddress) -> Laboratory {
        Laboratory {
            owner,
            lab_level: 1,
            equipment_quality: 30,
            safety_rating: 50,
            max_brewing_slots: 1,
            current_brewing_count: 0,
            total_upgrades: 0,
            has_advanced_tools: false,
            has_safety_equipment: false,
            has_rare_equipment: false,
        }
    }

    #[inline(always)]
    fn can_brew(self: Laboratory) -> bool {
        self.current_brewing_count < self.max_brewing_slots
    }

    #[inline(always)]
    fn start_brewing(ref self: Laboratory) -> bool {
        if self.can_brew() {
            self.current_brewing_count += 1;
            true
        } else {
            false
        }
    }

    #[inline(always)]
    fn finish_brewing(ref self: Laboratory) {
        if self.current_brewing_count > 0 {
            self.current_brewing_count -= 1;
        }
    }

    #[inline(always)]
    fn get_upgrade_cost(self: Laboratory) -> u64 {
        // Cost increases exponentially
        let base_cost = 100_u64;
        let level_mult: u64 = self.lab_level.into();
        base_cost * level_mult * level_mult
    }

    #[inline(always)]
    fn can_upgrade(self: Laboratory) -> bool {
        self.lab_level < 10
    }

    #[inline(always)]
    fn upgrade_level(ref self: Laboratory) {
        if self.lab_level < 10 {
            self.lab_level += 1;
            self.total_upgrades += 1;
            
            // Increase slots every 2 levels
            if self.lab_level % 2 == 0 && self.max_brewing_slots < 4 {
                self.max_brewing_slots += 1;
            }
            
            // Improve equipment quality
            if self.equipment_quality < 100 {
                self.equipment_quality += 10;
                if self.equipment_quality > 100 {
                    self.equipment_quality = 100;
                }
            }
        }
    }

    #[inline(always)]
    fn get_success_bonus(self: Laboratory) -> u8 {
        // Equipment quality provides brewing bonus
        self.equipment_quality / 10
    }

    #[inline(always)]
    fn get_quality_bonus(self: Laboratory) -> u8 {
        // Lab level affects potion quality
        self.lab_level * 2
    }

    #[inline(always)]
    fn get_explosion_protection(self: Laboratory) -> u8 {
        let mut protection = self.safety_rating;
        
        if self.has_safety_equipment {
            protection += 20;
        }
        
        if protection > 100 {
            100
        } else {
            protection
        }
    }

    #[inline(always)]
    fn install_advanced_tools(ref self: Laboratory) {
        self.has_advanced_tools = true;
        self.equipment_quality += 15;
        if self.equipment_quality > 100 {
            self.equipment_quality = 100;
        }
    }

    #[inline(always)]
    fn install_safety_equipment(ref self: Laboratory) {
        self.has_safety_equipment = true;
        self.safety_rating += 25;
        if self.safety_rating > 100 {
            self.safety_rating = 100;
        }
    }

    #[inline(always)]
    fn install_rare_equipment(ref self: Laboratory) {
        self.has_rare_equipment = true;
        self.equipment_quality += 20;
        if self.equipment_quality > 100 {
            self.equipment_quality = 100;
        }
    }
}

/// Active brewing process tracking
#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct BrewingProcess {
    #[key]
    pub process_id: u64,
    pub player_id: ContractAddress,
    pub recipe_id: u32,
    pub started_at: u64,
    pub completion_time: u64,
    pub status: BrewingStatus,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum BrewingStatus {
    #[default]
    InProgress,
    Completed,
    Failed,
    Exploded,
}

#[generate_trait]
pub impl BrewingProcessImpl of BrewingProcessTrait {
    #[inline(always)]
    fn new(
        process_id: u64,
        player_id: ContractAddress,
        recipe_id: u32,
        started_at: u64,
        brewing_time: u32,
    ) -> BrewingProcess {
        BrewingProcess {
            process_id,
            player_id,
            recipe_id,
            started_at,
            completion_time: started_at + brewing_time.into(),
            status: BrewingStatus::InProgress,
        }
    }

    #[inline(always)]
    fn is_complete(self: BrewingProcess, current_time: u64) -> bool {
        current_time >= self.completion_time
    }

    #[inline(always)]
    fn is_in_progress(self: BrewingProcess) -> bool {
        self.status == BrewingStatus::InProgress
    }

    #[inline(always)]
    fn mark_completed(ref self: BrewingProcess) {
        self.status = BrewingStatus::Completed;
    }

    #[inline(always)]
    fn mark_failed(ref self: BrewingProcess) {
        self.status = BrewingStatus::Failed;
    }

    #[inline(always)]
    fn mark_exploded(ref self: BrewingProcess) {
        self.status = BrewingStatus::Exploded;
    }

    #[inline(always)]
    fn time_remaining(self: BrewingProcess, current_time: u64) -> u64 {
        if current_time >= self.completion_time {
            0
        } else {
            self.completion_time - current_time
        }
    }
}

/// Laboratory equipment upgrades
#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct LabEquipment {
    #[key]
    pub equipment_id: u32,
    pub name: felt252,
    pub equipment_type: EquipmentType,
    pub cost: u64,
    pub quality_bonus: u8,
    pub safety_bonus: u8,
    pub success_bonus: u8,
    pub required_lab_level: u8,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum EquipmentType {
    #[default]
    Cauldron,
    Distiller,
    Grinder,
    Burner,
    SafetyGear,
    MagicEnhancer,
}

#[generate_trait]
pub impl LabEquipmentImpl of LabEquipmentTrait {
    #[inline(always)]
    fn new(
        equipment_id: u32,
        name: felt252,
        equipment_type: EquipmentType,
        cost: u64,
        required_lab_level: u8,
    ) -> LabEquipment {
        let (quality_bonus, safety_bonus, success_bonus) = match equipment_type {
            EquipmentType::Cauldron => (15, 5, 10),
            EquipmentType::Distiller => (20, 0, 5),
            EquipmentType::Grinder => (10, 0, 15),
            EquipmentType::Burner => (5, 10, 5),
            EquipmentType::SafetyGear => (0, 30, 0),
            EquipmentType::MagicEnhancer => (25, 0, 20),
        };

        LabEquipment {
            equipment_id,
            name,
            equipment_type,
            cost,
            quality_bonus,
            safety_bonus,
            success_bonus,
            required_lab_level,
        }
    }

    #[inline(always)]
    fn can_install(self: LabEquipment, lab_level: u8) -> bool {
        lab_level >= self.required_lab_level
    }
}