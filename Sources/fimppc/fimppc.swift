//
//  fimppc.swift
//  fimppc
//
//  Created by Ky on 2025-12-02.
//  Public domain, under The Fair License. See LICENSE.txt
//

import Foundation

import ArgumentParser



@main
struct fimppc: ParsableCommand {
    
    @Argument
    var inputFilePaths: [String]
    
    mutating func run() throws {
        let outputFiles = Compiler().compile(inputFilePaths.map { URL(filePath: $0) })
        for outputFile in outputFiles {
            // `outputFile` is a URL, so give it an explicit URL destination.
            let destination = URL(string: currentWorkingDirectory)!
            try outputFile.write(to: destination)
        }
    }
}



public var currentWorkingDirectory: String {
    FileManager.default.currentDirectoryPath
}
