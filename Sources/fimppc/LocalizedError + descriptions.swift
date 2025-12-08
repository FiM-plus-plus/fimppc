//
//  LocalizedError + descriptions.swift
//  fimppc
//
//  Created by Ky on 2025-12-06.
//  Public domain, under The Fair License. See LICENSE.txt
//

import Foundation




internal extension LocalizedError {
    var bestDescription: String {
        """
        \(errorDescription ?? localizedDescription)
        
        \(recoverySuggestion ?? "Please try again or contact the FiM++ maintainers")
        """
    }
}



internal extension CustomStringConvertible where Self: LocalizedError {
    var description: String { bestDescription }
}
