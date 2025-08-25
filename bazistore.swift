import Foundation

// 十日主
let riZhu: [String] = ["甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸"]

// 天干
let tianGan: [String] = ["甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸"]

// 地支
let diZhi: [String] = ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"]

// 10x10 二维数组（十日主 × 天干），初始为 0
var riZhuVsTianGan: [[Int]] = Array(
    repeating: Array(repeating: 0, count: tianGan.count),
    count: riZhu.count
)

// 10x12 二维数组（十日主 × 地支），初始为 0
var riZhuVsDiZhi: [[Int]] = Array(
    repeating: Array(repeating: 0, count: diZhi.count),
    count: riZhu.count
)

// 任务对元素的影响（保持空字典，占位）
var taskToElement: [String: String] = [:]

// 任务有向图
let graph: [String: [String]] = [
    "A": ["B", "C"], // A 指向 B, C
    "B": ["D"],      // B 指向 D
    "C": ["D", "E"], // C 指向 D, E
    "D": [],         // D 无后继
    "E": []          // E 无后继
]

// 五行列表
let wuXing: [String] = ["金", "木", "水", "火", "土"]

// 五行到整数的映射
let wuXingToInt: [String: Int] = [
    "金": 0,
    "木": 1,
    "水": 2,
    "火": 3,
    "土": 4
]

// ===== 八字存储相关 =====

// 行与列头
let rows: [String] = ["金", "木", "水", "火", "土"]
let cols: [String] = tianGan + diZhi // 共 22 列

// 天干/地支 -> 五行
let tgElem: [String: String] = [
    "甲":"木","乙":"木","丙":"火","丁":"火","戊":"土",
    "己":"土","庚":"金","辛":"金","壬":"水","癸":"水"
]
let dzElem: [String: String] = [
    "子":"水","丑":"土","寅":"木","卯":"木","辰":"土","巳":"火",
    "午":"火","未":"土","申":"金","酉":"金","戌":"土","亥":"水"
]

// 五行 -> 行索引
let rowIdx: [String: Int] = ["金":0, "木":1, "水":2, "火":3, "土":4]

// 预计算列索引以便 O(1) 查找
let colIdx: [String: Int] = {
    var dict: [String: Int] = [:]
    for (i, c) in cols.enumerated() { dict[c] = i }
    return dict
}()

/// M[row][col] == k 表示该列符号在输入八字中的第 k 位（0..7），否则为 -1
/// - Parameter bazi8: 长度为 8 的数组（年干, 年支, 月干, 月支, 日干, 日支, 时干, 时支）
func baziToMatrix(_ bazi8: [String]) -> [[Int]] {
    // 初始化为 -1
    var M = Array(
        repeating: Array(repeating: -1, count: cols.count),
        count: rows.count
    )

    for (pos, ch) in bazi8.enumerated() where pos < 8 {
        // 判断五行
        let elem: String?
        if let e = tgElem[ch] {
            elem = e
        } else if let e = dzElem[ch] {
            elem = e
        } else {
            elem = nil
        }
        guard let e = elem,
              let r = rowIdx[e],
              let c = colIdx[ch] else { continue }

        M[r][c] = pos // 填入位置索引 0..7
    }

    return M
}

// ===== 示例 =====
// let example = ["壬", "午", "庚", "戌", "庚", "辰", "丙", "子"]
// let M = baziToMatrix(example)
// print(M)
