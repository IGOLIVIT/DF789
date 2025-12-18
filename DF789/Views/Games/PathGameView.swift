//
//  PathGameView.swift
//  DF789
//

import SwiftUI

struct PathGameView: View {
    @ObservedObject var gameManager: GameManager
    let difficulty: Difficulty
    let level: Int
    let onDismiss: () -> Void
    
    @State private var currentNode: Int = 0
    @State private var selectedPath: [Int] = [0]
    @State private var revealedNodes: Set<Int> = [0]
    @State private var pathTree: PathTree = PathTree()
    @State private var showResult = false
    @State private var score: Int = 0
    @State private var gameComplete = false
    @State private var correctChoices = 0
    @State private var showRules = false
    
    // Level progression factor (0.0 to 1.0)
    private var levelFactor: Double {
        Double(level - 1) / max(Double(difficulty.levelsCount - 1), 1)
    }
    
    private var branchCount: Int {
        switch difficulty {
        case .easy: return 2
        case .medium: return level <= 8 ? 2 : 3  // Starts with 2, increases to 3
        case .hard: return 3
        }
    }
    
    private var depth: Int {
        // Depth increases more gradually with more levels
        switch difficulty {
        case .easy: return 3 + Int(levelFactor * 3)      // 3-6 steps
        case .medium: return 4 + Int(levelFactor * 4)    // 4-8 steps
        case .hard: return 5 + Int(levelFactor * 5)      // 5-10 steps
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                AppBackground()
                
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Button {
                            onDismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.softSilver)
                                .frame(width: 44, height: 44)
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 2) {
                            Text("Level \(level)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            Text(difficulty.rawValue)
                                .font(.system(size: 12))
                                .foregroundColor(.softSilver)
                        }
                        
                        Spacer()
                        
                        Button {
                            showRules = true
                        } label: {
                            Image(systemName: "questionmark.circle")
                                .font(.system(size: 22))
                                .foregroundColor(.electricCyan)
                                .frame(width: 44, height: 44)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    
                    // Score display
                    HStack {
                        Text("Correct: \(correctChoices)/\(depth)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.electricCyan)
                        
                        Spacer()
                        
                        Text("Choose the highest value")
                            .font(.system(size: 12))
                            .foregroundColor(.softSilver)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    
                    // Game tree visualization
                    ScrollView([.horizontal, .vertical], showsIndicators: false) {
                        PathTreeView(
                            tree: pathTree,
                            selectedPath: selectedPath,
                            revealedNodes: revealedNodes,
                            currentNode: currentNode,
                            onNodeSelect: selectNode
                        )
                        .frame(
                            width: max(geometry.size.width - 32, CGFloat(depth + 1) * 90),
                            height: max(geometry.size.height * 0.5, CGFloat(pow(Double(branchCount), Double(min(depth, 3)))) * 60)
                        )
                        .padding(.vertical, 20)
                    }
                    .frame(maxHeight: geometry.size.height * 0.55)
                    .background(Color.deepNavyDark.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    
                    Spacer()
                    
                    // Current choices at bottom
                    if !gameComplete && !showResult {
                        VStack(spacing: 16) {
                            Text("Select Next Path")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                            
                            HStack(spacing: 16) {
                                ForEach(getAvailableChoices(), id: \.self) { nodeId in
                                    PathChoiceButton(
                                        node: pathTree.nodes[nodeId],
                                        isRevealed: true
                                    ) {
                                        makeChoice(nodeId: nodeId)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        .padding(.bottom, 30)
                    }
                    
                    if gameComplete && !showResult {
                        PrimaryButton(title: "See Results") {
                            calculateScore()
                        }
                        .padding(.horizontal, 40)
                        .padding(.bottom, 30)
                    }
                }
                
                // Result overlay
                if showResult {
                    ResultOverlay(
                        success: correctChoices == depth,
                        score: score,
                        onRetry: {
                            showResult = false
                            resetGame()
                        },
                        onNext: {
                            onDismiss()
                        }
                    )
                }
                
                // Rules overlay
                if showRules {
                    RulesOverlay(onDismiss: { showRules = false })
                }
            }
        }
        .onAppear {
            generateTree()
        }
    }
    
    private func generateTree() {
        pathTree = PathTree()
        
        // Create root node
        let root = PathNode(id: 0, value: 0, depth: 0, parentId: nil, isCorrectPath: true, children: nil)
        pathTree.nodes[0] = root
        
        var nodeId = 1
        var currentLevelParents: [Int] = [0]
        
        // Generate tree level by level - only from nodes on the correct path
        for d in 1...depth {
            var nextLevelParents: [Int] = []
            
            for parentId in currentLevelParents {
                guard pathTree.nodes[parentId]?.isCorrectPath == true else { continue }
                
                let correctChildIndex = Int.random(in: 0..<branchCount)
                var childrenIds: [Int] = []
                
                // Generate values - correct path gets 7-9, others get 1-6
                for i in 0..<branchCount {
                    let isCorrect = (i == correctChildIndex)
                    let value = isCorrect ? Int.random(in: 7...9) : Int.random(in: 1...6)
                    
                    let node = PathNode(
                        id: nodeId,
                        value: value,
                        depth: d,
                        parentId: parentId,
                        isCorrectPath: isCorrect,
                        children: nil
                    )
                    
                    pathTree.nodes[nodeId] = node
                    childrenIds.append(nodeId)
                    
                    if isCorrect {
                        nextLevelParents.append(nodeId)
                    }
                    
                    nodeId += 1
                }
                
                pathTree.nodes[parentId]?.children = childrenIds
            }
            
            currentLevelParents = nextLevelParents
        }
        
        revealedNodes = [0]
        // Reveal first level choices
        if let rootChildren = pathTree.nodes[0]?.children {
            for childId in rootChildren {
                revealedNodes.insert(childId)
            }
        }
        currentNode = 0
        selectedPath = [0]
        correctChoices = 0
        gameComplete = false
    }
    
    private func getAvailableChoices() -> [Int] {
        guard let current = pathTree.nodes[currentNode],
              let children = current.children else {
            return []
        }
        return children
    }
    
    private func selectNode(nodeId: Int) {
        guard !gameComplete else { return }
        
        // Only allow selecting children of current node
        guard let current = pathTree.nodes[currentNode],
              let children = current.children,
              children.contains(nodeId) else { return }
        
        makeChoice(nodeId: nodeId)
    }
    
    private func makeChoice(nodeId: Int) {
        guard let node = pathTree.nodes[nodeId],
              !gameComplete else { return }
        
        withAnimation(.easeOut(duration: 0.3)) {
            revealedNodes.insert(nodeId)
            selectedPath.append(nodeId)
            currentNode = nodeId
            
            // Reveal next level choices
            if let children = node.children {
                for childId in children {
                    revealedNodes.insert(childId)
                }
            }
        }
        
        // Check if correct choice (picked the highest value among siblings)
        if node.isCorrectPath {
            correctChoices += 1
        }
        
        // Check if game complete
        if node.children == nil || node.children?.isEmpty == true {
            gameComplete = true
        }
    }
    
    private func calculateScore() {
        let success = correctChoices == depth
        
        if success {
            let accuracyBonus = correctChoices * 20
            let difficultyBonus = Int(difficulty.multiplier * 50)
            let depthBonus = depth * 10
            score = 100 + accuracyBonus + difficultyBonus + depthBonus
            
            gameManager.completeLevel(
                gameType: .pathSelection,
                difficulty: difficulty,
                level: level,
                score: score
            )
        } else {
            score = correctChoices * 15
        }
        
        showResult = true
    }
    
    private func resetGame() {
        generateTree()
    }
}

// MARK: - Rules Overlay

struct RulesOverlay: View {
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
            
            VStack(spacing: 20) {
                Text("How to Play")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                VStack(alignment: .leading, spacing: 16) {
                    RuleRow(number: 1, text: "Navigate through the branching tree from start to end")
                    RuleRow(number: 2, text: "At each step, choose the path with the HIGHEST value")
                    RuleRow(number: 3, text: "Your path is highlighted in cyan")
                    RuleRow(number: 4, text: "Select all maximum values to win")
                }
                .padding(.horizontal, 20)
                
                Spacer().frame(height: 10)
                
                Text("Tip: The correct path always has values 7-9!")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.electricCyan)
                    .multilineTextAlignment(.center)
                
                PrimaryButton(title: "Got it!") {
                    onDismiss()
                }
                .padding(.horizontal, 40)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.deepNavy)
            )
            .padding(.horizontal, 24)
        }
    }
}

struct RuleRow: View {
    let number: Int
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.electricCyan)
                    .frame(width: 28, height: 28)
                
                Text("\(number)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.deepNavy)
            }
            
            Text(text)
                .font(.system(size: 15))
                .foregroundColor(.softSilver)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Path Tree Model

struct PathTree {
    var nodes: [Int: PathNode] = [:]
}

struct PathNode: Identifiable {
    let id: Int
    var value: Int
    let depth: Int
    let parentId: Int?
    var isCorrectPath: Bool
    var children: [Int]?
}

// MARK: - Path Tree View

struct PathTreeView: View {
    let tree: PathTree
    let selectedPath: [Int]
    let revealedNodes: Set<Int>
    let currentNode: Int
    let onNodeSelect: (Int) -> Void
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Draw connections first
                ForEach(Array(tree.nodes.values), id: \.id) { node in
                    if let children = node.children {
                        ForEach(children, id: \.self) { childId in
                            if let childNode = tree.nodes[childId] {
                                PathConnection(
                                    from: getNodePosition(node, in: geometry.size),
                                    to: getNodePosition(childNode, in: geometry.size),
                                    isSelected: selectedPath.contains(node.id) && selectedPath.contains(childId),
                                    isRevealed: revealedNodes.contains(childId)
                                )
                            }
                        }
                    }
                }
                
                // Draw nodes
                ForEach(Array(tree.nodes.values), id: \.id) { node in
                    PathNodeView(
                        node: node,
                        isSelected: selectedPath.contains(node.id),
                        isRevealed: revealedNodes.contains(node.id),
                        isCurrent: currentNode == node.id,
                        isSelectable: isNodeSelectable(node),
                        onTap: { onNodeSelect(node.id) }
                    )
                    .position(getNodePosition(node, in: geometry.size))
                }
            }
        }
    }
    
    private func isNodeSelectable(_ node: PathNode) -> Bool {
        guard let currentNodeData = tree.nodes[currentNode],
              let children = currentNodeData.children else { return false }
        return children.contains(node.id)
    }
    
    private func getNodePosition(_ node: PathNode, in size: CGSize) -> CGPoint {
        let maxDepth = getMaxDepth()
        let xSpacing = size.width / CGFloat(maxDepth + 2)
        let x = xSpacing * CGFloat(node.depth + 1)
        
        let nodesAtDepth = tree.nodes.values.filter { $0.depth == node.depth }.sorted { $0.id < $1.id }
        let nodeIndex = nodesAtDepth.firstIndex { $0.id == node.id } ?? 0
        let totalAtDepth = nodesAtDepth.count
        
        let ySpacing = size.height / CGFloat(totalAtDepth + 1)
        let y = ySpacing * CGFloat(nodeIndex + 1)
        
        return CGPoint(x: x, y: y)
    }
    
    private func getMaxDepth() -> Int {
        tree.nodes.values.map { $0.depth }.max() ?? 0
    }
}

