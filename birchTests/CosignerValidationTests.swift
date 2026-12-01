@testable import birch
import Foundation
import Testing

@MainActor
struct CosignerValidationTests {
  @Test func `valid fingerprint`() {
    let vm = SetupWizardViewModel()
    #expect(vm.validateFingerprint("73c5da0a") == nil)
    #expect(vm.validateFingerprint("AABBCCDD") == nil)
    #expect(vm.validateFingerprint("00000000") == nil)
  }

  @Test func `fingerprint too short`() {
    let vm = SetupWizardViewModel()
    let error = vm.validateFingerprint("73c5da")
    #expect(error != nil)
    #expect(error?.contains("8") == true)
  }

  @Test func `fingerprint too long`() {
    let vm = SetupWizardViewModel()
    let error = vm.validateFingerprint("73c5da0a1b")
    #expect(error != nil)
  }

  @Test func `fingerprint non hex`() {
    let vm = SetupWizardViewModel()
    let error = vm.validateFingerprint("73c5dazz")
    #expect(error != nil)
    #expect(error?.contains("hex") == true)
  }

  @Test func `empty fingerprint`() {
    let vm = SetupWizardViewModel()
    let error = vm.validateFingerprint("")
    #expect(error != nil)
  }

  @Test func `valid testnet xpub`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    vm.cosignerXpubs = ["", ""]

