import SwiftUI

@propertyWrapper
struct PersistedSet: DynamicProperty {
    @AppStorage private var data: Data

    init(wrappedValue: Set<UUID> = [], _ key: String) {
        self._data = AppStorage(wrappedValue: PersistedSet.encode(wrappedValue), key)
    }

    var wrappedValue: Set<UUID> {
        get { PersistedSet.decode(data) }
        nonmutating set { data = PersistedSet.encode(newValue) }
    }

    var projectedValue: Binding<Set<UUID>> {
        Binding(
            get: { self.wrappedValue },
            set: { self.wrappedValue = $0 }
        )
    }

    private static func encode(_ set: Set<UUID>) -> Data {
        (try? JSONEncoder().encode(Array(set))) ?? Data()
    }

    private static func decode(_ data: Data) -> Set<UUID> {
        (try? JSONDecoder().decode([UUID].self, from: data)).map(Set.init) ?? []
    }
}
