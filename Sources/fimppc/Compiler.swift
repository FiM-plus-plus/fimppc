//
//  Compiler.swift
//  fimppc
//
//  Created by Ky on 2025-12-03.
//  Public domain, under The Fair License. See LICENSE.txt
//

import Foundation

@preconcurrency import Covfefe
import Introspection
import OptionalTools
import SimpleLogging



private let grammarResource = (name: "FiM++ 1.1 grammar EBNF", extension: "txt")



public struct Compiler: Sendable {
    let grammar: Grammar
    let parser: Parser
    
    
    init() throws {
        print("Resources at", Bundle.main.resourceURL ?? "(null)")
        let grammarFileUrl = try Bundle.main.url(
            forResource: grammarResource.name,
            withExtension: grammarResource.extension
        )
            .unwrappedOrThrow(error: CorruptedBundleError.noGrammarFileFound)
        
//        let x = #resourceLiteral(resourceName: grammarResource.name, withExtension: grammarResource.name)
//        PackageResources.fim___1_1_grammar_EBNF
        Bundle.module.FiM___1_1_grammar_EBNF
        
        let grammarFileContents = try String(contentsOf: grammarFileUrl, encoding: .utf8)
        
        grammar = try Grammar(ebnf: grammarFileContents, start: "report")
        parser = EarleyParser(grammar: grammar)
    }
}



public enum CorruptedBundleError: LocalizedError {
    
    /// The file which says how to parse FiM++ wasn't found
    case noGrammarFileFound
    
    
    public var errorDescription: String? {
        switch self {
        case .noGrammarFileFound:
            return "No grammar file found in the bundle."
        }
    }
    
    
    public var failureReason: String? {
        switch self {
        case .noGrammarFileFound:
            return "The grammar file is missing from the bundle."
        }
    }
    
    
    public var recoverySuggestion: String? {
        switch self {
        case .noGrammarFileFound:
            return "\(Introspection.appName) might be corrupted. You may need to re-download it, or modify the distribution to include the necessary grammar file (\(grammarResource.name).\(grammarResource.extension))"
        }
    }
}



// MARK: - compile

public extension Compiler {
    func compile(_ sourceFilePaths: [URL]) async throws -> [Data] {
        try await compile(sourceFilePaths.map { (url: URL) -> LazySourceLoader in
            let fileURL = url
            return { @Sendable () async throws -> String in
                let data = try Data(contentsOf: fileURL)
                let string = String(data: data, encoding: .utf8)
                return try string.unwrappedOrThrow(error: EncodingError(incorrectlyEncodedFile: fileURL))
            }
        })
    }
    
    
    func compile(_ sources: [LazySourceLoader]) async throws -> [Data] {
        let tasks: [Task<String, Error>] = sources.map { sourceLoader in
            Task { try await sourceLoader() }
        }
        
        return try await withThrowingTaskGroup(of: Data.self, returning: [Data].self) { taskGroup in
            for task in tasks {
                let goodToGo = taskGroup.addTaskUnlessCancelled {
                    let source = try await task.value
                    return try await compile(source)
                }
                
                guard goodToGo else { break }
            }
            
            try await taskGroup.waitForAll()
            
            return try await taskGroup.collect()
        }
    }
    
    
    @Sendable
    func compile(_ source: String) async throws -> Data {
        let syntaxTree = try parser.syntaxTree(for: source)
        return "\(syntaxTree)".data(using: .utf8)!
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

