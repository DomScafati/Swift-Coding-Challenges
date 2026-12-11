import Foundation
import Combine

// Combine Challenge
//
// The relationship:
//   Publisher    sends values over time, and may say when it's finished.
//   Subscriber   listens to a publisher and reacts to each value.
//   Cancellable  the link between them. Let go of it and the listening stops.
//
// Phrases/patterns that signal "Combine":
// "react to each value that arrives"       → sink
// "know when there's nothing more coming"  → receiveCompletion
// "send values in by hand"                 → PassthroughSubject
// "send by hand AND remember the latest"   → CurrentValueSubject
// "announce every change to a property"    → @Published
// "keep listening after the function ends" → AnyCancellable
// "check a value, and fail if it's bad"    → tryMap
// "turn JSON data into a struct"           → decode

// Night shift at Static FM, a tiny radio station.
// The station sends things out: songs, news flashes, the volume, the listener count.
// Your job is to build the other end: the subscribers.

// ============================================================
// MARK: - Challenge 1 (The Playlist): Publisher + sink
// ============================================================
/*
 Write a function. Turn `songs` into a publisher and subscribe to it.

 Return an array with:
   - every song you receive, in order
   - then "off air", added when the publisher says it has finished

 An empty playlist still finishes, so it returns ["off air"].

 func playAll(_ songs: [String]) -> [String]

 Hint: Arrays can hand you a publisher. One form of sink takes two closures.
*/

// MARK: Pre-defined (do not modify)

let playlist = ["Dusk", "Neon Rain", "Last Train"]
// expected: ["Dusk", "Neon Rain", "Last Train", "off air"]

// MARK: Your solution (Challenge 1)

func playAll(_ songs: [String]) -> [String] {
    var cancellables = Set<AnyCancellable>()
    var array = [String]()
    songs
        .publisher
        .map{$0}
        .sink { completion in
            array.append("off air")
        } receiveValue: { song in
            array.append(song)
        }
        .store(in: &cancellables)
    
    return array
}

// MARK: Tests (Challenge 1) — uncomment as you go

 assert(playAll(playlist) == ["Dusk", "Neon Rain", "Last Train", "off air"])   // full playlist
 assert(playAll(["Dusk"]) == ["Dusk", "off air"])                              // one song
 assert(playAll([]) == ["off air"])                                            // empty playlist
 print("Challenge 1 passed!")


// ============================================================
// MARK: - Challenge 2 (News Flash): PassthroughSubject
// ============================================================
/*
 Write a class called NewsListener with:

   var heard: [String]
       every headline received, starts empty

   func tuneIn(to station: PassthroughSubject<String, Never>)
       start listening to the station

   func tuneOut()
       stop listening

 Headlines sent before tuneIn or after tuneOut are not heard.

 Hint: The listening only lasts as long as someone holds on to the AnyCancellable.
*/

// MARK: Pre-defined (do not modify)

let newsStation = PassthroughSubject<String, Never>()

// MARK: Your solution (Challenge 2)

class NewsListener {
    var heard: [String] = []
    var cancellable = Set<AnyCancellable>()
    
    func tuneIn(to station: PassthroughSubject<String, Never>) {
        station
            .sink { str in
                self.heard.append(str)
            }
            .store(in: &cancellable)

    }
    
    func tuneOut() {
        cancellable
            .removeAll()
    }
}

// MARK: Tests (Challenge 2) — uncomment as you go
//
 let listener = NewsListener()
 newsStation.send("Cat stuck in tree")
 assert(listener.heard == [])                                   // not tuned in yet
 listener.tuneIn(to: newsStation)
 assert(listener.heard == [])                                   // old news is gone
 newsStation.send("Storm coming")
 newsStation.send("Roads closed")
 assert(listener.heard == ["Storm coming", "Roads closed"])     // hears new headlines
 listener.tuneOut()
 newsStation.send("All clear")
 assert(listener.heard == ["Storm coming", "Roads closed"])     // stopped listening
 print("Challenge 2 passed!")


// ============================================================
// MARK: - Challenge 3 (The Volume Dial): CurrentValueSubject
// ============================================================
/*
 Write a function. First subscribe to `dial`.
 Then send each number in `turns` through the dial, in order.

 Return every volume your subscriber received.
 The first one is the volume the dial was already set to.

 func watchDial(_ dial: CurrentValueSubject<Int, Never>, turns: [Int]) -> [Int]

 Hint: Hang on to your subscription while you turn the dial.
*/

// MARK: Pre-defined (do not modify)

let studioDial = CurrentValueSubject<Int, Never>(5)
// watchDial(studioDial, turns: [7, 3])  expected: [5, 7, 3]

// MARK: Your solution (Challenge 3)

func watchDial(_ dial: CurrentValueSubject<Int, Never>, turns: [Int]) -> [Int] {
    var cancellable = Set<AnyCancellable>()
    var array = [Int]()
    
    dial.sink { num in
        array.append(num)
    }
    .store(in: &cancellable)
    
    for turn in turns {
        dial.send(turn)
    }
    
    return array
}


