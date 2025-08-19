//
//  ObservedPropertyWrapper.swift
//  ObservedPropertyWrapper
//
//  Created by Tobias Jordan on 06.08.25.
//  Copyright © 2025 Mailbutler. All rights reserved.
//

import Combine

@propertyWrapper
public final class Observed<Value> {
    public struct Change {
        public let old: Value
        public let new: Value
    }

    private let subject: CurrentValueSubject<Value, Never>

    public init(wrappedValue: Value) {
        self.subject = CurrentValueSubject(wrappedValue)
    }

    public var wrappedValue: Value {
        get { subject.value }
        set { subject.value = newValue }
    }

    public var projectedValue: Publishers {
        return Publishers(subject: subject)
    }

    public struct Publishers {
        fileprivate let subject: CurrentValueSubject<Value, Never>

        public func changes(initial: Bool) -> AnyPublisher<Change, Never> {
            let changePublisher = subject
                .scan((old: subject.value, new: subject.value)) { (old: $0.new, new: $1) }
                .map { Change(old: $0.old, new: $0.new) }
            return initial ? changePublisher.eraseToAnyPublisher() : changePublisher.dropFirst().eraseToAnyPublisher()
        }

        public var changes: AnyPublisher<Change, Never> {
            return changes(initial: false)
        }

        public func values(initial: Bool) -> AnyPublisher<Value, Never> {
            return initial ? subject.eraseToAnyPublisher() : subject.dropFirst().eraseToAnyPublisher()
        }

        public var values: AnyPublisher<Value, Never> {
            return values(initial: false)
        }
    }
}
