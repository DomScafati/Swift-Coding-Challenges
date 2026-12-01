
import Foundation

// Binary Search Challenge
//
// Phrases/patterns that signal "Binary Search":
// "sorted array"                              → binary search
// "find the index / does it exist"            → binary search
// "O(log n) lookup"                           → binary search
// "left, right, middle / cut the range"       → binary search
// "first / last item that meets a condition"  → binary search, keep narrowing after a hit

// The Harbour Customs House keeps every shipment in one huge ledger,
// sorted by shipment number. The ledger is thousands of entries long,
// so the clerks never read it from the top. They jump to the middle
// and cut the search in half, again and again.


// ============================================================
// MARK: - Challenge 1 (The Missing Crate): Find the Index
// ============================================================
/*
 A ship's captain claims shipment 520 was logged yesterday. A clerk
 must check the ledger. If the shipment is in the ledger, return its
 index. If it isn't, return -1.

 The ledger is sorted from smallest to largest and has no duplicates.
 It may be empty.

 func findShipment(_ ledger: [Int], target: Int) -> Int

 Hint: keep a left and right boundary and look at the middle each
 step. Throw away the half that can't contain the target.
*/

// MARK: Pre-defined (do not modify)

let ledger = [104, 212, 305, 417, 520, 633, 748, 859, 960]
// expected: findShipment(ledger, target: 520) == 4
// expected: findShipment(ledger, target: 999) == -1

// MARK: Your solution (Challenge 1)

func findShipment(_ ledger: [Int], target: Int) -> Int {
    var left = 0
    var right = ledger.count - 1
    
    while left <= right {
        var middle = (left + right)/2
        var guess = ledger[middle]
        
        if guess == target {
            return middle
        } else if guess < target {
            left = middle + 1
        } else {
            right = middle - 1
        }
    }
    
    return -1
}


// MARK: Tests (Challenge 1) — uncomment as you go
 assert(findShipment(ledger, target: 520) == 4)        // found in the middle
 assert(findShipment(ledger, target: 104) == 0)        // first entry
 assert(findShipment(ledger, target: 960) == 8)        // last entry
 assert(findShipment(ledger, target: 417) == 3)        // found left of the middle
 assert(findShipment(ledger, target: 859) == 7)        // found right of the middle
 assert(findShipment(ledger, target: 500) == -1)       // between two entries
 assert(findShipment(ledger, target: 50) == -1)        // smaller than everything
 assert(findShipment(ledger, target: 999) == -1)       // larger than everything
 assert(findShipment([], target: 5) == -1)             // empty ledger
 assert(findShipment([5], target: 5) == 0)             // single entry, found
 assert(findShipment([5], target: 2) == -1)            // single entry, missing

 let bigLedger = (0..<1_000_000).map { $0 * 2 }
 assert(findShipment(bigLedger, target: 1_234_568) == 617_284)   // a huge ledger, found
 assert(findShipment(bigLedger, target: 1_234_569) == -1)        // a huge ledger, missing
 print("Challenge 1 passed!")


// ============================================================
// MARK: - Challenge 2 (The Late Arrival): Where Does It Go
// ============================================================
/*
 A late shipment has arrived and the clerk must file it in the ledger.
 Return the index where the shipment number belongs so the ledger
 stays sorted. If the number is already in the ledger, return the index
 it is already at.

 The ledger is sorted from smallest to largest and has no duplicates.
 It may be empty.

 func filingSlot(_ ledger: [Int], target: Int) -> Int

 Hint: run a normal binary search. When the target isn't found, think
 about where your left and right boundaries end up.
*/

// MARK: Pre-defined (do not modify)

let filedLedger = [104, 212, 305, 417, 520, 633, 748, 859, 960]
// expected: filingSlot(filedLedger, target: 417) == 3   (already there)
// expected: filingSlot(filedLedger, target: 600) == 5   (goes between 520 and 633)

// MARK: Your solution (Challenge 2)

func filingSlot(_ ledger: [Int], target: Int) -> Int {
    var left = 0
    var right = ledger.count - 1
    
    while left <= right {
        var middle = (left + right)/2
        var guess = ledger[middle]
        
        if guess == target {
            return middle
        } else if guess < target {
            left = middle + 1
        } else {
            right = middle - 1
        }
    }
    
    return left
}



