extension SummarizedTree: IdentifiedCollection where Element: Identifiable, Context: IdentifiedSummarizedTreeContext {
    
    @inlinable
    public func contains(id: Element.ID) -> Bool {
        if context.isMappingElementsToLeafStorages {
            return context.contains(id: id)
        } else {
            return offset(id: id) != nil
        }        
    }
    
    @inlinable
    public func offset(id: Element.ID) -> Int? {
        guard context.isMappingElementsToLeafStorages else {
            for (i, each) in enumerated() {
                if each.id == id {
                    return i
                }
            }
            return nil
        }
        
        guard let leaf = context[trackedLeafOf: id]?.inner.takeUnretainedValue() else {
            return nil
        }
        
        let leafId = ObjectIdentifier(leaf)
        var offset = leaf.rd { $0.buffer.firstIndex { $0.id == id }! }
        var parent = context[trackedParentStorageOf: leafId]
        var child = leafId

        while let p = parent?.inner.takeUnretainedValue() {
            /*for each in p.subSequence {
                if each.objectIdentifier == child {
                    break
                } else {
                    offset += each.summary.count
                }
            }*/
            
            p.rd { handle in
                let buffer = handle.buffer
                for each in buffer {
                    if each.objectIdentifier == child {
                        return
                    } else {
                        offset += each.summary.count
                    }
                }
            }
            
            let pId = ObjectIdentifier(p)            
            parent = context[trackedParentStorageOf: pId]
            child = pId
        }
        
        return offset
    }
    
    @inlinable
    public subscript(id: ID) -> Element? {
        get {
            guard context.isMappingElementsToLeafStorages else {
                for each in self {
                    if each.id == id {
                        return each
                    }
                }
                return nil
            }
            
            guard let leaf = context[trackedLeafOf: id]?.inner.takeUnretainedValue() else {
                return nil
            }
            
            return leaf.rd { handle in
                for each in handle.buffer {
                    if each.id == id {
                        return each
                    }
                }
                return nil
            }
        }
    }

}
