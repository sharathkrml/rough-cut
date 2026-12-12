import RoughCutKit
import SwiftUI

struct ContentView: View {
    let project: Project

    var body: some View {
        VStack(spacing: 0) {
            TopBar(project: project)
            HRule()
            Workbench(project: project)
            HRule()
            HStack(spacing: 0) {
                TranscriptPane(project: project)
                VRule()
                SidePane(project: project)
                    .frame(width: 372)
            }
            .frame(maxHeight: .infinity)
            HRule()
            TimelinePane()
            HRule()
            StatusBar(project: project)
        }
        .background(Ed.bg)
    }
}

// MARK: - Top bar

struct TopBar: View {
    let project: Project

    var body: some View {
        HStack(spacing: Space.md) {
            Text(project.name)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Ed.text)
                .lineLimit(1)

            VRule().frame(height: 16)

            HStack(spacing: Space.sm) {
                ForEach(project.sources) { source in
                    HStack(spacing: 8) {
                        Image(systemName: "film")
                            .font(.system(size: 10))
                            .foregroundStyle(Ed.faint)
                        Text(source.name)
                            .font(.system(size: 11))
                            .foregroundStyle(Ed.text.opacity(0.85))
                        Text(Timecode.clock(source.duration))
                            .font(.system(size: 9.5, design: .monospaced))
                            .foregroundStyle(Ed.faint)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Ed.well, in: RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Ed.line))
                }
            }

            Spacer(minLength: Space.md)

            Text("\(project.takeCount) takes · \(project.lines.count) lines")
                .font(.system(size: 11))
                .foregroundStyle(Ed.dim)

            Button("Listen pass 2/7") {}
                .buttonStyle(.bordered)
                .controlSize(.small)
            Button("Export cut…") {}
                .buttonStyle(.bordered)
                .controlSize(.small)
            Button("Render 8:32") {}
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
        }
        .padding(.horizontal, Space.lg)
        .frame(height: 56)
        .background(Ed.panel)
    }
}

// MARK: - Workbench

struct Workbench: View {
    let project: Project

    private var line: Line { project.current }

    var body: some View {
        HStack(alignment: .top, spacing: Space.lg) {
            PreviewFrame()

            VStack(alignment: .leading, spacing: Space.sm) {
                HStack(spacing: Space.sm) {
                    Text("L\(line.number)")
                        .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                        .foregroundStyle(Ed.keep)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Ed.keep.opacity(0.12), in: RoundedRectangle(cornerRadius: 4))
                        .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Ed.keep.opacity(0.35)))
                    Text("“\(line.text)”")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(Ed.text)
                        .lineLimit(1)
                    Spacer(minLength: Space.sm)
                    Text("\(line.takes.count) takes · \(line.sourceCount) sources")
                        .font(.system(size: 10))
                        .foregroundStyle(Ed.faint)
                }

                VStack(spacing: 0) {
                    ForEach(line.takes) { take in
                        TakeRow(take: take,
                                source: project.source(take.source),
                                chosen: take.id == line.chosen)
                    }
                }

                Text(why(line))
                    .font(.system(size: 10))
                    .foregroundStyle(Ed.faint)
                    .lineLimit(2)

                Spacer(minLength: 0)

                HStack(spacing: Space.xl) {
                    Stat(value: "\(project.takeCount)", label: "takes found")
                    Stat(value: "\(project.lines.count)", label: "lines")
                    Stat(value: "\(project.openCount)", label: "open", tone: Ed.warn)
                    Stat(value: "2", label: "joins flagged")
                }
                .padding(.top, Space.sm)
                .overlay(alignment: .top) { HRule() }
            }
        }
        .padding(Space.lg)
        .frame(height: 216)
        .background(Ed.bg)
    }

    private func why(_ line: Line) -> String {
        if line.decision == .tie {
            return "A and B are within 0.02. Both are complete; pick on energy."
        }
        if line.decision == .retake {
            return "Only one take, and it stumbles at 04:21. Record this line again."
        }
        let best = line.chosenTake?.letter ?? "B"
        return "\(best) wins on completeness and word edges. C was matched by audio, 0.92 — the transcript heard “hello all, welcome”."
    }
}

