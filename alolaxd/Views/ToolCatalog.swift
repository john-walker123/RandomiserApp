//
//  ToolCatalog.swift
//  Randomiser
//
//  Every tool in the app and the folder it belongs to.
//

import SwiftUI

enum ToolCategory: String, CaseIterable, Identifiable, Hashable {
    case chance = "Chance"
    case generators = "Generators"
    case utilities = "Utilities"

    var id: Self { self }
    var title: String { rawValue }
    var tools: [Tool] { Tool.allCases.filter { $0.category == self } }

    var subtitle: String {
        switch self {
        case .chance: "Leave it to luck"
        case .generators: "Make something new"
        case .utilities: "Everyday helpers"
        }
    }
}

enum Tool: String, CaseIterable, Identifiable, Hashable {
    // Chance
    case dice, coin, wheel, cards, yesNo, lottery, rockPaperScissors, coinStreak
    // Generators
    case number, password, teams, colour, name, uuid, lorem, qrCode, gradient
    // Utilities
    case currency, units, tip, timer, counter

    var id: Self { self }

    var category: ToolCategory {
        switch self {
        case .dice, .coin, .wheel, .cards, .yesNo, .lottery, .rockPaperScissors, .coinStreak: .chance
        case .number, .password, .teams, .colour, .name, .uuid, .lorem, .qrCode, .gradient: .generators
        case .currency, .units, .tip, .timer, .counter: .utilities
        }
    }

    var title: String {
        switch self {
        case .dice: "Dice Roller"
        case .coin: "Coin Flip"
        case .wheel: "Spin the Wheel"
        case .cards: "Card Draw"
        case .yesNo: "Yes or No"
        case .lottery: "Lottery Draw"
        case .rockPaperScissors: "Rock Paper Scissors"
        case .coinStreak: "Coin Toss Streak"
        case .number: "Random Number"
        case .password: "Password Generator"
        case .teams: "Team Generator"
        case .colour: "Random Colour"
        case .name: "Random Name"
        case .uuid: "UUID Generator"
        case .lorem: "Lorem Ipsum"
        case .qrCode: "QR Code Generator"
        case .gradient: "Gradient Generator"
        case .currency: "Currency Converter"
        case .units: "Unit Converter"
        case .tip: "Tip Calculator"
        case .timer: "Stopwatch & Timer"
        case .counter: "Counter"
        }
    }

    var subtitle: String {
        switch self {
        case .dice: "Roll a six-sided die"
        case .coin: "Heads or tails"
        case .wheel: "Let the wheel choose"
        case .cards: "Draw from a deck"
        case .yesNo: "Get a quick answer"
        case .lottery: "Pick lucky numbers"
        case .rockPaperScissors: "Play against the app"
        case .coinStreak: "Flip lots of coins"
        case .number: "Any range you like"
        case .password: "Memorable passwords"
        case .teams: "Split up a group"
        case .colour: "Discover a colour"
        case .name: "Made-up people"
        case .uuid: "Generate and copy"
        case .lorem: "Placeholder text"
        case .qrCode: "From text or a link"
        case .gradient: "Blend two colours"
        case .currency: "Live exchange rates"
        case .units: "Length, weight, more"
        case .tip: "Split the bill"
        case .timer: "Count up or down"
        case .counter: "Tally anything"
        }
    }

    var symbol: String {
        switch self {
        case .dice: "dice.fill"
        case .coin: "circle.lefthalf.filled"
        case .wheel: "chart.pie.fill"
        case .cards: "suit.spade.fill"
        case .yesNo: "questionmark.bubble.fill"
        case .lottery: "ticket.fill"
        case .rockPaperScissors: "scissors"
        case .coinStreak: "circle.grid.3x3.fill"
        case .number: "number"
        case .password: "key.fill"
        case .teams: "person.3.fill"
        case .colour: "paintpalette.fill"
        case .name: "person.text.rectangle.fill"
        case .uuid: "barcode"
        case .lorem: "text.alignleft"
        case .qrCode: "qrcode"
        case .gradient: "square.lefthalf.filled"
        case .currency: "arrow.left.arrow.right"
        case .units: "ruler.fill"
        case .tip: "percent"
        case .timer: "timer"
        case .counter: "plus.forwardslash.minus"
        }
    }

    var tint: Color {
        switch self {
        case .dice, .name: .blue
        case .coin, .tip: .green
        case .wheel, .gradient: .pink
        case .cards, .uuid: .indigo
        case .yesNo: .mint
        case .lottery, .timer: .orange
        case .rockPaperScissors, .number: .purple
        case .coinStreak, .teams: .teal
        case .password: .orange
        case .colour: .brown
        case .lorem, .counter: .gray
        case .qrCode: .green
        case .currency: .red
        case .units: .blue
        }
    }

    @ViewBuilder var destination: some View {
        switch self {
        case .dice: DiceRollerView()
        case .coin: CoinFlipView()
        case .wheel: WheelSpinnerView()
        case .cards: CardDrawView()
        case .yesNo: DecisionMakerView()
        case .lottery: LotteryDrawView()
        case .rockPaperScissors: RockPaperScissorsView()
        case .coinStreak: CoinStreakView()
        case .number: RandomNumberView()
        case .password: PasswordGeneratorView()
        case .teams: TeamGeneratorView()
        case .colour: ColourGeneratorView()
        case .name: RandomNameView()
        case .uuid: UUIDGeneratorView()
        case .lorem: LoremIpsumView()
        case .qrCode: QRCodeView()
        case .gradient: GradientGeneratorView()
        case .currency: CurrencyConverterView()
        case .units: UnitConverterView()
        case .tip: TipCalculatorView()
        case .timer: StopwatchTimerView()
        case .counter: CounterView()
        }
    }
}
