import Array
import Buffer
import Buffer_Linear
import Buffer_Sharing
import Index
import Memory
import Ordinal
import Standard_Library_Extensions_Test_Support
import Storage
import Tagged
import Testing

private final class Log {
    var destroyed: [Int] = []
}

private struct Item: ~Copyable {
    let id: Int
    var value: Int
    let log: Log
    init(_ id: Int, value: Int = 0, log: Log = Log()) {
        self.id = id
        self.value = value
        self.log = log
    }
    deinit { log.destroyed.append(id) }
}

private typealias HeapColumn<E: ~Copyable> =
    Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear

private typealias SharedColumn<E: ~Copyable> = Buffer<HeapColumn<E>>.Shared

private typealias MoveArray<E: ~Copyable> = __Array<HeapColumn<E>>

private typealias CoWArray<E: ~Copyable> = __Array<SharedColumn<E>>

private func latticeSum<C: Collection.`Protocol` & ~Copyable>(_ c: borrowing C) -> Int
where C.Element == Item, C.Index == Index<Item> {
    var total = 0
    var i = c.startIndex
    while i < c.endIndex {
        total += c[i].value
        i = c.index(after: i)
    }
    return total
}

@Suite
struct `Array Tests` {

    @Suite struct Unit {
        @Test
        func `direct column constructs empty with capacity`() {
            let a = MoveArray<Int>(initialCapacity: .init(clamping: 4))
            let isEmpty = a.isEmpty
            let count = a.count
            #expect(isEmpty)
            #expect(count == Index<Int>.Count(0))
            let capacityOK = a.capacity >= Index<Int>.Count(4)
            #expect(capacityOK)
            let free = a.freeCapacity
            #expect(free == a.capacity)
        }

