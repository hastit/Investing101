import SwiftUI

struct PortfolioBuildingView: View {
    let block: LessonBlock
    let onComplete: ([String: Double]) -> Void
    let onContinue: () -> Void
    
    @State private var allocations: [String: Double] = [:]
    @State private var isShowingAnalysis = false
    @State private var analysisResult: PortfolioAnalysis?
    
    private var content: BlockContent {
        block.content
    }
    
    private var budget: Double {
        content.budget ?? 10000
    }
    
    private var assets: [PortfolioAsset] {
        content.availableAssets ?? []
    }
    
    private var question: String {
        content.question ?? "Construis ton portefeuille avec \(formatCurrency(budget))"
    }
    
    private var totalAllocated: Double {
        allocations.values.reduce(0, +)
    }
    
    private var remainingBudget: Double {
        budget - totalAllocated
    }
    
    private var isValidAllocation: Bool {
        abs(remainingBudget) < 0.01
    }
    
    var body: some View {
        QuestionCard(question: question) {
            VStack(spacing: Spacing.lg) {
                BudgetOverview(
                    total: budget,
                    allocated: totalAllocated,
                    remaining: remainingBudget
                )
                
                ScrollView {
                    VStack(spacing: Spacing.md) {
                        ForEach(assets) { asset in
                            AssetAllocationRow(
                                asset: asset,
                                allocation: allocations[asset.id] ?? 0,
                                budget: budget,
                                onAllocationChange: { newValue in
                                    updateAllocation(for: asset.id, value: newValue)
                                },
                                isDisabled: isShowingAnalysis
                            )
                        }
                    }
                }
                .frame(maxHeight: 300)
                
                if !allocations.isEmpty && !isShowingAnalysis {
                    PortfolioPieChart(allocations: allocations, assets: assets, budget: budget)
                        .frame(height: 150)
                }
                
                if isShowingAnalysis, let analysis = analysisResult {
                    PortfolioAnalysisCard(analysis: analysis, onContinue: onContinue)
                        .transition(.slideFromBottom)
                } else {
                    VStack(spacing: Spacing.sm) {
                        if !isValidAllocation && totalAllocated > 0 {
                            Text(remainingBudget > 0 ? "Il te reste \(formatCurrency(remainingBudget))" : "Tu dépasses de \(formatCurrency(-remainingBudget))")
                                .font(.trading101Caption())
                                .foregroundColor(remainingBudget > 0 ? Color.trading101.warning : Color.trading101.error)
                        }
                        
                        PrimaryButton(
                            title: "ANALYSER MON PORTEFEUILLE",
                            icon: "📊",
                            action: analyzePortfolio,
                            isEnabled: isValidAllocation
                        )
                    }
                }
            }
        }
    }
    