struct TakeRow: View {
    let take: Take
    let source: Source?
    let chosen: Bool

    var body: some View {
        HStack(spacing: Space.sm) {
            Text(take.letter)
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(chosen ? Ed.keep : Ed.dim)
                .frame(width: 20, height: 20)
                .background(chosen ? Ed.keep.opacity(0.18) : Ed.panel2,
                            in: RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(chosen ? Ed.keep.opacity(0.5) : Ed.line2))

            Text("\(source?.short ?? "—") \(Timecode.short(take.start))")
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(Ed.faint)
                .frame(width: 88, alignment: .leading)

            Waveform(seed: take.start, tint: chosen ? Ed.keep : Ed.dim.opacity(0.55), phrases: false)
                .frame(width: 64, height: 20)

            Text(take.text)
                .font(.system(size: 12.5))
                .foregroundStyle(chosen ? Ed.text : Ed.text.opacity(0.70))
                .lineLimit(1)

            Spacer(minLength: Space.sm)

            Text(take.note)
                .font(.system(size: 10))
                .foregroundStyle(chosen ? Ed.keep : Ed.faint)
                .lineLimit(1)
        }
        .padding(.horizontal, Space.sm)
        .padding(.vertical, 4)
        .background(chosen ? Ed.keep.opacity(0.07) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 4))
        .overlay(alignment: .leading) {
            if chosen {
                Rectangle().fill(Ed.keep).frame(width: 2)
            }
        }
    }
}

struct PreviewFrame: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Ed.frameA, Ed.frameB], startPoint: .topLeading, endPoint: .bottomTrailing)
            RadialGradient(colors: [Ed.frameWarm, .clear],
                           center: UnitPoint(x: 0.28, y: 0.22),
                           startRadius: 4, endRadius: 220)
            RadialGradient(colors: [Ed.frameCool, .clear],
                           center: UnitPoint(x: 0.84, y: 0.82),
                           startRadius: 4, endRadius: 200)

            Ellipse()
                .fill(Ed.silhouette)
                .frame(width: 84, height: 96)
                .blur(radius: 14)

            Circle()
                .fill(.black.opacity(0.45))
                .frame(width: 36, height: 36)
                .overlay(Circle().strokeBorder(.white.opacity(0.16)))
                .overlay {
                    Image(systemName: "play.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(Ed.text)
                        .padding(.leading, 1)
                }

            VStack {
                Spacer()
                HStack(spacing: 8) {
                    Pill(text: "src 03:15.2")
                    Pill(text: "seq 01:12")
                    Spacer()
                }
                .padding(8)
            }
        }
        .frame(width: 320, height: 180)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Ed.line2))
    }
}

struct Pill: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 9, design: .monospaced))
            .foregroundStyle(Ed.text.opacity(0.8))
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(.black.opacity(0.5), in: RoundedRectangle(cornerRadius: 4))
            .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(.white.opacity(0.10)))
    }
}

struct Stat: View {
    let value: String
    let label: String
    var tone: Color = Ed.text

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(tone)
                .monospacedDigit()
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(Ed.faint)
        }
    }
}

// MARK: - Transcript

struct TranscriptPane: View {
    let project: Project

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Space.sm) {
                Text("Lines")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(Ed.text)
                Text("\(project.takeCount) takes across \(project.sources.count) sources")
                    .font(.system(size: 10))
                    .foregroundStyle(Ed.faint)
                Spacer()
            }
            .padding(.horizontal, Space.lg)
            .padding(.top, Space.md)
            .padding(.bottom, Space.sm)

            AuditionStrip(project: project)
                .padding(.horizontal, Space.lg)
                .padding(.bottom, Space.sm)

            HRule()

            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(project.lines) { line in
                        LineRow(line: line, selected: line.number == project.selectedLine)
                    }
                }
                .padding(.horizontal, Space.sm)
                .padding(.top, Space.sm)
                .padding(.bottom, Space.md)
            }
            .scrollIndicators(.automatic)
        }
    }
}

struct AuditionStrip: View {
    let project: Project

