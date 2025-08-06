//
//  ChipManager.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 29/07/25.
//
@MainActor 
struct ChipManager {
    private var vm: GameRoomViewModel
    
    init(viewModel: GameRoomViewModel) {
        self.vm = viewModel
    }
    func initializeChips(currency: String) {
        let savedKey = "\(currency)_selectedChipValues"
        let existing = UserDefaults.standard.array(forKey: savedKey) as? [Int] ?? []
        
        let newValues = self.vm.arrayChips.compactMap { Int(exactly: $0) }
        
        if Set(existing) != Set(newValues), !newValues.isEmpty {
            UserDefaults.standard.set(newValues, forKey: savedKey)
        } else {
            print("🟰 Chip list unchanged — skipping overwrite")
        }
        
        // Always call loadChips to refresh local state
        self.loadChips(currency: currency)
    }
    func loadChips(currency: String = "USD") {
        let allChips = CasinoChips.shared.fetchAllChips(currency: currency)
        self.vm.chips = allChips.sorted(by: { $0.value < $1.value })
        
        let selectedKey = "\(currency)_selectedChipValues"
        let indexKey = "\(currency)_coinSelectedIndex"
        
        // Load chip values from UserDefaults
        let savedValues = UserDefaults.standard.array(forKey: selectedKey) as? [Int] ?? []
        
        if !savedValues.isEmpty {
            // Filter the chips based on saved values
            let savedChips = allChips.filter { savedValues.contains($0.value) }.sorted(by: { $0.value < $1.value })
            self.vm.selectedChips = savedChips
            
            // Read and validate the saved selected index
            let savedIndex = UserDefaults.standard.integer(forKey: indexKey)
            let savedValue = savedValues[safe: savedIndex]
            
            if let savedValue = savedValue,
               let validIndex = savedChips.firstIndex(where: { $0.value == savedValue }) {
                self.vm.selectedChipIndex = validIndex
            } else if savedChips.indices.contains(savedIndex) {
                self.vm.selectedChipIndex = savedIndex
            } else {
                self.vm.selectedChipIndex = min(2, savedChips.count - 1)
            }
            
        } else {
            // No saved chip values — fallback to default config
            let defaultValues = ChipsUtils.getChips(currency: currency)
                .split(separator: ",")
                .compactMap { Int($0) }
            
            let defaultChips = allChips.filter { defaultValues.contains($0.value) }
            let uniqueSorted = Array(Set(defaultChips)).sorted(by: { $0.value < $1.value })
            
            self.vm.selectedChips = Array(uniqueSorted.prefix(10))
            self.vm.selectedChipIndex = min(2, self.vm.selectedChips.count - 1)
        }
        
        self.vm.selectedChip = self.vm.selectedChips[safe: self.vm.selectedChipIndex]
    }
    func saveChips(currency: String, chips: [CasinoChip], selectedIndex: Int) {
        let uniqueChips = Array(Set(chips)).sorted(by: { $0.value < $1.value })
        self.vm.selectedChips = uniqueChips
        
        let chipValues = uniqueChips.map { $0.value }
        UserDefaults.standard.set(chipValues, forKey: "\(currency)_selectedChipValues")
        
        let selectedValue = self.vm.selectedChip?.value
        
        let finalIndex: Int
        if let value = selectedValue,
           let indexInNewList = uniqueChips.firstIndex(where: { $0.value == value }) {
            finalIndex = indexInNewList
        } else if uniqueChips.indices.contains(selectedIndex) {
            finalIndex = selectedIndex
        } else {
            finalIndex = 0
        }
        
        UserDefaults.standard.set(finalIndex, forKey: "\(currency)_coinSelectedIndex")
        self.vm.selectedChipIndex = finalIndex
    }
    
    func sortSelectedChips(_ chips: [CasinoChip]) {
        self.vm.selectedChips = chips.sorted(by: { $0.value < $1.value })
    }
    
    func getChipsForBetRecord(for amount: Int) -> [CasinoChip] {
        var result: [CasinoChip] = []
        var remaining = amount
        
        // Sort selected chips from highest to lowest value
        let sortedChips = self.vm.selectedChips.sorted(by: { $0.value > $1.value })
        
        for chip in sortedChips {
            while remaining >= chip.value {
                result.append(chip)
                remaining -= chip.value
            }
        }
        
        return result
    }
    
     func getSelfBets(
        from records: [PBTableBetRecord],
        into confirmedBets: inout [String: [CasinoChip]],
        and lastConfirmedBets: inout [String: [CasinoChip]], playtype: Int, gameId: Int
    ) {
        var codeToAreaMap: [String: String] = [:]
        
        if gameId == 101 {
            codeToAreaMap =  [
                "1": "PLAYER",
                "4": "BANKER",
                "5": "P PAIR",
                "7": "TIE",
                "8": "B PAIR",
                "a": "LUCKY 6",
                "i": "SMALL TIGER",
                "h": "BIG TIGER",
                "g": "CONTRAST",
                "d": "BEAR 8",
                "c": "DRAGON 7"
            ]
        } else {
            codeToAreaMap =  [
                "1": "TIGER",
                "4": "DRAGON",
                "5": "PAIR",
                "7": playtype == 1 ? "SUITED PAIR" : "TIE"
            ]
        }

        guard let selfRecord = records.first(where: { $0.self_p }) else { return }

        var newConfirmedBets: [String: [CasinoChip]] = [:]

        for (code, amount) in selfRecord.betDetails {
            guard let areaName = codeToAreaMap[code] else { continue }

            let chipValue = Int(amount)
            let chips = self.vm.getChipsForBetRecord(for: chipValue)
            newConfirmedBets[areaName] = chips
        }

        confirmedBets = newConfirmedBets
        lastConfirmedBets = newConfirmedBets
    }

}
