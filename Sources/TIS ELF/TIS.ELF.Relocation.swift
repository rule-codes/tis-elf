extension TIS.ELF {
    @frozen public struct Relocation: Sendable, Hashable {
        public let offset: UInt64
        public let symbol: UInt32
        public let type: UInt32
        public let addend: Int64

        public init(offset: UInt64, symbol: UInt32, type: UInt32, addend: Int64) {
            self.offset = offset
            self.symbol = symbol
            self.type = type
            self.addend = addend
        }
    }
}
