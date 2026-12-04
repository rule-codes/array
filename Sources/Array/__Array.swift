public import Buffer
public import Buffer_Linear
public import Buffer_Shared
public import Cardinal
internal import Index
public import Memory
public import Memory_Allocator
public import Memory_Allocator_Protocol
public import Standard_Library_Extensions_Span
public import Storage
public import Tagged

extension __Array where S: ~Copyable {

    @inlinable
    public mutating func append<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        _ element: consuming E
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear {
        store.append(element)
    }

    @inlinable
    public mutating func append<E>(_ element: consuming E)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>.Shared
    {
        store.append(element)
    }

    @inlinable
    public mutating func append<E: ~Copyable>(_ element: consuming E)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>.Shared
    {
        // Sound in every build configuration: `Buffer.Shared` is `Copyable`
        // only where `Element: Copyable`, so a move-only column cannot be
        // copied and its box is always uniquely referenced here.
        store.appendAssumingUnique(element)
    }
}

extension __Array where S: ~Copyable {

    @inlinable

    public mutating func removeAll<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        capacity: Retention = .release
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear {
        store.removeAll()
        switch capacity {
        case .keep:
            break

        case .release:
            store = S(minimumCapacity: Tagged<E, Cardinal>.zero)
        }
    }

    @inlinable

    public mutating func removeAll<E>(capacity: Retention = .release)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>.Shared
    {
        let minimumCapacity: Tagged<E, Cardinal>
        switch capacity {
        case .keep:
            minimumCapacity = store.capacity

        case .release:
            minimumCapacity = .zero
        }
        self.store = .init(
            Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear(
                minimumCapacity: minimumCapacity
            )
        )
    }
}

extension __Array where S: ~Copyable {

    @inlinable

    public mutating func reserveCapacity<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        _ minimumCapacity: Tagged<E, Cardinal>
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear {
        store.reserveCapacity(minimumCapacity)
    }

    @inlinable
    public mutating func reserveCapacity<E>(_ minimumCapacity: Tagged<E, Cardinal>)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>.Shared
    {
        store.reserveCapacity(minimumCapacity)
    }

    @inlinable

    public mutating func reallocate<E: ~Copyable>(
        capacity newCapacity: Tagged<E, Cardinal>
    )
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear {
        store.reallocate(capacity: newCapacity)
    }

    @inlinable
    public mutating func reallocate<E>(capacity newCapacity: Tagged<E, Cardinal>)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>.Shared
    {
        store.reallocate(capacity: newCapacity)
    }
}

extension __Array where S: ~Copyable {

    @inlinable
    public func clone<E>() -> Self
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear {
        Self(store: store.clone())
    }

    @inlinable
    public func clone<E>(capacity: Tagged<E, Cardinal>) -> Self
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear {
        Self(store: store.clone(capacity: capacity))
    }
}

extension __Array where S: ~Copyable {

    @inlinable
    @_lifetime(&self)
    public mutating func mutableSpan<E: ~Copyable, Resource: Memory.Region & ~Copyable>() -> Span<E>.Mutable
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear {
        store.mutableSpan()
    }

    @inlinable
    public func withSpan<E, Resource: Memory.Region & ~Copyable, R, Failure: Swift::Error>(
        _ body: (Swift::Span<E>) throws(Failure) -> R
    ) throws(Failure) -> R
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear>.Shared
    {
        try store.withSpan(body)
    }

    @inlinable
    public mutating func withMutableSpan<E, Resource: Memory.Region & ~Copyable, R, Failure: Swift::Error>(
        _ body: (inout Span<E>.Mutable) throws(Failure) -> R
    ) throws(Failure) -> R
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear>.Shared
    {
        try store.withMutableSpan(body)
    }
}

@_spi(Unsafe)
extension __Array where S: ~Copyable {

    @unsafe
    @inlinable
    public func withUnsafeBufferPointer<E, R, Failure: Swift::Error>(
        _ body: (UnsafeBufferPointer<E>) throws(Failure) -> R
    ) throws(Failure) -> R
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear {
        try unsafe store.withUnsafeBufferPointer(body)
    }
}

extension __Array: Equatable where S: Equatable {

    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.store == rhs.store
    }
}

extension __Array: Hashable where S: Hashable {

    @inlinable
    public func hash(into hasher: inout Hasher) {
        store.hash(into: &hasher)
    }
}

extension __Array where S: ~Copyable {

    @inlinable

    public init<E: ~Copyable, Failure: Swift::Error>(
        capacity: Tagged<E, Cardinal>,
        initializingWith initializer: (inout Span<E>.Output) throws(Failure) -> Void
    ) throws(Failure)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear {
        self.init(
            store: try Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear(
                capacity: capacity,
                initializingWith: initializer
            )
        )
    }

    @inlinable

    public mutating func append<E: ~Copyable, Failure: Swift::Error>(
        addingCapacity: Tagged<E, Cardinal>,
        initializingWith initializer: (inout Span<E>.Output) throws(Failure) -> Void
    ) throws(Failure)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear {
        try store.append(
            addingCapacity: addingCapacity,
            initializingWith: initializer
        )
    }

    @inlinable
    public mutating func edit<E: ~Copyable, Failure: Swift::Error, R: ~Copyable>(
        _ body: (inout Span<E>.Output) throws(Failure) -> R
    ) throws(Failure) -> R
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear {
        try store.edit(body)
    }
}
