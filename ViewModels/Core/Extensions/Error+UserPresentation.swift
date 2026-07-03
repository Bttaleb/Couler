//
//  Error+UserPresentation.swift
//  Couler
//
//  Created by Nyla Wilson on 5/7/26.
//

import Foundation

extension Error {
    var shouldPresentToUser: Bool {
        if self is CancellationError { return false }
        let ns = self as NSError
        if ns.domain == NSURLErrorDomain, ns.code == NSURLErrorCancelled { return false }
        if let url = self as? URLError, url.code == .cancelled { return false }
        return true
    }
}