    private var line: Line { project.current }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: Space.sm) {
                Text("Audition strip")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(Ed.dim)
                Text("\(line.takes.count) takes · \(line.sourceCount) sources")
                    .font(.system(size: 10))
                    .foregroundStyle(Ed.faint)
                Spacer()
                Text("same line, back to back")
                    .font(.system(size: 10))
                    .foregroundStyle(Ed.faint)
            }

            HStack(spacing: 4) {
                ForEach(Array(line.takes.enumerated()), id: \.element.id) { index, take in
                    if index > 0, take.source != line.takes[index - 1].source {
                        FileBreak(source: project.source(take.source)?.short ?? "")
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Text(take.letter)
                                .font(.system(size: 9, weight: .medium, design: .monospaced))
                                .foregroundStyle(take.id == line.chosen ? Ed.keep : Ed.faint)
                            Text("\(project.source(take.source)?.short ?? "") \(Timecode.short(take.start))")
                                .font(.system(size: 9, design: .monospaced))
                                .foregroundStyle(Ed.faint)
                            Spacer(minLength: 0)
                        }
                        Waveform(seed: take.start, tint: take.id == line.chosen ? Ed.keep : Ed.dim.opacity(0.5),
                                 phrases: true)
                            .frame(height: 24)
                    }
                    .padding(8)
                    .frame(maxWidth: .infinity)
                    .background(take.id == line.chosen ? Ed.keep.opacity(0.10) : Ed.well,
                                in: RoundedRectangle(cornerRadius: 4))
                    .overlay(RoundedRectangle(cornerRadius: 4)
                        .strokeBorder(take.id == line.chosen ? Ed.keep.opacity(0.5) : Ed.line))
                }
            }
            .frame(height: 56)
        }
    }
}

struct FileBreak: View {
    let source: String

    var body: some View {
        VStack(spacing: 2) {
            Text(source)
                .font(.system(size: 8, weight: .medium, design: .monospaced))
                .foregroundStyle(Ed.warn)
            Rectangle().fill(Ed.warn.opacity(0.5)).frame(width: 1).frame(maxHeight: .infinity)
        }
        .frame(width: 16)
    }
}

struct LineRow: View {
    let line: Line
    let selected: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Space.sm) {
            Text("L\(line.number)")
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(selected ? Ed.keep : Ed.faint)
                .frame(width: 32, alignment: .leading)
                .padding(.top, 2)

            Text(Timecode.short(line.chosenTake?.start ?? line.takes[0].start))
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(Ed.faint)
                .frame(width: 52, alignment: .leading)
                .padding(.top, 2)

            Text(line.text)
                .font(.system(size: 12))
                .foregroundStyle(line.decision == .settled ? Ed.text.opacity(0.92) : Ed.text)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: Space.sm)

            Text("\(line.takes.count)×")
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(line.takes.count > 1 ? Ed.text.opacity(0.8) : Ed.faint)
                .frame(width: 20, alignment: .trailing)
                .padding(.top, 2)

            StatusDot(decision: line.decision)
                .padding(.top, 8)
        }
        .padding(.horizontal, Space.sm)
        .padding(.vertical, 4)
        .background(selected ? Palette.accent.opacity(0.10) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 4))
        .overlay(alignment: .leading) {
            if selected { Rectangle().fill(Palette.accent).frame(width: 2) }
        }
        .contentShape(Rectangle())
    }
}

struct StatusDot: View {
    let decision: Decision

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 8, height: 8)
    }

    private var color: Color {
        switch decision {
        case .settled: Ed.keep
        case .tie: Ed.warn
        case .retake: Ed.cut
        }
    }
}

// MARK: - Side pane

struct SidePane: View {
    let project: Project

