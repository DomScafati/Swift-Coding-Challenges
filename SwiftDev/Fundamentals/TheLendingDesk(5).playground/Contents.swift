import Foundation

// Swift Dev Challenge — Structs, Optionals & Caching
//
// When to reach for these:
// "creating it can fail if the input is bad"        → failable init (init?)
// "a struct method that changes its own properties" → mutating func
// "readable from outside, changeable only inside"   → private(set)
// "it might not be there"                           → Optional, unwrap with guard let
// "use a fallback when it's missing"                → ?? default value
// "reach inside something that might be nil"        → optional chaining ?.
// "slow to fetch, asked for again and again"        → Dictionary cache, with a size limit

// The Elmwood Library is moving to a new app. The lending desk needs
// membership cards, a quick way to look up members, and a fix
// for the catalogue search, which is painfully slow.


// ============================================================
// MARK: - Challenge 1 (The Card Desk): init? + mutating — level 4
// ============================================================
/*
 Write a struct LibraryCard.

 Properties:
   let number: Int
   private(set) var borrowed: [Int]    — book IDs, starts empty

 init?(number: Int)
   Returns nil unless number is between 1000 and 9999 (both included).

 mutating func borrow(_ bookID: Int) -> Bool
   Returns false and changes nothing if:
     - the card already holds 3 books, or
     - the card already holds this bookID.
   Otherwise appends bookID to borrowed and returns true.

 mutating func giveBack(_ bookID: Int) -> Bool
   Removes bookID from borrowed and returns true.
   Returns false if the card doesn't hold it.

 Hint: a failable init can `return nil` before any property is set.
*/

// MARK: Pre-defined (do not modify)
// (no pre-defined data — write LibraryCard below)

// MARK: Your solution (Challenge 1)

struct LibraryCard {
    let number: Int
    private(set) var borrowed: [Int] = []
    
    init?(number: Int) {
        guard (1000...9999).contains(number) else {
            return nil
        }
        self.number = number
    }
    
    mutating func borrow(_ bookID: Int) -> Bool {
        if borrowed.count >= 3 || borrowed.contains(bookID) {
            return false
        } else {
            borrowed.append(bookID)
            return true
        }
    }

    mutating func giveBack(_ bookID: Int) -> Bool {
        if borrowed.contains(bookID) {
            borrowed = borrowed.filter({$0 != bookID})
            return true
        }
        
        return false
    }
    
}

// MARK: Tests (Challenge 1) — uncomment as you go

 assert(LibraryCard(number: 999) == nil)       // too low
 assert(LibraryCard(number: 10000) == nil)     // too high
 assert(LibraryCard(number: 1000) != nil)      // lowest valid number
 assert(LibraryCard(number: 9999) != nil)      // highest valid number

 var card = LibraryCard(number: 4821)!
 assert(card.borrow(101))                      // first book
 assert(card.borrow(101) == false)             // already holds it
 assert(card.borrow(102))
 assert(card.borrow(103))
 assert(card.borrow(104) == false)             // limit of 3 reached
 assert(card.borrowed == [101, 102, 103])
 assert(card.giveBack(102))                    // returned from the middle
 assert(card.giveBack(102) == false)           // not held any more
 assert(card.borrow(104))                      // room again
 assert(card.borrowed == [101, 103, 104])
 print("Challenge 1 passed!")


// ============================================================
// MARK: - Challenge 2 (The Member List): guard let + ?? + ?. — level 4
// ============================================================
/*
 The desk keeps members in a Dictionary, keyed by card number.
 Some members never gave an email, so `email` is optional.
 `Member` and `members` are pre-defined below.

 func contactLine(for cardNumber: Int) -> String
   - No member with that card number: return "No member <cardNumber>"
   - Member found: return "<name>: <email>"
     If their email is nil, use "no email" in its place.
   Examples: "Ava: ava@example.com", "Ben: no email", "No member 9999"

 func emailCount(_ cardNumbers: [Int]) -> Int
   How many of these card numbers belong to a member who has an email.
   Card numbers with no member don't count.

 Hint: `members[cardNumber]` is already optional, because the card
 might not exist. `?.` lets you reach inside an optional.
*/

// MARK: Pre-defined (do not modify)

struct Member {
    let name: String
    let email: String?      // nil if the member never gave one
}

let members: [Int: Member] = [
    1001: Member(name: "Ava", email: "ava@example.com"),
    1002: Member(name: "Ben", email: nil),
    1003: Member(name: "Cleo", email: "cleo@example.com"),
]

// MARK: Your solution (Challenge 2)

