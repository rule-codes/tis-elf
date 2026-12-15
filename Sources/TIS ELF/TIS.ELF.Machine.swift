extension TIS.ELF {
    @frozen public enum Machine {}
}

extension TIS.ELF.Machine {
    public static let x86_64: UInt16 = 62
    public static let aarch64: UInt16 = 183
}
