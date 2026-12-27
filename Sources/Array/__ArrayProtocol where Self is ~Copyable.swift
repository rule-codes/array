import Index

extension __ArrayProtocol where Self: ~Copyable {

    @inlinable
    public func withElement<R>(at index: Index, _ body: (borrowing Element) -> R) -> R? {
        guard startIndex <= index, index < endIndex else { return nil }
        return body(self[index])
    }
}

extension __ArrayProtocol where Self: ~Copyable, Index == Index::Index<Element> {

    @inlinable
    public var startIndex: Index { .zero }

    @inlinable
    public var endIndex: Index { count.map(Ordinal.init) }

    @inlinable
    public func index(after i: Index) -> Index { i.successor.saturating() }

    @inlinable
    public func index(before i: Index) -> Index {

        do throws(Ordinal.Error) {
            return try i.predecessor.exact()
        } catch {
            preconditionFailure()
        }
    }
}
