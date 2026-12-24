internal import Product_Macro

extension TIS.ELF {
    @Memberwise
    @frozen public struct Symbol: Hashable {
        public let name: String
        public let info: UInt8
        public let other: UInt8
        public let section: UInt32
        public let value: UInt64
        public let size: UInt64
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
