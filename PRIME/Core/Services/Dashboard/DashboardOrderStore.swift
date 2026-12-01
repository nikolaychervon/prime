import Foundation

enum DashboardOrderStore {
    static func parse(_ jsonCSV: String) -> [DashboardCardID] {
        let parts = jsonCSV.split(separator: ",").compactMap { DashboardCardID(rawValue: String($0)) }
        var order = parts
        for id in DashboardCardID.allCases where !order.contains(id) {
            order.append(id)
        }
        return order.isEmpty ? DashboardCardID.defaultOrder : order
    }

    static func serialize(_ order: [DashboardCardID]) -> String {
        order.map(\.rawValue).joined(separator: ",")
    }

    static func move(order: inout [DashboardCardID], from: IndexSet, to: Int) {
        order.move(fromOffsets: from, toOffset: to)
    }
}
