import Array
import Testing

@Suite
struct `Array Layout Tests` {
    @Test
    func `an array is three words, also as an optional`() {
        let words = 3 * MemoryLayout<Int>.stride
        #expect(MemoryLayout<Array::Array<Int>>.stride == words)
        #expect(MemoryLayout<Array::Array<Int>?>.stride == words)
    }

    @Test
    func `every empty array of an element type has the same first slot`() {
        let first = Array::Array<Int>()
        let second = Array::Array<Int>()
        let firstSlot = first.span.withUnsafeBufferPointer { UInt(bitPattern: $0.baseAddress) }
        let secondSlot = second.span.withUnsafeBufferPointer { UInt(bitPattern: $0.baseAddress) }
        #expect(firstSlot != 0)
        #expect(firstSlot == secondSlot)
    }
}
