extension TIS.ELF {
    @frozen public enum Error: Swift.Error, Hashable {
        case truncated
        case magic([UInt8])
        case unsupported(class: UInt8, encoding: UInt8)
    }
}