    var body: some View {
        ScrollView {
        VStack(alignment: .leading, spacing: Space.md) {
            VStack(alignment: .leading, spacing: Space.sm) {
                HStack(spacing: Space.sm) {
                    Text("Line decisions")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(Ed.text)
                    Text("\(project.openCount) open")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(Ed.warn)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Ed.warn.opacity(0.12), in: RoundedRectangle(cornerRadius: 4))
                    Spacer()
                    Text("\(project.lines.count) lines")
                        .font(.system(size: 10))
                        .foregroundStyle(Ed.faint)
                }

                ForEach(project.lines.filter(\.isOpen)) { line in
                    DecisionRow(line: line, chosen: false)
                }
            }

            VStack(alignment: .leading, spacing: Space.sm) {
                HStack(spacing: Space.sm) {
                    Text("Joins to listen")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(Ed.text)
                    Text("2 of 7 left")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(Ed.warn)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Ed.warn.opacity(0.12), in: RoundedRectangle(cornerRadius: 4))
                    Spacer()
                }

                JoinRow(id: "J12", text: "editing. → It was to prove", chips: [("breath 180ms", .plain), ("−1.2dB", .plain)], heard: false)
                JoinRow(id: "J13", text: "Welcome. → I recorded", chips: [("hollow", .bad), ("gap 40ms", .plain)], heard: false)
                JoinRow(id: "J11", text: "the same intro. → And I cut", chips: [("listened · good", .ok)], heard: true)
            }

            VStack(alignment: .leading, spacing: Space.sm) {
                HStack(spacing: Space.sm) {
                    Text("Timing after re-cut")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(Ed.text)
                    Text("3 need review")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(Ed.warn)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Ed.warn.opacity(0.12), in: RoundedRectangle(cornerRadius: 4))
                    Spacer()
                    Text("11 re-checked")
                        .font(.system(size: 10))
                        .foregroundStyle(Ed.faint)
                }

                TimingRow(name: "Captions v2", note: "3 cues cross a join", tone: .bad, delta: "−2.4s", action: "Re-time")
                TimingRow(name: "Lower third", note: "1.4s early", tone: .warn, delta: "−1.4s", action: "Move")
                TimingRow(name: "B-roll 04", note: "out of sync", tone: .warn, delta: "−0.9s", action: "Align")
            }

            Spacer(minLength: 0)
        }
        .padding(Space.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Ed.panel.opacity(0.65))
    }
}

struct DecisionRow: View {
    let line: Line
    let chosen: Bool

    var body: some View {
        HStack(spacing: Space.sm) {
            Text("L\(line.number)")
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(Ed.faint)
                .frame(width: 24, alignment: .leading)

            VStack(alignment: .leading, spacing: 1) {
                Text("“\(line.text)”")
                    .font(.system(size: 11))
                    .foregroundStyle(Ed.text.opacity(0.92))
                    .lineLimit(1)
                Text(subtitle)
                    .font(.system(size: 9.5))
                    .foregroundStyle(Ed.faint)
                    .lineLimit(1)
            }

            Spacer(minLength: Space.sm)

            Chip(text: chip, tone: tone)
        }
        .padding(4)
        .background(Ed.panel, in: RoundedRectangle(cornerRadius: 4))
        .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(chosen ? Ed.keep.opacity(0.4) : Ed.line))
    }

    private var subtitle: String {
        if line.decision == .tie {
            return "\(line.takes.count) takes · 0.02 apart"
        }
        if line.decision == .retake {
            return "1 take · flub at 04:21"
        }
        let letter = line.chosenTake?.letter ?? "—"
        let score = line.chosenTake?.score ?? 0
        return "\(line.takes.count) takes · \(letter), \(String(format: "%.2f", score))"
    }

    private var chip: String {
        switch line.decision {
        case .settled: "chosen"
        case .tie: "tie"
        case .retake: "retake?"
        }
    }

    private var tone: Chip.Tone {
        switch line.decision {
        case .settled: .ok
        case .tie: .warn
        case .retake: .bad
        }
    }
}

struct TimingRow: View {
    let name: String
    let note: String
    let tone: Chip.Tone
    let delta: String
    let action: String?

    var body: some View {
        HStack(spacing: Space.sm) {
            Text(name)
                .font(.system(size: 10.5))
                .foregroundStyle(Ed.text.opacity(0.9))
                .frame(width: 80, alignment: .leading)
            Chip(text: note, tone: tone)
            Spacer(minLength: Space.sm)
            Text(delta)
                .font(.system(size: 9.5, design: .monospaced))
                .foregroundStyle(Ed.faint)
            if let action {
                Text(action)
                    .font(.system(size: 9.5))
                    .foregroundStyle(tone == .ok ? Ed.dim : Ed.warnText)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 1)
                    .background(Ed.panel2, in: RoundedRectangle(cornerRadius: 4))
                    .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Ed.line2))
            } else {
                Text("ok")
                    .font(.system(size: 9.5))
                    .foregroundStyle(Ed.okText)
                    .frame(width: 44, alignment: .trailing)
            }
        }
        .padding(.vertical, 2)
    }
}

