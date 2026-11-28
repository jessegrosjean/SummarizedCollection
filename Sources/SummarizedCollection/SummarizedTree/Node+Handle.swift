extension SummarizedTree.Node {
    
    @inlinable
    @inline(__always)
    func rdInner<R>(_ body: (InnerStorage.Handle) throws -> R) rethrows -> R {
        try inner.rd { try body($0) }
    }
    
    @inlinable
    @inline(__always)
    func rdLeaf<R>(_ body: (LeafStorage.Handle) throws -> R) rethrows -> R {
        try leaf.rd { try body($0) }
    }

    @inlinable
    @inline(__always)
    mutating func mutInner<R>(
        isUnique: Bool? = nil,
        ctx: inout Context,
        body: (InnerStorage.Handle, inout Context) throws -> R
    ) rethrows -> R {
        ensureUnique(isUnique, ctx: &ctx)
        defer { updateFromStorage() }
        return try inner.mut { try body($0, &ctx) }
    }

    @inlinable
    @inline(__always)
    mutating func mutInner<R>(
        with node: inout Self,
        ctx: inout Context,
        body: (InnerStorage.Handle, InnerStorage.Handle, inout Context) throws -> R
    ) rethrows -> R {
        try mutInner(ctx: &ctx) { handle, ctx in
            try node.mutInner(ctx: &ctx) { nodeHandle, ctx in
                return try body(handle, nodeHandle, &ctx)
            }
        }
    }
    
    @inlinable
    @inline(__always)
    mutating func mutLeaf<R>(
        isUnique: Bool? = nil,
        ctx: inout Context,
        body: (LeafStorage.Handle, inout Context) throws -> R
    ) rethrows -> R {
        ensureUnique(isUnique, ctx: &ctx)
        defer { updateFromStorage() }
        return try leaf.mut { try body($0, &ctx) }
    }

    @inlinable
    @inline(__always)
    mutating func mutLeaf<R>(
        with node: inout Self,
        ctx: inout Context,
        body: (LeafStorage.Handle, LeafStorage.Handle, inout Context) throws -> R) rethrows -> R
    {
        try mutLeaf(ctx: &ctx) { handle, ctx in
            try node.mutLeaf(ctx: &ctx) { nodeHandle, ctx in
                return try body(handle, nodeHandle, &ctx)
            }
        }
    }
    
    @inlinable
    @inline(__always)
    mutating func updateFromStorage() {
        if isInner {
            _header = inner.header
        } else {
            _header = leaf.header
        }
    }
    
    @inlinable
    mutating func isUnique() -> Bool {
        if isInner {
            return isKnownUniquelyReferenced(&_inner)
        } else if isKnownUniquelyReferenced(&_leaf) {
            return true
        }
        return false
    }

    @inlinable
    mutating func ensureUnique(_ isUnique: Bool? = nil, ctx: inout Context) {
        if let isUnique = isUnique {
            if !isUnique {
                copy(ctx: &ctx)
            }
        } else if !self.isUnique() {
            copy(ctx: &ctx)
        }
    }
    
    @inlinable
    mutating func copy(ctx: inout Context) {
        let objectIdentifier = objectIdentifier
        let isTracking = ctx.isTrackingStorage(objectIdentifier: objectIdentifier)
        
        self = Self(copying: self)

        if isTracking {
            // Updated context with new instance
            
            let isRoot = ctx.rootStorageObjectIdentifier == objectIdentifier
            let parent = ctx[trackedParentStorageOf: objectIdentifier]
            
            if isRoot {
                ctx.rootStorageObjectIdentifier = objectIdentifier
            }
                    
            ctx[trackedParentStorageOf: objectIdentifier] = nil
            ctx[trackedParentStorageOf: objectIdentifier] = parent
            
            if isInner {
                let unmanged: Unmanaged = .passUnretained(inner)
                for each in children {
                    ctx[trackedParentStorageOf: each.objectIdentifier] = .init(inner: unmanged)
                }
            } else {
                let unmanged: Unmanaged = .passUnretained(leaf)
                for each in elements {
                    ctx[trackedLeafStorageOf: each] = .init(inner: unmanged)
                }
            }
        }
        
    }
}
