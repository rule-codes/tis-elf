extension TIS.ELF.File {
    struct Header {
        let name: UInt32
        let type: UInt32
        let flags: UInt64
        let offset: UInt64
        let size: UInt64
        let link: UInt32
        let info: UInt32
        let entry: UInt64

        init(_ reader: TIS.ELF.Reader, at: Int) throws(TIS.ELF.Error) {
            name = try reader.integer(UInt32.self, at: at)
            type = try reader.integer(UInt32.self, at: at + 4)
            flags = try reader.integer(UInt64.self, at: at + 8)
            offset = try reader.integer(UInt64.self, at: at + 24)
            size = try reader.integer(UInt64.self, at: at + 32)
            link = try reader.integer(UInt32.self, at: at + 40)
            info = try reader.integer(UInt32.self, at: at + 44)
            entry = try reader.integer(UInt64.self, at: at + 56)
        }
    }
}
