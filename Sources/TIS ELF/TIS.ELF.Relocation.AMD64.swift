extension TIS.ELF.Relocation {
    @frozen public enum AMD64 {}
}

extension TIS.ELF.Relocation.AMD64 {
    public static let absolute64: UInt32 = 1
    public static let pc32: UInt32 = 2
    public static let plt32: UInt32 = 4
    public static let gotpcrel: UInt32 = 9
    public static let absolute32: UInt32 = 10
    public static let signed32: UInt32 = 11
    public static let gotpcrelx: UInt32 = 41
    public static let rexGotpcrelx: UInt32 = 42
}