struct PathConnection: View {
    let from: CGPoint
    let to: CGPoint
    let isSelected: Bool
    let isRevealed: Bool
    
    var body: some View {
        Path { path in
            path.move(to: from)
            
            let controlPoint1 = CGPoint(x: (from.x + to.x) / 2, y: from.y)
            let controlPoint2 = CGPoint(x: (from.x + to.x) / 2, y: to.y)
            
            path.addCurve(to: to, control1: controlPoint1, control2: controlPoint2)
        }
        .stroke(
            isSelected ? Color.electricCyan : (isRevealed ? Color.softSilver.opacity(0.5) : Color.softSilver.opacity(0.2)),
            style: StrokeStyle(lineWidth: isSelected ? 3 : 2, lineCap: .round)
        )
    }
}

struct PathNodeView: View {
    let node: PathNode
    let isSelected: Bool
    let isRevealed: Bool
    let isCurrent: Bool
    let isSelectable: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Outer glow for current
                if isCurrent {
                    Circle()
                        .fill(Color.electricCyan.opacity(0.3))
                        .frame(width: 55, height: 55)
                }
                
                // Pulsing ring for selectable nodes
                if isSelectable {
                    Circle()
                        .stroke(Color.electricCyan.opacity(0.6), lineWidth: 2)
                        .frame(width: 52, height: 52)
                }
                
