import Foundation

// Hashing / Dictionary Challenge
//
// Phrases/patterns that signal "Hashing":
// "have you seen this value before"      → Set of seen values
// "first value that repeats"             → Set, stop at the first hit
// "appears exactly once"                 → frequency map, then a second pass
// "in both lists"                        → Set from one list, check the other
// "no duplicates in the result"          → Set of values already added

// Opening night at the Gaslight Theatre. Every coat handed in at
// the cloakroom gets a numbered tag, and every tag scan is logged.
// The cloakroom manager is checking the logs before the doors close.


// ============================================================
// MARK: - Challenge 1 (Double Tag): First Repeat
// ============================================================
/*
 Each tag number should only be handed out once. Find the
 mistake: read the log from the start and return the first tag
 number that shows up for a second time.

 Return -1 if no tag number repeats (or the log is empty).

 Note: in [3, 1, 4, 1, 3] the answer is 1, not 3. The 1 repeats
 first as you read along, even though 3 appears earlier.

 func firstRepeat(_ tags: [Int]) -> Int

 Hint: a Set can tell you instantly whether you've seen a tag before.
*/

// MARK: Pre-defined (do not modify)

let handedOut = [14, 7, 22, 9, 7, 31, 14, 9]
// expected: firstRepeat(handedOut) == 7   → 7 repeats at index 4, before 14 does


// MARK: Your solution (Challenge 1)

func firstRepeat(_ tags: [Int]) -> Int {
    var dict = [Int: Int]()
    
    for num in tags {
        dict[num, default: 0] += 1
        
        if dict[num] ?? 0 > 1 {
            return num
        }
    }
    
    return -1
}


// MARK: Tests (Challenge 1) — uncomment as you go

 assert(firstRepeat(handedOut) == 7)            // repeat in the middle of the log
 assert(firstRepeat([3, 1, 4, 1, 3]) == 1)      // 1 repeats before 3 does
 assert(firstRepeat([5, 5, 8]) == 5)            // repeat right at the start
 assert(firstRepeat([4, 6, 8, 4]) == 4)         // repeat on the last element
 assert(firstRepeat([2, 6, 9]) == -1)           // no repeats
 assert(firstRepeat([]) == -1)                  // empty log
 print("Challenge 1 passed!")


// ============================================================
// MARK: - Challenge 2 (The Lone Coat): First Unique
// ============================================================
/*
 At closing time, the scanner log lists every tag scanned
 tonight. Find the first tag number in the log that was scanned
 exactly once.

 Return -1 if every tag was scanned more than once (or the log
 is empty).

 func firstUnique(_ scans: [Int]) -> Int

 Hint: count every tag first, then walk the log again in order.
*/

// MARK: Pre-defined (do not modify)

let scanLog = [12, 5, 12, 8, 5, 3, 8, 20]
// counts: 12 → 2, 5 → 2, 8 → 2, 3 → 1, 20 → 1
// expected: firstUnique(scanLog) == 3


// MARK: Your solution (Challenge 2)

func firstUnique(_ scans: [Int]) -> Int {
    var dict = [Int: Int]()
    
    for num in scans {
        dict[num, default: 0] += 1
    }
    
    for num in scans {
        if dict[num] == 1 {
            return num
        }
    }
    
    return -1
}


// MARK: Tests (Challenge 2) — uncomment as you go

 assert(firstUnique(scanLog) == 3)              // unique tag in the middle
 assert(firstUnique([6, 2, 2]) == 6)            // first element is unique
 assert(firstUnique([4, 4, 9]) == 9)            // last element is unique
 assert(firstUnique([5, 5, 5, 6]) == 6)         // 5 appears three times, not once
 assert(firstUnique([7]) == 7)                  // single scan
 assert(firstUnique([1, 1, 2, 2]) == -1)        // nothing unique
 assert(firstUnique([]) == -1)                  // empty log
 print("Challenge 2 passed!")


// ============================================================
// MARK: - Challenge 3 (Shift Change): Common Values
// ============================================================
/*
 Two attendants worked tonight. Each kept a list of the tag
 numbers they handled. Return the tag numbers that appear in
 BOTH lists.

 - Order: the order they first appear in the first list.
 - Each tag number appears only once in the result.
 - Return [] if the lists have nothing in common.

 func commonTags(_ first: [Int], _ second: [Int]) -> [Int]

 Hint: turn the second list into a Set for fast lookups. Another
 Set can stop you adding the same tag twice.
*/

// MARK: Pre-defined (do not modify)

let earlyShift = [3, 8, 15, 8, 21, 4]
let lateShift  = [21, 9, 8, 30, 8, 3]
// 3 ✓, 8 ✓, 15 ✗, 8 (already added), 21 ✓, 4 ✗
// expected: commonTags(earlyShift, lateShift) == [3, 8, 21]


// MARK: Your solution (Challenge 3)

func commonTags(_ first: [Int], _ second: [Int]) -> [Int] {
    let lateTags = Set(second)
    var added = Set<Int>()
    var result = [Int]()

    for tag in first {
        if lateTags.contains(tag) && !added.contains(tag) {
            result.append(tag)
            added.insert(tag)
        }
    }

    return result
}

// MARK: Tests (Challenge 3) — uncomment as you go
 assert(commonTags(earlyShift, lateShift) == [3, 8, 21])   // mixed lists with duplicates
 assert(commonTags([5, 6], [6, 5]) == [5, 6])               // order follows the first list
 assert(commonTags([7, 7, 7], [7]) == [7])                  // no duplicates in the result
 assert(commonTags([1, 2, 3], [4, 5, 6]) == [])             // nothing in common
 assert(commonTags([], [1, 2]) == [])                       // first list empty
 print("Challenge 3 passed!")
