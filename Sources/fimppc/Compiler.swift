//
//  Compiler.swift
//  fimppc
//
//  Created by Ky on 2025-12-03.
//  Public domain, under The Fair License. See LICENSE.txt
//

import Foundation

import Covfefe
import Introspection
import OptionalTools
import SimpleLogging



private let grammarResource = (name: "FiM++ 1.1 grammar EBNF", extension: ".txt")



public struct Compiler {
    let grammar: Grammar
    
    
    init() throws {
        let grammarFileUrl = try Bundle.main.url(
            forResource: grammarResource.name,
            withExtension: grammarResource.extension
        )
            .unwrappedOrThrow(error: CorruptedBundleError.noGrammarFileFound)
        
        let grammarFileContents = try String(contentsOf: grammarFileUrl, encoding: .utf8)
        
        grammar = try Grammar(ebnf: grammarFileContents, start: "report")
    }
}



public enum CorruptedBundleError: LocalizedError {
    
    /// The file which says how to parse FiM++ wasn't found
    case noGrammarFileFound
    
    
    public var errorDescription: String {
        switch self {
        case .noGrammarFileFound:
            return "No grammar file found in the bundle."
        }
    }
    
    
    public var failureReason: String {
        switch self {
        case .noGrammarFileFound:
            return "The grammar file is missing from the bundle."
        }
    }
    
    
    public var recoverySuggestion: String {
        switch self {
        case .noGrammarFileFound:
            return "\(Introspection.appName) might be corrupted. You may need to re-download it, or modify the distribution to include the necessary grammar file (\(grammarResource.name).\(grammarResource.extension))"
        }
    }
}



// MARK: - compile

public extension Compiler {
    func compile(_ sourceFilePaths: [URL]) async -> [Data] {
        await compile(sourceFilePaths.map { (url: URL) -> LazySourceLoader in
            let fileURL = url
            return { @Sendable () async throws -> String in
                let data = try Data(contentsOf: fileURL)
                let string = String(data: data, encoding: .utf8)
                return try string.unwrappedOrThrow(error: EncodingError(incorrectlyEncodedFile: fileURL))
            }
        })
    }
    
    
    func compile(_ sources: [LazySourceLoader]) async -> [Data] {
        let tasks: [Task<String, Error>] = sources.map { sourceLoader in
            Task { try await sourceLoader() }
        }
        var outputs: [Data] = []
        for task in tasks {
            do {
                let source = try await task.value
                outputs.append(await compile(source))
            } catch {
                log(error: error)
            }
        }
        return outputs
    }
    
    
    func compile(_ source: String) async -> Data {
        return "TODO".data(using: .utf8)!
    }
    
    
    
    typealias LazySourceLoader = @Sendable () async throws -> String
}



private struct EncodingError: LocalizedError {
    
    let incorrectlyEncodedFile: URL
    
    var errorDescription: String? {
        "FiM++ source files need to be UTF-8 plain-text files, but I couldn't read them like that."
    }
    
    
    var failureReason: String? {
        "The file \"\(incorrectlyEncodedFile.lastPathComponent)\" is not UTF-8 plain-text."
    }
    
    
    var recoverySuggestion: String? {
        "Please make sure that this file is saved as UTF-8 plain-text: \(incorrectlyEncodedFile.path(percentEncoded: false))"
    }
}

