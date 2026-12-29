#if (os(macOS) || os(Linux)) && !DEBUG
    import Array
    import Benchmark
    import Buffer
    import Buffer_Linear
    import Buffer_Sharing
    import Index
    import Memory
    import Storage
    import Tagged
    import Testing

    private typealias Column = Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Linear
    private typealias Unique = __Array<Column>
    private typealias Shared = __Array<Buffer<Column>.Shared>

    extension Allocations {
        private static func filled() -> Unique {
            var made = Unique(initialCapacity: .init(clamping: 4))
            made.append(1)
            made.append(2)
            return made
        }

        private static func shared() -> Shared {
            var made = Shared(initialCapacity: .init(clamping: 4))
            made.append(1)
            made.append(2)
            return made
        }

        @Test
        func `Array init initial capacity by hand`() {
            Self.record("__Array.init(initialCapacity:)", expected: 1) {
                let made = Unique(initialCapacity: .init(clamping: 4))
                Benchmark.consume(made.capacity)
            }
        }

        // CEILING: A shared array holds a reference-counted box, and the box holds the elements' storage.
        @Test
        func `Array init shared initial capacity by hand`() {
            Self.record(
                "__Array.init(initialCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>.Shared",
                expected: 2
            ) {
                let made = Shared(initialCapacity: .init(clamping: 4))
                Benchmark.consume(made.capacity)
            }
        }

        @Test
        func `Array init capacity initializing by hand`() {
            Self.record("__Array.init(capacity:initializingWith:)", expected: 1) {
                let made = Unique(capacity: .init(clamping: 2)) { output in output.append(1) }
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Array capacity by hand`() {
            let filled = Self.filled()
            Self.record("__Array.capacity", expected: 0) { Benchmark.consume(filled.capacity) }
        }

        @Test
        func `Array count by hand`() {
            let filled = Self.filled()
            Self.record("__Array.count", expected: 0) { Benchmark.consume(filled.count) }
        }

        @Test
        func `Array free capacity by hand`() {
            let filled = Self.filled()
            Self.record("__Array.freeCapacity", expected: 0) { Benchmark.consume(filled.freeCapacity) }
        }

        @Test
        func `Array isEmpty by hand`() {
            let filled = Self.filled()
            Self.record("__Array.isEmpty", expected: 0) { Benchmark.consume(filled.isEmpty) }
        }

        @Test
        func `Array subscript by hand`() {
            let filled = Self.filled()
            Self.record("__Array.subscript(_:)", expected: 0) { Benchmark.consume(filled[1]) }
        }

        @Test
        func `Array element at by hand`() {
            let filled = Self.filled()
            Self.record("__Array.element(at:)", expected: 0) { Benchmark.consume(filled.element(at: 1)) }
        }

        @Test
        func `Array element offset by hand`() {
            let filled = Self.filled()
            Self.record("__Array.element(at:offsetBy:)", expected: 0) {
                Benchmark.consume(filled.element(at: 0, offsetBy: 1))
            }
        }

        @Test
        func `Array swap by hand`() {
            var filled = Self.filled()
            Self.record("__Array.swap(at:with:)", expected: 0) {
                Benchmark.consume(filled.swap(at: 0, with: 1))
                Benchmark.consume(filled.swap(at: 0, with: 1))
            }
        }

        @Test
        func `Array append by hand`() {
            var scratch = Unique(initialCapacity: .init(clamping: 4))
            Self.record(
                "__Array.append(_: E) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear",
                expected: 0
            ) {
                scratch.append(3)
                Benchmark.consume(scratch.pop())
            }
        }

        @Test
        func `Array append shared by hand`() {
            var array = Shared(initialCapacity: .init(clamping: 4))
            Self.record(
                "__Array.append(_: E) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>.Shared",
                expected: 0
            ) {
                array.append(3)
            }
            Benchmark.consume(array.count)
        }

        @Test
        func `Array pop by hand`() {
            var scratch = Unique(initialCapacity: .init(clamping: 4))
            Self.record("__Array.pop()", expected: 0) {
                scratch.append(4)
                Benchmark.consume(scratch.pop())
            }
        }

        @Test
        func `Array remove at by hand`() {
            var scratch = Unique(initialCapacity: .init(clamping: 4))
            Self.record("__Array.remove(at:)", expected: 0) {
                scratch.append(5)
                Benchmark.consume(scratch.remove(at: 0))
            }
        }

        @Test
        func `Array drain by hand`() {
            var scratch = Unique(initialCapacity: .init(clamping: 4))
            Self.record("__Array.drain(_:)", expected: 0) {
                scratch.append(6)
                scratch.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Array append adding capacity by hand`() {
            var scratch = Unique(initialCapacity: .init(clamping: 4))
            Self.record("__Array.append(addingCapacity:initializingWith:)", expected: 0) {
                scratch.append(addingCapacity: .init(clamping: 1)) { output in output.append(7) }
                Benchmark.consume(scratch.pop())
            }
        }

        @Test
        func `Array edit by hand`() {
            var scratch = Unique(initialCapacity: .init(clamping: 4))
            Self.record("__Array.edit(_:)", expected: 0) {
                scratch.edit { output in output.append(8) }
                Benchmark.consume(scratch.pop())
            }
        }

        @Test
        func `Array remove all by hand`() {
            var scratch = Unique(initialCapacity: .init(clamping: 4))
            Self.record(
                "__Array.removeAll(capacity: Buffer.Retention) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear",
                expected: 0
            ) {
                scratch.append(9)
                scratch.removeAll(capacity: .kept)
            }
        }

        @Test
        func `Array remove all shared by hand`() {
            var array = Shared(initialCapacity: .init(clamping: 4))
            Self.record(
                "__Array.removeAll(capacity: Buffer.Retention) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>.Shared",
                expected: 2
            ) {
                array.removeAll(capacity: .kept)
            }
            Benchmark.consume(array.count)
        }

        @Test
        func `Array reserve by hand`() {
            var scratch = Unique(initialCapacity: .init(clamping: 4))
            Self.record(
                "__Array.reserve(minimum: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear",
                expected: 0
            ) {
                scratch.reserve(minimum: .init(clamping: 2))
            }
        }

        @Test
        func `Array reserve shared by hand`() {
            var array = Shared(initialCapacity: .init(clamping: 4))
            Self.record(
                "__Array.reserve(minimum: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>.Shared",
                expected: 0
            ) {
                array.reserve(minimum: .init(clamping: 2))
            }
            Benchmark.consume(array.capacity)
        }

        @Test
        func `Array reallocate by hand`() {
            var scratch = Unique(initialCapacity: .init(clamping: 4))
            Self.record(
                "__Array.reallocate(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear",
                expected: 1
            ) {
                scratch.reallocate(capacity: .init(clamping: 4))
            }
        }

        @Test
        func `Array reallocate shared by hand`() {
            var array = Shared(initialCapacity: .init(clamping: 4))
            Self.record(
                "__Array.reallocate(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>.Shared",
                expected: 1
            ) {
                array.reallocate(capacity: .init(clamping: 8))
            }
            Benchmark.consume(array.capacity)
        }

        @Test
        func `Array clone by hand`() {
            let filled = Self.filled()
            Self.record(
                "__Array.clone() where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear",
                expected: 1
            ) {
                let made = filled.clone()
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Array clone shared by hand`() {
            let shared = Self.shared()
            Self.record("__Array.clone() where S: Copyable, S: Store.`Protocol`", expected: 2) {
                let made = shared.clone()
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Array clone capacity by hand`() {
            let filled = Self.filled()
            Self.record("__Array.clone(capacity:)", expected: 1) {
                let made = filled.clone(capacity: .init(clamping: 4))
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Array mutable span by hand`() {
            var filled = Self.filled()
            Self.record("__Array.mutableSpan()", expected: 0) { Benchmark.consume(filled.mutableSpan().count) }
        }

        @Test
        func `Array span by hand`() {
            let filled = Self.filled()
            Self.record("__Array.span", expected: 0) { Benchmark.consume(filled.span.count) }
        }

        @Test
        func `Array with span by hand`() {
            let shared = Self.shared()
            Self.record("__Array.withSpan(_:)", expected: 0) {
                Benchmark.consume(shared.withSpan { $0.count })
            }
        }

        @Test
        func `Array with mutable span by hand`() {
            var shared = Self.shared()
            Self.record("__Array.withMutableSpan(_:)", expected: 0) {
                Benchmark.consume(shared.withMutableSpan { $0.count })
            }
        }

        @Test
        func `Array make iterator by hand`() {
            let shared = Self.shared()
            Self.record("__Array.makeIterator()", expected: 0) {
                var iterator = shared.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Array equal by hand`() {
            let shared = Self.shared()
            Self.record("__Array.==(_:_:)", expected: 0) { Benchmark.consume(shared == shared) }
        }

        @Test
        func `Array hash by hand`() {
            let shared = Self.shared()
            Self.record("__Array.hash(into:)", expected: 0) {
                var hasher = Hasher()
                shared.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `Array take by hand`() {
            let shared = Self.shared()
            Self.record("__Array.take()", expected: 0) {
                let copy = shared
                Benchmark.consume(copy.take().count)
            }
        }

        static func startIndex<A: __ArrayProtocol & ~Copyable>(_ array: borrowing A) -> A.Index {
            array.startIndex
        }

        static func endIndex<A: __ArrayProtocol & ~Copyable>(_ array: borrowing A) -> A.Index {
            array.endIndex
        }

        static func after<A: __ArrayProtocol & ~Copyable>(_ array: borrowing A) -> A.Index {
            array.index(after: array.startIndex)
        }

        static func before<A: __ArrayProtocol & ~Copyable>(_ array: borrowing A) -> A.Index {
            array.index(before: array.endIndex)
        }

        static func first<A: __ArrayProtocol & ~Copyable>(_ array: borrowing A) -> Int? where A.Element == Int {
            array.withElement(at: array.startIndex) { $0 }
        }

        @Test
        func `Array protocol start index by hand`() {
            let filled = Self.filled()
            Self.record("__ArrayProtocol.startIndex", expected: 0) { Benchmark.consume(Self.startIndex(filled)) }
        }

        @Test
        func `Array protocol end index by hand`() {
            let filled = Self.filled()
            Self.record("__ArrayProtocol.endIndex", expected: 0) { Benchmark.consume(Self.endIndex(filled)) }
        }

        @Test
        func `Array protocol index after by hand`() {
            let filled = Self.filled()
            Self.record("__ArrayProtocol.index(after:)", expected: 0) { Benchmark.consume(Self.after(filled)) }
        }

        @Test
        func `Array protocol index before by hand`() {
            let filled = Self.filled()
            Self.record("__ArrayProtocol.index(before:)", expected: 0) { Benchmark.consume(Self.before(filled)) }
        }

        @Test
        func `Array protocol with element by hand`() {
            let filled = Self.filled()
            Self.record("__ArrayProtocol.withElement(at:_:)", expected: 0) { Benchmark.consume(Self.first(filled)) }
        }
    }
#endif
