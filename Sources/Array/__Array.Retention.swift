extension __Array where S: ~Copyable {

    /// What `removeAll(capacity:)` does with the storage of the removed elements.
    @frozen
    public enum Retention: Sendable, Hashable {

        /// The array keeps its storage and its capacity.
        case keep

        /// The array gives its storage back; its capacity becomes zero.
        case release
    }
}