    private func updateAllocation(for assetId: String, value: Double) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            allocations[assetId] = max(0, min(value, budget))
        }
    }
    
    private func analyzePortfolio() {
        let analysis = generateAnalysis()
        analysisResult = analysis
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isShowingAnalysis = true
        }
        
        onComplete(allocations)
    }
    
    private func generateAnalysis() -> PortfolioAnalysis {
        var strengths: [String] = []
        var weaknesses: [String] = []
        var profile = ""
        var riskLevel: RiskLevel = .moderate
        
        let stockPercentage = getPercentageForTypes(["stock"])
        let etfPercentage = getPercentageForTypes(["etf"])
        let bondPercentage = getPercentageForTypes(["bond"])
        let commodityPercentage = getPercentageForTypes(["commodity"])
        let cashPercentage = getPercentageForTypes(["cash"])
        
        let equityPercentage = stockPercentage + etfPercentage
        let uniqueAssets = allocations.filter { $0.value > 0 }.count
        
        if uniqueAssets == 1 {
            weaknesses.append("Concentration totale sur un seul actif")
            weaknesses.append("Aucune diversification")
            riskLevel = .veryHigh
        } else if uniqueAssets <= 2 {
            weaknesses.append("Diversification très limitée")
            riskLevel = .high
        } else if uniqueAssets >= 4 {
            strengths.append("Bonne diversification entre actifs")
        }
        
        if etfPercentage > 50 {
            strengths.append("Diversification instantanée via ETF")
            strengths.append("Frais généralement faibles")
        }
        
        if stockPercentage > 70 {
            strengths.append("Potentiel de croissance élevé")
            weaknesses.append("Forte volatilité attendue")
            riskLevel = .high
        }
        
        if bondPercentage > 0 {
            strengths.append("Stabilité grâce aux obligations")
        }
        
        if bondPercentage > 30 {
            strengths.append("Protection contre les baisses de marché")
        }
        
        if cashPercentage > 20 {
            weaknesses.append("Le cash perd de la valeur avec l'inflation")
        } else if cashPercentage > 0 {
            strengths.append("Réserve de liquidité disponible")
        }
        
        if commodityPercentage > 0 && commodityPercentage < 20 {
            strengths.append("Protection contre l'inflation avec les matières premières")
        } else if commodityPercentage > 30 {
            weaknesses.append("Les matières premières ne génèrent pas de revenus")
        }
        
        if equityPercentage > 80 {
            profile = "Agressif - Croissance maximale"
            riskLevel = .veryHigh
        } else if equityPercentage > 60 {
            profile = "Croissance - Orienté performance"
            riskLevel = .high
        } else if equityPercentage > 40 {
            profile = "Équilibré - Bon compromis risque/rendement"
            riskLevel = .moderate
        } else if equityPercentage > 20 {
            profile = "Prudent - Priorité à la stabilité"
            riskLevel = .low
        } else {
            profile = "Très conservateur - Faible exposition aux marchés"
            riskLevel = .veryLow
        }
        
        if strengths.isEmpty {
            strengths.append("Tu as fait un choix ! C'est le premier pas.")
        }
        
        if weaknesses.isEmpty {
            weaknesses.append("Aucun point faible majeur détecté")
        }
        
        return PortfolioAnalysis(
            profile: profile,
            riskLevel: riskLevel,
            strengths: strengths,
            weaknesses: weaknesses,
            recommendation: getRecommendation(riskLevel: riskLevel, uniqueAssets: uniqueAssets)
        )
    }
    
    private func getPercentageForTypes(_ types: [String]) -> Double {
        var total: Double = 0
        for (assetId, amount) in allocations {
            if let asset = assets.first(where: { $0.id == assetId }),
               types.contains(asset.type) {
                total += amount
            }
        }
        return (total / budget) * 100
    }
    
    private func getRecommendation(riskLevel: RiskLevel, uniqueAssets: Int) -> String {
        if uniqueAssets == 1 {
            return "Pour réduire le risque, diversifie sur plusieurs actifs. Un ETF peut être un bon point de départ."
        }
        
        switch riskLevel {
        case .veryHigh:
            return "Ce portefeuille est très risqué. Envisage d'ajouter des obligations pour plus de stabilité."
        case .high:
            return "Bon potentiel de croissance, mais prépare-toi à de la volatilité. Reste investi sur le long terme."
        case .moderate:
            return "Excellent équilibre ! Ce type de portefeuille convient à la plupart des investisseurs."
        case .low, .veryLow:
            return "Portefeuille sécurisé, mais le rendement sera probablement limité sur le long terme."
        }
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "EUR"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))€"
    }
}

// MARK: - Supporting Types

struct PortfolioAnalysis {
    let profile: String
    let riskLevel: RiskLevel
    let strengths: [String]
    let weaknesses: [String]
    let recommendation: String
}

enum RiskLevel: String {
    case veryLow = "Très faible"
    case low = "Faible"
    case moderate = "Modéré"
    case high = "Élevé"
    case veryHigh = "Très élevé"
    
    var color: Color {
        switch self {
        case .veryLow: return Color.trading101.success
        case .low: return Color.trading101.primary
        case .moderate: return Color.trading101.secondary
        case .high: return Color.trading101.warning
        case .veryHigh: return Color.trading101.error
        }
    }
}

// MARK: - Budget Overview

struct BudgetOverview: View {
    let total: Double
    let allocated: Double
    let remaining: Double
    
    private var progress: Double {
        min(allocated / total, 1.0)
    }
    
