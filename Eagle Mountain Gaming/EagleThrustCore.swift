import Foundation
import SwiftUI

struct EagleEntryScreen: View {
    @StateObject private var loader: EagleWebLoader

    init(loader: EagleWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            EagleWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                EagleProgressIndicator(value: percent)
            case .failure(let err):
                EagleErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                EagleOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct EagleProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            EagleLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct EagleErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct EagleOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}

