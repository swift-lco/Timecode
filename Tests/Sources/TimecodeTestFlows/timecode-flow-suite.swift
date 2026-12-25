import TestFlows

enum TimecodeFlowSuite {
    static let suite = TestSuite("timecode", title: "Timecode", tests: [
        ltcFlow,
    ])
}