    var body: some View {
        VStack(spacing: Spacing.sm) {
            HStack {
                Text("Budget")
                    .font(.trading101Caption())
                    .foregroundColor(Color.trading101.textMuted)
                Spacer()
                Text(formatCurrency(total))
                    .font(.trading101BodyBold())
                    .foregroundColor(Color.trading101.textPrimary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: CornerRadius.pill)
                        .fill(Color.trading101.cardBackground)
                    
                    RoundedRectangle(cornerRadius: CornerRadius.pill)
                        .fill(remaining >= 0 ? Color.trading101.primary : Color.trading101.error)
                        .frame(width: geometry.size.width * progress)
                }
            }
            .frame(height: 8)
            
            HStack {
                Text("Alloué: \(formatCurrency(allocated))")
                    .font(.trading101Caption())
                    .foregroundColor(Color.trading101.textSecondary)
                Spacer()
                Text("Reste: \(formatCurrency(max(0, remaining)))")
                    .font(.trading101Caption())
                    .foregroundColor(remaining >= 0 ? Color.trading101.success : Color.trading101.error)
            }
        }
        .padding(Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.medium)
                .fill(Color.trading101.cardBackground)
        )
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "EUR"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))€"
    }
}

// MARK: - Asset Allocation Row

struct AssetAllocationRow: View {
    let asset: PortfolioAsset
    let allocation: Double
    let budget: Double
    let onAllocationChange: (Double) -> Void
    let isDisabled: Bool
    
    private var percentage: Double {
        (allocation / budget) * 100
    }
    
    var body: some View {
        VStack(spacing: Spacing.sm) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(asset.name)
                        .font(.trading101BodyBold())
                        .foregroundColor(Color.trading101.textPrimary)
                    Text(asset.type.capitalized)
                        .font(.trading101Caption())
                        .foregroundColor(Color.trading101.textMuted)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatCurrency(allocation))
                        .font(.trading101BodyBold())
                        .foregroundColor(Color.trading101.textPrimary)
                    Text("\(Int(percentage))%")
                        .font(.trading101Caption())
                        .foregroundColor(Color.trading101.secondary)
                }
            }
            
            Slider(
                value: Binding(
                    get: { allocation },
                    set: { onAllocationChange($0) }
                ),
                in: 0...budget,
                step: 100
            )
            .tint(Color.trading101.primary)
            .disabled(isDisabled)
        }
        .padding(Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.medium)
                .fill(allocation > 0 ? Color.trading101.primary.opacity(0.1) : Color.trading101.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.medium)
                .stroke(allocation > 0 ? Color.trading101.primary.opacity(0.3) : Color.trading101.cardBackgroundLight, lineWidth: 1)
        )
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "EUR"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))€"
    }
}

// MARK: - Portfolio Pie Chart

struct PortfolioPieChart: View {
    let allocations: [String: Double]
    let assets: [PortfolioAsset]
    let budget: Double
    
    private var slices: [(asset: PortfolioAsset, percentage: Double, color: Color)] {
        let colors: [Color] = [
            Color.trading101.primary,
            Color.trading101.secondary,
            Color.trading101.accent,
            Color.trading101.xpGold,
            Color.trading101.error,
            Color(hex: "9B59B6"),
            Color(hex: "1ABC9C"),
            Color(hex: "E74C3C")
        ]
        
        var result: [(PortfolioAsset, Double, Color)] = []
        var colorIndex = 0
        
        for (assetId, amount) in allocations where amount > 0 {
            if let asset = assets.first(where: { $0.id == assetId }) {
                let percentage = (amount / budget) * 100
                result.append((asset, percentage, colors[colorIndex % colors.count]))
                colorIndex += 1
            }
        }
        
        return result
    }
    
    var body: some View {
        HStack(spacing: Spacing.lg) {
            ZStack {
                ForEach(Array(slices.enumerated()), id: \.element.asset.id) { index, slice in
                    PieSlice(
                        startAngle: startAngle(for: index),
                        endAngle: endAngle(for: index),
                        color: slice.color
                    )
                }
            }
            .frame(width: 100, height: 100)
            
            VStack(alignment: .leading, spacing: Spacing.xs) {
                ForEach(slices, id: \.asset.id) { slice in
                    HStack(spacing: Spacing.sm) {
                        Circle()
                            .fill(slice.color)
                            .frame(width: 10, height: 10)
                        Text(slice.asset.name)
                            .font(.trading101Caption())
                            .foregroundColor(Color.trading101.textSecondary)
                        Spacer()
                        Text("\(Int(slice.percentage))%")
                            .font(.trading101Caption())
                            .foregroundColor(Color.trading101.textPrimary)
                    }
                }
            }
        }
    }
    
