import CasterrCore
import MetricKit

/// Receives the freeze and crash reports iOS hands Casterr on a later launch, and keeps them for Report a Bug.
final class Diagnostics: NSObject, MXMetricManagerSubscriber, Sendable {
    static let shared = Diagnostics()
    let reports = FreezeReports.standard

    func start() {
        MXMetricManager.shared.add(self)
    }

    func didReceive(_ payloads: [MXDiagnosticPayload]) {
        for payload in payloads {
            try? reports.save(payload.jsonRepresentation())
        }
    }
}
