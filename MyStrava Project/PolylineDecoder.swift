import CoreLocation
import Foundation

enum PolylineDecoder {
    static func decode(_ encoded: String) -> [CLLocationCoordinate2D] {
        var coordinates: [CLLocationCoordinate2D] = []
        var index = encoded.startIndex
        var latitude = 0
        var longitude = 0

        while index < encoded.endIndex {
            guard let latitudeDelta = nextValue(in: encoded, index: &index) else { break }
            latitude += latitudeDelta
            guard let longitudeDelta = nextValue(in: encoded, index: &index) else { break }
            longitude += longitudeDelta
            coordinates.append(
                CLLocationCoordinate2D(
                    latitude: Double(latitude) / 1e5,
                    longitude: Double(longitude) / 1e5
                )
            )
        }

        return coordinates
    }

    private static func nextValue(in encoded: String, index: inout String.Index) -> Int? {
        var result = 0
        var shift = 0

        while index < encoded.endIndex {
            let value = Int(encoded[index].asciiValue ?? 63) - 63
            index = encoded.index(after: index)
            result |= (value & 0x1F) << shift
            shift += 5
            if value < 0x20 {
                let decoded = (result & 1) != 0 ? ~(result >> 1) : (result >> 1)
                return decoded
            }
        }

        return nil
    }
}
