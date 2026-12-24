internal import Product_Macro

extension TIS.ELF {
    @Memberwise
    @frozen public struct Section: Hashable {
        public let name: String
        public let type: UInt32
        public let flags: UInt64
        public let offset: UInt64
        public let size: UInt64
        public let link: UInt32
        public let info: UInt32
        public let relocations: [Relocation]
    }
}

extension TIS.ELF.Section {
    public var isWritable: Bool { flags & 0x1 != 0 }

    public var isAllocated: Bool { flags & 0x2 != 0 }

    public var isExecutable: Bool { flags & 0x4 != 0 }

    public var hasNoBits: Bool { type == 8 }
}
