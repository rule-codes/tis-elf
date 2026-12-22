extension TIS.ELF {
    @usableFromInline
    internal struct Reader {
        @usableFromInline let bytes: [UInt8]

        @usableFromInline
        init(_ bytes: [UInt8]) {
            self.bytes = bytes
        }
    }
}

extension TIS.ELF.Reader {
    @usableFromInline
    func integer<T: FixedWidthInteger & UnsignedInteger>(_: T.Type, at offset: Int) throws(TIS.ELF.Error) -> T {
        let size = MemoryLayout<T>.size
        guard offset >= 0, offset + size <= bytes.count else { throw .truncated }
        return bytes[offset..<(offset + size)].reversed().reduce(0) { value, byte in value << 8 | T(byte) }
    }

    @usableFromInline
    func string(at offset: Int) throws(TIS.ELF.Error) -> String {
        guard offset >= 0, offset < bytes.count else { throw .truncated }
        return String(decoding: bytes[offset...].prefix { $0 != 0 }, as: UTF8.self)
    }
}
