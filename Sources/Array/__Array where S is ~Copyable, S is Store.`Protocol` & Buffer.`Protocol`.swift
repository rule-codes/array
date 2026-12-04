public import Buffer
public import Buffer_Shared
public import Store

extension __Array
where
    S: ~Copyable,
    S: Store.`Protocol` & Buffer.`Protocol`
{

    public typealias Shared = __Array<Buffer<S>.Shared>
}