    let error = vm.validateCosignerXpub(
      "tpubDFH9dgzveyD8zTbPUFuLrGmCydNvxehyNdUXKJAQN8x4aZ4j6UZqGfnqFrD4NqyaTVGKbvEW54tsvPTK2UoSbCC1PJY8iCNiwTL3RWZEheQ",
      at: 0,
    )
    #expect(error == nil)
  }

  @Test func `reject mainnet xpub on testnet`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    vm.cosignerXpubs = ["", ""]

    let error = vm.validateCosignerXpub(
      "xpub6CUGRUonZSQ4TWtTMmzXdrXDtypWKiKrhko4egpiMZbpiaQL2jkwSB1icqYh2cfDfVxdx4df189oLKnC5fSwqPfgyP3hooxujYzAu3fDVmz",
      at: 0,
    )
    #expect(error != nil)
    #expect(error?.contains("tpub") == true)
  }

  @Test func `reject duplicate xpub`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    let xpub = "tpubDFH9dgzveyD8zTbPUFuLrGmCydNvxehyNdUXKJAQN8x4aZ4j6UZqGfnqFrD4NqyaTVGKbvEW54tsvPTK2UoSbCC1PJY8iCNiwTL3RWZEheQ"
    vm.cosignerXpubs = [xpub, ""]

    let error = vm.validateCosignerXpub(xpub, at: 1)
    #expect(error != nil)
    #expect(error?.contains("Duplicate") == true)
  }

  @Test func `reject empty xpub`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    vm.cosignerXpubs = ["", ""]

    let error = vm.validateCosignerXpub("", at: 0)
    #expect(error != nil)
  }

  // MARK: - Extended Public Key Structure

  private static let tpub1 =
    "tpubDFH9dgzveyD8zTbPUFuLrGmCydNvxehyNdUXKJAQN8x4aZ4j6UZqGfnqFrD4NqyaTVGKbvEW54tsvPTK2UoSbCC1PJY8iCNiwTL3RWZEheQ"
  private static let tpub2 =
    "tpubDF2rnouQaaYrXF4noGTv6rQYmx87cQ4GrUdhpvXkhtChwQPbdGTi8GA88NUaSrwZBwNsTkC9bFkkC8vDyGBVVAQTZ2AS6gs68RQXtXcCvkP"

  /// A cosigner field must hold exactly one key. Text that starts with a valid
  /// tpub and then carries descriptor syntax would add a second, hidden key to
  /// the wallet if it were spliced into the descriptor.
  @Test func `reject xpub with injected second key`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    vm.cosignerXpubs = ["", ""]

    let injected = "\(Self.tpub1)/0/*,[aabbccdd/48'/1'/0'/2']\(Self.tpub2)"
    #expect(vm.validateCosignerXpub(injected, at: 0) != nil)
  }

  @Test func `reject xpub with bad checksum`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    vm.cosignerXpubs = ["", ""]

    // Last character changed (Q -> R)
    let corrupted = String(Self.tpub1.dropLast()) + "R"
    #expect(vm.validateCosignerXpub(corrupted, at: 0) != nil)
  }

  @Test func `reject truncated xpub`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    vm.cosignerXpubs = ["", ""]

    #expect(vm.validateCosignerXpub(String(Self.tpub1.dropLast(10)), at: 0) != nil)
    #expect(vm.validateCosignerXpub("tpubA", at: 0) != nil)
  }

  /// A SLIP132 Vpub and the tpub it converts to (the same key).
  private static let vpub =
    "Vpub5kv6Y3xqGFyhZQyCz8LzaSwVzAJLJTvHcUewWAhrLRRRjZeYs53qrfspVEBKZw6rvwGy8Z1ef7e7Vzsu3BLF6MkjFXWnLpmftKQT1Eub5Cf"
  private static let vpubAsTpub =
    "tpubDE4AYPPuhwTk7ENvANSMNU84wRecxjikg4e1WFHE4a6fxsNogCqnA7zzxyDoXp93JeyWNViXEKnkqaysaCrZRnTZDLYXnmbt7zrGxWYc3Mx"

  @Test func `accept vpub cosigner`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    vm.cosignerXpubs = ["", ""]

    #expect(vm.validateCosignerXpub(Self.vpub, at: 0) == nil)
  }

  @Test func `accept xpub with surrounding whitespace`() throws {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    vm.cosignerXpubs = ["", ""]

    let padded = "  \(Self.tpub1)\n"
    #expect(vm.validateCosignerXpub(padded, at: 0) == nil)

    // The descriptor is built from the key alone
    let withPadding = try BitcoinService.buildDescriptor(
      requiredSignatures: 2,
      cosigners: [
        (xpub: padded, fingerprint: "73c5da0a", derivationPath: "m/48'/1'/0'/2'"),
        (xpub: Self.tpub2, fingerprint: "0f056943", derivationPath: "m/48'/1'/0'/2'"),
      ],
      network: .testnet4,
      isChange: false,
    )
    let withoutPadding = try BitcoinService.buildDescriptor(
      requiredSignatures: 2,
      cosigners: [
        (xpub: Self.tpub1, fingerprint: "73c5da0a", derivationPath: "m/48'/1'/0'/2'"),
        (xpub: Self.tpub2, fingerprint: "0f056943", derivationPath: "m/48'/1'/0'/2'"),
      ],
      network: .testnet4,
      isChange: false,
    )
    #expect(withPadding == withoutPadding)
  }

  @Test func `reject duplicate across formats`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    vm.cosignerXpubs = [Self.vpub, ""]

    let error = vm.validateCosignerXpub(Self.vpubAsTpub, at: 1)
    #expect(error != nil)
    #expect(error?.contains("Duplicate") == true)
  }

  // MARK: - Key Placement (BIP48 depth and last step)

  /// Keys that decode correctly but do not sit at m/48'/coin'/0'/2'. The first is
  /// a real account-level key (descriptor vector #17). The rest are the descriptor
  /// vector #13 key (depth 4, last step 2') re-encoded with its depth or last-step
  /// field changed; the key material is untouched.
  private static let keysOffTheBIP48Path: [(name: String, xpub: String)] = [
    ("single-sig account key, depth 3, last step 0'",
     "tpubDDtPnSgWYk8dDnaDwnof4ehcnjuL5VoUt1eW2MoAed1grPHuXPDnkX1fWMvXfcz3NqFxPbhqNZ3QBdYjLz2hABeM9Z2oqMR1Gt2HHYDoCgh"),
    ("depth 4, last step 1' (nested segwit script type)",
     "tpubDFS7QGevX3YHN1stvEwMdMtM5dB74oDTFGjuyqc7MVVSqa4HgZke1R79Pc1jw6dWs6HGBBXLMMxwwezcuVftj9VG4FeuDsoMPb3KRfWhjgd"),
    ("depth 4, last step 2 (not hardened)",
     "tpubDFS7QGenBP1KEHR6YkZYvhqwuwHMcbecK9hvYtWvjbMQ7jcKavWfdoYZnXmSumJzTLCQG6QgR3hotdqJ81YNTpizoyi8wp85KWd93zJeCkc"),
    ("depth 5, last step 2'",
     "tpubDHKFG4AwjMDHGLLLVCACx2iepbeaWRAdFi8CrEHGonKirZE14aF9AuPwRR9AfEYuSh6WMrfZXNoofjSVEmZUyrjuFKxeNNtc3sozzEFXicz"),
    ("depth 3, last step 2'",
     "tpubDDYyYV8uJjsHYo5QRDEgKmByE9ph6xwj7usQ6WXwTubuzjLNz1ETbYEjvGbVBMjyZJED5ik91JPgJnTsW42ts2Y362JnyiJCQR96tDRr1yD"),
    ("depth 0, last step 2'",
     "tpubD7uZy8aqfprHyVC1KErPPMtwqV5rzncNvDVBxvuwT6XChzVws9iSEVVwfYmxxYXajCvmAWs1EBmVGMzwtyk1gnEEr4q1tiQawE8kjBfLo8Q"),
  ]

  @Test func `accept key at BIP 48 path`() {
    // Testnet: tpub and SLIP132 Vpub, both depth 4 with a last step of 2'
    #expect(SetupWizardViewModel.validateXpub(Self.tpub1, for: .testnet4) == nil)
    #expect(SetupWizardViewModel.validateXpub(Self.vpub, for: .testnet4) == nil)
    #expect(SetupWizardViewModel.validateXpub(Self.tpub1, for: .signet) == nil)

    // Mainnet (descriptor vector #3)
    let mainnetKey = "xpub6FC1fXFP1GXLX5TKtcjHGT4q89SDRehkQLtbKJ2PzWcvbBHtyDsJPLtpLtkGqYNYZdVVAjRQ5kug9CsapegmmeRutpP7PW4u4wVF9JfkDhw"
    #expect(SetupWizardViewModel.validateXpub(mainnetKey, for: .mainnet) == nil)
  }

  @Test func `reject key not at BIP 48 path`() {
    for (name, xpub) in Self.keysOffTheBIP48Path {
      let error = SetupWizardViewModel.validateXpub(xpub, for: .testnet4)
      #expect(error != nil, "\(name) should be rejected")
      #expect(error?.contains("m/48'/1'/0'/2'") == true, "\(name): unexpected message '\(error ?? "nil")'")

      // The cosigner entry screen goes through the same check
      let vm = SetupWizardViewModel()
      vm.network = .testnet4
      vm.cosignerXpubs = ["", ""]
      #expect(vm.validateCosignerXpub(xpub, at: 0) != nil, "\(name) should be rejected on entry")
    }
  }

  @Test func `reject mainnet key not at BIP 48 path`() {
    // Account-level key (depth 3, last step 0')
    let accountKey = "xpub6CUGRUonZSQ4TWtTMmzXdrXDtypWKiKrhko4egpiMZbpiaQL2jkwSB1icqYh2cfDfVxdx4df189oLKnC5fSwqPfgyP3hooxujYzAu3fDVmz"
    let accountError = SetupWizardViewModel.validateXpub(accountKey, for: .mainnet)
    #expect(accountError?.contains("m/48'/0'/0'/2'") == true)
    #expect(accountError?.contains("3 steps") == true)
    #expect(accountError?.contains("last step of 0'") == true)

    // Master public key (depth 0)
    let masterKey = "Zpub6vZyhw1ShkEwP45J3TumYQietzUhSMreYW7k4sCza1iYaH9LrzR3inCtQ91szWGaMYWVNy74YBE9n1gmPHBzq2wEFGR83SMcFGuAbGkfiwg"
    #expect(SetupWizardViewModel.validateXpub(masterKey, for: .mainnet)?.contains("0 steps") == true)
  }

  /// Only for a key that is already part of a saved wallet (see CosignerEditTests).
  @Test func `placement check can be skipped for key already saved`() {
    for (name, xpub) in Self.keysOffTheBIP48Path {
      #expect(
        SetupWizardViewModel.validateXpub(xpub, for: .testnet4, checkingPlacement: false) == nil,
        "\(name) is still a valid extended public key",
      )
    }
    // Skipping placement never skips the structural checks
    #expect(SetupWizardViewModel.validateXpub("tpubA", for: .testnet4, checkingPlacement: false) != nil)
  }

  /// The wizard builds descriptors only from cosigners that pass every check,
  /// even when the list was filled in without going through the entry screen.
  @Test func `wizard builds descriptors only from standard cosigners`() {
    func wizard(_ change: (SetupWizardViewModel) -> Void) -> SetupWizardViewModel {
      let vm = SetupWizardViewModel()
      vm.network = .testnet4
      vm.requiredSignatures = 2
      vm.totalCosigners = 2
      vm.resizeCosigners()
      vm.cosignerXpubs = [Self.tpub1, Self.tpub2]
      vm.cosignerFingerprints = ["73c5da0a", "0f056943"]
      change(vm)
      vm.currentStep = .cosignerImport
      vm.goToNext()
      return vm
    }

    let standard = wizard { _ in }
    #expect(standard.currentStep == .verify)
    #expect(standard.externalDescriptor.contains("[0f056943/48'/1'/0'/2']\(Self.tpub2)/0/*"))

    let rejected: [(name: String, vm: SetupWizardViewModel, message: String)] = [
      ("key off the BIP48 path",
       wizard { $0.cosignerXpubs[1] = Self.keysOffTheBIP48Path[0].xpub }, "m/48'/1'/0'/2'"),
      ("account 1 path", wizard { $0.cosignerDerivationPaths[1] = "m/48'/1'/1'/2'" }, "account 0"),
      ("mainnet path", wizard { $0.cosignerDerivationPaths[1] = "m/48'/0'/0'/2'" }, "mainnet"),
      ("non-BIP48 path", wizard { $0.cosignerDerivationPaths[1] = "m/84'/1'/0'" }, "BIP48"),
      ("bad fingerprint", wizard { $0.cosignerFingerprints[1] = "0f05694z" }, "hex"),
      ("duplicate key", wizard { $0.cosignerXpubs[1] = Self.tpub1 }, "Duplicate"),
    ]

    for (name, vm, message) in rejected {
      #expect(vm.currentStep == .cosignerImport, "\(name): the wizard must not advance")
      #expect(vm.externalDescriptor.isEmpty && vm.internalDescriptor.isEmpty, "\(name): no descriptor may be built")
      #expect(vm.errorMessage?.contains("Cosigner 2") == true, "\(name): '\(vm.errorMessage ?? "nil")'")
      #expect(vm.errorMessage?.contains(message) == true, "\(name): '\(vm.errorMessage ?? "nil")'")
    }
  }

  // MARK: - Derivation Path Network Validation

  @Test func `valid testnet derivation path`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    #expect(vm.validateDerivationPath("m/48'/1'/0'/2'") == nil)
  }

  @Test func `valid mainnet derivation path`() {
    let vm = SetupWizardViewModel()
    vm.network = .mainnet
    #expect(vm.validateDerivationPath("m/48'/0'/0'/2'") == nil)
  }

  @Test func `reject testnet path on mainnet`() {
    let vm = SetupWizardViewModel()
    vm.network = .mainnet
    let error = vm.validateDerivationPath("m/48'/1'/0'/2'")
    #expect(error != nil)
    let lower = error?.lowercased() ?? ""
    #expect(lower.contains("testnet"))
    #expect(lower.contains("mainnet"))
  }

  @Test func `reject mainnet path on testnet`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    let error = vm.validateDerivationPath("m/48'/0'/0'/2'")
    #expect(error != nil)
    let lower = error?.lowercased() ?? ""
    #expect(lower.contains("mainnet"))
    #expect(lower.contains("testnet"))
  }

  @Test func `reject non zero account on testnet`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    let error = vm.validateDerivationPath("m/48'/1'/1'/2'")
    #expect(error != nil)
    #expect(error?.contains("account 0") == true)
  }

  @Test func `reject non zero account on mainnet`() {
    let vm = SetupWizardViewModel()
    vm.network = .mainnet
    let error = vm.validateDerivationPath("m/48'/0'/5'/2'")
    #expect(error != nil)
    #expect(error?.contains("account 0") == true)
  }

  @Test func `reject invalid BIP 48 format`() {
    let vm = SetupWizardViewModel()
    vm.network = .testnet4
    // Wrong script type
    #expect(vm.validateDerivationPath("m/48'/1'/0'/1'") != nil)
    // Missing hardened
    #expect(vm.validateDerivationPath("m/48/1/0/2") != nil)
    // Wrong purpose
    #expect(vm.validateDerivationPath("m/44'/1'/0'/2'") != nil)
    // Empty
    #expect(vm.validateDerivationPath("") != nil)
  }

  @Test func `cosigner info validation`() {
    let valid = CosignerInfo(
      label: "Test",
      xpub: "tpubDFH9dgzveyD8",
      fingerprint: "73c5da0a",
      derivationPath: "m/48'/1'/0'/2'",
      orderIndex: 0,
    )
    #expect(valid.isValidFingerprint)

    let invalidFP = CosignerInfo(
      label: "Test",
      xpub: "tpubDFH9dgzveyD8",
      fingerprint: "73c5da",
      derivationPath: "m/48'/1'/0'/2'",
      orderIndex: 0,
    )
    #expect(!invalidFP.isValidFingerprint)
  }

  // MARK: - Cross-Network Key Rejection (Paste, Toggle, Scan, Build)

  private static let mainnetBIP48Xpub =
    "xpub6FC1fXFP1GXLX5TKtcjHGT4q89SDRehkQLtbKJ2PzWcvbBHtyDsJPLtpLtkGqYNYZdVVAjRQ5kug9CsapegmmeRutpP7PW4u4wVF9JfkDhw"

  @Test func `pasting opposite network key never rewrites it to target network`() throws {
    let mainnetVM = SetupWizardViewModel()
    mainnetVM.network = .mainnet
    mainnetVM.totalCosigners = 2
    mainnetVM.resizeCosigners()

    // Pasting a testnet tpub or Vpub on Mainnet keeps the raw prefix so validation rejects it
    mainnetVM.pasteCosignerXpub("  \(Self.tpub1)\n")
    #expect(mainnetVM.cosignerXpubs[0] == Self.tpub1)
    #expect(mainnetVM.validateCosignerXpub(mainnetVM.cosignerXpubs[0], at: 0)?.contains("xpub or Zpub") == true)

    mainnetVM.pasteCosignerXpub(Self.vpub)
    #expect(mainnetVM.cosignerXpubs[0] == Self.vpub)
    #expect(mainnetVM.validateCosignerXpub(mainnetVM.cosignerXpubs[0], at: 0)?.contains("xpub or Zpub") == true)

    // Pasting a same-network Zpub on Mainnet still normalizes to xpub
    let mainnetZpub = try #require(URService.toggleXpubFormat(Self.mainnetBIP48Xpub, isTestnet: false))
    mainnetVM.pasteCosignerXpub(mainnetZpub)
    #expect(mainnetVM.cosignerXpubs[0] == Self.mainnetBIP48Xpub)
    #expect(mainnetVM.validateCosignerXpub(mainnetVM.cosignerXpubs[0], at: 0) == nil)

    // Pasting a mainnet xpub or Zpub on Testnet4 keeps the raw prefix so validation rejects it
    let testnetVM = SetupWizardViewModel()
    testnetVM.network = .testnet4
    testnetVM.totalCosigners = 2
    testnetVM.resizeCosigners()

    testnetVM.pasteCosignerXpub(Self.mainnetBIP48Xpub)
    #expect(testnetVM.cosignerXpubs[0] == Self.mainnetBIP48Xpub)
    #expect(testnetVM.validateCosignerXpub(testnetVM.cosignerXpubs[0], at: 0)?.contains("tpub or Vpub") == true)

    testnetVM.pasteCosignerXpub(mainnetZpub)
    #expect(testnetVM.cosignerXpubs[0] == mainnetZpub)
    #expect(testnetVM.validateCosignerXpub(testnetVM.cosignerXpubs[0], at: 0)?.contains("tpub or Vpub") == true)

    // Pasting a same-network Vpub on Testnet4 still normalizes to tpub
    testnetVM.pasteCosignerXpub(Self.vpub)
    #expect(testnetVM.cosignerXpubs[0] == Self.vpubAsTpub)
    #expect(testnetVM.validateCosignerXpub(testnetVM.cosignerXpubs[0], at: 0) == nil)
  }

  @Test func `toggling format never converts opposite network key`() {
    let mainnetVM = SetupWizardViewModel()
    mainnetVM.network = .mainnet
    mainnetVM.totalCosigners = 2
    mainnetVM.resizeCosigners()

    mainnetVM.cosignerXpubs[0] = Self.tpub1
    mainnetVM.toggleCosignerXpubFormat()
    #expect(mainnetVM.cosignerXpubs[0] == Self.tpub1)

    mainnetVM.cosignerXpubs[0] = Self.vpub
    mainnetVM.toggleCosignerXpubFormat()
    #expect(mainnetVM.cosignerXpubs[0] == Self.vpub)

    let testnetVM = SetupWizardViewModel()
    testnetVM.network = .testnet4
    testnetVM.totalCosigners = 2
    testnetVM.resizeCosigners()

    testnetVM.cosignerXpubs[0] = Self.mainnetBIP48Xpub
    testnetVM.toggleCosignerXpubFormat()
    #expect(testnetVM.cosignerXpubs[0] == Self.mainnetBIP48Xpub)
  }

  @Test func `scanning opposite network key without path is rejected immediately`() throws {
    let mainnetVM = SetupWizardViewModel()
    mainnetVM.network = .mainnet
    mainnetVM.totalCosigners = 2
    mainnetVM.resizeCosigners()

    // Raw tpub QR has no derivation path; must be rejected instead of rewritten to xpub
    mainnetVM.applyScannedCosigner(.hdKey(xpub: Self.tpub1, fingerprint: "", derivationPath: ""))
    #expect(mainnetVM.cosignerXpubs[0].isEmpty)
    #expect(mainnetVM.cosignerErrors[0]?[.xpub]?.contains("xpub or Zpub") == true)

    // Raw Vpub QR with a mainnet origin claim must also be rejected
    mainnetVM.applyScannedCosigner(.hdKey(xpub: Self.vpub, fingerprint: "73c5da0a", derivationPath: "m/48'/0'/0'/2'"))
    #expect(mainnetVM.cosignerXpubs[0].isEmpty)
    #expect(mainnetVM.cosignerFingerprints[0].isEmpty)
    #expect(mainnetVM.cosignerErrors[0]?[.xpub]?.contains("xpub or Zpub") == true)

    // Scanning a valid same-network Zpub succeeds, normalizes to xpub, and clears the error
    let mainnetZpub = try #require(URService.toggleXpubFormat(Self.mainnetBIP48Xpub, isTestnet: false))
    mainnetVM.applyScannedCosigner(.hdKey(xpub: mainnetZpub, fingerprint: "73c5da0a", derivationPath: "m/48'/0'/0'/2'"))
    #expect(mainnetVM.cosignerXpubs[0] == Self.mainnetBIP48Xpub)
    #expect(mainnetVM.cosignerFingerprints[0] == "73c5da0a")
    #expect(mainnetVM.cosignerErrors[0]?[.xpub] == nil)

    // Opposite direction: raw mainnet xpub scanned into a testnet wallet
    let testnetVM = SetupWizardViewModel()
    testnetVM.network = .testnet4
    testnetVM.totalCosigners = 2
    testnetVM.resizeCosigners()

    testnetVM.applyScannedCosigner(.hdKey(xpub: Self.mainnetBIP48Xpub, fingerprint: "", derivationPath: ""))
    #expect(testnetVM.cosignerXpubs[0].isEmpty)
    #expect(testnetVM.cosignerErrors[0]?[.xpub]?.contains("tpub or Vpub") == true)
  }

  @Test func `descriptor builders reject opposite network keys`() {
    #expect(throws: AppError.self) {
      try BitcoinService.buildDescriptor(
        requiredSignatures: 1,
        cosigners: [(xpub: Self.tpub1, fingerprint: "73c5da0a", derivationPath: "m/48'/0'/0'/2'")],
        network: .mainnet,
        isChange: false,
      )
    }

    #expect(throws: AppError.self) {
      try BitcoinService.buildCombinedDescriptor(
        requiredSignatures: 1,
        cosigners: [(xpub: Self.vpub, fingerprint: "73c5da0a", derivationPath: "m/48'/0'/0'/2'")],
        network: .mainnet,
      )
    }

    #expect(throws: AppError.self) {
      try BitcoinService.buildDescriptor(
        requiredSignatures: 1,
        cosigners: [(xpub: Self.mainnetBIP48Xpub, fingerprint: "73c5da0a", derivationPath: "m/48'/1'/0'/2'")],
        network: .testnet4,
        isChange: false,
      )
    }
  }
}
