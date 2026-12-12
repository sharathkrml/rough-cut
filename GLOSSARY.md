# Rough Cut

A Mac editor that turns one continuous recording into a finished cut, then keeps
everything timed to it honest when the cut changes.

## Language

**Source**:
One continuous recording imported into a project: its picture, its audio, and its transcript.
A **Source** contains every **Take**; it is never itself a take.
_Avoid_: Clip, file, footage

**Line**:
One intended passage of what is being said, usually a sentence or two. The unit a person chooses and cuts.
_Avoid_: Paragraph, segment, beat

**Take**:
One performance of a **Line** inside a **Source**. A **Line** may have several **Takes**, recorded back to back in the same **Source**.
_Avoid_: Attempt, version, reading

**Selection**:
The span of a **Source** that the **Sequence** keeps: the chosen **Take** of a **Line**, trimmed to word edges.
_Avoid_: Clip, in/out, range

**Cut**:
The removal of everything between two **Selections**.
_Avoid_: Edit, trim, delete

**Join**:
The seam a **Cut** leaves between two **Selections**. A **Join** is heard, not just measured.
_Avoid_: Transition, splice point, edit point

**Sequence**:
The ordered result of all **Selections** and **Cuts**.
_Avoid_: Timeline, program, output
