extension TIS.ELF {
    @frozen public struct File {
        public let bytes: [UInt8]
        public let type: UInt16
        public let machine: UInt16
        public let sections: [Section]
        public let symbols: [Symbol]

        public init(_ bytes: [UInt8]) throws(Error) {
            let reader = Reader(bytes)
            guard bytes.count >= 64 else { throw .truncated }
            let identification = Array(bytes[0..<4])
            guard identification == [0x7F, 0x45, 0x4C, 0x46] else { throw .magic(identification) }
            guard bytes[4] == 2, bytes[5] == 1 else { throw .unsupported(class: bytes[4], encoding: bytes[5]) }
            self.bytes = bytes
            self.type = try reader.integer(UInt16.self, at: 16)
            self.machine = try reader.integer(UInt16.self, at: 18)
            let table = Int(try reader.integer(UInt64.self, at: 40))
            var count = Int(try reader.integer(UInt16.self, at: 60))
            var names = Int(try reader.integer(UInt16.self, at: 62))
            if table != 0, count == 0 { count = Int(try reader.integer(UInt64.self, at: table + 32)) }
            if table != 0, names == 0xFFFF { names = Int(try reader.integer(UInt32.self, at: table + 40)) }
            var headers: [Header] = []
            headers.reserveCapacity(min(count, bytes.count / 64))
            for index in 0..<count {
                headers.append(try Header(reader, at: table + index * 64))
            }
            let strings = names < headers.count ? Int(headers[names].offset) : -1
            var relocations = [[Relocation]](repeating: [], count: headers.count)
            for header in headers where header.type == 4 && Int(header.info) < headers.count {
                relocations[Int(header.info)] += try Self.relocations(reader, header)
            }
            var sections: [Section] = []
            sections.reserveCapacity(headers.count)
            for (index, header) in headers.enumerated() {
                sections.append(
                    Section(
                        name: strings < 0 ? "" : try reader.string(at: strings + Int(header.name)),
                        type: header.type,
                        flags: header.flags,
                        offset: header.offset,
                        size: header.size,
                        link: header.link,
                        info: header.info,
                        relocations: relocations[index]
                    )
                )
            }
            self.sections = sections
            self.symbols = try Self.symbols(reader, headers)
        }
    }
}

extension TIS.ELF.File {
    public func contents(of section: TIS.ELF.Section) -> ArraySlice<UInt8> {
        guard !section.hasNoBits, section.offset < UInt64(bytes.count) else { return [] }
        let start = Int(section.offset)
        let end = Int(min(UInt64(bytes.count), section.offset &+ section.size))
        return bytes[start..<end]
    }

    public func section(_ name: String) -> TIS.ELF.Section? {
        sections.first { $0.name == name }
    }
}

extension TIS.ELF.File {

    private static func relocations(_ reader: TIS.ELF.Reader, _ header: Header) throws(TIS.ELF.Error) -> [TIS.ELF.Relocation] {
        let count = header.entry == 0 ? 0 : Int(header.size / header.entry)
        var relocations: [TIS.ELF.Relocation] = []
        relocations.reserveCapacity(min(count, reader.bytes.count / 24))
        for index in 0..<count {
            let at = Int(header.offset) + index * Int(header.entry)
            let info = try reader.integer(UInt64.self, at: at + 8)
            relocations.append(
                TIS.ELF.Relocation(
                    offset: try reader.integer(UInt64.self, at: at),
                    symbol: UInt32(truncatingIfNeeded: info >> 32),
                    type: UInt32(truncatingIfNeeded: info),
                    addend: Int64(bitPattern: try reader.integer(UInt64.self, at: at + 16))
                )
            )
        }
        return relocations
    }

    private static func symbols(_ reader: TIS.ELF.Reader, _ headers: [Header]) throws(TIS.ELF.Error) -> [TIS.ELF.Symbol] {
        guard let position = headers.firstIndex(where: { $0.type == 2 }) else { return [] }
        let table = headers[position]
        guard Int(table.link) < headers.count, table.entry != 0 else { return [] }
        let strings = Int(headers[Int(table.link)].offset)
        let extended = headers.first { $0.type == 18 && Int($0.link) == position }
        let count = Int(table.size / table.entry)
        var symbols: [TIS.ELF.Symbol] = []
        symbols.reserveCapacity(min(count, reader.bytes.count / 24))
        for index in 0..<count {
            let at = Int(table.offset) + index * Int(table.entry)
            var section = UInt32(try reader.integer(UInt16.self, at: at + 6))
            if section == 0xFFFF, let extended {
                section = try reader.integer(UInt32.self, at: Int(extended.offset) + index * 4)
            }
            symbols.append(
                TIS.ELF.Symbol(
                    name: try reader.string(at: strings + Int(try reader.integer(UInt32.self, at: at))),
                    info: try reader.integer(UInt8.self, at: at + 4),
                    other: try reader.integer(UInt8.self, at: at + 5),
                    section: section,
                    value: try reader.integer(UInt64.self, at: at + 8),
                    size: try reader.integer(UInt64.self, at: at + 16)
                )
            )
        }
        return symbols
    }
}

extension TIS.ELF.File: Swift.Equatable {}
extension TIS.ELF.File: Swift.Hashable {}
