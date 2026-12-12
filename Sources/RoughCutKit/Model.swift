import Foundation

/// One continuous recording imported into a project. It contains every Take;
/// it is never itself a take.
public struct Source: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let short: String
    public let duration: Double

    public init(id: String, name: String, short: String, duration: Double) {
        self.id = id
        self.name = name
        self.short = short
        self.duration = duration
    }
}

public enum TakeState: String, Hashable, Sendable {
    case clean, rushed, restart, flub, tie, unverified
}

/// One performance of a Line inside a Source.
public struct Take: Identifiable, Hashable, Sendable {
    public let id: String
    public let letter: String
    public let source: String
    public let start: Double
    public let end: Double
    public let text: String
    public let note: String
    public let score: Double
    public let state: TakeState

    public init(id: String, letter: String, source: String, start: Double, end: Double,
                text: String, note: String, score: Double, state: TakeState) {
        self.id = id
        self.letter = letter
        self.source = source
        self.start = start
        self.end = end
        self.text = text
        self.note = note
        self.score = score
        self.state = state
    }
}

public enum Decision: String, Hashable, Sendable {
    /// One Take is chosen.
    case settled
    /// Two Takes are too close to call.
    case tie
    /// The only Take has a flub and wants a retake.
    case retake
}

/// One intended passage of what is being said: the unit a person chooses and cuts.
public struct Line: Identifiable, Hashable, Sendable {
    public let id: String
    public let number: Int
    public let text: String
    public let takes: [Take]
    public let chosen: String?
    public let decision: Decision

    public init(id: String, number: Int, text: String, takes: [Take],
                chosen: String?, decision: Decision) {
        self.id = id
        self.number = number
        self.text = text
        self.takes = takes
        self.chosen = chosen
        self.decision = decision
    }

    public var chosenTake: Take? { takes.first { $0.id == chosen } }
    public var isOpen: Bool { decision != .settled }
    public var sourceCount: Int { Set(takes.map(\.source)).count }
}

public struct Project: Hashable, Sendable {
    public let name: String
    public let sources: [Source]
    public let lines: [Line]
    public let selectedLine: Int

    public init(name: String, sources: [Source], lines: [Line], selectedLine: Int) {
        self.name = name
        self.sources = sources
        self.lines = lines
        self.selectedLine = selectedLine
    }

    public var takeCount: Int { lines.reduce(0) { $0 + $1.takes.count } }
    public var openCount: Int { lines.filter(\.isOpen).count }
    public var current: Line { lines.first { $0.number == selectedLine } ?? lines[0] }

    public func source(_ id: String) -> Source? { sources.first { $0.id == id } }
}

public enum Timecode {
    /// 03:12.4
    public static func short(_ seconds: Double) -> String {
        let m = Int(seconds) / 60
        let s = seconds - Double(m * 60)
        return String(format: "%02d:%04.1f", m, s)
    }

    /// 8:32
    public static func clock(_ seconds: Double) -> String {
        let m = Int(seconds) / 60
        let s = Int(seconds) % 60
        return String(format: "%d:%02d", m, s)
    }
}
