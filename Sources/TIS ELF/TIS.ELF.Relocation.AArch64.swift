extension TIS.ELF.Relocation {
    @frozen public enum AArch64 {}
}

extension TIS.ELF.Relocation.AArch64 {
    public static let absolute64: UInt32 = 257
    public static let absolute32: UInt32 = 258
    public static let page21: UInt32 = 275
    public static let gotPage21: UInt32 = 311
    public static let conditionalBranch19: UInt32 = 280
    public static let testBranch14: UInt32 = 279
    public static let jump26: UInt32 = 282
    public static let call26: UInt32 = 283
}
