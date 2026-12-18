import Foundation

public enum ApprovalError: Error, Sendable {
  case badParams
  case notSignable(String)
  case unsupportedKind
}

/// Pure, testable computation of the signable digest and JSON-RPC result for a wallet
/// approval kind. No key material and no side effects. This is the single native owner
/// of "what exactly gets signed and what is returned" so the popup's params can never be
/// interpreted as the signing input.
/// The single rule for turning a `personal_sign` message param into the bytes that are
/// signed and displayed. It matches MetaMask's normalization: a `0x`-prefixed string is
/// hex-encoded bytes and must be valid hex; any other string is signed as its UTF-8 bytes.
/// Many dapps (for example SIWE sign-ins) send the plain message text.
public enum PersonalSignMessage {
  public static func bytes(_ message: String) -> [UInt8]? {
    if message.hasPrefix("0x") { return Hex.data(message) }
    return Array(message.utf8)
  }

  /// Human-readable form: the UTF-8 text when the bytes decode, otherwise the raw param.
  public static func display(_ message: String) -> String {
    guard let bytes = bytes(message), let text = String(bytes: bytes, encoding: .utf8)
    else { return message }
    return text
  }
}

public enum RequestExecutor {
  /// The 32-byte digest the account key must sign for a request kind.
  public static func signableDigest(for request: WalletPendingRequest) throws -> [UInt8] {
    switch request.kind {
    case .message:
      return MessageHash.eip191(message: try selfMessage(request.params))
    case .siwe:
      return MessageHash.eip191(message: Data(try SIWE.message(from: request.params).utf8))
    case .typedData:
      return try EIP712.prefixedHash(of: typedDataParams(request.params))
    case .send:
      return try transactionDigest(request)
    case .connect:
      return MessageHash.eip191(message: Data("Stupid Wallet: connect \(request.account)".utf8))
    case .chain:
      return MessageHash.eip191(message: Data("Stupid Wallet: chain \(request.chainId)".utf8))
    case .batch, .denied, .passthrough:
      throw ApprovalError.notSignable(request.method)
    }
  }

  /// The method-appropriate JSON-RPC result paired with an already-produced signature.
  public static func resultValue(
    signature: [UInt8], for request: WalletPendingRequest
  ) throws -> JSONValue {
    switch request.kind {
    case .message, .typedData:
      return .string("0x" + Hex.encode(signature))
    case .siwe:
      guard case .object(let params) = request.params,
        let message = params["message"]?.stringValue
      else { throw ApprovalError.badParams }
      var response: [String: JSONValue] = [
        "accounts": .array([
          .object([
            "address": .string(request.account),
            "capabilities": .object([
              "signInWithEthereum": .object([
                "message": .string(message),
                "signature": .string("0x" + Hex.encode(signature)),
              ])
            ]),
          ])
        ])
      ]
      if let chainIDs = params["responseChainIds"] { response["chainIds"] = chainIDs }
      return .object(response)
    case .connect:
      // eth_requestAccounts / wallet_connect resolve to the account list.
      return .array([.string(request.account)])
    case .chain:
      return .null
    case .send:
      return .string("0x" + Hex.encode(try signedTransaction(signature: signature, for: request)))
    case .batch, .denied, .passthrough:
      throw ApprovalError.notSignable(request.method)
    }
  }

  /// Serializes the authenticated signature into the exact raw transaction submitted to
  /// `eth_sendRawTransaction`.
  public static func signedTransaction(
    signature: [UInt8], for request: WalletPendingRequest
  ) throws -> [UInt8] {
    switch try transaction(request) {
    case .legacy(let transaction): return try transaction.signedPayload(signature: signature)
    case .eip1559(let transaction): return try transaction.signedPayload(signature: signature)
    }
  }

  // MARK: message

  /// params = [message, address] (standard EIP-1193 `personal_sign` order, as sent by
  /// viem/wagmi and MetaMask). The message is the first element; see `PersonalSignMessage`
  /// for how it becomes bytes.
  private static func selfMessage(_ params: JSONValue) throws -> Data {
    guard case .array(let array) = params, array.count >= 2,
      case .string(let message) = array[0],
      let bytes = PersonalSignMessage.bytes(message)
    else { throw ApprovalError.badParams }
    return Data(bytes)
  }

  // MARK: typed data

  /// Standard `eth_signTypedData_v4` params are `[address, jsonString]` (viem/wagmi,
  /// MetaMask). Unwrap the serialized EIP-712 object the hasher consumes.
  private static func typedDataParams(_ params: JSONValue) throws -> JSONValue {
    if case .array(let array) = params, array.count >= 2,
      case .string(let json) = array[1],
      let data = json.data(using: .utf8),
      let object = try? JSONDecoder().decode(JSONValue.self, from: data)
    {
      return object
    }
    // Accept a bare object too (canonical pending-record form used by hermetic tests).
    if case .object = params { return params }
    throw ApprovalError.badParams
  }

  // MARK: transaction

  /// eth_sendTransaction params = [ { ... } ]. Returns the canonical 32-byte signing
  /// digest (legacy or EIP-1559) for the transaction, mixing the request ID in so the
  /// digest is bound to the pending record.
  private static func transactionDigest(_ request: WalletPendingRequest) throws -> [UInt8] {
    let payload: [UInt8]
    switch try transaction(request) {
    case .legacy(let transaction): payload = try transaction.signingPayload()
    case .eip1559(let transaction): payload = try transaction.signingPayload()
    }
    return Keccak.keccak256(payload)
  }

  private enum ParsedTransaction {
    case legacy(LegacyTransaction)
    case eip1559(EIP1559Transaction)
  }

  private static func transaction(_ request: WalletPendingRequest) throws -> ParsedTransaction {
    guard case .array(let items) = request.resolvedParams ?? request.params,
      case .object(let tx) = items.first
    else { throw ApprovalError.badParams }

    func h(_ key: String) -> String { tx[key]?.stringValue ?? "" }
    let chainID = tx["chainId"]?.intValue ?? 1
    if tx["type"]?.stringValue == "0x2" || (!h("maxFeePerGas").isEmpty) {
      return .eip1559(
        EIP1559Transaction(
          chainId: chainID,
          nonce: h("nonce"),
          maxPriorityFeePerGas: h("maxPriorityFeePerGas"),
          maxFeePerGas: h("maxFeePerGas"),
          gasLimit: h("gas"),
          to: h("to").isEmpty ? nil : h("to"),
          value: h("value"),
          data: h("data")
        ))
    } else {
      return .legacy(
        LegacyTransaction(
          nonce: h("nonce"),
          gasPrice: h("gasPrice"),
          gasLimit: h("gas"),
          to: h("to").isEmpty ? nil : h("to"),
          value: h("value"),
          data: h("data"),
          chainId: chainID
        ))
    }
  }
}

extension JSONValue {
  var intValue: Int? {
    guard case .string(let s) = self else { return nil }
    return Int(s.replacingOccurrences(of: "0x", with: ""), radix: 16) ?? Int(s)
  }
}
