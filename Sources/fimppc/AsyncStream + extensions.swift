//
//  AsyncStream + extensions.swift
//  fimppc
//
//  Created by Ky on 2025-12-03.
//  Public domain, under The Fair License. See LICENSE.txt
//

import Foundation



internal extension AsyncStream {
    init<C: Collection>(_ source: C)
    where C.Element == Self.Element,
        Element: Sendable
    {
        var iterator = source.makeIterator()
        self.init { continuation in
            if let next = iterator.next() {
                continuation.yield(next)
            }
            else {
                continuation.finish()
            }
        }
    }
}




internal extension AsyncSequence {
    func collect() async throws(Failure) -> [Element] {
        var result: [Element] = []
        for try await element in self {
            result.append(element)
        }
        return result
    }
}
