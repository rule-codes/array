public import Buffer
public import Buffer_Linear
public import Buffer_Sharing
public import Cardinal
internal import Index
public import Memory
public import Storage
public import Tagged

@_documentation(visibility: public)
@frozen
public struct __Array<S: ~Copyable>: ~Copyable {

    @usableFromInline
    package var store: S

    @inlinable
    public init(store: consuming S) {
        self.store = store
    }

}

extension __Array where S: ~Copyable {

    @inlinable
    public consuming func take() -> S {
        store
    }
}

extension __Array: Copyable where S: Copyable {}

extension __Array: Sendable where S: Sendable & ~Copyable {}

extension __Array where S: ~Copyable {

    @inlinable

    public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        initialCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity = .init(clamping: .zero)
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear {
        self.init(store: S(minimumCapacity: initialCapacity))
    }

    @inlinable
    public init<E>(initialCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity = .init(clamping: .zero))
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>.Shared
    {
        self.init(
            store: .init(
                Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear(
                    minimumCapacity: initialCapacity
                )
            )
        )
    }

    @inlinable

    public init<E: ~Copyable>(initialCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity = .init(clamping: .zero))
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>.Shared
    {
        self.init(
            store: .init(
                Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear(
                    minimumCapacity: initialCapacity
                )
            )
        )
    }
}
