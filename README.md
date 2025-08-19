# ObservedPropertyWrapper

A useful Swift property wrapper that allows being notified _after_ a property has changed.

## Problem
Combine's built-in `@Published` property wrapper uses the `objectWillChange` publisher causing the observer to be notified _before_ the property actually changes. Depending on the use case though, this may be inconvenient (see this [swift forums discussion](https://forums.swift.org/t/is-this-a-bug-in-published/31292/71) for more info/discussion and other potential solutions).

## Solution
This custom property wrapper `@Observed` offers a possible solution to this by using combine's `CurrentValueSubject` to replicate Cocoa's KVO observer behavior, allowing to observe either the new value only or the changes (old/new value) _after_ the property was changed using `AnyPublisher`.

## Demo

```swift
@Observed var property = "String"

$property.values.sink { newValue in
    // Do something with the new value
}

or

$property.changes.sink { changes in
    // Do something with changes.old/changes.new
}
```

Note: Use `values(initial: true)` or `changes(initial: true)` to replicate KVO's `NSKeyValueObservingOptions.intial` observer option.
