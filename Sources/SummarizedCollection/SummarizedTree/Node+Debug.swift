#if DEBUG
extension SummarizedTree.Node: CustomDebugStringConvertible {
    
    static func debugNode(node: Node, indent: Int, result: inout String) {
        result.append(String(repeating: "  ", count: indent))
        
        if node.isInner {
            result.append("<Inner: \(Unmanaged.passUnretained(node.inner).toOpaque()) height: \(node.height) count: \(node.summary.count)>\n")
            for each in node.children {
                debugNode(node: each, indent: indent + 1, result: &result)
            }
        } else {
            result.append("<Leaf \(Unmanaged.passUnretained(node.leaf).toOpaque()) count: \(node.summary.count)>\n")
            result.append("\(String(repeating: "  ", count: indent + 1))\(node.leaf.subSequence)\n")
        }
    }
    
    @usableFromInline
    var debugDescription: String {
        var result = ""
        Node.debugNode(node: self, indent: 0, result: &result)
        return result
    }

}
#endif

extension SummarizedTree.Node {
    
    @inlinable
    func ensureValid(parent: Node?, ctx: Context) {
        if ctx.isMappingElementsToLeafStorages {
            let trackedParent = ctx[trackedParentStorageOf: objectIdentifier]
            assert(trackedParent?.inner.takeUnretainedValue() === parent?.inner)
        }
        
        if isLeaf {
            assert(height == 0)
            assert(count > 0 || parent == nil)
            assert(summary == Summary.summarize(elements: leaf.subSequence))
            
            if let parent, parent.slotCount > 1 {
                assert(!slotsUnderflowing)
            }
            
            if ctx.isMappingElementsToLeafStorages {
                for each in leaf.subSequence {
                    let trackedLeaf = ctx[trackedLeafStorageOf: each]
                    assert(trackedLeaf?.inner.takeUnretainedValue() === leaf)
                }
            }
        } else {
            assert(height > 0)
            assert(count > 0)

            if let parent {
                assert(height == parent.height - 1)
            }
            
            assert(inner.header.slotCount <= Context.innerCapacity)
            var childrenSummary: Summary = .zero
            for each in inner.subSequence {
                each.ensureValid(parent: self, ctx: ctx)
                childrenSummary += each.summary
            }
            assert(inner.header.summary == childrenSummary)
        }
    }
    
}
