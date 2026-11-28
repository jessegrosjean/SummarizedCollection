public protocol IdentifiedCollection: Collection where Element: Identifiable {
    
    typealias ID = Element.ID
    
    func offset(id: ID) -> Int?
    subscript(id: ID) -> Element? { get }
    //func iteratorAt(id: ID) -> Iterator<Element> { get } use next/prev leaf
    //func cursorAt(id: ID) -> Iterator<Element> { get }

}

extension IdentifiedCollection {

    @inlinable
    public func offset(id: ID) -> Int? {
        for (i, each) in enumerated() {
            if each.id == id {
                return i
            }
        }
        return nil
    }

    @inlinable
    public subscript(id: ID) -> Element? {
        get {
            for each in self {
                if each.id == id {
                    return each
                }
            }
            return nil
        }
        //set { assert(false) }
    }

}
