//
//  fimppc.swift
//  fimppc
//
//  Created by Ky on 2025-12-02.
//  Public domain, under The Fair License. See LICENSE.txt
//

import Foundation

import ArgumentParser
import SimpleLogging



@main
struct fimppc: AsyncParsableCommand {
    
    @Flag(name: .customLong("stdin"), help: "Read source from stdin instead of source files")
    var useStdin: Bool = false
    
    @Argument(help: "Everything else you send is considered to be a path to a FiM++ source file")
    var inputFilePaths: [String]
    
    
    mutating func run() async throws {
        do {
            print("starting...")
            let outputFiles: [Data]
            let compiler = try Compiler()
            
            if useStdin || inputFilePaths.isEmpty {
                let input = try String(
                    data: FileHandle.standardInput.readDataToEndOfFile(),
                    encoding: .utf8)
                    .unwrappedOrThrow(error: InputError.emptyInput)
                outputFiles = [try await compiler.compile(input)]
            }
            else {
                outputFiles = try await compiler.compile(inputFilePaths.map { URL(filePath: $0) })
            }
            
            for (index, outputFile) in outputFiles.enumerated() {
                // `outputFile` is a URL, so give it an explicit URL destination.
                let destination = URL(string: FileManager.default.currentDirectoryPath)!
                try outputFile.write(to: destination.appending(component: "\(index).o"))
            }
        }
        catch let error as LocalizedError {
            log(error: error.bestDescription)
            throw error
        }
    }
}



public enum InputError: LocalizedError {
    case emptyInput
    
    public var errorDescription: String {
        switch self {
        case .emptyInput:
            return "No input provided."
        }
    }
    
    
    public var failureReason: String? {
        switch self {
        case .emptyInput:
            return "No input file was specified, and stdin was empty."
        }
    }
    
    
    public var recoverySuggestion: String? {
        switch self {
        case .emptyInput:
            return "Specify input files/directories or provide input via stdin using `--stdin`."
        }
    }
}
