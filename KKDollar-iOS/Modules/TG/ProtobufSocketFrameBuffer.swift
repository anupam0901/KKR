//
//  ProtobufSocketFrameBuffer.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 25/7/25.
//

// Buffers a byte stream, extracting Protobuf messages framed as [varint][protobuf-message].
final class ProtobufSocketFrameBuffer {
    private var buffer = Data()
    private(set) var clearCount = 0
    private(set) var lastClearReason: String = ""

    /// Appends new bytes from the socket.
    func append(_ data: Data) {
        buffer.append(data)
    }

    /// Pops the next available frame, or nil if not enough data yet.
    /// Returns the extracted Data for a single protobuf message.
    func nextFrame() -> Data? {
        let start = 0
        guard buffer.count > 0 else { return nil }
        guard let (msgLength, varintLen) = decodeVarintWithLength(from: buffer, start: start) else {
            return nil
        }
        let totalNeeded = start + varintLen + msgLength

        // Defensive: bounds check
        if msgLength <= 0 || msgLength > 2_000_000 {
            // print("❗️Message length too large (\(msgLength)) or negative. Clearing buffer.")
            lastClearReason = "Message length too large (\(msgLength)) or negative. Clearing buffer."
            logBufferClear(reason: lastClearReason)
            clear()
            return nil
        }
        if totalNeeded > buffer.count {
            LogWriter.shared.log("Not enough data: want \(totalNeeded), have \(buffer.count)")
            return nil
        }
        // Extra sanity: range must be valid
        let frameRange = (start + varintLen)..<totalNeeded
        if frameRange.lowerBound < 0 || frameRange.upperBound > buffer.count || frameRange.lowerBound > frameRange.upperBound {
            // print("❗️Invalid subdata range: \(frameRange), buffer.count \(buffer.count). Clearing buffer.")
            lastClearReason = "Invalid subdata range: \(frameRange), buffer.count \(buffer.count). Clearing buffer."
            logBufferClear(reason: lastClearReason)
            clear()
            return nil
        }

//        LogWriter.shared.log("Extracting frame: msgLength \(msgLength), varintLen \(varintLen), totalNeeded \(totalNeeded), buffer.count \(buffer.count)")
        let messageData = buffer.subdata(in: frameRange)
        buffer.removeSubrange(0..<totalNeeded)
//        LogWriter.shared.log("Buffer count after extraction: \(buffer.count)")
        return messageData
    }

    private func logBufferClear(reason: String) {
        clearCount += 1
        let preview = buffer.prefix(16).map { String(format: "%02x", $0) }.joined(separator: " ")
        LogWriter.shared.log("""
        🚨 [FrameBuffer] Clearing buffer!
        ➡️ Reason: \(reason)
        ➡️ clearCount: \(clearCount)
        ➡️ Buffer preview (first 16 bytes): [\(preview)]
        """)
    }

    /// Decode varint at start index. Returns (value, bytes used) or nil if incomplete/corrupted.
    private func decodeVarintWithLength(from data: Data, start: Int) -> (Int, Int)? {
        guard start < data.count else { return nil }
        var value = 0
        var shift = 0
        var idx = start
        let bytes = data

        while idx < bytes.count {
            let byte = bytes[idx]
            value |= Int(byte & 0x7F) << shift
            if (byte & 0x80) == 0 {
                // Complete varint, return (value, bytes used)
                let used = idx - start + 1
                // Extra sanity check: disallow absurdly large lengths (paranoia)
                if used > 5 { // >5 bytes means > 32 bits (UInt32) in protobuf varint
                    LogWriter.shared.log("decodeVarintWithLength: Varint too long (\(used) bytes), possible corruption.")
                    return nil
                }
                return (value, used)
            }
            shift += 7
            if shift > 28 { // safety: protobuf UInt32 uses max 5 bytes
                LogWriter.shared.log("decodeVarintWithLength: Shift exceeded 28 bits, possible corruption.")
                return nil
            }
            idx += 1
        }
        // Incomplete varint
        return nil
    }

    /// Discard all buffered data (e.g. after unrecoverable error)
    func clear() {
        buffer.removeAll()
    }

    /// Reset clear counter (optional helper for diagnostics)
    func resetClearCount() {
        clearCount = 0
        lastClearReason = ""
    }
}

import SwiftProtobuf

extension SwiftProtobuf.Message {
    /// Serializes as [varint length][protobuf payload] (for socket send)
    func serializedDelimitedData() throws -> Data {
        let messageData = try self.serializedData()
        let lengthPrefix = messageData.count.encodeVarint()
        return lengthPrefix + messageData
    }
}

extension Int {
    /// Encodes this integer as protobuf varint (base-128)
    func encodeVarint() -> Data {
        var value = self
        var bytes: [UInt8] = []
        repeat {
            var byte = UInt8(value & 0x7F)
            value = value >> 7
            if value != 0 {
                byte |= 0x80
            }
            bytes.append(byte)
        } while value != 0
        return Data(bytes)
    }
}
