@usableFromInline
var innerCapacityCache: [ObjectIdentifier: Any] = [:]

@usableFromInline
var leafCapacityCache: [ObjectIdentifier: Any] = [:]

@usableFromInline
var nonTrackingContextCache: [ObjectIdentifier: Any] = [:]

extension SummarizedTreeContext {

    @inlinable
    public static var innerCapacity: Slot {
        #if DEBUG
            return 4
        #else
            if let capacity = innerCapacityCache[ObjectIdentifier(Self.self)] as? Slot {
                return capacity
            }
            
            let capacityInBytes = 1024
            let capacity = Slot(Swift.max(16, (capacityInBytes - MemoryLayout<Node.Header>.stride) / MemoryLayout<Node>.stride))
            innerCapacityCache[ObjectIdentifier(Self.self)] = capacity
            return capacity
        #endif
    }
    
    @inlinable
    public static var leafCapacity: Slot {
        #if DEBUG
            return 4
        #else
            if let capacity = leafCapacityCache[ObjectIdentifier(Self.self)] as? Slot {
                return capacity
            }

            let capacityInBytes = 1024
            let capacity = Slot(Swift.max(16, (capacityInBytes - MemoryLayout<Node.Header>.stride) / MemoryLayout<Element>.stride))
            leafCapacityCache[ObjectIdentifier(Self.self)] = capacity
            return capacity
       #endif
    }

    @inlinable
    public static var nonTracking: Self {
        get {
            if let nonTracking = nonTrackingContextCache[ObjectIdentifier(Self.self)] as? Self {
                return nonTracking
            }
            let nonTracking = Self.init()
            nonTrackingContextCache[ObjectIdentifier(Self.self)] = nonTracking
            return nonTracking
        }
        set {}
    }
    
    // Default context performs no tracking.
    // Tracking is only needed for contexts that support identified items
    // and need to walk tree backwards to get offset from item.ID.
    
    @inlinable
    public var isMappingElementsToLeafStorages: Bool {
        rootStorageObjectIdentifier != nil
    }

    @inlinable
    public var rootStorageObjectIdentifier: ObjectIdentifier? {
        get { nil }
        set {}
    }
    
    @inlinable
    public func isTrackingStorage(objectIdentifier: ObjectIdentifier) -> Bool {
        false
    }
    
    @inlinable
    public func reserveCapacity(_ n: Int) {}
    
    @inlinable
    public subscript(trackedParentStorageOf storageIdentifier: ObjectIdentifier) -> TrackedParent? {
        get { nil }
        set { assert(false) }
    }
    
    @inlinable
    public subscript(trackedPrevLeafStorageOf leafStorageIdentifier: ObjectIdentifier) -> TrackedLeaf? {
        get { nil }
        set { assert(false) }
    }
    
    @inlinable
    public subscript(trackedNextLeafStorageOf leafStorageIdentifier: ObjectIdentifier) -> TrackedLeaf? {
        get { nil }
        set { assert(false) }
    }
    
    @inlinable
    public subscript(trackedLeafStorageOf element: Element) -> TrackedLeaf? {
        get { nil }
        set { assert(false) }
    }
    
    @inlinable
    public func validateInsert<C>(_ elements: C, in tree: SummarizedTree<Self>) where C: Collection, C.Element == Element {}
    
    @inlinable
    public func validateReplace<C>(
        subrange: Range<Int>,
        with newElements: C,
        in tree: SummarizedTree<Self>
    ) where C: Collection, C.Element == Element {}

}
