import Testing
@testable import ObservedPropertyWrapper

class TestObject {
    @Observed var property: String = "Test"
}

@Test func testValuesObserver() async throws {
    let obj = TestObject()

    var received = false
    let cancellable = obj.$property.values.sink { property in
        received = true
        #expect(obj.property == property)
        #expect(property == "Test2")
    }

    defer { _ = cancellable } // keep alive during test

    obj.property = "Test2"
    #expect(received)
}

@Test func testChangesObserver() async throws {
    let obj = TestObject()

    var received = false
    let cancellable = obj.$property.changes.sink { changes in
        received = true
        #expect(obj.property == changes.new)
        #expect(changes.old == "Test")
        #expect(changes.new == "Test2")
    }

    defer { _ = cancellable } // keep alive during test

    obj.property = "Test2"
    #expect(received)
}

@Test func testValuesObserverWithInitialOption() async throws {
    let obj = TestObject()

    var receivedCount = 0
    let cancellable = obj.$property.values(initial: true).sink { property in
        receivedCount += 1

        #expect(obj.property == property)

        switch receivedCount {
        case 1:
            #expect(property == "Test")
        case 2:
            #expect(property == "Test2")
        default:
            #expect(Bool(false), "Expected observer to be called exactly two times, got \(String(describing: receivedCount))")
        }
    }

    defer { _ = cancellable } // keep alive during test

    #expect(receivedCount == 1)
    obj.property = "Test2"
    #expect(receivedCount == 2)
}

@Test func testChangesObserverWithInitialOption() async throws {
    let obj = TestObject()

    var receivedCount = 0
    let cancellable = obj.$property.changes(initial: true).sink { changes in
        receivedCount += 1

        #expect(obj.property == changes.new)

        switch receivedCount {
        case 1:
            #expect(changes.old == "Test")
            #expect(changes.new == "Test")
        case 2:
            #expect(changes.old == "Test")
            #expect(changes.new == "Test2")
        default:
            #expect(Bool(false), "Expected observer to be called exactly two times, got \(String(describing: receivedCount))")
        }
    }

    defer { _ = cancellable } // keep alive during test

    #expect(receivedCount == 1)
    obj.property = "Test2"
    #expect(receivedCount == 2)
}
