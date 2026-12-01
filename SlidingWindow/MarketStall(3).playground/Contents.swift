import Foundation

// Sliding Window Challenge
//
// Phrases/patterns that signal "Sliding Window":
// "best / highest / lowest over K consecutive..."     → fixed window, slide and track best
// "every group of K elements..."                      → fixed window, process each position
// "how many stretches of K days..."                   → fixed window, count qualifying windows
// "within a range / window of N days"                 → window boundary condition
// "consecutive stretch / run / sequence"              → think window before thinking loop-in-loop

// You run a food stall at Fernwood Weekend Market.
// You track daily sales figures and need to pull reports
// to decide staffing and spot your strongest trading windows.

// ============================================================
// MARK: - Challenge 1 (Best Window): Highest Sales Over K Days
// ============================================================
/*
 Story: The market committee awards a "Top Trader" trophy to the stall
 with the highest combined sales across any K consecutive trading days.
 You need to find your best K-day total to submit for consideration.

 Task: Given an array of daily sales figures and a window size K,
 return the highest combined total across any K consecutive days.
 */

// MARK: Pre-defined (do not modify)

let stallA: [Int] = [40, 15, 60, 80, 35, 50, 70]   // k=3 → best is [60,80,35] = 175
let stallB: [Int] = [10, 20, 30, 10, 20]            // k=2 → best is [20,30] = 50
let stallC: [Int] = [100, 200, 50]                  // k=1 → best single day = 200

// MARK: Your solution (Challenge 1)

func bestWindow(_ sales: [Int], days k: Int) -> Int {
    var windowSum = 0
    for i in 0..<k {
        windowSum += sales[i]
    }
    
    var best = windowSum
    
    for i in k..<sales.count {
        windowSum += sales[i]
        windowSum -= sales [i - k]
        
        best = max(windowSum, best)
    }
    return best
}


// MARK: Tests (Challenge 1) — uncomment as you go

 assert(bestWindow(stallA, days: 3) == 175)
 assert(bestWindow(stallB, days: 2) == 50)
 assert(bestWindow(stallC, days: 1) == 200)
 print("Challenge 1 passed!")


// ============================================================
// MARK: - Challenge 2 (Target Days): Count Strong Windows
// ============================================================
/*
 Story: Your supplier gives a discount whenever you can show K consecutive
 days where combined sales beat a target figure. You want to count how
 many such windows exist in your records to see how often you qualify.

 Task: Given an array of daily sales, a window size K, and a target,
 return the number of K-day windows whose total is strictly greater
 than the target.
 */

// MARK: Pre-defined (do not modify)

let recordA: [Int] = [40, 15, 60, 80, 35, 50, 70]  // k=3, target=160 → windows: 115,155,175,165,155 → count=2
let recordB: [Int] = [10, 20, 30, 40]               // k=2, target=45  → windows: 30,50,70 → count=2
let recordC: [Int] = [5, 5, 5, 5]                   // k=2, target=20  → windows: 10,10,10 → count=0

// MARK: Your solution (Challenge 2)

func strongWindows(_ sales: [Int], days k: Int, target: Int) -> Int {
    var strongDays = 0
    var windowSum = 0
    
    for i in 0..<k {
        windowSum += sales[i]
        if windowSum >= target {
            strongDays += 1
        }
    }
    
    for i in k..<sales.count {
        windowSum += sales[i]
        windowSum -= sales[i - k]
        
        if windowSum >= target {
            strongDays += 1
        }
    }
    
    return strongDays
}


// MARK: Tests (Challenge 2) — uncomment as you go

 assert(strongWindows(recordA, days: 3, target: 160) == 2)
 assert(strongWindows(recordB, days: 2, target: 45) == 2)
 assert(strongWindows(recordC, days: 2, target: 20) == 0)
 print("Challenge 2 passed!")
