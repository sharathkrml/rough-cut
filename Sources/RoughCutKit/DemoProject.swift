import Foundation

extension Project {
    /// Sample data for snapshots and the first run. Two Sources, nine Lines,
    /// seventeen Takes: the same lines performed again in a second session.
    public static let demo: Project = {
        let s14 = Source(id: "s14", name: "session-014.mov", short: "S14", duration: 761)
        let s15 = Source(id: "s15", name: "session-015.mov", short: "S15", duration: 558)

        func take(_ id: String, _ letter: String, _ source: Source, _ start: Double,
                  _ seconds: Double, _ text: String, _ note: String,
                  _ score: Double, _ state: TakeState) -> Take {
            Take(id: id, letter: letter, source: source.id, start: start, end: start + seconds,
                 text: text, note: note, score: score, state: state)
        }

        let lines: [Line] = [
            Line(id: "l1", number: 1,
                 text: "You know, the reason I started this channel — uh — was not to teach editing.",
                 takes: [take("l1a", "A", s14, 41.9, 6.4, "You know, the reason I started this channel…",
                              "clean", 0.91, .clean)],
                 chosen: "l1a", decision: .settled),

            Line(id: "l2", number: 2,
                 text: "It was to prove that a rough cut can carry a story on its own.",
                 takes: [
                    take("l2a", "A", s14, 47.0, 5.2, "It was to prove that a rough cut…",
                         "drops “story”", 0.74, .rushed),
                    take("l2b", "B", s14, 52.6, 6.1, "It was to prove that a rough cut…",
                         "clean", 0.93, .clean),
                 ],
                 chosen: "l2b", decision: .settled),

            Line(id: "l3", number: 3,
                 text: "Hello, all. Welcome.",
                 takes: [
                    take("l3a", "A", s14, 192.4, 1.7, "Hello, all. Welcome.",
                         "rushed entry", 0.71, .rushed),
                    take("l3b", "B", s14, 194.6, 2.3, "Hello, all. Welcome.",
                         "clean", 0.94, .clean),
                    take("l3c", "C", s15, 64.2, 2.8, "Hello all — welcome.",
                         "restarts on “welcome”", 0.62, .restart),
                 ],
                 chosen: "l3b", decision: .settled),

            Line(id: "l4", number: 4,
                 text: "I recorded eleven takes of the same intro.",
                 takes: [take("l4a", "A", s14, 201.4, 4.1, "I recorded eleven takes…",
                              "clean", 0.88, .clean)],
                 chosen: "l4a", decision: .settled),

            Line(id: "l5", number: 5,
                 text: "And I cut all of them with the same rule: keep the setup, keep the joke, lose the rest.",
                 takes: [
                    take("l5a", "A", s14, 207.8, 6.8, "And I cut all of them…",
                         "clean", 0.90, .clean),
                    take("l5b", "B", s15, 118.0, 7.2, "And I cut all of them…",
                         "heavier room", 0.79, .unverified),
                 ],
                 chosen: "l5a", decision: .settled),

            Line(id: "l6", number: 6,
                 text: "That is the whole trick.",
                 takes: [
                    take("l6a", "A", s14, 231.0, 2.6, "That is the whole trick.",
                         "steady", 0.86, .tie),
                    take("l6b", "B", s15, 141.5, 2.5, "That is the whole trick.",
                         "brighter", 0.85, .tie),
                 ],
                 chosen: nil, decision: .tie),

            Line(id: "l7", number: 7,
                 text: "Nothing else changes.",
                 takes: [take("l7a", "A", s14, 244.2, 2.2, "Nothing else changes.",
                              "clean", 0.84, .clean)],
                 chosen: "l7a", decision: .settled),

            Line(id: "l8", number: 8,
                 text: "Eleven takes, one rule.",
                 takes: [take("l8a", "A", s15, 261.0, 3.4, "Eleven takes, one— rule.",
                              "flub at 04:21", 0.58, .flub)],
                 chosen: "l8a", decision: .retake),

            Line(id: "l9", number: 9,
                 text: "Let's get into it.",
                 takes: [
                    take("l9a", "A", s14, 302.0, 1.9, "Let's get into it.", "flat", 0.66, .rushed),
                    take("l9b", "B", s14, 309.5, 2.1, "Let's get into it.", "up, clean", 0.81, .clean),
                    take("l9c", "C", s15, 300.0, 2.0, "Let's get into it.", "clean", 0.89, .clean),
                    take("l9d", "D", s15, 306.4, 2.4, "Let's get into— it.", "stumble", 0.55, .restart),
                 ],
                 chosen: "l9c", decision: .settled),
        ]

        return Project(name: "Session 014 — channel intro",
                       sources: [s14, s15], lines: lines, selectedLine: 3)
    }()
}