// MARK: Tests (Challenge 2) — uncomment as you go
 assert(filingSlot(filedLedger, target: 417) == 3)     // already in the ledger
 assert(filingSlot(filedLedger, target: 600) == 5)     // goes in the middle
 assert(filingSlot(filedLedger, target: 50) == 0)      // goes at the very front
 assert(filingSlot(filedLedger, target: 999) == 9)     // goes at the very end
 assert(filingSlot(filedLedger, target: 104) == 0)     // already at the first index
 assert(filingSlot(filedLedger, target: 960) == 8)     // already at the last index
 assert(filingSlot(filedLedger, target: 105) == 1)     // just after the first entry
 assert(filingSlot(filedLedger, target: 959) == 8)     // just before the last entry
 assert(filingSlot([], target: 5) == 0)                // empty ledger
 assert(filingSlot([5], target: 5) == 0)               // single entry, already there
 assert(filingSlot([5], target: 2) == 0)               // single entry, goes before
 assert(filingSlot([5], target: 9) == 1)               // single entry, goes after

 let bigFiledLedger = (0..<1_000_000).map { $0 * 2 }
 assert(filingSlot(bigFiledLedger, target: 1_234_569) == 617_285)   // a huge ledger, goes in the middle
 assert(filingSlot(bigFiledLedger, target: 2_000_000) == 1_000_000) // a huge ledger, goes at the end
 print("Challenge 2 passed!")


// ============================================================
// MARK: - Challenge 3 (The Repeat Filers): First Copy
// ============================================================
/*
 Some merchants file the same shipment number more than once, so this
 ledger can contain duplicates. The clerk needs the first time a
 shipment number appears. Return the lowest index of the target, or
 -1 if it isn't in the ledger.

 The ledger is sorted from smallest to largest. It may be empty.

 func firstFiling(_ ledger: [Int], target: Int) -> Int

 Hint: finding a match isn't the end. There might be an earlier copy,
 so keep narrowing to the left.
*/

// MARK: Pre-defined (do not modify)

let repeatLedger = [3, 5, 5, 5, 8, 8, 12]
// expected: firstFiling(repeatLedger, target: 5) == 1
// expected: firstFiling(repeatLedger, target: 7) == -1

// MARK: Your solution (Challenge 3)

func firstFiling(_ ledger: [Int], target: Int) -> Int {
    var left = 0
    var right = ledger.count - 1
    var currentLowest = -1
    
    while left <= right {
        var middle = (left + right)/2
        var guess = ledger[middle]
        
        if guess == target {
            currentLowest = middle
            right = middle - 1
        } else if guess < target {
            left = middle + 1
        } else {
            right = middle - 1
        }
    }
    
    return currentLowest
}


// MARK: Tests (Challenge 3) — uncomment as you go
 assert(firstFiling(repeatLedger, target: 5) == 1)     // several copies in the middle
 assert(firstFiling(repeatLedger, target: 8) == 4)     // two copies
 assert(firstFiling(repeatLedger, target: 3) == 0)     // single copy at the start
 assert(firstFiling(repeatLedger, target: 12) == 6)    // single copy at the end
 assert(firstFiling(repeatLedger, target: 7) == -1)    // between two entries
 assert(firstFiling(repeatLedger, target: 1) == -1)    // smaller than everything
 assert(firstFiling(repeatLedger, target: 20) == -1)   // larger than everything
 assert(firstFiling([4, 4, 4, 4], target: 4) == 0)     // every entry is a copy
 assert(firstFiling([], target: 4) == -1)              // empty ledger
 assert(firstFiling([4], target: 4) == 0)              // single entry, found
 assert(firstFiling([4], target: 9) == -1)             // single entry, missing

 let bigRepeatLedger = Array(repeating: 1, count: 250_000)
     + Array(repeating: 2, count: 250_000)
     + Array(repeating: 3, count: 250_000)
 assert(firstFiling(bigRepeatLedger, target: 2) == 250_000)   // a huge ledger, middle group
 assert(firstFiling(bigRepeatLedger, target: 3) == 500_000)   // a huge ledger, last group
 print("Challenge 3 passed!")
