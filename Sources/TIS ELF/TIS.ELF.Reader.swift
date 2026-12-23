internal import Standard_Library_Extensions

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
        guard let value = bytes.integer(littleEndian: T.self, at: offset) else { throw .truncated }
        return value
    }

    @usableFromInline
    func string(at offset: Int) throws(TIS.ELF.Error) -> String {
        guard let text = bytes.string(zeroTerminatedAt: offset) else { throw .truncated }
        return text
    }
}
