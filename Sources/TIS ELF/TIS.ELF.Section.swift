extension TIS.ELF {
    @frozen public struct Section: Sendable, Hashable {
        public let name: String
        public let type: UInt32
        public let flags: UInt64
        public let offset: UInt64
        public let size: UInt64
        public let link: UInt32
        public let info: UInt32
        public let relocations: [Relocation]

        public init(
            name: String,
            type: UInt32,
            flags: UInt64,
            offset: UInt64,
            size: UInt64,
            link: UInt32,
            info: UInt32,
            relocations: [Relocation]
        ) {
            self.name = name
            self.type = type
            self.flags = flags
            self.offset = offset
            self.size = size
            self.link = link
            self.info = info
            self.relocations = relocations
        }
    }
}

extension TIS.ELF.Section {
    public var isWritable: Bool { flags & 0x1 != 0 }

    public var isAllocated: Bool { flags & 0x2 != 0 }

    public var isExecutable: Bool { flags & 0x4 != 0 }

    public var hasNoBits: Bool { type == 8 }
}