struct JoinRow: View {
    let id: String
    let text: String
    let chips: [(String, Chip.Tone)]
    let heard: Bool

    var body: some View {
        HStack(spacing: Space.sm) {
            Button {} label: {
                Image(systemName: heard ? "checkmark" : "play.fill")
                    .font(.system(size: 8))
                    .foregroundStyle(heard ? Ed.keep : Ed.text.opacity(0.85))
                    .frame(width: 20, height: 20)
                    .background(Ed.panel2, in: RoundedRectangle(cornerRadius: 4))
                    .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Ed.line2))
            }
            .buttonStyle(.plain)

            ZStack {
                Waveform(seed: Double(id.count * 7), tint: Ed.dim.opacity(0.6), phrases: false)
                Rectangle().fill(Palette.accent).frame(width: 1)
            }
            .frame(width: 40, height: 16)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(id)
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(Ed.faint)
                    Text(text)
                        .font(.system(size: 10))
                        .foregroundStyle(Ed.dim)
                        .lineLimit(1)
                }
                HStack(spacing: 4) {
                    ForEach(Array(chips.enumerated()), id: \.offset) { _, chip in
                        Chip(text: chip.0, tone: chip.1)
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(4)
        .background(Ed.panel, in: RoundedRectangle(cornerRadius: 4))
        .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Ed.line))
    }
}

struct Chip: View {
    enum Tone { case plain, bad, warn, ok }

    let text: String
    var tone: Tone = .plain

    var body: some View {
        Text(text)
            .font(.system(size: 9))
            .foregroundStyle(foreground)
            .lineLimit(1)
            .padding(.horizontal, 4)
            .padding(.vertical, 1)
            .background(background, in: RoundedRectangle(cornerRadius: 4))
            .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(border))
    }

    private var foreground: Color {
        switch tone {
        case .plain: Ed.dim
        case .bad: Ed.badText
        case .warn: Ed.warnText
        case .ok: Ed.okText
        }
    }

    private var background: Color {
        switch tone {
        case .plain: Ed.panel2
        case .bad: Ed.badFill
        case .warn: Ed.warnFill
        case .ok: Ed.okFill
        }
    }

    private var border: Color {
        switch tone {
        case .plain: Ed.line2
        case .bad: Ed.badEdge
        case .warn: Ed.warnEdge
        case .ok: Ed.okEdge
        }
    }
}

// MARK: - Timeline

struct TimelinePane: View {
    private let vClips: [(Double, Double, Bool)] = [
        (0, 0.08, false), (0.084, 0.06, false), (0.148, 0.11, false), (0.262, 0.09, false),
        (0.356, 0.07, false), (0.429, 0.06, true), (0.492, 0.12, false), (0.616, 0.10, false),
        (0.72, 0.265, false),
    ]
    private let aClips: [(Double, Double, Bool)] = [(0, 0.418, false), (0.423, 0.29, false), (0.716, 0.284, false)]
    private let cClips: [(Double, Double, Bool)] = [
        (0, 0.12, false), (0.13, 0.14, true), (0.275, 0.13, false),
        (0.41, 0.17, false), (0.584, 0.13, false), (0.72, 0.19, false),
    ]
    private let mClips: [(Double, Double, Bool)] = [(0, 0.55, false), (0.56, 0.40, false)]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: Space.sm) {
                Text("Sequence")
                    .font(.system(size: 10.5))
                    .foregroundStyle(Ed.faint)
                Text("v3 · 9 ranges from 2 sources")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(Palette.accentText)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(Palette.accent.opacity(0.14), in: RoundedRectangle(cornerRadius: 4))
                Spacer()
                Text("8:32 · 23.98 fps")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(Ed.faint)
            }

            Ruler()

            Lane(label: "V1", clips: vClips, kind: .video)
            Lane(label: "A1", clips: aClips, kind: .audio)
            Lane(label: "C1", clips: cClips, kind: .caption)
            Lane(label: "M1", clips: mClips, kind: .music)
        }
        .padding(.horizontal, Space.lg)
        .padding(.vertical, Space.md)
        .background(Ed.panel)
    }
}

