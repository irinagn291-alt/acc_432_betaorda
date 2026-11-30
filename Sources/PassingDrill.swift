import Foundation

struct PassingDrill {
    // Five rows per pitch. B is the ball, O a receiver, X a defender and G the finisher.
    static let pitches = [
        ".O..O.OGX.O.OO.X.OO..BOO.",
        "OOO.GOOOO.O..O....BOXO.X.",
        "OXOXO..OGOO...O..OOBOO..O",
        "..OX.O.GOOO...X..XBOO...O",
        ".OX.....G..O.O.O.O...OOBO",
        "O...OOG..OOOOO.OO.OBXO...",
        ".O.O..X.GO..O.O.O.OBO....",
        "..OO.O.OGOOOOO.O..BXOOX.X",
        "O.OXOOO.G....OOOX.XB.OOXO",
        ".XOOXOG.OO.O...OO.XO.BO.O",
        "OGO...O.O...XOO.OBOO.XXOO",
        ".XO.GOXXOOXXOO.OOOBOX.O.O",
        "O.OG.O..O.O...OX..O.OBO..",
        "..OOO.G..OXOO.XOXBO.OO.OX",
        "G.O.O.OXX.O.O.O.OBX..XO.O",
        "XOG.O.O.OO..X.X.BO...O..O",
        ".OO..XOGX.OX.XOO.OOBXO.O.",
        "XO.OO..G...O...X.OOO.OXBO",
        "....OG.X.XOOOOOXB..OOOOOO",
        ".OO.GOX..OX..O.O..OOB.OOO",
        "XO..OG.O...X...OOOOO.O..B",
        "X..O....OG.X..O.O.O..BO.X",
        "..O.OO.XXGO.O.O.OO.OB..OO",
        "..G.O....OXOO..O.XO.BO.O.",
        "OGOX.OXO.X..OOOO.O.OB..O.",
        "GXX.O.OX.XOO..O..OOBXOOOX",
        ".XGOX..O.OOO.O.B..OX.XXOO",
        "G.XOOO.O.X.O.XO.BO.O.O.O.",
        "OX.GOO..OXO...XB....OOXOO",
        ".OXX.O..G.O.OX.OBOOOO.X..",
        "OOG...O.X.OO..OXBX.O.OOOO",
        "XG.O.O.....X.OOO.BO.O..X.",
        ".OOO.O..OG.XXXOOOBO.OXX.O",
        "G...O.OXO..XXOXOOOOB.O.XO",
        ".OOOG....OO..XXO.OXOO.OBO",
        "XXO.GOO.OOOOXOOOX.XO.OOBO",
        ".X.GO.O.X.XOO.OOX.OXOBO.O",
        ".G.OOO.XO.O..O.BXOO.O.O.O",
        "OOO.O..OXGO.OO.OO.B...OO.",
        "O.OX..O.GOOX.XOO.O.O.OBOO",
        "O..G..X..OOOO..O.O.BOXO.O",
        "XXXX..GXO.XO.O.XXOOOO.O.B",
        ".O.O.O.GO...XOOOO.X...OBO",
        "GOOO.OOX.OX.O...OX..O.BOO",
        "...OOOOOOGOO.XXXXOO.OB.OX",
        "XX..G....OOO...BOOOO...OO",
        "OOO.OG.X...XX.O.O..BOX.X.",
        ".XOOX..X.GO.O.OO.X.OO..B.",
        "OG.X.OOO.O..X.OO.OXOO.OOB",
        "OO..G.OXOOXX.OX.O.OOOBO.O",
        "GXO..OOO...OO.OXOO.OOO.BO",
        ".OOOG.OXO.OO.OXBXO.OOXOO.",
        "OO.GO..OXO.O....OOOX.OXBO",
        "GO.XO.OOXX.O.O.OXO.O.O..B",
        "GO.OOXOOXOOO.OOO.X.OB.OOX",
        "G.OOX..OX.XXO.XXOOOBOOO.O",
        "OXOGOOX.X..XOOXOOXOOB.OOX",
        "O.XGOOOO.OO.O.XOXOX.BOOX.",
        "GO.O..XXOO.OO.O.OB....O.O",
        "..XO.O.G..OX.XOOOXBO.O.O.",
        "..O.GOOOOXXXXO.B.OOOO..O.",
        "OOX.OOOG..OXXOOOOOOXXXBOO",
        "XO.OGOO..X..O...XB.OO.OXX",
        ".G.O.OX.O..O.OX.OO..BOXO.",
        "G.OOO...OOX..O.OBX...O.OO",
        "GOO..XXOOXOXXO.OOBO..O..O",
        "XXGXOO.OOOOX..OOOXX..OBO.",
        "GO.O.XXOOXO.O.OO..X.B.OXO",
        "..O.G.XOOX...O.OBX.OOOOOO",
        "XO.O.G.XO..O..XO.OO..B..O",
        ".OO.OGOXOOOXO.OXB.O.OOO.X",
        "...OOOG...OXO.OOOO..XXXOB",
    ]
    let cells: [Character]
    let start: Int
    let goal: Int
    init(_ index:Int) {
        let cells = Array(Self.pitches[index])
        self.cells = cells
        start = cells.firstIndex(of:"B")!
        goal = cells.firstIndex(of:"G")!
    }
    func receivers(from cell:Int) -> [Int] {
        var result = [Int]()
        for (dx,dy) in [(0,-1),(0,1),(1,0),(-1,0)] {
            var x = cell%5 + dx, y = cell/5 + dy
            while (0..<5).contains(x) && (0..<5).contains(y) {
                let i = y*5 + x
                if cells[i] != "." {
                    if cells[i] != "X" { result.append(i) }
                    break
                }
                x += dx; y += dy
            }
        }
        return result
    }
    var par:Int {
        var queue = [(start,0)], visited:Set<Int> = [start], head=0
        while head < queue.count {
            let (cell,depth) = queue[head]
            head += 1
            if cell == goal { return depth }
            for next in receivers(from:cell) where visited.insert(next).inserted { queue.append((next,depth+1)) }
        }
        preconditionFailure("Unreachable finishing player")
    }
}

struct PassingSeason: Codable {
    var level = 0
    var trail = [Int]()
    var best = [Int:Int]()
    var drill:PassingDrill { PassingDrill(level) }
    var ball:Int { trail.last ?? drill.start }
    var complete:Bool { ball == drill.goal }
    mutating func pass(to next:Int) {
        guard !complete, drill.receivers(from:ball).contains(next) else { return }
        trail.append(next)
        if complete { best[level] = min(best[level] ?? trail.count,trail.count) }
    }
    mutating func start(_ index:Int) { level=index; trail=[] }
    var atPar:Int { best.filter { PassingDrill($0.key).par == $0.value }.count }
}
