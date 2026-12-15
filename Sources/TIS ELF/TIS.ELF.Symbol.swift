extension TIS.ELF {
    @frozen public struct Symbol: Sendable, Hashable {
        public let name: String
        public let info: UInt8
        public let other: UInt8
        public let section: UInt32
        public let value: UInt64
        public let size: UInt64

        public init(name: String, info: UInt8, other: UInt8, section: UInt32, value: UInt64, size: UInt64) {
            self.name = name
            self.info = info
            self.other = other
            self.section = section
            self.value = value
            self.size = size
        }
    }
}

extension TIS.ELF.Symbol {
    public var binding: UInt8 { info >> 4 }

    public var kind: UInt8 { info & 0xF }

    public var isDefined: Bool { section != 0 && section != 0xFFF1 && section != 0xFFF2 }

    public var isExternal: Bool { binding == 1 || binding == 2 }

    public var isFunction: Bool { kind == 2 }

    public var isSection: Bool { kind == 3 }
}