// MARK: Tests (Challenge 3) — uncomment as you go

 assert(watchDial(studioDial, turns: [7, 3]) == [5, 7, 3])                    // starts with current value
 assert(studioDial.value == 3)                                                // dial remembers the last turn
 assert(watchDial(studioDial, turns: []) == [3])                              // no turns, still get current value
 assert(watchDial(CurrentValueSubject(0), turns: [10]) == [0, 10])            // fresh dial
 print("Challenge 3 passed!")


// ============================================================
// MARK: - Challenge 4 (The On Air Sign): @Published
// ============================================================
/*
 Write two classes.

 Studio (the publisher):
   var listenerCount: Int
       starts at 0, and announces every change

 OnAirSign (the subscriber):
   var isLit: Bool
   init(studio: Studio)
       subscribe to the studio's listenerCount
       keep the subscription in a Set<AnyCancellable> property

 The sign is lit whenever listenerCount is above 0.
 It must also be right the moment it is created.

 Hint: A $ gets you the publisher behind a property. Use the value your closure is given.
*/

// MARK: Pre-defined (do not modify)

// (No pre-defined data: you write both classes)

// MARK: Your solution (Challenge 4)

class Studio {
    @Published var listenerCount: Int = 0
}

class OnAirSign {
    var isLit: Bool = false
    var cancellable = Set<AnyCancellable>()
    
    init(studio: Studio) {
        studio.$listenerCount
            .sink { count in
                self.isLit = count > 0
            }
            .store(in: &cancellable)
    }
    
    
}

// MARK: Tests (Challenge 4) — uncomment as you go

 let studio = Studio()
 let sign = OnAirSign(studio: studio)
 assert(sign.isLit == false)                  // nobody listening
 studio.listenerCount = 12
 assert(sign.isLit == true)                   // listeners arrive
 studio.listenerCount = 1
 assert(sign.isLit == true)                   // one is enough
 studio.listenerCount = 0
 assert(sign.isLit == false)                  // everyone left
 let busyStudio = Studio()
 busyStudio.listenerCount = 3
 assert(OnAirSign(studio: busyStudio).isLit)  // already busy when the sign is made
 print("Challenge 4 passed!")


// ============================================================
// MARK: - Challenge 5 (The Request Line): tryMap + decode
// ============================================================
/*
 A listener requests a song. The server's answer arrives as a publisher.

 PART 1: the network call. Return a publisher. No sink here.

 func requestSong(_ response: AnyPublisher<MockResponse, Never>) -> AnyPublisher<String, Error>

 Use .tryMap to check the status code.
     If it is not 200, throw RequestError.badStatus with that code.
     If it is 200, pass the data along.

 Use .decode to turn the data into a Song.

 Your publisher sends only the song's title.

 Hint: Chaining makes a long, ugly type. There's a method that hides it.


 PART 2: the screen. Subscribe to the publisher from Part 1.

 Write a class called SongScreen with:

   var text: String
       starts as "Loading..."

   func load(_ request: AnyPublisher<String, Error>)
       subscribe to the request
       if it works, set text to the song's title
       if it fails, set text to "Request failed"

 Hint: A failure doesn't arrive as a value. Look at the completion.
*/

// MARK: Pre-defined (do not modify)

struct Song: Decodable {
    let title: String
    let plays: Int
}

struct MockResponse {
    let statusCode: Int
    let data: Data
}

enum RequestError: Error {
    case badStatus(Int)
}

// A pretend network call
func mockFetch(statusCode: Int, json: String) -> AnyPublisher<MockResponse, Never> {
    Just(MockResponse(statusCode: statusCode, data: Data(json.utf8)))
        .eraseToAnyPublisher()
}

let goodJSON = #"{ "title": "Neon Rain", "plays": 42 }"#
let missingFieldJSON = #"{ "title": "Neon Rain" }"#

// MARK: Your solution (Challenge 5)

func requestSong(_ response: AnyPublisher<MockResponse, Never>) -> AnyPublisher<String, Error> {
    return response
        .tryMap { response in
            let data = response.data
            let statusCode = response.statusCode
            
            guard statusCode == 200 else {
                throw RequestError.badStatus(response.statusCode)
            }
            
            return data
        }
        .decode(type: Song.self, decoder: JSONDecoder())
        .map{$0.title}
        .eraseToAnyPublisher()    
}

class SongScreen {
    var text: String = "Loading..."
    var cancellables = Set<AnyCancellable>()
    
    func load(_ request: AnyPublisher<String, Error>) {
        request
            .sink { completion in
                switch completion {
                case .finished: break
                case .failure:
                    self.text = "Request failed"
                }
            } receiveValue: { string in
                self.text = string
            }
            .store(in: &cancellables)
    }
}


// MARK: Tests (Challenge 5) — uncomment when both parts are written

 let screen = SongScreen()
 assert(screen.text == "Loading...")                                        // nothing loaded yet
 screen.load(requestSong(mockFetch(statusCode: 200, json: goodJSON)))
 assert(screen.text == "Neon Rain")                                         // success
 screen.load(requestSong(mockFetch(statusCode: 404, json: goodJSON)))
 assert(screen.text == "Request failed")                                    // bad status
 let otherScreen = SongScreen()
 otherScreen.load(requestSong(mockFetch(statusCode: 200, json: missingFieldJSON)))
 assert(otherScreen.text == "Request failed")                               // missing field
 print("Challenge 5 passed!")