                // Main circle
                Circle()
                    .fill(backgroundColor)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Circle()
                            .stroke(borderColor, lineWidth: 2)
                    )
                
                // Value or icon
                if node.depth == 0 {
                    Image(systemName: "play.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.deepNavy)
                } else if isRevealed {
                    Text("\(node.value)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(textColor)
                } else {
                    Text("?")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.softSilver)
                }
            }
        }
        .disabled(!isSelectable)
    }
    
    private var backgroundColor: Color {
        if node.depth == 0 {
            return .electricCyan
        } else if isSelected {
            return .electricCyan.opacity(0.8)
        } else if isRevealed {
            return .deepNavyDark
        } else {
            return .softSilver.opacity(0.2)
        }
    }
    
    private var borderColor: Color {
        if isSelected || node.depth == 0 {
            return .electricCyan
        } else if isSelectable {
            return .electricCyan.opacity(0.8)
        } else if isRevealed {
            return .softSilver.opacity(0.5)
        } else {
            return .softSilver.opacity(0.3)
        }
    }
    
    private var textColor: Color {
        if isSelected || node.depth == 0 {
            return .deepNavy
        } else {
            return .white
        }
    }
}

struct PathChoiceButton: View {
    let node: PathNode?
    let isRevealed: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color.electricCyan.opacity(0.2))
                        .frame(width: 70, height: 70)
                    
                    Circle()
                        .stroke(Color.electricCyan, lineWidth: 2)
                        .frame(width: 70, height: 70)
                    
                    if isRevealed, let node = node {
                        Text("\(node.value)")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.electricCyan)
                    } else {
                        Text("?")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.softSilver)
                    }
                }
                
                Text("Choose")
                    .font(.system(size: 12))
                    .foregroundColor(.softSilver)
            }
        }
    }
}
