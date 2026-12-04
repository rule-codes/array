public import Cardinal
public import Collection
public import Tagged

extension __Array where S: ~Copyable {

    public typealias `Protocol` = __ArrayProtocol
}

@_documentation(visibility: public)
public protocol __ArrayProtocol: Collection.Bidirectional & ~Copyable {

    var count: Tagged<Element, Cardinal> { get }

    subscript(_ position: Index) -> Element { get set }
}

@available(*, deprecated, renamed: "__ArrayProtocol")
public typealias Indexable = __ArrayProtocol
