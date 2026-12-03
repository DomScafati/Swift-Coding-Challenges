import Foundation

// Sliding Window Challenge
//
// Phrases/patterns that signal "Sliding Window":
// "longest / shortest stretch where..."               → variable window, expand then shrink
// "at most N / no more than N / stays under..."       → shrink while the rule is broken
// "no repeats / all different"                        → window + Set of what's inside
// "consecutive stretch / run / sequence"              → think window before thinking loop-in-loop

// You're walking the Ridge Trail in the high country. The trail is
// split into numbered sections, and you keep a notebook as you go:
// how much each section climbs, and which birds you spot along the way.


// ============================================================
// MARK: - Challenge 1 (Tired Legs): Variable Sliding Window — level 3
// ============================================================
/*
 Each number in `climbs` is how many metres one trail section climbs.
 Every value is 0 or more.

 Your legs can handle a total climb of at most `limit` metres in one
 go. Return the length of the longest run of consecutive sections
 whose climbs add up to `limit` or less.

 Return 0 if no section fits (or the array is empty).

 func longestHike(_ climbs: [Int], limit: Int) -> Int

 Hint: grow the window one section at a time. When the total climb
 goes over the limit, shrink it from the left.
*/

// MARK: Pre-defined (do not modify)

let ridge = [40, 10, 30, 60, 20, 10, 20, 50]
// expected: longestHike(ridge, limit: 70) == 3   → [20, 10, 20] = 50


// MARK: Your solution (Challenge 1)

func longestHike(_ climbs: [Int], limit: Int) -> Int {
    var windowSum = 0
    var left = 0
    var longestRun = 0
    
    for right in 0..<climbs.count {
        windowSum += climbs[right]
        
        while windowSum > limit {
            windowSum -= climbs[left]
            left += 1
        }
        
        let count = (right - left) + 1
        longestRun = max(count, longestRun)
        
    }
    
    return longestRun
}

// MARK: Tests (Challenge 1) — uncomment as you go

 assert(longestHike(ridge, limit: 70) == 3)          // best run in the middle
 assert(longestHike(ridge, limit: 100) == 4)         // best run at the end: [20, 10, 20, 50]
 assert(longestHike(ridge, limit: 30) == 2)          // [20, 10] or [10, 20]
 assert(longestHike(ridge, limit: 500) == 8)         // the whole trail fits
 assert(longestHike([0, 0, 90, 0], limit: 0) == 2)   // flat sections cost nothing
 assert(longestHike(ridge, limit: 5) == 0)           // no section fits
 assert(longestHike([], limit: 50) == 0)             // empty input
 print("Challenge 1 passed!")


// ============================================================
// MARK: - Challenge 2 (Fresh Sightings): Variable Sliding Window — level 4
// ============================================================
/*
 Each number in `sightings` is the species ID of the bird you
 spotted at one section, in trail order.

 Return the length of the longest run of consecutive sections where
 no species ID appears twice.

 Return 0 if the array is empty.

 func longestFreshRun(_ sightings: [Int]) -> Int

 Hint: keep a Set of the species inside the window. When a repeat
 arrives, shrink from the left until the old copy is gone.
*/

// MARK: Pre-defined (do not modify)

let birdLog = [3, 7, 2, 7, 5, 9, 2, 3, 5]
// expected: longestFreshRun(birdLog) == 5   → [7, 5, 9, 2, 3]


// MARK: Your solution (Challenge 2)

func longestFreshRun(_ sightings: [Int]) -> Int {
    var left = 0
    var windowSum = 0
    var longestRun = 0
    var currentWindow = [Int: Int]()
    
    for right in 0..<sightings.count {
        var currentNum = sightings[right]
        currentWindow[currentNum, default: 0] += 1
        
        while currentWindow[currentNum]! > 1 {
            currentWindow[sightings[left]]! -= 1
            left += 1
        }
                
        let count = (right - left) + 1
        longestRun = max(count, longestRun)
    }
    
    return longestRun
}

// MARK: Tests (Challenge 2) — uncomment as you go

 assert(longestFreshRun(birdLog) == 5)                  // best run in the middle
longestFreshRun([8, 1, 2, 3, 1, 4, 5])
 assert(longestFreshRun([8, 1, 2, 3, 1, 4, 5]) == 5)    // must shrink past two sections: [2, 3, 1, 4, 5]
 assert(longestFreshRun([1, 2, 3, 4]) == 4)             // no repeats at all
 assert(longestFreshRun([4, 4, 4]) == 1)                // the same bird every time
 assert(longestFreshRun([6]) == 1)                      // single section
 assert(longestFreshRun([]) == 0)                       // empty input
 print("Challenge 2 passed!")
