import TIS_ELF
import Testing

enum `TIS.ELF.File Tests` {}

extension `TIS.ELF.File Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `TIS.ELF.File Tests` {
    static var object: [UInt8] {
        var bytes: [UInt8] = []
        func u8(_ value: UInt8) { bytes.append(value) }
        func u16(_ value: UInt16) { bytes += (0..<2).map { UInt8(truncatingIfNeeded: value >> (8 * $0)) } }
        func u32(_ value: UInt32) { bytes += (0..<4).map { UInt8(truncatingIfNeeded: value >> (8 * $0)) } }
        func u64(_ value: UInt64) { bytes += (0..<8).map { UInt8(truncatingIfNeeded: value >> (8 * $0)) } }
        let names: [UInt8] = Array("\0.text.f\0.rela.text.f\0.symtab\0.strtab\0.shstrtab\0".utf8)
        let strings: [UInt8] = Array("\0f\0g\0".utf8)
        let text = 64
        let rela = text + 8
        let symtab = rela + 24
        let strtab = symtab + 3 * 24
        let shstrtab = strtab + strings.count
        let table = shstrtab + names.count
        bytes += [0x7F, 0x45, 0x4C, 0x46, 2, 1, 1, 0] + [UInt8](repeating: 0, count: 8)
        u16(1)
        u16(62)
        u32(1)
        u64(0)
        u64(0)
        u64(UInt64(table))
        u32(0)
        u16(64)
        u16(0)
        u16(0)
        u16(64)
        u16(6)
        u16(5)
        bytes += [0xE8, 0, 0, 0, 0, 0xC3, 0x90, 0x90]
        u64(1)
        u64(2 << 32 | 4)
        u64(UInt64(bitPattern: -4))
        bytes += [UInt8](repeating: 0, count: 24)
        u32(1)
        u8(0x12)
        u8(0)
        u16(1)
        u64(0)
        u64(6)
        u32(3)
        u8(0x10)
        u8(0)
        u16(0)
        u64(0)
        u64(0)
        bytes += strings + names
        func header(name: Int, type: UInt32, flags: UInt64, offset: Int, size: Int, link: UInt32, info: UInt32, entry: UInt64) {
            u32(UInt32(name))
            u32(type)
            u64(flags)
            u64(0)
            u64(UInt64(offset))
            u64(UInt64(size))
            u32(link)
            u32(info)
            u64(1)
            u64(entry)
        }
        bytes += [UInt8](repeating: 0, count: 64)
        header(name: 1, type: 1, flags: 6, offset: text, size: 8, link: 0, info: 0, entry: 0)
        header(name: 9, type: 4, flags: 0, offset: rela, size: 24, link: 3, info: 1, entry: 24)
        header(name: 22, type: 2, flags: 0, offset: symtab, size: 72, link: 4, info: 1, entry: 24)
        header(name: 30, type: 3, flags: 0, offset: strtab, size: strings.count, link: 0, info: 0, entry: 0)
        header(name: 38, type: 3, flags: 0, offset: shstrtab, size: names.count, link: 0, info: 0, entry: 0)
        return bytes
    }
}

extension `TIS.ELF.File Tests`.Test.Unit {
    @Test
    func `a relocatable object gives its sections, symbols and relocations`() throws {
        let file = try TIS.ELF.File(`TIS.ELF.File Tests`.object)
        #expect(file.type == 1)
        #expect(file.machine == TIS.ELF.Machine.x86_64)
        #expect(file.sections.map(\.name) == ["", ".text.f", ".rela.text.f", ".symtab", ".strtab", ".shstrtab"])
        let text = try #require(file.section(".text.f"))
        #expect(text.isExecutable && text.isAllocated && !text.isWritable)
        #expect(Array(file.contents(of: text)) == [0xE8, 0, 0, 0, 0, 0xC3, 0x90, 0x90])
        #expect(text.relocations == [TIS.ELF.Relocation(offset: 1, symbol: 2, type: TIS.ELF.Relocation.AMD64.plt32, addend: -4)])
        #expect(file.symbols.map(\.name) == ["", "f", "g"])
        let f = file.symbols[1]
        #expect(f.isDefined && f.isExternal && f.isFunction && f.section == 1 && f.size == 6)
        let g = file.symbols[2]
        #expect(!g.isDefined && g.isExternal)
    }
}

extension `TIS.ELF.File Tests`.Test.`Edge Case` {
    @Test
    func `a file that is not ELF is refused by its magic`() {
        #expect(throws: TIS.ELF.Error.magic([0xCF, 0xFA, 0xED, 0xFE])) {
            try TIS.ELF.File([0xCF, 0xFA, 0xED, 0xFE] + [UInt8](repeating: 0, count: 60))
        }
    }

    @Test
    func `a 32-bit object is refused`() {
        #expect(throws: TIS.ELF.Error.unsupported(class: 1, encoding: 1)) {
            try TIS.ELF.File([0x7F, 0x45, 0x4C, 0x46, 1, 1] + [UInt8](repeating: 0, count: 58))
        }
    }

    @Test
    func `a short file is truncated`() {
        #expect(throws: TIS.ELF.Error.truncated) { try TIS.ELF.File([0x7F, 0x45, 0x4C, 0x46]) }
    }
}

extension `TIS.ELF.File Tests`.Test.`Edge Case` {
    @Test
    func `a symbol with an extended section index takes it from the index table`() throws {
        var bytes = `TIS.ELF.File Tests`.object
        let shndx = 64 + 8 + 24 + 2 * 24 + 6
        bytes[shndx] = 0xFF
        bytes[shndx + 1] = 0xFF
        bytes[60] = 7
        let indices = bytes.count + 64
        for (value, width) in [(0, 4), (18, 4), (0, 8), (0, 8), (indices, 8), (12, 8), (3, 4), (0, 4), (1, 8), (4, 8)] {
            bytes += (0..<width).map { UInt8(truncatingIfNeeded: value >> (8 * $0)) }
        }
        bytes += [0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0]
        let file = try TIS.ELF.File(bytes)
        #expect(file.symbols[2].section == 1)
    }

    @Test
    func `a weak symbol is external and a section symbol is not`() {
        let weak = TIS.ELF.Symbol(name: "w", info: 0x20, other: 0, section: 1, value: 0, size: 0)
        let section = TIS.ELF.Symbol(name: "", info: 0x03, other: 0, section: 1, value: 0, size: 0)
        #expect(weak.isExternal && !weak.isSection)
        #expect(!section.isExternal && section.isSection)
    }
}
