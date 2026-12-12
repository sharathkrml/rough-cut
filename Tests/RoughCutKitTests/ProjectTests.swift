import Testing
@testable import RoughCutKit

@Test func sampleProjectHangsTogether() {
    let project = Project.demo
    #expect(project.sources.count == 2)
    #expect(project.lines.count == 9)
    #expect(project.takeCount == 17)
}

@Test func chosenTakeBelongsToItsLine() {
    for line in Project.demo.lines {
        guard let chosen = line.chosen else { continue }
        #expect(line.takes.contains { $0.id == chosen })
    }
}

@Test func takesSpanSources() {
    // Line 3 was performed in both sessions.
    let line = Project.demo.current
    #expect(line.takes.count == 3)
    #expect(line.sourceCount == 2)
}

@Test func tieHasNoChosenTake() {
    for line in Project.demo.lines where line.decision == .tie {
        #expect(line.chosen == nil)
    }
}

@Test func timecodeFormats() {
    #expect(Timecode.short(192.4) == "03:12.4")
    #expect(Timecode.clock(512) == "8:32")
}
