import SwiftUI

struct Card: Identifiable {
    let id = UUID()
    let suit: String
    let value: String

    var points: Int {
        switch value {
        case "J", "Q", "K":
            return 10
        case "A":
            return 11
        default:
            return Int(value) ?? 0
        }
    }

    var label: String {
        return "\(value)\(suit)"
    }
}

struct CardView: View {
    let card: Card

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white)
                .frame(width: 60, height: 90)
                .shadow(radius: 4)

            Text(card.label)
                .font(.title3.bold())
                .foregroundColor(.black)
        }
    }
}

struct CardBackView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.red)
                .frame(width: 60, height: 90)
                .shadow(radius: 4)

            Text("🂠")
                .font(.title)
                .foregroundColor(.white)
        }
    }
}

struct ActionButton: View {
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(color)
                .foregroundColor(.white)
                .font(.headline)
                .cornerRadius(10)
        }
    }
}

struct Deck {
    private(set) var cards: [Card] = []

    init() {
        let suits = ["♠", "♥", "♦", "♣"]
        let values = ["2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K", "A"]
        cards = suits.flatMap { suit in values.map { value in Card(suit: suit, value: value) } }
        cards.shuffle()
    }

    mutating func draw() -> Card? {
        return cards.popLast()
    }
}

enum GameState {
    case playerTurn
    case computerTurn
    case gameOver
}

struct ContentView: View {
    @State private var deck = Deck()
    @State private var playerCards: [Card] = []
    @State private var computerCards: [Card] = []
    @State private var gameState: GameState = .playerTurn
    @State private var resultMessage = ""
    @State private var budget: Int = 200
    @State private var currentBet: Int = 0
    @State private var customBetInput: String = ""

    var body: some View {
        ZStack {
            LinearGradient(colors: [.green.opacity(0.6), .black], startPoint: .top, endPoint: .bottom)
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 25) {
                Text("🃏 Blackjack 21")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)

                VStack(spacing: 10) {
                    Text("Your Cards")
                        .foregroundColor(.white)
                        .font(.title2.bold())

                    HStack {
                        ForEach(playerCards) { card in
                            CardView(card: card)
                        }
                    }

                    Text("Score: \(calculateScore(for: playerCards))")
                        .foregroundColor(.white)
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(15)

                VStack(spacing: 10) {
                    Text("Computer")
                        .foregroundColor(.white)
                        .font(.title2.bold())

                    HStack {
                        ForEach(computerCards.indices, id: \.self) { index in
                            if gameState == .gameOver || index != 0 {
                                CardView(card: computerCards[index])
                            } else {
                                CardBackView()
                            }
                        }
                    }

                    if gameState == .gameOver {
                        Text("Score: \(calculateScore(for: computerCards))")
                            .foregroundColor(.white)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(15)

                if !resultMessage.isEmpty {
                    Text(resultMessage)
                        .font(.title2.bold())
                        .foregroundColor(.yellow)
                }

                Spacer()

                if currentBet > 0 {
                    if gameState == .playerTurn {
                        HStack(spacing: 20) {
                            ActionButton(title: "Take a card", color: .green) {
                                drawCardForPlayer()
                            }

                            ActionButton(title: "Pass", color: .orange) {
                                gameState = .computerTurn
                                computerTurn()
                            }
                        }
                    } else if gameState == .gameOver {
                        ActionButton(title: "Play again", color: .blue) {
                            resetGame()
                        }
                    }
                }

                VStack(spacing: 10) {
                    Text("Budget: \(budget)")
                        .font(.headline)
                        .foregroundColor(.white)

                    if currentBet == 0 && budget > 0 {
                        Text("Choose your bet:")
                            .foregroundColor(.white)

                        HStack(spacing: 10) {
                            ForEach([10, 20, 50, 100], id: \.self) { bet in
                                Button("\(bet)") {
                                    placeBet(amount: bet)
                                }
                                .disabled(bet > budget)
                                .padding()
                                .background(bet <= budget ? Color.gray : Color.gray.opacity(0.3))
                                .foregroundColor(.white)
                                .cornerRadius(8)
                            }

                            Button("All In") {
                                placeBet(amount: budget)
                            }
                            .padding()
                            .background(Color.red)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }

                        HStack {
                            TextField("Custom", text: $customBetInput)
                                .keyboardType(.numberPad)
                                .frame(width: 80)
                                .textFieldStyle(RoundedBorderTextFieldStyle())

                            Button("Bet") {
                                if let bet = Int(customBetInput), bet > 0 && bet <= budget {
                                    placeBet(amount: bet)
                                }
                            }
                            .padding(.horizontal)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                    } else if budget == 0 {
                        Text("You're out of money!")
                            .foregroundColor(.red)
                            .font(.title2.bold())
                    } else {
                        Text("Current bet: \(currentBet)")
                            .foregroundColor(.white)
                    }
                }

                Spacer()
            }
            .padding()
            .onAppear {
                resetGameStateOnly()
            }
        }
    }

    func resetGameStateOnly() {
        playerCards = []
        computerCards = []
        deck = Deck()
        gameState = .playerTurn
        resultMessage = ""
        currentBet = 0
        customBetInput = ""
    }

    func startGame() {
        playerCards = []
        computerCards = []
        deck = Deck()
        gameState = .playerTurn
        resultMessage = ""

        if let card1 = deck.draw(), let card2 = deck.draw() {
            playerCards.append(contentsOf: [card1, card2])
        }

        if let card1 = deck.draw(), let card2 = deck.draw() {
            computerCards.append(contentsOf: [card1, card2])
        }

        if calculateScore(for: playerCards) == 21 {
            resultMessage = "You have 21! You win!"
            gameState = .gameOver
            budget += currentBet * 2
        }
    }

    func drawCardForPlayer() {
        guard let card = deck.draw() else { return }
        playerCards.append(card)

        let score = calculateScore(for: playerCards)
        if score > 21 {
            resultMessage = "Card busting! You lose!"
            gameState = .gameOver
        } else if score == 21 {
            gameState = .computerTurn
            computerTurn()
        }
    }

    func computerTurn() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            var score = calculateScore(for: self.computerCards)
            while score < 17 {
                if let card = self.deck.draw() {
                    self.computerCards.append(card)
                    score = calculateScore(for: self.computerCards)
                } else {
                    break
                }
            }

            gameState = .gameOver
            checkWinner()
        }
    }

    func calculateScore(for cards: [Card]) -> Int {
        var total = cards.reduce(0) { $0 + $1.points }
        var aceCount = cards.filter { $0.value == "A" }.count

        while total > 21 && aceCount > 0 {
            total -= 10
            aceCount -= 1
        }

        return total
    }

    func checkWinner() {
        let playerScore = calculateScore(for: playerCards)
        let computerScore = calculateScore(for: computerCards)

        if playerScore > 21 {
            resultMessage = "Card busting! You lose!"
        } else if computerScore > 21 {
            resultMessage = "Computer busts. You win!"
            budget += currentBet * 2
        } else if playerScore > computerScore {
            resultMessage = "You win!"
            budget += currentBet * 2
        } else if playerScore < computerScore {
            resultMessage = "You lose!"
        } else {
            resultMessage = "Draw!"
            budget += currentBet
        }

        if budget <= 0 {
            resultMessage += "\nYou're out of money!"
        }
    }

    func placeBet(amount: Int) {
        currentBet = amount
        budget -= amount
        startGame()
    }

    func resetGame() {
        resetGameStateOnly()
    }
}
