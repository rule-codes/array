import Array
import Buffer
import Buffer_Linear
import Buffer_Sharing
import Cardinal
import Memory
import Storage
import Tagged
import Testing

private typealias Column = Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Linear

private typealias Unique = __Array<Column>

private typealias Shared = __Array<Buffer<Column>.Shared>

@Suite
struct `Array Capacity Tests` {
    @Test
    func `init refuses a capacity whose bytes do not fit`() {
        #expect(throws: (any Swift.Error).self) { _ = try Unique(initialCapacity: .init(Tagged<Int, Cardinal>(UInt.max))).count }
        #expect(throws: (any Swift.Error).self) { _ = try Shared(initialCapacity: .init(Tagged<Int, Cardinal>(UInt.max))).count }
        #expect(throws: (any Swift.Error).self) { _ = try Unique(capacity: .init(Tagged<Int, Cardinal>(UInt.max))) { _ in }.count }
    }

    @Test
    func `growth refuses a capacity whose bytes do not fit`() {
        var unique = Unique()
        var shared = Shared()
        #expect(throws: (any Swift.Error).self) { unique.reserve(minimum: try .init(Tagged<Int, Cardinal>(UInt.max))) }
        #expect(throws: (any Swift.Error).self) { shared.reserve(minimum: try .init(Tagged<Int, Cardinal>(UInt.max))) }
        #expect(throws: (any Swift.Error).self) { unique.reallocate(capacity: try .init(Tagged<Int, Cardinal>(UInt.max))) }
        #expect(throws: (any Swift.Error).self) { shared.reallocate(capacity: try .init(Tagged<Int, Cardinal>(UInt.max))) }
        #expect(throws: (any Swift.Error).self) { _ = try unique.clone(capacity: .init(Tagged<Int, Cardinal>(UInt.max))).count }
        #expect(throws: (any Swift.Error).self) { unique.append(addingCapacity: try .init(Tagged<Int, Cardinal>(UInt.max))) { _ in } }
    }
}