func contactLine(for cardNumber: Int) -> String {
    
    for (id, member) in members {
        if id == cardNumber {
            let email = member.email ?? "no email"
            return "\(member.name): \(email)"
        }
    }
    
    return "No member \(cardNumber)"
}

func emailCount(_ cardNumbers: [Int]) -> Int {
    var count = 0
    
    for num in cardNumbers {
        if let member = members[num],
           let email = member.email {
            count += 1
        }
    }
    
    return count
}


// MARK: Tests (Challenge 2) — uncomment as you go

 assert(contactLine(for: 1001) == "Ava: ava@example.com")   // member with an email
 assert(contactLine(for: 1002) == "Ben: no email")          // member without an email
 assert(contactLine(for: 9999) == "No member 9999")         // no such card
 assert(emailCount([1001, 1002, 1003]) == 2)                // Ben has no email
 assert(emailCount([1003, 4242, 1001]) == 2)                // unknown card is skipped
 assert(emailCount([1002, 9999]) == 0)                      // nobody with an email
 assert(emailCount([]) == 0)                                // empty list
 print("Challenge 2 passed!")


// ============================================================
// MARK: - Challenge 3 (The Slow Catalogue): Dictionary Cache — level 5
// ============================================================
/*
 Looking up a title in the catalogue is slow. The desk wants a cache:
 a class that remembers titles it has already looked up, so it only
 asks the slow catalogue once per book. It only has room for 2 titles.

 Write a class CatalogueCache with these four properties:

   let maxTitles = 2                         — the most titles it keeps
   let catalogue = SlowCatalogue()           — the slow catalogue (pre-defined below)
   private var titles: [Int: String] = [:]   — book ID → title
   private(set) var storedIDs: [Int] = []    — the cached book IDs, oldest first

 No init is needed: every property has a starting value.

 Why two collections? `titles` finds a title instantly but has no
 order. `storedIDs` remembers the order, so you know which is oldest.
 Keep them in step: an ID is in both, or in neither.

 func title(for bookID: Int) -> String
   - If bookID is in `titles`: return that title. Don't call the catalogue.
   - Otherwise:
       - If the cache already holds maxTitles titles, remove the oldest
         one (the first ID in storedIDs) from both collections.
       - Get the title with catalogue.lookup(bookID).
       - Add it to both collections, then return it.

 func remove(_ bookID: Int)
   Removes bookID from both collections. Does nothing if it isn't there.

 The tests read cache.catalogue.lookupCount to check how many slow
 lookups really happened.
*/

// MARK: Pre-defined (do not modify)

final class SlowCatalogue {
    private(set) var lookupCount = 0      // goes up by 1 on every real lookup

    func lookup(_ bookID: Int) -> String {
        lookupCount += 1
        return "Book \(bookID)"
    }
}

// MARK: Your solution (Challenge 3)

final class CatalogueCache {
    let maxTitles = 2
    let catalogue = SlowCatalogue()
    private var titles: [Int: String] = [:]
    private(set) var storedIDs: [Int] = []

    func title(for bookID: Int) -> String {
        if let saved = titles[bookID] {
            return saved
        }

        if storedIDs.count == maxTitles {
            let oldest = storedIDs.removeFirst()
            titles[oldest] = nil
        }

        let title = catalogue.lookup(bookID)
        titles[bookID] = title
        storedIDs.append(bookID)
        return title
    }

    func remove(_ bookID: Int) {
        titles[bookID] = nil
        storedIDs.removeAll { $0 == bookID }
    }
}


// MARK: Tests (Challenge 3) — uncomment as you go

// let cache = CatalogueCache()
// assert(cache.title(for: 7) == "Book 7")
// assert(cache.catalogue.lookupCount == 1)      // first time: slow lookup
// assert(cache.title(for: 7) == "Book 7")
// assert(cache.catalogue.lookupCount == 1)      // second time: from the cache
// _ = cache.title(for: 8)
// assert(cache.storedIDs == [7, 8])             // now full (2 titles)
// _ = cache.title(for: 9)
// assert(cache.storedIDs == [8, 9])             // 7 was oldest, so it was removed
// assert(cache.catalogue.lookupCount == 3)
// _ = cache.title(for: 7)
// assert(cache.catalogue.lookupCount == 4)      // 7 was removed, so look it up again
// assert(cache.storedIDs == [9, 7])             // 8 was oldest this time
// cache.remove(9)
// assert(cache.storedIDs == [7])                // removed by hand
// _ = cache.title(for: 9)
// assert(cache.catalogue.lookupCount == 5)
// assert(cache.storedIDs == [7, 9])             // back in, as the newest
// cache.remove(42)
// assert(cache.storedIDs == [7, 9])             // not cached: nothing happens
// print("Challenge 3 passed!")
