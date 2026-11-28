import XCTest
import OSLog

@testable import SummarizedCollection

import _CollectionsTestSupport

final class PerformanceTests: CollectionTestCase {
    
    let count = 1_000_000
    
    @usableFromInline
    struct IdentifiedItem: Identifiable {
        @usableFromInline
        let id: Int
    }

    func testForLoopListOfRow() {
        let list = List((0..<count).map { Row(id: $0, line: "\($0)", height: 1) })
        //OSLog.pointsOfInterest.begin(name: "testForEachListOfRow")
        //measure {
            for _ in list {
            }
        //}
        //OSLog.pointsOfInterest.end(name: "testForEachListOfRow")
    }

    func testForEachListOfRow() {
        let list = List((0..<count).map { Row(id: $0, line: "\($0)", height: 1) })
        //OSLog.pointsOfInterest.begin(name: "testForEachListOfRow")
        //measure {
        list.forEach { _ in            
        }
        //}
        //OSLog.pointsOfInterest.end(name: "testForEachListOfRow")
    }

    func testForEachArrayOfRow() {
        let array = Array((0..<count).map { Row(id: $0, line: "\($0)", height: 1) })
        //OSLog.pointsOfInterest.begin(name: "testForEachArrayOfRow")
        measure {
            for _ in array {
            }
        }
        //OSLog.pointsOfInterest.end(name: "testForEachArrayOfRow")
    }

    func testPerformanceIdentifiedList() {
        let list = IdentifiedList((0..<count).map { IdentifiedItem(id: $0) })
        let shuffled = (0..<count).shuffled()

        OSLog.pointsOfInterest.begin(name: "testPerformanceIdentifiedList")
        measure {
            for i in shuffled {
                precondition(list.offset(id: i) == i)
            }
        }
        OSLog.pointsOfInterest.end(name: "testPerformanceIdentifiedList")
    }
    
    func testPerformanceArray() {
        let list = Array((0..<count).map { IdentifiedItem(id: $0) })
        let shuffled = (0..<count).shuffled()
        
        OSLog.pointsOfInterest.begin(name: "testPerformanceArray")
        measure {
            for i in shuffled {
                precondition(list.firstIndex { $0.id == i } == i)
            }
        }
        OSLog.pointsOfInterest.end(name: "testPerformanceArray")
    }
    
}