        @Test
        func `swap exchanges elements in place`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 3))
            a.append(1)
            a.append(2)
            a.append(3)
            let swapped = a.swap(at: 0, with: 2)
            #expect(swapped)
            let e0 = a[0]
            let e2 = a[2]
            #expect(e0 == 3)
            #expect(e2 == 1)
            let kept = a.swap(at: 1, with: 1)
            #expect(kept)
            let e1 = a[1]
            #expect(e1 == 2)
        }

        @Test
        func `drain consumes front-to-back and empties the array`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 3))
            a.append(7)
            a.append(8)
            a.append(9)
            var seen: [Int] = []
            a.drain { seen.append($0) }
            #expect(seen == [7, 8, 9])
            let isEmpty = a.isEmpty
            #expect(isEmpty)
        }

        @Test
        func `pinned clone copies the direct column into fresh storage`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 2))
            a.append(4)
            a.append(5)
            var c = a.clone()
            c[0] = 40
            let a0 = a[0]
            let c0 = c[0]
            #expect(a0 == 4)
            #expect(c0 == 40)
            let cCount = c.count
            #expect(cCount == Index<Int>.Count(2))
        }
    }

    @Suite struct `Edge Case` {
        @Test
        func `shared column constructs empty with capacity`() {
            let a = CoWArray<Int>(initialCapacity: .init(clamping: 4))
            let isEmpty = a.isEmpty
            #expect(isEmpty)
            let capacityOK = a.capacity >= Index<Int>.Count(4)
            #expect(capacityOK)
        }

        @Test
        func `shared column appends and reads; copies share until mutation`() {
            var a = CoWArray<Int>(initialCapacity: .init(clamping: 2))
            a.append(1)
            a.append(2)
            let b = a
            let bCount = b.count
            #expect(bCount == Index<Int>.Count(2))
            a.append(3)
            let aCount = a.count
            let bCount2 = b.count
            #expect(aCount == Index<Int>.Count(3))
            #expect(bCount2 == Index<Int>.Count(2))
        }

        @Test
        func `the seam mutation gate makes the generic subscript CoW-correct`() {
            var a = CoWArray<Int>(initialCapacity: .init(clamping: 2))
            a.append(1)
            a.append(2)
            let b = a
            a[0] = 100
            let aSees = a[0]
            let bSees = b[0]
            #expect(aSees == 100)
            #expect(bSees == 1)
        }

        @Test
        func `remove(at:) on the shared column diverges from siblings`() {
            var a = CoWArray<Int>(initialCapacity: .init(clamping: 4))
            a.append(1)
            a.append(2)
            a.append(3)
            let b = a
            let removed = a.remove(at: 0)
            #expect(removed == 1)
            let aCount = a.count
            let bCount = b.count
            #expect(aCount == Index<Int>.Count(2))
            #expect(bCount == Index<Int>.Count(3))
            let a0 = a[0]
            let b0 = b[0]
            #expect(a0 == 2)
            #expect(b0 == 1)
        }

        @Test
        func `swap on a shared column detaches from siblings first`() {
            var a = CoWArray<Int>(initialCapacity: .init(clamping: 3))
            a.append(1)
            a.append(2)
            a.append(3)
            let b = a
            let swapped = a.swap(at: 0, with: 2)
            #expect(swapped)
            let a0 = a[0]
            let a2 = a[2]
            let b0 = b[0]
            let b2 = b[2]
            #expect(a0 == 3)
            #expect(a2 == 1)
            #expect(b0 == 1)
            #expect(b2 == 3)
        }

        @Test
        func `drain on a shared column detaches from siblings first`() {
            var a = CoWArray<Int>(initialCapacity: .init(clamping: 2))
            a.append(5)
            a.append(6)
            let b = a
            var seen: [Int] = []
            a.drain { seen.append($0) }
            #expect(seen == [5, 6])
            let aEmpty = a.isEmpty
            let bCount = b.count
            #expect(aEmpty)
            #expect(bCount == Index<Int>.Count(2))
        }

        @Test
        func `removeAll on both columns; capacity .kept preserves slots`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 4))
            a.append(1)
            a.append(2)
            a.removeAll(capacity: .kept)
            let aEmpty = a.isEmpty
            #expect(aEmpty)
            let aCapacityKept = a.capacity >= Index<Int>.Count(4)
            #expect(aCapacityKept)

            var c = CoWArray<Int>(initialCapacity: .init(clamping: 4))
            c.append(1)
            let d = c
            c.removeAll()
            let cEmpty = c.isEmpty
            let dCount = d.count
            #expect(cEmpty)
            #expect(dCount == Index<Int>.Count(1))
        }

        @Test
        func `removeAll with capacity .released gives the storage back; .kept on the shared column keeps it`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 4))
            a.append(1)
            a.removeAll(capacity: .released)
            let aEmpty = a.isEmpty
            #expect(aEmpty)
            let aCapacity = a.capacity
            #expect(aCapacity == .zero)

            var c = CoWArray<Int>(initialCapacity: .init(clamping: 4))
            c.append(1)
            let d = c
            c.removeAll(capacity: .kept)
            let cEmpty = c.isEmpty
            let cCapacityKept = c.capacity >= Index<Int>.Count(4)
            let dCount = d.count
            #expect(cEmpty)
            #expect(cCapacityKept)
            #expect(dCount == Index<Int>.Count(1))
        }

        @Test
        func `move-only shared column appends while unique`() {
            var a = CoWArray<Item>(initialCapacity: .init(clamping: 1))
            a.append(Item(1, value: 10))
            a.append(Item(2, value: 20))
            let count = a.count
            #expect(count == Index<Item>.Count(2))
            let v1 = a.withElement(at: 1) { $0.value }
            #expect(v1 == 20)
        }

        @Test
        func `a shared array made where the element need not be copyable is copied on a write`() {
            func made<E: ~Copyable>(of _: E.Type) -> CoWArray<E> { CoWArray<E>(initialCapacity: .init(clamping: 2)) }
            var a = made(of: Int.self)
            a.append(1)
            let b = a
            a.append(2)
            #expect([a[0], a[1]] == [1, 2])
            #expect(b.count == Index<Int>.Count(1))
            #expect(b[0] == 1)
        }

        @Test
        func `a shared array of elements that cannot be copied reads, removes and drains them`() {
            var a = CoWArray<Item>(initialCapacity: .init(clamping: 2))
            for id in 1...4 { a.append(Item(id)) }
            guard let first = a.remove(at: 0), let last = a.pop() else {
                Issue.record("an array of four elements gave none")
                return
            }
            let ids = [first.id, last.id]
            #expect(ids == [1, 4])
            let swapped = a.swap(at: 0, with: 1)
            #expect(swapped)
            let total = latticeSum(a)
            #expect(total == 0)
            var seen: [Int] = []
            a.drain { seen.append($0.id) }
            #expect(seen == [3, 2])
        }

        @Test
        func `generic clone always detaches the CoW column`() {
            var a = CoWArray<Int>(initialCapacity: .init(clamping: 2))
            a.append(1)
            a.append(2)
            var c = a.clone()
            c[0] = 99
            let a0 = a[0]
            let c0 = c[0]
            #expect(a0 == 1)
            #expect(c0 == 99)
        }

        @Test
        func `pop on an empty array gives nil on both columns`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 2))
            let none = a.pop()
            #expect(none == nil)
            var c = CoWArray<Int>(initialCapacity: .init(clamping: 2))
            c.append(1)
            let only = c.pop()
            #expect(only == 1)
            let after = c.pop()
            #expect(after == nil)
        }

        @Test
        func `remove, swap and withElement refuse the position at the count and leave the array as it was`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 4))
            a.append(1)
            a.append(2)
            let removed = a.remove(at: 2)
            #expect(removed == nil)
            let right = a.swap(at: 0, with: 2)
            #expect(!right)
            let left = a.swap(at: 2, with: 0)
            #expect(!left)
            let seen = a.withElement(at: 2) { $0 }
            #expect(seen == nil)
            let kept = [a[0], a[1]]
            #expect(kept == [1, 2])
            let count = a.count
            #expect(count == Index<Int>.Count(2))
        }

        @Test
        func `an offset that leads before the first position gives nil`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 2))
            a.append(1)
            let before = a.element(at: 0, offsetBy: -1)
            #expect(before == nil)
        }

        @Test
        func `pop on a shared column leaves its sibling whole`() {
            var a = CoWArray<Int>(initialCapacity: .init(clamping: 2))
            a.append(1)
            a.append(2)
            let b = a
            let popped = a.pop()
            #expect(popped == 2)
            #expect(b.count == Index<Int>.Count(2))
            #expect(b[1] == 2)
        }

        @Test
        func `a clone has storage of its own before anything is written`() {
            func address(of array: CoWArray<Int>) -> UInt {
                array.withSpan { span in
                    span.withUnsafeBufferPointer { UInt(bitPattern: $0.baseAddress) }
                }
            }
            var a = CoWArray<Int>(initialCapacity: .init(clamping: 2))
            a.append(1)
            let copy = a
            #expect(address(of: copy) == address(of: a))
            let clone = a.clone()
            #expect(address(of: clone) != address(of: a))
            #expect(clone == a)
        }

        @Test(.hang)
        func `reading the position at the count stops the process`() async {
            await #expect(processExitsWith: .failure) {
                var a = MoveArray<Int>(initialCapacity: .init(clamping: 4))
                a.append(1)
                let value = a[1]
                #expect(value == value)
            }
        }

        @Test(.hang)
        func `writing the position at the count stops the process`() async {
            await #expect(processExitsWith: .failure) {
                var a = MoveArray<Int>(initialCapacity: .init(clamping: 4))
                a.append(1)
                a[1] = 2
            }
        }

        @Test(.hang)
        func `the index before the start stops the process`() async {
            await #expect(processExitsWith: .failure) {
                let a = MoveArray<Int>(initialCapacity: .init(clamping: 4))
                let before = a.index(before: a.startIndex)
                #expect(before == a.startIndex)
            }
        }

        @Test
        func `sendable composes through both columns`() {
            let a = MoveArray<Int>(initialCapacity: .init(clamping: 1))
            requireSendable(a)
            let b = CoWArray<Int>(initialCapacity: .init(clamping: 1))
            requireSendable(b)
            #expect(Bool(true))
        }
    }

    @Suite struct Integration {
        @Test
        func `direct column appends, reads, and writes through the gated subscript`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 2))
            a.append(10)
            a.append(20)
            a.append(30)
            let count = a.count
            #expect(count == Index<Int>.Count(3))
            let e1 = a[1]
            #expect(e1 == 20)
            a[1] = 25
            let e1b = a[1]
            #expect(e1b == 25)
            let opt = a.element(at: 2)
            #expect(opt == 30)
            let beyond = a.element(at: 3)
            #expect(beyond == nil)
            let viaClosure = a.withElement(at: 0) { $0 * 2 }
            #expect(viaClosure == 20)
        }

        @Test
        func `pop and remove(at:) shift correctly on the direct column`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 4))
            a.append(1)
            a.append(2)
            a.append(3)
            a.append(4)
            let last = a.pop()
            #expect(last == 4)
            let removed = a.remove(at: 1)
            #expect(removed == 2)
            let count = a.count
            #expect(count == Index<Int>.Count(2))
            let e0 = a[0]
            let e1 = a[1]
            #expect(e0 == 1)
            #expect(e1 == 3)
        }

        @Test
        func `remove(at:) sweeps every removal order on a growing column without corrupting order`()
            throws
        {
            let size = 12

            for startOffset in 0..<size {

                for stride in 1...5 {
                    var a = MoveArray<Int>(initialCapacity: .init(clamping: try Index<Int>.Count(size)))
                    var model: [Int] = Swift::Array(0..<size)
                    for value in model {
                        a.append(value)
                    }
                    var offset = startOffset
                    while !model.isEmpty {
                        let idx = offset % model.count
                        let removed = a.remove(at: Index<Int>(Ordinal(UInt(idx))))
                        let expected = model.remove(at: idx)
                        #expect(removed == expected)
                        let survivorCount = a.count
                        let expectedCount = try Index<Int>.Count(model.count)
                        #expect(survivorCount == expectedCount)
                        for position in model.indices {
                            let survivor = a[Index<Int>(Ordinal(UInt(position)))]
                            #expect(survivor == model[position])
                        }
                        offset += stride
                    }
                }
            }
        }

        @Test
        func `drain sweeps every size under growth and mixed prior operations`() {
            for size in 0...12 {
                var a = MoveArray<Int>(initialCapacity: .init(clamping: 2))
                var model: [Int] = Swift::Array(0..<size)
                for value in model {
                    a.append(value)
                }

                if !model.isEmpty {
                    let popped = a.pop()
                    #expect(popped == model.removeLast())
                }
                if model.count > 1 {
                    let removed = a.remove(at: Index<Int>(Ordinal(UInt(model.count / 2))))
                    let expected = model.remove(at: model.count / 2)
                    #expect(removed == expected)
                }
                if model.count > 1 {
                    let swapped = a.swap(at: 0, with: Index<Int>(Ordinal(UInt(model.endIndex - 1))))
                    #expect(swapped)
                    model.swapAt(0, model.endIndex - 1)
                }

                var seen: [Int] = []
                a.drain { seen.append($0) }
                #expect(seen == model)
                let isEmpty = a.isEmpty
                #expect(isEmpty)
            }
        }

        @Test
        func `move-only elements append, mutate via withElement, and tear down once`() {
            let log = Log()
            do {
                var a = MoveArray<Item>(initialCapacity: .init(clamping: 2))
                a.append(Item(1, value: 10, log: log))
                a.append(Item(2, value: 20, log: log))
                let v = a.withElement(at: 1) { $0.value }
                #expect(v == 20)
                guard let taken = a.pop() else {
                    Issue.record("pop returned nil on a non-empty array")
                    return
                }
                let tid = taken.id
                #expect(tid == 2)
                _ = consume taken
                let mid = log.destroyed.sorted()
                #expect(mid == [2])
            }
            let ds = log.destroyed.sorted()
            #expect(ds == [1, 2])
        }

        @Test
        func `reserve and reallocate on both columns`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 1))
            a.append(1)
            a.reserve(minimum: .init(clamping: 8))
            let aCapacityOK = a.capacity >= Index<Int>.Count(8)
            #expect(aCapacityOK)
            a.reallocate(capacity: .init(clamping: 1))
            let aCapacityShrunk = a.capacity
            #expect(aCapacityShrunk == Index<Int>.Count(1))
            let kept = a[0]
            #expect(kept == 1)

            var c = CoWArray<Int>(initialCapacity: .init(clamping: 1))
            c.append(2)
            let sibling = c
            c.reserve(minimum: .init(clamping: 8))
            let cCapacityOK = c.capacity >= Index<Int>.Count(8)
            #expect(cCapacityOK)
            let siblingValue = sibling[0]
            #expect(siblingValue == 2)
            c.reallocate(capacity: .init(clamping: 1))
            #expect(c.capacity == Index<Int>.Count(1))
            #expect(c[0] == 2)
            #expect(sibling.capacity == Index<Int>.Count(1))
        }

        @Test
        func `a clone with a capacity keeps the elements in storage of that size`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 2))
            a.append(4)
            a.append(5)
            var c = a.clone(capacity: .init(clamping: 8))
            c[0] = 40
            let capacity = c.capacity
            #expect(capacity == Index<Int>.Count(8))
            let copied = [c[0], c[1]]
            #expect(copied == [40, 5])
            let original = a[0]
            #expect(original == 4)
        }

        @Test
        func `generic code borrows an element through the array protocol`() {
            func value<A: Array<Item>.`Protocol` & ~Copyable>(in array: borrowing A, at index: A.Index) -> Int? where A.Element == Item {
                array.withElement(at: index) { $0.value }
            }
            var a = MoveArray<Item>(initialCapacity: .init(clamping: 2))
            a.append(Item(1, value: 10))
            a.append(Item(2, value: 20))
            let last = value(in: a, at: a.index(before: a.endIndex))
            #expect(last == 20)
            let first = value(in: a, at: a.startIndex)
            #expect(first == 10)
            let past = value(in: a, at: a.endIndex)
            #expect(past == nil)
        }

        @Test
        func `direct column vends span (Span.Protocol witness) and mutableSpan`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 3))
            a.append(1)
            a.append(2)
            a.append(3)
            var sum = 0
            do {
                let span: Swift::Span<Int> = a.span

                for i in span.indices { sum += span[i] }
            }
            #expect(sum == 6)
            do {
                var m = a.mutableSpan()
                m[0] = 10
            }
            let e0 = a[0]
            #expect(e0 == 10)
        }

        @Test
        func `shared column scoped spans; mutable restores uniqueness first`() {
            var a = CoWArray<Int>(initialCapacity: .init(clamping: 3))
            a.append(1)
            a.append(2)
            let b = a
            let sum = a.withSpan { span in
                var acc = 0

                for i in span.indices { acc += span[i] }
                return acc
            }
            #expect(sum == 3)
            a.withMutableSpan { span in
                span[0] = 100
            }
            let aSees = a[0]
            let bSees = b[0]
            #expect(aSees == 100)
            #expect(bSees == 1)
        }

        @Test
        func `Equatable and Hashable chain through the column`() {
            var a = CoWArray<Int>(initialCapacity: .init(clamping: 4))
            a.append(1)
            a.append(2)
            var b = CoWArray<Int>(initialCapacity: .init(clamping: 8))
            b.append(1)
            b.append(2)
            #expect(a == b)
            b.append(3)
            #expect(a != b)
            var h1 = Hasher()
            var h2 = Hasher()
            a.hash(into: &h1)
            var a2 = a
            a2[0] = 1
            a2.hash(into: &h2)
            #expect(h1.finalize() == h2.finalize())
        }

        @Test
        func `index navigation defaults walk the direct column`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 3))
            a.append(10)
            a.append(20)
            a.append(30)
            let start: Index<Int> = a.startIndex
            let end: Index<Int> = a.endIndex
            var walked: [Int] = []
            var i: Index<Int> = start
            while i < end {
                walked.append(a[i])
                i = a.index(after: i)
            }
            #expect(walked == [10, 20, 30])
            let back: Index<Int> = a.index(before: end)
            let lastValue = a[back]
            #expect(lastValue == 30)
        }

        @Test
        func `move-only elements reach the span-bridged lattice`() {
            let log = Log()
            do {
                var a = MoveArray<Item>(initialCapacity: .init(clamping: 3))
                a.append(Item(1, value: 10, log: log))
                a.append(Item(2, value: 20, log: log))
                a.append(Item(3, value: 30, log: log))
                let total = latticeSum(a)
                #expect(total == 60)
                var walked = 0
                a.forEach { (item: borrowing Item) in
                    walked += item.value
                }
                #expect(walked == 60)
            }
            let ds = log.destroyed.sorted()
            #expect(ds == [1, 2, 3])
        }

        @Test
        func `OutputSpan init, windowed append, and edit on the direct column`() {
            var a = MoveArray<Int>(capacity: .init(clamping: 3)) { span in
                span.append(1)
                span.append(2)
            }
            let count = a.count
            #expect(count == Index<Int>.Count(2))
            a.append(addingCapacity: .init(clamping: 2)) { span in
                span.append(3)
            }
            let count2 = a.count
            #expect(count2 == Index<Int>.Count(3))
            let total: Int = a.edit { span in
                var acc = 0

                for i in span.indices { acc += span[i] }
                return acc
            }
            #expect(total == 6)
        }

        @Test
        func `take unwraps the column; Sequenceable consumes through it`() {
            var a = MoveArray<Int>(initialCapacity: .init(clamping: 2))
            a.append(1)
            a.append(2)
            let column = a.take()
            let columnCount = column.count
            #expect(columnCount == Index<Int>.Count(2))

            var b = MoveArray<Int>(initialCapacity: .init(clamping: 2))
            b.append(7)
            b.append(8)
            var it = b.makeIterator()
            var seen: [Int] = []
            while let x = it.next() { seen.append(x) }
            #expect(seen == [7, 8])
        }
    }
}

private func requireSendable<T: Sendable & ~Copyable>(_ value: borrowing T) {}