struct Ruler: View {
    private let marks = ["0:00", "1:40", "3:20", "5:00", "6:40", "8:32"]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(marks, id: \.self) { mark in
                Text(mark)
                    .font(.system(size: 8.5, design: .monospaced))
                    .foregroundStyle(Ed.faint.opacity(0.8))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.leading, 28)
        .frame(height: 12)
    }
}

struct Lane: View {
    enum Kind { case video, audio, caption, music }

    let label: String
    let clips: [(Double, Double, Bool)]
    let kind: Kind

    var body: some View {
        HStack(spacing: Space.sm) {
            Text(label)
                .font(.system(size: 8.5, design: .monospaced))
                .foregroundStyle(Ed.faint)
                .frame(width: 20, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .topLeading) {
                    Rectangle().fill(Ed.well)
                    ForEach(Array(clips.enumerated()), id: \.offset) { _, clip in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(clip.2 ? fillBad : fill)
                            .overlay(RoundedRectangle(cornerRadius: 2)
                                .strokeBorder(clip.2 ? edgeBad : edge))
                            .frame(width: max(2, geo.size.width * clip.1), height: 16)
                            .padding(.leading, geo.size.width * clip.0)
                    }
                    Rectangle()
                        .fill(Palette.accent)
                        .frame(width: 1)
                        .padding(.leading, geo.size.width * 0.44)
                }
            }
            .frame(height: 16)
        }
        .frame(height: 20)
    }

    private var fill: Color {
        switch kind {
        case .video: Ed.clip
        case .audio: Ed.clipAudio
        case .caption: Ed.clipCaption
        case .music: Ed.clipMusic
        }
    }

    private var edge: Color {
        switch kind {
        case .video: Ed.clipEdge
        case .audio: Ed.clipAudioEdge
        case .caption: Ed.clipCaptionEdge
        case .music: Ed.clipMusicEdge
        }
    }

    private var fillBad: Color { Ed.clipBad }
    private var edgeBad: Color { Ed.clipBadEdge }
}

// MARK: - Status

struct StatusBar: View {
    let project: Project

    var body: some View {
        HStack(spacing: Space.md) {
            Text("\(project.sources.count) sources · takes matched by words + audio")
            Text("\(project.takeCount)/\(project.takeCount) word edges verified")
            Spacer()
            Text("join −0.4 dB avg · peak −1.0 dBFS")
        }
        .font(.system(size: 9, design: .monospaced))
        .foregroundStyle(Ed.faint)
        .padding(.horizontal, Space.lg)
        .frame(height: 24)
        .background(Ed.well)
    }
}

// MARK: - Small parts

struct Waveform: View {
    var seed: Double
    var tint: Color
    var phrases: Bool = true

    var body: some View {
        Canvas { context, size in
            var rng = SeededRNG(seed)
            let step: CGFloat = 3
            let count = max(Int(size.width / step), 4)
            for i in 0..<count {
                let t = Double(i) / Double(count)
                let env: Double
                if phrases {
                    let hump = sin(Double.pi * t * 4.2)
                    env = hump > 0 ? 0.35 + 0.65 * hump : 0.08
                } else {
                    env = 0.35 + 0.65 * sin(Double.pi * t)
                }
                let h = (0.20 + 0.80 * Double.random(in: 0...1, using: &rng)) * env
                let height = max(1, CGFloat(h) * size.height)
                let rect = CGRect(x: CGFloat(i) * step,
                                  y: (size.height - height) / 2,
                                  width: 2, height: height)
                context.fill(Path(rect), with: .color(tint))
            }
        }
    }
}

struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64

    init(_ seed: Double) {
        state = UInt64(max(0, seed) * 1_000) ^ 0x9E37_79B9_7F4A_7C15
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

struct HRule: View {
    var body: some View { Rectangle().fill(Ed.line).frame(height: 1) }
}

struct VRule: View {
    var body: some View { Rectangle().fill(Ed.line).frame(width: 1) }
}