    private func startAngle(for index: Int) -> Angle {
        let precedingPercentages = slices.prefix(index).map { $0.percentage }.reduce(0, +)
        return .degrees(precedingPercentages * 3.6 - 90)
    }
    
    private func endAngle(for index: Int) -> Angle {
        let includingPercentages = slices.prefix(index + 1).map { $0.percentage }.reduce(0, +)
        return .degrees(includingPercentages * 3.6 - 90)
    }
}

struct PieSlice: Shape {
    let startAngle: Angle
    let endAngle: Angle
    let color: Color
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        path.move(to: center)
        path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Portfolio Analysis Card

struct PortfolioAnalysisCard: View {
    let analysis: PortfolioAnalysis
    let onContinue: () -> Void
    
    @State private var isVisible = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            HStack {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("TON PROFIL")
                        .font(.trading101Caption())
                        .foregroundColor(Color.trading101.textMuted)
                    Text(analysis.profile)
                        .font(.trading101Headline())
                        .foregroundColor(Color.trading101.textPrimary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: Spacing.xs) {
                    Text("RISQUE")
                        .font(.trading101Caption())
                        .foregroundColor(Color.trading101.textMuted)
                    Text(analysis.riskLevel.rawValue)
                        .font(.trading101BodyBold())
                        .foregroundColor(analysis.riskLevel.color)
                }
            }
            
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("✅ Points forts")
                    .font(.trading101BodyBold())
                    .foregroundColor(Color.trading101.success)
                
                ForEach(analysis.strengths, id: \.self) { strength in
                    HStack(alignment: .top, spacing: Spacing.sm) {
                        Text("•")
                            .foregroundColor(Color.trading101.success)
                        Text(strength)
                            .font(.trading101Body())
                            .foregroundColor(Color.trading101.textSecondary)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("⚠️ Points d'attention")
                    .font(.trading101BodyBold())
                    .foregroundColor(Color.trading101.warning)
                
                ForEach(analysis.weaknesses, id: \.self) { weakness in
                    HStack(alignment: .top, spacing: Spacing.sm) {
                        Text("•")
                            .foregroundColor(Color.trading101.warning)
                        Text(weakness)
                            .font(.trading101Body())
                            .foregroundColor(Color.trading101.textSecondary)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("💡 Conseil")
                    .font(.trading101BodyBold())
                    .foregroundColor(Color.trading101.secondary)
                Text(analysis.recommendation)
                    .font(.trading101Body())
                    .foregroundColor(Color.trading101.textSecondary)
            }
            
            ContinueButton(action: onContinue, title: "TERMINER")
        }
        .padding(Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .fill(Color.trading101.cardBackground)
        )
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : 30)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                isVisible = true
            }
        }
    }
}

#Preview {
    let block = LessonBlock(
        id: "portfolio_test",
        type: .exercise,
        exerciseType: .portfolioBuilding,
        xp: 50,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "Construis ton premier portefeuille avec 10 000€",
            options: nil,
            correctAnswer: nil,
            explanation: nil,
            items: nil,
            categories: nil,
            correctAnswers: nil,
            pairs: nil,
            blanks: nil,
            correctOrder: nil,
            scenario: nil,
            inputType: nil,
            tolerance: nil,
            unit: nil,
            hint: nil,
            budget: 10000,
            availableAssets: [
                PortfolioAsset(id: "AAPL", name: "Apple", type: "stock", price: nil, description: nil),
                PortfolioAsset(id: "SP500_ETF", name: "ETF S&P 500", type: "etf", price: nil, description: nil),
                PortfolioAsset(id: "BONDS", name: "Obligations", type: "bond", price: nil, description: nil),
                PortfolioAsset(id: "GOLD", name: "Or", type: "commodity", price: nil, description: nil),
                PortfolioAsset(id: "CASH", name: "Cash", type: "cash", price: nil, description: nil)
            ],
            feedbackRules: nil,
            imageUrl: nil,
            imagePlaceholder: nil
        )
    )
    
    return PortfolioBuildingView(
        block: block,
        onComplete: { _ in },
        onContinue: {}
    )
    .background(Color.trading101.background)
}
